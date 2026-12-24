---
name: quick-fix
description: Fix a small, clear bug from a ticket without a full OpenSpec change - root cause first, then test first, with the spec written into the PR description. Use only for fixes in one or two files with no contract change.
argument-hint: "[TICKET]"
disable-model-invocation: true
---

Fix the bug in ticket $ARGUMENTS using the light path.

## 1. Check that the light path fits

Read the ticket (with the issue tracker tool if available; otherwise ask me to paste it). Then check the code it touches. **Stop and recommend `/openspec-propose` instead** if any of these is true:
- The fix touches 3 or more files, or more than one service.
- It changes an API, message or database contract, or security.
- It changes behaviour described in `openspec/specs/` in a way the spec doesn't already allow.
- The expected behaviour is unclear from the ticket.

## 2. Find the root cause

Invoke **superpowers:systematic-debugging** with the Skill tool. Before looking for the cause, build **one fast command that shows this bug**: a test, a request or a small script that fails with the symptom from the ticket, not with a similar one. Run it and show the output. If the bug comes and goes, repeat the command until it fails often enough to judge a fix. Then trace the root cause, and don't propose a fix until you have it. If you can't reproduce it, stop and tell me what you tried and what you need (logs, a monitoring link, test data).

## 3. Write the light spec

Before changing code, show me:
- **Expected behaviour** and **actual behaviour**.
- **Acceptance criteria** in Given / When / Then form.
- **Suggested risk tier** (1 or 2) and why.
- **Root cause**, with the evidence for it.

Wait for my OK.

## 4. Fix it, test first

Invoke **superpowers:test-driven-development** with the Skill tool. The new test must run and fail because of the bug, not because of a compile error or a broken test setup.

1. Make sure you're on a branch `bugfix/<TICKET>-<short-name>`, not `main`/`master`. Without a ticket, use `NOKEY` in its place. Branch from the default branch (`main`), not from another unmerged change.
2. Turn the command from step 2 into a test, or write one if it can't become one. Run it and confirm it fails for the right reason.
3. Make the smallest change that makes it pass, following existing patterns.
4. Run the verify command from `AGENTS.md` and fix every failure. If a failure also exists on a clean checkout of `main` (compare by test name), don't fix it here: list it in the PR description instead. Never weaken, skip or delete an existing test.
5. Commit as `<TICKET>: <what changed>` (`NOKEY:` without a ticket).

## 5. Finish

Invoke **superpowers:verification-before-completion** with the Skill tool: show the test and build results, don't just describe them.

- If `openspec/specs/` describes this behaviour and the fix makes the description more precise, tell me; don't edit the spec yourself.
- Write the PR description from `docs/pull-request-template.md`, filling in the "Light-path spec" section with step 3.
- Invoke the `aidd:review-pr` skill and fix blocking findings.
- Ask me before pushing.
