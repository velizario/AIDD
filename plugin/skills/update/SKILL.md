---
name: update
description: Update this repository's AIDD files to the installed plugin version. Refreshes the managed files (CLAUDE.md, ci/, PR template), merges settings, and pins the OpenSpec preset to the same release, on a branch for review.
disable-model-invocation: true
---

Update AIDD in this repository.

The templates are in `../setup/templates/` relative to this SKILL.md.

## 1. Compare versions

1. Read `.aidd.json` in the repo (version, profile and review mode; no review mode means `local`). If it is missing, stop and suggest `/aidd:setup`.
2. Read the plugin version from `../../.claude-plugin/plugin.json`. Compare it with the newest release (`git ls-remote --tags https://github.com/velizario/AIDD.git "aidd--v*"`); if the plugin is older, ask me to run the AIDD installer and restart Claude Code first. If the repo is already on it, say so and stop unless I ask to re-apply.
3. The working tree must be clean. Create the branch `chore/aidd-update-<version>`.

## 2. Refresh managed files

Managed files belong to AIDD and are replaced with the template version: `CLAUDE.md`, `ci/review-prompt.md`, `docs/pull-request-template.md`, on GitHub `.github/pull_request_template.md`, and in review mode `ci` also `ci/claude-pr-review.sh`.

For each, show the difference. If the repo copy contains local edits that the template doesn't have, point them out: they belong in `AGENTS.md` instead. Then replace the file.

## 3. Merge settings

Merge `profiles/<profile>/settings.json` into `.claude/settings.json`: update our `extraKnownMarketplaces`, `enabledPlugins` and `env`, add new permission rules, and keep every rule the repo added itself. An empty `ask` list is a choice: leave it empty. Show the result.

Check the CI pipeline files against the profile's template for this host (`bitbucket-pipelines.yml` or `github-checks.yml`), especially the OpenSpec version, which must equal `openspec` in `../../versions.json`. Propose the changes; don't rewrite the repo's own steps.

## 4. Don't touch

`AGENTS.md` and module `AGENTS.md` files, `openspec/specs/`, `openspec/changes/`, `docs/architecture.md`, `docs/adr/`, `constitution.md`, `CODEOWNERS`. If a template for one of them changed in a way that matters, tell me what to add by hand.

## 5. OpenSpec

**Pin the rules to the plugin's release.** OpenSpec always links the newest commit, which may belong to another version than your plugin. Look up the release commit with `git ls-remote <repo URL> "refs/tags/aidd--v<plugin version>*"`: use the hash on the line ending in `^{}`, or the only line if there is just one. Set it as `sha` under `presets` in `openspec/config.yaml`, all 40 characters. If the tag doesn't exist, keep the linked commit and tell me that the rules are not pinned to a release. Then run `openspec update` to refresh OpenSpec's own skills. Do not use `openspec preset update`: it moves to the newest commit instead of the release.

If the preset is linked from a local folder (`path`), leave it and say so.

## 6. Always validate

Run `openspec validate --all --strict` and create and delete a throwaway change (`openspec new change aidd-update-check`, then remove its folder) to prove the preset still loads, even if you changed nothing yourself: the preset may have changed. If either fails, stop and report the error; don't fix the preset from this repo.

## 7. Finish

Update the version in `.aidd.json` and keep its other values. If it has no `mode`, add `"mode": "guided"` and tell me what `independent` would change. Commit as `chore: update AIDD to <version>`, summarise what changed, and ask me before pushing. Changes to `CLAUDE.md`, settings or the pipeline make it a **Tier 3** PR.
