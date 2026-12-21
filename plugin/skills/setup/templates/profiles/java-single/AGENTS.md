# AGENTS.md: <service-name>

Instructions for AI coding agents working in this repository. Keep this file short: every line should prevent a real mistake. If removing a line wouldn't cause errors, remove it.

## What this service does

TODO: two or three sentences. What comes in, what goes out, who depends on it.

- **Inputs:** TODO (e.g. REST endpoints, queues, topics)
- **Outputs:** TODO
- **Upstream / downstream services:** TODO
- **Data it owns:** TODO (tables, buckets)

## Commands

```bash
./mvnw -B verify          # full build: compile, unit tests, ArchUnit, static checks
./mvnw -B test            # unit tests only
./mvnw -B test -Dtest=ClassNameTest   # one test class
./mvnw spotless:apply     # format code (if Spotless is configured)
openspec validate --all --strict      # check specs and in-progress changes
```

TODO: add the commands for integration tests, running locally, and any profiles.

## Project layout

TODO: adjust to this repo.

```
src/main/java/<base-package>/
  controller/   REST controllers: thin, no business logic
  service/      business logic
  repository/   persistence
  messaging/    message listeners and publishers
  config/       Spring configuration
  model/        domain objects and DTOs
openspec/specs/     how the service behaves today: the source of truth
openspec/changes/   proposed changes in progress
api/                OpenAPI / AsyncAPI contracts
docs/adr/           architecture decisions; do not reverse these without a new ADR
```

## How we work

1. **Behaviour is defined in `openspec/specs/`.** Read the relevant spec before changing behaviour. If the spec and the code disagree, stop and ask.
2. **Features and larger changes go through OpenSpec:** `/openspec-propose`, human review of the proposal, `/openspec-apply-change`, then `/openspec-archive-change` as the last commit before merge.
3. **Small bug fixes use `/aidd:quick-fix <TICKET>`** instead (see `CLAUDE.md`).
4. **Write a failing test first**, then make it pass.
5. **Run `./mvnw -B verify` before you say you are done.** Fix every failure yourself. Failures that also exist on `main` are the exception: prove it and report them as blocked.
6. **Keep changes small.** One task per commit, one change per PR. Commit messages: `<TICKET>: <what changed>`, or `NOKEY: <what changed>` without a ticket.

## Coding rules

- Follow the existing patterns in this repo. If you see two patterns, ask which one is preferred.
- Constructor injection only. No field injection (`@Autowired` on fields).
- Use SLF4J for logging. Never log secrets, tokens or personal data.
- No new dependencies without saying why in the PR description.
- TODO: add rules that are specific to this service.

## Testing rules

- Every bug fix includes a test that fails without the fix.
- Test behaviour from the spec scenarios, not implementation details.
- Do not weaken, skip or delete an existing test to make the build pass. If a test seems wrong, stop and ask.
- TODO: integration test approach (e.g. Testcontainers, LocalStack).

## Never

- Never change `api/` contracts, database migrations, security configuration, `CODEOWNERS`, the CI pipeline files, `.claude/` or `openspec/config.yaml` unless the task explicitly says so. These are Tier 3 changes.
- Never edit `openspec/specs/` by hand to match the code. Specs change through an OpenSpec change and its archive.
- Never commit secrets or real customer data, including in tests.
- Never push to `main`/`master`.
- Never call production systems or use production credentials.

## Known pitfalls

TODO: add things agents got wrong here, one line each, as they come up.
