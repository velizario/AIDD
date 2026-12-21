# AGENTS.md: <repo-name>

Instructions for AI coding agents working in this repository. Keep this file short: every line should prevent a real mistake. Each service module has its own short `AGENTS.md` with what is specific to it.

## What this repo is

TODO: two or three sentences. Which product, who uses it, how the services work together.

| Module | What it does | Owns data | Called by |
|---|---|---|---|
| TODO `discovery-service` | TODO | — | all services |
| TODO `<service>` | TODO | TODO tables | TODO |

## Commands

```bash
mvn -B verify                                   # VERIFY COMMAND: build every module, run all tests and checks
mvn -B -pl <module> -am verify                  # one service and the modules it depends on
mvn -B -pl <module> test -Dtest=ClassNameTest -Dsurefire.failIfNoSpecifiedTests=false   # one test class
openspec validate --all --strict                # check specs and in-progress changes
```

TODO: profiles, local run, anything needed to resolve dependencies (for example a private repository).

## Project layout

```
<module>/src/main/java/...   one Spring Boot service per module
<module>/AGENTS.md           what is specific to that service
common-service/              TODO: shared code used by other modules; changes here affect every service
openspec/specs/              how the services behave today, one capability per <service>-<area>
openspec/changes/            proposed changes in progress
docs/spec-baseline-plan.md   which capabilities are baselined
docs/adr/                    architecture decisions; do not reverse these without a new ADR
```

## How we work

1. **Behaviour is defined in `openspec/specs/`.** Capabilities are named `<service>-<area>`. Read the relevant spec before changing behaviour. If the spec and the code disagree, stop and ask.
2. **Pick the path** from the table in `CLAUDE.md`: feature, bug, refactor (including optimisation) or spec baseline.
3. **Write a failing test first**, then make it pass (except in baseline and refactor changes, where tests pin today's behaviour first).
4. **Run the verify command before you say you are done.** Fix every failure yourself. Failures that also exist on `main` are the exception: prove it and report them as blocked. While iterating, verify one module with `-pl <module> -am`; before finishing, run the full `mvn -B verify`.
5. **Keep changes small.** One task per commit, one change per PR. Commit messages: `<TICKET>: <what changed>`, or `NOKEY: <what changed>` without a ticket.
6. **A change to a shared module** (for example `common-service`) affects every service that uses it: name them in the proposal and verify the whole repo.

## Coding rules

- Follow the existing patterns in the module you are changing. If you see two patterns, ask which one is preferred.
- Constructor injection in new code. Don't convert existing field injection unless the task is a refactor that says so.
- No code formatter is enforced yet: match the formatting of the file you are editing and don't reformat code you aren't changing.
- Use SLF4J for logging. Never log secrets, tokens or personal data.
- No new dependencies, and no version changes, without saying why in the PR description.

## Testing rules

- Every bug fix includes a test that fails without the fix.
- Test behaviour from the spec scenarios, not implementation details.
- Do not weaken, skip or delete an existing test to make the build pass. If a test seems wrong, stop and ask.
- TODO: how to test controllers (for example `@WebMvcTest` with mocked services) and what to do about tests that need a database, Redis or the config server.

## Never

- Never change database changelogs, security configuration, gateway routing, `application-*.properties`/`.yml`, `pom.xml` dependencies, the CI pipeline files, deploy scripts, `.claude/`, `CODEOWNERS` or `openspec/config.yaml` unless the task explicitly says so. These are Tier 3 changes.
- Never remove or rename an endpoint, parameter or response field as part of a refactor. That is a contract change: use the feature path.
- Never edit `openspec/specs/` by hand. Specs change through an OpenSpec change and its archive.
- Never commit secrets or real customer data, including in tests.
- Never push to `main`/`master`/`dev`.
- Never call production systems or use production credentials.

## Known pitfalls

TODO: add things agents got wrong here, one line each, as they come up.
