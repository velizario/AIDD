# AGENTS.md: <repo-name>

Instructions for AI coding agents working in this Angular front end. Keep this file short: every line should prevent a real mistake.

## What this app is

TODO: two or three sentences. Who uses it, which backend it talks to (repo name), how it is deployed.

## Toolchain

This repo runs on the toolchain below, which is old. **Do not upgrade Angular, TypeScript, Node or any dependency** unless the task says so; an upgrade is its own piece of work.

- Node: TODO (from `.nvmrc`). Run `nvm use` before any npm or ng command.
- Angular CLI: TODO (for example 7.3.9, local in `node_modules`; use `npx ng`).
- Tests: Karma and Jasmine. Lint: TSLint (`ng lint`).

## Commands

```bash
nvm use
npm ci                                                        # install exactly what package-lock.json says
npx ng lint && npx ng test --watch=false --browsers=ChromeHeadless && npx ng build   # VERIFY COMMAND
npx ng test --watch=false --browsers=ChromeHeadless           # unit tests only
# TODO: the command for one test file, and for browser tests one with a short time limit, used while it is expected to fail
# TODO: mark every suite that takes minutes with "slow"; agents run those once, after the last task
openspec validate --all --strict                              # check specs and in-progress changes
```

## Project layout

TODO: adjust to this repo.

```
src/app/<feature>/        one folder per screen or feature: component, template, styles, spec
src/app/*.service.ts      services that call the backend API (base URL from environment files)
src/app/models/           data models matching backend responses
src/environments/         per-environment settings; never put secrets here
openspec/specs/           how the UI behaves today, one capability per ui-<area>
openspec/changes/         proposed changes in progress
```

## How we work

1. **UI behaviour is defined in `openspec/specs/`** (capabilities `ui-<area>`). The backend API is specified in the backend repo, not here.
2. **Pick the path** from the table in `CLAUDE.md`.
3. **A feature that needs backend changes** starts in the backend repo, which owns the API contract. This repo's change covers only the UI part and names the backend change and ticket key. Never invent or assume a backend endpoint or field: if it doesn't exist in the backend, stop and say so.
4. **Write a failing test first** (a Jasmine spec next to the component or service), then make it pass.
5. **Run the verify command before you say you are done** and fix every failure yourself. Failures that also exist on `main` are the exception: prove it and report them as blocked.
6. **Keep changes small.** One task per commit. Commit messages: `<TICKET>: <what changed>`, or `NOKEY: <what changed>` without a ticket.

## Coding rules

- Follow the existing patterns of the feature folder you are changing (module declarations, services, forms, ag-Grid setup).
- Backend calls go through the existing services, never straight from components.
- No new npm packages without saying why in the PR description.
- No API keys or credentials in source or environment files.

## Testing rules

- Services: test with `HttpClientTestingModule`, asserting the URL, method and body sent to the backend.
- Components: test what the user sees and can do, not private methods.
- Do not weaken, skip (`xit`, `xdescribe`) or delete an existing test. If a test seems wrong, stop and ask.

## Never

- Never change `package.json`, `package-lock.json`, `angular.json`, `tsconfig*.json`, `src/environments/`, the CI pipeline files, deploy scripts, `.claude/`, `CODEOWNERS` or `openspec/config.yaml` unless the task explicitly says so. These are Tier 3 changes.
- Never edit `openspec/specs/` by hand.
- Never push to `main`/`master`/`dev`.

## Known pitfalls

TODO: add things agents got wrong here, one line each, as they come up.
