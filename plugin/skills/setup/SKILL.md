---
name: setup
description: Install AIDD in the current repository from a stack profile (java-single, java-maven-multimodule, angular or node-web). Writes the repo's agent files, settings, pipeline steps and OpenSpec setup on a branch, for review as a pull request.
argument-hint: "[java-single | java-maven-multimodule | angular | node-web]"
disable-model-invocation: true
---

Install AIDD in this repository with profile: $ARGUMENTS

The templates are in the `templates/` folder next to this SKILL.md: `templates/core/` for every repo and `templates/profiles/<profile>/` for the stack. `templates/README.md` explains the profiles. Read it first.

## 1. Check before you start

1. **Readiness gate.** Ask me whether the three readiness blockers are met and signed off by whoever is responsible for this repo: it builds with one command, tests run on every PR, and the test status is known. If not, stop: offer `/aidd:readiness-check` instead. **New project** (branch `chore/new-project` with `docs/product/brief.md`): run the verify command instead of asking. If it passes, continue. Tests on every PR come with this setup, so tell me the pull request must not be merged before its first pipeline run is green.
2. **Profile.** If no profile was given, look at the repo (single `pom.xml` with `mvnw`; root `pom.xml` with `<modules>`; `angular.json`; `package.json` without `angular.json`) and suggest one. Wait for my OK.
3. **Clean start.** The working tree must be clean. Create the branch `chore/aidd-setup` from the default branch. In a new project, stay on `chore/new-project`.
4. **Host.** Find out where the repo is hosted (remote URL, existing `.github/` or `bitbucket-pipelines.yml`): GitHub or Bitbucket. Other hosts: install everything except the pipeline files and say so.
5. **Review mode.** Ask me which one: `local` (default) or `ci`. In `local`, no Claude runs in the pipeline: developers run `/aidd:review-pr` with their own Claude login before they open a PR. In `ci`, the pipeline also reviews each PR and needs a Claude credential as a secret.
6. **Organisation overlay.** Ask whether there is an overlay folder (a local path). It holds the organisation's own versions of any of: `constitution.md`, `openspec-context.yaml`, `CODEOWNERS`, `AGENTS-extra.md`. Where one exists, it wins over the template.
7. **Existing files.** List every file the setup would create or change, and mark the ones that already exist.

## 2. Write the files

Never overwrite an existing file silently: for files that already exist, show the difference and ask, or merge as described. Copy and merge files with your own file tools (read, write, edit), not with scripts: Python may not be installed, especially in Git Bash on Windows.

| Target in the repo | From | How |
|---|---|---|
| `CLAUDE.md` | `core/CLAUDE.md` | Managed by AIDD. If a `CLAUDE.md` exists, move anything repo-specific from it into `AGENTS.md`. |
| `constitution.md` | overlay, otherwise `core/constitution.md` | Only if missing. Owned by the team afterwards. |
| `ci/review-prompt.md` | `core/ci/` | Managed. Used by `/aidd:review-pr` in both review modes. |
| `ci/claude-pr-review.sh` | `core/ci/` | Managed. Review mode `ci` only. |
| `docs/pull-request-template.md` | `core/docs/pull-request-template.md` | Managed. |
| `docs/architecture.md`, `docs/adr/0000-adr-template.md` | `core/docs/` | Only if missing. Owned by the repo afterwards. |
| `AGENTS.md` | `profiles/<profile>/AGENTS.md`, plus the overlay's `AGENTS-extra.md` appended | Owned by the repo. See step 4. |
| `.claude/settings.json` | `profiles/<profile>/settings.json` | Merge with any existing file: add our `extraKnownMarketplaces`, `enabledPlugins`, `env` and permission rules; keep the repo's own rules. Then read the repo's scripts (`package.json`, Makefile, shell scripts): any that deploys, publishes, deletes data or changes a hosted service must be in `ask` or `deny`, never covered by an `allow` rule. |
| `.claude/hooks/format-java.sh` | `profiles/java-single/hooks/` | java-single only. |
| `.github/CODEOWNERS` or `.bitbucket/CODEOWNERS` | overlay, otherwise `profiles/<profile>/CODEOWNERS` | Only if missing; otherwise show what to add. Placeholder reviewers stay TODO. |
| Bitbucket: `bitbucket-pipelines.yml` | `profiles/<profile>/bitbucket-pipelines.yml` | Merge: keep every existing step and trigger, add our pull-request steps. In review mode `ci`, enable the commented `claude-review` step. Show me the merged file before writing it. |
| GitHub: `.github/workflows/aidd-checks.yml` | `profiles/<profile>/github-checks.yml` | New file. If an existing workflow already builds and tests every PR, add only the OpenSpec job. |
| GitHub: `.github/workflows/claude-review.yml` | `core/github/claude-review.yml` | Review mode `ci` only. |
| `<module>/AGENTS.md`, `<module>/CLAUDE.md` | `profiles/java-maven-multimodule/module-template/` | java-maven-multimodule only, one pair per module listed in the root `pom.xml`. |

Copy `profiles/java-single/extras/` only if I ask for ArchUnit.

## 3. Set up OpenSpec

1. Check `openspec --version` matches the version in the pipeline template (`@fission-ai/openspec@...`). If not, tell me and stop.
2. `openspec init --tools claude --scope project --profile core --no-animation`. It also creates `.agents/skills/` and `.claude/skills/openspec*`; both are expected and are committed with the setup.
3. `openspec preset add aidd https://github.com/velizario/AIDD.git`. If the team uses its own fork, use that URL here and in `.claude/settings.json`. This pins the preset to a commit in `openspec/config.yaml`.
4. Add the `context` and `rules` blocks from `profiles/<profile>/openspec-config.yaml` to `openspec/config.yaml`. If the overlay has `openspec-context.yaml`, add its `context` lines and `rules` to the same blocks (YAML keys must stay unique).
5. `openspec validate --all --strict` must pass.

## 4. Fill in what you can, mark the rest

Read the code (read-only) and draft the TODOs in `AGENTS.md`, the module `AGENTS.md` files and the OpenSpec `context`: what the repo does, modules, inputs and outputs, data owned, commands. Keep every line short. Leave a `TODO` where you are not sure; don't guess.

**Always fill in the "Testing rules" section** from what the repo actually has: test frameworks and libraries in the build files (JUnit, Mockito, Spring test slices, Testcontainers, Karma), how existing tests are written, and which tests need external systems (a database, the config server). Proposals rely on this section to plan tests with tools the repo really has.

Run the verify command from `AGENTS.md` once and report the result; in a multi-module Maven repo add `-fae` so every module reports. Don't fix anything.

## 5. Record and hand over

1. Write `.aidd.json` at the repo root: `{ "version": "<plugin version from plugin.json>", "profile": "<profile>", "review": "local" or "ci" }`.
2. Commit as `chore: install AIDD <version> (<profile>)`.
3. Summarise: files created, files merged, TODOs left, and that this PR is **Tier 3** (it changes `.claude/`, pipelines and code owners). Ask me before pushing.
4. Remind me of the one-time steps on the code host in `INSTALL.md`: branch protection, and in review mode `ci` the secrets for the Claude review.
