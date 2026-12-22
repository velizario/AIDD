#!/usr/bin/env bash
# Prints a notice for the user when the repo's AIDD version differs from the plugin's.
# Silent in repos without AIDD and when versions match. Reads two files, changes nothing.
repo_file="${CLAUDE_PROJECT_DIR:-.}/.aidd.json"
plugin_file="${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}/.claude-plugin/plugin.json"
[ -f "$repo_file" ] && [ -f "$plugin_file" ] || exit 0
version() { sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9.]*\)".*/\1/p' "$1" | head -n 1; }
repo=$(version "$repo_file"); plugin=$(version "$plugin_file")
[ -n "$repo" ] && [ -n "$plugin" ] && [ "$repo" != "$plugin" ] || exit 0
newest=$(printf '%s\n%s\n' "$repo" "$plugin" | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
if [ "$newest" = "$plugin" ]; then
  msg="AIDD: this repo is on $repo, your plugin is $plugin. Run /aidd:update to bring the repo up to date."
else
  msg="AIDD: this repo is on $repo, your plugin is only $plugin. Run the AIDD installer again to update your machine."
fi
printf '{"systemMessage":"%s"}\n' "$msg"
