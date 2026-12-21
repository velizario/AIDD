---
name: spec-baseline
description: Capture how existing code behaves today as OpenSpec specs plus tests that pin that behaviour, without changing production code. "plan" inventories the whole repo into capabilities; a capability name baselines one of them.
argument-hint: "plan | <capability-name>"
disable-model-invocation: true
---

Spec baseline for: $ARGUMENTS

A baseline describes **what the code does today**, not what it should do. It never changes production code. Its output is a living spec in `openspec/specs/` and tests that keep that behaviour from changing by accident.

## If the argument is `plan`: inventory the repo

1. Find everything visible at the boundary of every service in the repo:
   - REST endpoints (`@RestController`, `@*Mapping`), with method, path and parameters.
   - Message listeners and publishers (Kafka, SQS, RabbitMQ, MQTT and similar).
   - Scheduled jobs (`@Scheduled`) and anything else that runs on its own.
   - Outbound calls to other services (Feign clients, REST clients) and the data each service owns (entities, tables, Liquibase changelogs).
   - **In a frontend repo** the boundary is what users see and do: routes and screens, forms and actions, messages shown, and which backend API calls each screen makes. The API itself is specified in the backend repo.
2. Group them into **capabilities**: one area of behaviour a person can review in one sitting (roughly 5 to 15 endpoints, flows or screens). Name each in kebab-case. In a backend repo: the module name without `-service`, then the area, for example `orders-checkout`, `order-history-export`, `auth-login`; a library module keeps its full name without `-service` (`common-error-handling`). In a single-service repo: just the area. In a frontend repo: `ui-<area>`, for example `ui-order-list`. Never shorten or reword the module part.
3. Write `docs/spec-baseline-plan.md` with one row per capability: name, service, source classes, number of endpoints or flows, suggested reviewer (who knows this area), status (`todo`, `in review`, `archived`). Order them so areas with upcoming work come first.
4. Show me the grouping and wait for my OK. Do not create any OpenSpec change in this mode.

## If the argument is a capability name: baseline it

### 1. Prepare
- Check the capability is in `docs/spec-baseline-plan.md` and has no spec yet in `openspec/specs/<capability>/`. If it has one, stop and tell me.
- Check `openspec/changes/` for open changes that touch this capability. The baseline still describes the code on `main`. Tell me about each open change: after the baseline is archived, that change must be rebased so its delta for this capability uses `## MODIFIED Requirements` against the baseline instead of `## ADDED Requirements`.
- Make sure you are on a branch `baseline/<capability>` taken from the default branch (`main`), not `main`/`master` itself. A baseline describes the code on `main`.
- Run `openspec new change baseline-<capability>`.

### 2. Read the code
Read every code path behind this capability: controllers, services, repositories, validation, error handling, security annotations and outbound calls. Note what the code actually does for valid input, invalid input, missing data, missing permissions and failing dependencies.

### 3. Write the artifacts
Get the rules for each artifact with `openspec instructions <artifact> --change baseline-<capability>` and follow them.

- **proposal.md:** `Type: baseline`, the Ticket line (or "none"), `Risk tier: 1` (specs and tests only, no production code change). Add a section **Left out of the spec** listing behaviour that looks wrong (a likely bug, an inconsistent rule, dead code), each with `file:line` and one line on why. Do not put that behaviour in the spec.
- **specs/<capability>/spec.md:** a `## Purpose` section, then `## ADDED Requirements`. One requirement per endpoint, message or job, or per closely related group. Scenarios cover the paths the code really implements: success, invalid input, not found, not allowed, downstream failure. Describe it at the boundary (status codes, response fields, stored data, messages sent), never by class names. Do not invent behaviour the code does not have.
- **design.md:** map each requirement to the code that implements it (`Class#method`), so reviewers can check it, and say which existing tests already cover it.
- **tasks.md:** one task per requirement or group: "Add tests pinning <requirement>, scenarios: ...". The last task updates the status in `docs/spec-baseline-plan.md`.

Run `openspec validate baseline-<capability> --strict` and fix any errors.

### 4. Stop for review
Tell me the change is ready for review: someone who knows this area reads the spec against how the system is used, and checks the "Left out" list. Wait for my OK.

### 5. Add the tests
When I say go, use `/openspec-apply-change`. For a baseline:
- **Do not change production code.** If a test can't pass without a code change, the spec is wrong: fix the spec, or move that behaviour to "Left out".
- Tests pass against today's code from the start; there is no failing-test step. Make each test assert on observable results (status, body, stored data, messages sent), not just that nothing threw.
- Follow the test approach in `AGENTS.md`. Invoke **superpowers:verification-before-completion** with the Skill tool before saying it's done. Commit each task when its tests pass.

### 6. Finish
Run `/aidd:review-pr`, open the PR, and after approval run `/openspec-archive-change` as the last commit. Set the capability's status to `archived` in the plan.
