# Changelog

## 0.4.0 (2026-12-21)

First public version. Independent of organisation, product, issue tracker and code host.

- Skills: `setup`, `update`, `readiness-check`, `quick-fix`, `refactor`, `spec-baseline`, `review-pr`.
- OpenSpec preset, and Superpowers 7.0.2 pinned by commit.
- Profiles for a single Java service, a Maven multi-module repo and Angular; checks for GitHub Actions and Bitbucket Pipelines.
- Review modes: `local` (default, each developer's own Claude login) and `ci` (subscription token, API key or Bedrock).
- Organisation overlay for principles, context, reviewers and extra rules.
- Tasks blocked by failures already on the main branch stay unticked with a `BLOCKED` note.
