---
name: setup
description: Install AIDD in the current repository from a stack profile (java-single, java-maven-multimodule, angular or node-web). Writes the repo's agent files, settings, pipeline steps and OpenSpec setup on a branch, for review as a pull request.
argument-hint: "[java-single | java-maven-multimodule | angular | node-web]"
disable-model-invocation: true
---

Install AIDD in this repository with profile: $ARGUMENTS

The templates are in the `templates/` folder next to this SKILL.md: `templates/core/` for every repo and `templates/profiles/<profile>/` for the stack. `templates/README.md` explains the profiles. Read it first.

## 1. Look first, then ask once

Find out as much as you can yourself. Do not ask me about anything you can detect.

| Find out | How | Default if unclear |
|---|---|---|
| Profile | The argument; otherwise `pom.xml` with `mvnw`; root `pom.xml` with `<modules>`; `angular.json`; `package.json` without `angular.json` | Ask |
| Code host | Remote URL, `.github/`, `bitbucket-pipelines.yml` | Other host: install everything except pipeline files, and say so |
| Default branch | `git remote show origin` or local branches | `main` |
| Tools | `openspec --version` equals `openspec` in `../../versions.json` | Stop and ask me to run the AIDD installer |
| Newest release | `git ls-remote --tags https://github.com/velizario/AIDD.git "aidd--v*"`, compared with `version` in `../../.claude-plugin/plugin.json` | If the plugin is older, stop and ask me to run the AIDD installer and restart Claude Code. If the lookup fails, continue and say so |
| Clean start | `git status` | Stop if there are uncommitted changes |
| Existing files | Every file this setup would create or change | |
| Risky scripts | Scripts in `package.json`, Makefiles and shell scripts that deploy, publish, migrate, delete data or change a hosted service | |
| Readiness | Try the verify command; look for a pipeline step that tests every pull request; note failing or skipped tests | |

Then show **one plan** and wait for my approval of it as a whole:

1. Profile, host, default branch, and the branch you will work on: `chore/aidd-setup` from the default branch (in a new project, stay on `chore/new-project`).
2. **Readiness:** what you found for each of the three blockers: builds with one command, tests run on every PR, known test status. If one isn't met, recommend stopping and fixing it first. Continue only if the person responsible for the repo explicitly accepts the gap; record that in the PR. In a new project, a passing verify command is enough, because this setup adds the tests on every PR.
3. **Review mode:** `local` unless I choose `ci`. In `local`, developers run `/aidd:review-pr` with their own Claude login; no Claude runs in the pipeline. `ci` reviews every PR in the pipeline and needs a Claude credential stored as a secret.
4. **Mode:** `guided` unless I choose `independent`. In `independent`, the agent goes from an approved plan to an open pull request without stopping, and decides open details itself; `CLAUDE.md` has the limits. Recommend `guided` when several people share the repo or its tests are weak.
5. **Organisation overlay:** none unless I give a folder. It may hold `constitution.md`, `openspec-context.yaml`, `CODEOWNERS` and `AGENTS-extra.md`, which win over the templates.
6. Files to create, files to merge, and scripts that will always ask first.

## 2. Write the files

Never overwrite an existing file silently: for files that already exist, show the difference and ask, or merge as described. Copy and merge files with your own file tools (read, write, edit), not with scripts: Python may not be installed, especially in Git Bash on Windows.

| Target in the repo | From | How |
|---|---|---|
| `CLAUDE.md` | `core/CLAUDE.md` | Managed by AIDD. If a `CLAUDE.md` exists, move anything repo-specific from it into `AGENTS.md`. |
| `constitution.md` | overlay, otherwise `core/constitution.md` | Only if missing. Owned by the team afterwards. |
| `ci/review-prompt.md` | `core/ci/` | Managed. Used by `/aidd:review-pr` in both review modes. |
| `ci/claude-pr-review.sh` | `core/ci/` | Managed. Review mode `ci` only. |
| `docs/pull-request-template.md` | `core/docs/pull-request-template.md` | Managed. |
| GitHub: `.github/pull_request_template.md` | the same file | Managed. If the repo already has its own, show the difference and ask. On Bitbucket, tell me to paste the text into the repository settings. |
| `docs/architecture.md`, `docs/adr/0000-adr-template.md` | `core/docs/` | Only if missing. Owned by the repo afterwards. |
| `AGENTS.md` | `profiles/<profile>/AGENTS.md`, plus the overlay's `AGENTS-extra.md` appended | Owned by the repo. See step 4. |
| `.claude/settings.json` | `profiles/<profile>/settings.json` | Merge with any existing file: add our `extraKnownMarketplaces`, `enabledPlugins`, `env` and permission rules; keep the repo's own rules. Then read the repo's scripts (`package.json`, Makefile, shell scripts): any that deploys, publishes, deletes data or changes a hosted service must be in `ask` or `deny`, never covered by an `allow` rule. |
| `.claude/hooks/format-java.sh` | `profiles/java-single/hooks/` | java-single only. |
| `.github/CODEOWNERS` or `.bitbucket/CODEOWNERS` | overlay, otherwise `profiles/<profile>/CODEOWNERS` | Only if missing; otherwise show what to add. Placeholder reviewers stay TODO. |
| Bitbucket: `bitbucket-pipelines.yml` | `profiles/<profile>/bitbucket-pipelines.yml` | Merge: keep every existing step and trigger, add our pull-request steps. In review mode `ci`, enable the commented `claude-review` step. Show me the merged file before writing it. |
| GitHub: `.github/workflows/aidd-checks.yml` | `profiles/<profile>/github-checks.yml` | New file. If an existing workflow already builds and tests every PR, add only the OpenSpec job. |
| GitHub: `.github/workflows/claude-review.yml` | `core/github/claude-review.yml` | Review mode `ci` only. |
| `<module>/AGENTS.md`, `<module>/CLAUDE.md` | `profiles/java-maven-multimodule/module-template/` | java-maven-multimodule only, one pair per module listed in the root `pom.xml`. |

Copy `profiles/java-single/extras/` only if I ask for ArchUnit; `/aidd:architecture boundaries` sets up such a check later.

## 3. Set up OpenSpec

1. The OpenSpec version was checked in step 1.
2. `openspec init --tools claude --scope project --profile core --no-animation`. It also creates `.agents/skills/` and `.claude/skills/openspec*`; both are expected and are committed with the setup.
3. `openspec preset add aidd https://github.com/velizario/AIDD.git`. If the team uses its own fork, use that URL here and in `.claude/settings.json`.
   **Pin the rules to the plugin's release.** OpenSpec always links the newest commit, which may belong to another version than your plugin. Look up the release commit with `git ls-remote <repo URL> "refs/tags/aidd--v<plugin version>*"`: use the hash on the line ending in `^{}`, or the only line if there is just one. Set it as `sha` under `presets` in `openspec/config.yaml`, all 40 characters. If the tag doesn't exist, keep the linked commit and tell me that the rules are not pinned to a release.
4. Add the `context` and `rules` blocks from `profiles/<profile>/openspec-config.yaml` to `openspec/config.yaml`. If the overlay has `openspec-context.yaml`, add its `context` lines and `rules` to the same blocks (YAML keys must stay unique).
5. `openspec validate --all --strict` must pass.

## 4. Fill in what you can, mark the rest

Read the code (read-only) and draft the TODOs in `AGENTS.md`, the module `AGENTS.md` files and the OpenSpec `context`: what the repo does, modules, inputs and outputs, data owned, commands. Keep every line short. Leave a `TODO` where you are not sure; don't guess.

**Always fill in the "Testing rules" section** from what the repo actually has: test frameworks and libraries in the build files (JUnit, Mockito, Spring test slices, Testcontainers, Karma), how existing tests are written, and which tests need external systems (a database, the config server). Proposals rely on this section to plan tests with tools the repo really has.

Run the verify command from `AGENTS.md` once and report the result; in a multi-module Maven repo add `-fae` so every module reports. Don't fix anything.

## 5. Record and hand over

1. Write `.aidd.json` at the repo root: `{ "version": "<plugin version from plugin.json>", "profile": "<profile>", "review": "local" or "ci", "mode": "guided" or "independent" }`.
2. Commit as `chore: install AIDD <version> (<profile>)`.
3. Summarise: files created, files merged, TODOs left, and that this PR is **Tier 3** (it changes `.claude/`, pipelines and code owners). Ask me before pushing.
4. **Branch protection.** On GitHub, if `gh` is installed and signed in, offer to switch it on after the first pipeline run, so the check names exist. Show the exact settings first: pull request required, the AIDD checks must pass, no force pushes, and one approval if more than one person works on the repo. Apply them only with my explicit approval. Private repos on some plans don't support this; say so if it fails. On other hosts, or without `gh`, list the steps for me.
5. In review mode `ci`, tell me which secret to add and where (`INSTALL.md`, section 3). Never ask me to paste it here.
