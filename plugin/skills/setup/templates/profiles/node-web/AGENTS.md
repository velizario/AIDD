# AGENTS.md: <repo-name>

Instructions for AI coding agents working in this repository. Keep this file short: every line should prevent a real mistake.

## What this app is

TODO: two or three sentences. See `docs/product/brief.md` if it exists.

## Toolchain

- Node: TODO (from `.nvmrc` or `engines`). Package manager: npm.
- Framework, database and test tools: TODO, from `docs/adr/0001-tech-stack.md` if it exists. Don't add or upgrade dependencies unless the task says so.

## Commands

```bash
npm ci                                # install exactly what the lockfile says
npm run verify                        # VERIFY COMMAND: lint, type check, tests, build
npm test -- <file>                    # one test file
# TODO, if there are browser tests: the command for one file with a short time limit, used while it is expected to fail
# TODO: mark every suite that takes minutes with "slow"; agents run those once, after the last task
npm run dev                           # run locally
openspec validate --all --strict      # check specs and in-progress changes
```

TODO: how to start the local database, and how to apply migrations.

## Project layout

TODO: adjust to this repo.

```
src/app/            routes and pages: thin, no business rules
src/<domain>/       business rules and data access, one folder per area, testable without the framework
docs/product/       brief and roadmap
docs/adr/           architecture decisions; do not reverse these without a new ADR
openspec/specs/     how the app behaves today, one capability per area
openspec/changes/   proposed changes in progress
```

## How we work

1. **Behaviour is defined in `openspec/specs/`.** Read the relevant spec before changing behaviour. If the spec and the code disagree, stop and ask.
2. **Pick the path** from the table in `CLAUDE.md`.
3. **Write a failing test first**, then make it pass.
4. **Run the verify command before you say you are done** and fix every failure yourself. Failures that also exist on `main` are the exception: prove it and report them as blocked.
5. **Keep changes small.** One task per commit, one change per PR. Commit messages: `<TICKET>: <what changed>`, or `NOKEY: <what changed>` without a ticket.

## Coding rules

- TypeScript in strict mode. No `any` and no `@ts-ignore` without a comment saying why.
- **Check permissions on the server, in every action and endpoint.** Hiding a button is not access control.
- Validate all input on the server with a schema.
- Keep secrets and database code on the server. Only variables meant for the browser may carry the public prefix.
- Database changes go through a migration file. Never edit a migration that has been applied elsewhere.
- Never log personal data.

## Testing rules

- Business rules: unit tests without the framework or network.
- Every permission rule: a test that the wrong user is refused.
- Main user flows: end-to-end tests, few and stable.
- Do not weaken, skip or delete an existing test to make the build pass. If a test seems wrong, stop and ask.
- TODO: test tools in this repo and how the test database works.

## Never

- Never change migrations already applied, authentication, CI pipeline files, `.claude/`, `CODEOWNERS` or `openspec/config.yaml` unless the task explicitly says so. These are Tier 3 changes.
- Never edit `openspec/specs/` by hand.
- Never commit secrets or real personal data, including in tests and seed data.
- Never deploy, change hosted settings or secrets, or touch a hosted database unless the user asks for exactly that. Deployment belongs in the pipeline, not on a developer's machine.
- Never push to `main`.

## Known pitfalls

TODO: add things agents got wrong here, one line each, as they come up.
