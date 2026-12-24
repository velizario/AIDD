---
name: doctor
description: Check that AIDD is installed correctly on this machine and in this repo - versions, duplicate plugins, folder trust, preset and managed files - and suggest the fix for each problem. Read-only until you approve a fix.
---

Check the AIDD installation. **Change nothing** until I approve a fix. Never print the value of a token or key.

Expected versions are in `../../versions.json`, and the plugin's own version in `../../.claude-plugin/plugin.json` (both relative to this SKILL.md).

## 1. Machine

| Check | How | Fix |
|---|---|---|
| Newest release | `git ls-remote --tags https://github.com/velizario/AIDD.git "aidd--v*"` against the plugin version | Run the AIDD installer, restart Claude Code |
| OpenSpec version | `openspec --version` equals `openspec` in `versions.json` | Run the AIDD installer again |
| Superpowers | `claude plugin list --json` shows `superpowers@aidd` in the expected version, enabled | Run the installer again |
| No second Superpowers | No other `superpowers@...` except `@synced`, which is ignored | `claude plugin uninstall <id>` |
| Git identity | `git config user.name` and `user.email` | Set them |

## 2. This repo (skip if there is no `.aidd.json`, and say so)

| Check | How | Fix |
|---|---|---|
| Versions match | `.aidd.json` against the plugin version | Repo older: `/aidd:update`. Plugin older: run the installer |
| Mode | `mode` in `.aidd.json` is `guided` or `independent` (missing means `guided`). In `independent`, `git push` is not in `ask`, or the agent still stops there | Correct it, or remove that rule if I want no question |
| Folder trusted | `echo $OPENSPEC_TELEMETRY $SUPERPOWERS_DISABLE_TELEMETRY` prints `0 1` | Restart Claude Code here and accept the trust prompt |
| Settings | `.claude/settings.json` is valid JSON, enables both plugins, and points at the marketplace the plugin came from | `/aidd:update` |
| Deploy scripts | No `allow` rule covers a script that deploys, publishes, migrates or deletes | Move it to `ask` |
| Preset loads | `openspec validate --all --strict` | Report the error |
| Rules match the version | The `sha` under `presets` in `openspec/config.yaml` is the commit of the tag `aidd--v<version in .aidd.json>` | `/aidd:update` |
| Pipeline version | The OpenSpec version in the pipeline files equals `versions.json` | `/aidd:update` |
| Managed files unchanged | `CLAUDE.md`, `ci/`, the PR template against `../setup/templates/core/` | Move local edits to `AGENTS.md` |

## 3. Report

One table: check, result (ok, problem, could not check), fix. Then the single most important next step. If everything is fine, say so in one line. Offer to apply the fixes one by one.
