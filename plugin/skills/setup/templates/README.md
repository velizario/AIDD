# AIDD templates: core and stack profiles

`/aidd:setup <profile>` installs AIDD in a repo from these templates, and `/aidd:update` refreshes the managed ones.

## Core (every repo)

| File | Managed? |
|---|---|
| `CLAUDE.md`: which work path and which tool owns each phase (OpenSpec, Superpowers, AIDD skills) | Managed: replaced on update |
| `constitution.md`: the team's principles, from the overlay if there is one | Written once, then owned by the team |
| `ci/review-prompt.md`: the review checklist | Managed |
| `ci/claude-pr-review.sh`, `github/claude-review.yml`: Claude review in the pipeline | Managed, review mode `ci` only |
| `docs/pull-request-template.md` | Managed |
| `docs/architecture.md`, `docs/adr/0000-adr-template.md` | Written once, then owned by the repo |

Repo-specific instructions never go in managed files; they go in `AGENTS.md`.

## Profiles

| Profile | For | Verify command |
|---|---|---|
| `java-single` | A single Java / Spring Boot service with the Maven wrapper | `./mvnw -B verify` |
| `java-maven-multimodule` | A Maven multi-module repo, one Spring Boot service per module | `mvn -B verify` |
| `angular` | An Angular front end | `npx ng lint && npx ng test --watch=false --browsers=ChromeHeadless && npx ng build` |
| `node-web` | A Node, React or Next.js app in TypeScript | `npm run verify` (lint, type check, tests, build) |

Each profile holds: `AGENTS.md` (owned by the repo after setup), `settings.json` (becomes `.claude/settings.json`), `github-checks.yml` and `bitbucket-pipelines.yml` (the one for your host is used), `CODEOWNERS` (goes in `.github/` or `.bitbucket/`) and `openspec-config.yaml` (blocks added to `openspec/config.yaml`, combined with the preset's).

- `java-single` also has `hooks/format-java.sh` (Spotless, for services that already use it) and `extras/` (ArchUnit test and pom snippets).
- `java-maven-multimodule` also has `module-template/`: a short `AGENTS.md` and a `CLAUDE.md` for each service module. Claude Code reads a module's `CLAUDE.md` when it works in that module.

## Choices built into the profiles

- **One `openspec/` per repo**, at the root. Capabilities are named `<service>-<area>` in backends and `ui-<area>` in front ends.
- **No formatter is enforced** in the multi-module and Angular profiles: agents match the file they edit and don't reformat untouched code.
- **The Angular profile works with whatever toolchain the repo has**, old versions included. Agents never upgrade it as part of a change.
- **Repos on an old Node version:** OpenSpec needs Node 22.12+. Use the standalone build (`openspec install`, or the PowerShell installer on Windows), which doesn't need Node, or switch with `nvm`.

## Changes across repos

Each repo specs only the behaviour it owns. The repo that owns the contract (usually the backend) holds the full change, including the API. The other repo's change covers only its own part and names the owning change and the ticket key. Merge the owning side first, or keep it backward compatible.
