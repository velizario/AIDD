---
name: refactor
description: Restructure or optimise code without changing anything callers can see, as an OpenSpec change with no spec deltas. Tests that pin today's behaviour come first; optimisations add a before-and-after measurement against a target.
argument-hint: "[TICKET] [short description]"
disable-model-invocation: true
---

Refactor or optimisation: $ARGUMENTS

## 1. Check that this path fits

Ask me whether this is a **refactor** (better structure) or an **optimisation** (faster, less memory, fewer calls), unless the request already says.

**Stop and recommend `/openspec-propose` instead** if the work changes anything callers can see: REST paths, parameters or responses, messages, database schema, configuration keys, or removing or renaming any of these. That includes removing duplicate endpoint versions. Those are contract changes (Tier 3).

**Stop and recommend `/aidd:spec-baseline` first** if the code you'll touch is not described in `openspec/specs/`.

## 2. Create the change

1. Make sure you are on a branch `refactor/<TICKET>-<short-name>`, not `main`/`master`. Without a ticket, use `NOKEY` in its place. Branch from the default branch (`main`), not from another unmerged change.
2. Run `openspec new change refactor-<short-name>` (or `optimise-<short-name>`).
3. Add `skip_specs: true` to the change's `.openspec.yaml`: the change declares no behaviour change, so it has no spec deltas.

## 3. Write the artifacts

Get the rules for each artifact with `openspec instructions <artifact> --change <name>` and follow them.

- **proposal.md:** `Type: refactor` or `Type: optimisation`, the Ticket line, the risk tier, and the sentence **"Behaviour visible to callers does not change."** Name the scope: modules, classes and which living specs cover them.
  - For an **optimisation**, add a **Target** section: what is measured, the target value, how it is measured (tool, data volume, environment) and the current value if known.
- **design.md:** the target structure and the steps to get there. Each step leaves the code working and could be released on its own.
- **tasks.md:**
  1. Add tests that pin today's behaviour of the code being changed, where the baseline tests don't already cover it. They must pass on today's code.
  2. For an optimisation: measure and record the "before" value.
  3. One task per small step. Each step keeps every test green and is one commit.
  4. For an optimisation: measure the "after" value and compare it with the target.

Run `openspec validate <name> --strict` and fix any errors. Then stop and wait for my OK on the proposal.

## 4. Do the work

When I say go, use `/openspec-apply-change`. Invoke **superpowers:subagent-driven-development** with the Skill tool for this change, with `tasks.md` as the plan.

- Never change what an existing test asserts. Updating a test only because code moved (imports, class names) is fine; say so in the commit message.
- If a test fails after a step, the step changed behaviour. Invoke **superpowers:systematic-debugging**, then fix or undo the step. Don't adjust the test.
- If you find you must change something callers can see, stop and tell me.
- Before saying it's done, invoke **superpowers:verification-before-completion** with the Skill tool.
- Commit each step as its own commit when its tests pass.

## 5. Finish

- Write the PR description from `docs/pull-request-template.md`, including the refactor evidence: tests before and after (all green, none weakened) and, for an optimisation, the measurement table against the target.
- Run `/aidd:review-pr`, open the PR, and after approval run `/openspec-archive-change` as the last commit.
