#!/usr/bin/env bash
# Prints one line for the user when AIDD versions don't match. Works only in repos with .aidd.json.
#  1. A newer release exists than the installed plugin (looked up at most once a day, in the background).
#  2. The repo and the plugin have different versions.
# Set AIDD_NO_UPDATE_CHECK=1 to switch the lookup off. It only asks GitHub for the list of release tags.
repo_file="${CLAUDE_PROJECT_DIR:-.}/.aidd.json"
plugin_file="${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}/.claude-plugin/plugin.json"
[ -f "$repo_file" ] && [ -f "$plugin_file" ] || exit 0

source_url="${AIDD_RELEASE_URL:-https://github.com/velizario/AIDD.git}"
cache_dir="${CLAUDE_PLUGIN_DATA:-${HOME}/.cache/aidd}"
cache="$cache_dir/latest-release"

version() { sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9.]*\)".*/\1/p' "$1" | head -n 1; }
newest_of() { sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1; }
newer() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | newest_of)" = "$1" ]; }
notice() { printf '{"systemMessage":"%s"}\n' "$1"; }

if [ -z "${AIDD_NO_UPDATE_CHECK:-}" ] && [ -z "$(find "$cache" -mtime -1 2>/dev/null)" ]; then
  # Detached, so starting Claude Code never waits for the network. The result is used from the next start.
  (
    mkdir -p "$cache_dir"
    found=$(GIT_TERMINAL_PROMPT=0 git -c credential.helper= ls-remote --tags "$source_url" 'aidd--v*' |
      sed -n 's#.*refs/tags/aidd--v\([0-9][0-9.]*\)$#\1#p' | newest_of)
    if [ -n "$found" ]; then printf '%s\n' "$found" > "$cache"; fi
  ) < /dev/null > /dev/null 2>&1 &
fi

repo=$(version "$repo_file"); plugin=$(version "$plugin_file")
[ -n "$repo" ] && [ -n "$plugin" ] || exit 0
latest=""
if [ -z "${AIDD_NO_UPDATE_CHECK:-}" ] && [ -f "$cache" ]; then latest=$(grep -E '^[0-9]+(\.[0-9]+)*$' "$cache" | head -n 1); fi

if [ -n "$latest" ] && newer "$latest" "$plugin"; then
  notice "AIDD $latest is available, you have $plugin. Run the AIDD installer again, restart Claude Code, then /aidd:update in this repo."
elif newer "$repo" "$plugin"; then
  notice "AIDD: this repo is on $repo, your plugin is only $plugin. Run the AIDD installer again to update your machine."
elif newer "$plugin" "$repo"; then
  notice "AIDD: this repo is on $repo, your plugin is $plugin. Run /aidd:update to bring the repo up to date."
fi
exit 0
