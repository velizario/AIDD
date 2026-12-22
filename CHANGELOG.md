# Changelog

## 0.6.0 (2026-12-22)

- **One-command installers** for Windows (`install.ps1`) and macOS/Linux (`install.sh`). Running them again updates.
- Java profiles: Maven deploy, release and database goals now ask first. Before this, every `mvn` command was allowed.
- `/aidd:doctor` checks an installation and suggests fixes.
- `/aidd:setup` detects the stack, host and readiness, and asks for one approval of one plan. It can switch on GitHub branch protection.
- A one-line notice when a repo and the plugin have different versions.
- `/aidd:hotfix` for urgent production problems, with a mandatory follow-up.
- `/aidd:health`: outdated specs, stale work, skipped tests, dependencies and delivery measures.
- **Team guide:** working loop, definition of ready, risk tiers, readiness gate, usage policy, incidents, metrics, roles.
- `plugin/versions.json` is the single source for the OpenSpec and Superpowers versions.
- AIDD checks itself: `scripts/check.py`, run by its own pipeline with both installers on Linux and Windows.

## 0.5.1 (2026-12-22)

- `node-web` and `angular`: agents may run only named, harmless npm scripts without asking. Deploy, publish, migrate and reset scripts always ask. Before this, `npm run *` was allowed, including a deploy script.
- `setup` checks the repo's own scripts against the permission rules.
- `new-project`: changing an approved decision needs approval; the skeleton says how database tests run.

## 0.5.0 (2026-12-21)

- New path for new projects, `/aidd:new-project`: product brainstorm (with Superpowers), brief, tech stack decision, roadmap, principles and a minimal runnable skeleton, approved phase by phase.
- New profile `node-web` for Node, React and Next.js.
- Behaviour that doesn't exist yet no longer triggers the baseline recommendation.
- `setup` accepts a new project when its verify command passes.

## 0.4.0 (2026-12-21)

First public version. Independent of organisation, product, issue tracker and code host.

- Skills: `setup`, `update`, `readiness-check`, `quick-fix`, `refactor`, `spec-baseline`, `review-pr`.
- OpenSpec preset, and Superpowers 7.0.2 pinned by commit.
- Profiles for a single Java service, a Maven multi-module repo and Angular; checks for GitHub Actions and Bitbucket Pipelines.
- Review modes: `local` (default, each developer's own Claude login) and `ci` (subscription token, API key or Bedrock).
- Organisation overlay for principles, context, reviewers and extra rules.
- Tasks blocked by failures already on the main branch stay unticked with a `BLOCKED` note.
