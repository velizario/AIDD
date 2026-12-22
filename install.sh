#!/usr/bin/env bash
# AIDD installer for macOS and Linux. Safe to run again: it installs or updates.
#   bash install.sh            install or update
#   bash install.sh --check    check only, change nothing
#   bash install.sh --yes      answer yes to questions
# AIDD_SOURCE installs from a fork or a local folder instead of velizario/AIDD.
set -u
OPENSPEC_VERSION="2.4.1"
SUPERPOWERS_VERSION="7.0.2"
SOURCE="${AIDD_SOURCE:-velizario/AIDD}"

main() {
  local check=0 yes=0 problems=0 arg
  for arg in "$@"; do
    case "$arg" in
      --check) check=1 ;; --yes) yes=1 ;;
      *) echo "Unknown option: $arg"; return 2 ;;
    esac
  done
  ok()   { printf '  [ok]   %s\n' "$1"; }
  bad()  { printf '  [FAIL] %s\n' "$1"; problems=$((problems + 1)); }
  warn() { printf '  [note] %s\n' "$1"; }
  have() { command -v "$1" >/dev/null 2>&1; }
  plugins() { claude plugin list --json 2>/dev/null; }
  plugin_version() { plugins | grep -A 1 "\"id\": \"$1\"" | sed -n 's/.*"version": "\(.*\)".*/\1/p' | head -n 1; }
  openspec_version() { openspec --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1; }
  ask() {
    [ "$yes" = 1 ] && return 0
    local reply=""
    if ! { printf '  %s [y/N] ' "$1" > /dev/tty && read -r reply < /dev/tty; } 2>/dev/null; then return 1; fi
    case "$reply" in y|Y|yes) return 0 ;; *) return 1 ;; esac
  }
  run() { local out; if ! out=$("$@" 2>&1); then printf '%s\n' "$out" | tail -n 3 | sed 's/^/         /'; return 1; fi; }

  echo "AIDD: checking required tools"
  if ! have claude; then bad "Claude Code is missing. Install it and sign in, then run this again: https://code.claude.com/docs/en/setup"; return 1; fi
  if ! have git; then bad "Git is missing. Install it, then run this again."; return 1; fi
  ok "Claude Code and Git found"

  if [ "$check" = 0 ]; then
    echo "AIDD: installing"
    if [ "$(openspec_version)" != "$OPENSPEC_VERSION" ]; then
      if have npm && node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a===22&&b>=12)?0:1)' 2>/dev/null; then
        echo "  Installing OpenSpec $OPENSPEC_VERSION"; run npm install -g "@fission-ai/openspec@$OPENSPEC_VERSION" || true
      else
        warn "OpenSpec needs Node 22.12 or newer. Install Node, or see INSTALL.md for the build without Node."
      fi
    fi
    have openspec && run openspec config set telemetry.enabled false

    for id in $(plugins | sed -n 's/.*"id": "\(superpowers@[^"]*\)".*/\1/p' | sort -u); do
      case "$id" in superpowers@aidd|superpowers@synced) continue ;; esac
      if ask "Remove the second copy of Superpowers ($id)?"; then run claude plugin uninstall "$id" || true; fi
    done

    if claude plugin marketplace list --json 2>/dev/null | grep -q '"name": "aidd"'; then
      echo "  Updating the AIDD marketplace"; run claude plugin marketplace update aidd || true
    else
      echo "  Adding the AIDD marketplace"; run claude plugin marketplace add "$SOURCE" || true
    fi
    for p in aidd superpowers; do
      if [ -n "$(plugin_version "$p@aidd")" ]; then echo "  Updating $p"; run claude plugin update "$p@aidd" || true
      else echo "  Installing $p"; run claude plugin install "$p@aidd" || true; fi
    done
  fi

  echo "AIDD: result"
  local v; v=$(openspec_version)
  if [ "$v" = "$OPENSPEC_VERSION" ]; then ok "OpenSpec $v"; else bad "OpenSpec is ${v:-missing}, needs $OPENSPEC_VERSION"; fi
  if have openspec && [ "$(openspec config get telemetry.enabled 2>/dev/null)" != "false" ]; then warn "OpenSpec usage statistics are on"; fi
  v=$(plugin_version aidd@aidd); if [ -n "$v" ]; then ok "AIDD $v"; else bad "The AIDD plugin is not installed"; fi
  v=$(plugin_version superpowers@aidd)
  if [ "$v" = "$SUPERPOWERS_VERSION" ]; then ok "Superpowers $v"; else bad "Superpowers from AIDD is ${v:-missing}, needs $SUPERPOWERS_VERSION"; fi
  if plugins | grep '"id": "superpowers@' | grep -vqE '@(aidd|synced)"'; then bad "A second copy of Superpowers is installed. Remove it, or its skills load twice."; fi
  if [ -n "$(git config --global user.name)" ] && [ -n "$(git config --global user.email)" ]; then ok "Git identity set"
  else warn "No global Git name and email. Agents can't commit until you set them."; fi

  if [ "$problems" -gt 0 ]; then echo "AIDD: $problems problem(s) left. See INSTALL.md, Troubleshooting."; return 1; fi
  if [ "$check" = 0 ]; then echo "AIDD: ready. Restart Claude Code, then run /aidd:setup in a repo, or /aidd:new-project in an empty one."; fi
}
main "$@"
