---
name: hotfix
description: Urgent fix for a problem in production - restore service first, then the smallest safe fix with a person deciding every step, and a mandatory follow-up. Not for ordinary bugs.
argument-hint: "[TICKET or what is broken]"
disable-model-invocation: true
---

Production problem: $ARGUMENTS

A person leads. You analyse, propose and write the fix; **you never deploy, roll back, merge, change production settings or touch production data.** Keep messages short: someone is under pressure.

## 1. Restore first

Ask at most three questions: what users see, since when, and what was released or changed just before. Then look at the recent merges and say which is the most likely cause, and how sure you are.

**Recommend rolling back or switching the feature off whenever that is possible.** It is faster and safer than new code. Say what a rollback would not undo (for example a database migration or sent messages). Give the person the steps; they carry them out.

- If service is restored, stop here. The rest is an ordinary bug: go to step 4, then `/aidd:quick-fix` or `/openspec-propose`.
- Continue only if a rollback isn't possible or doesn't help, and the person says so.

## 2. The smallest safe fix

1. Create `hotfix/<TICKET>-<short-name>` (`NOKEY` without a ticket) **from the version that is running in production**. Ask which tag, branch or commit that is.
2. Invoke **superpowers:systematic-debugging** with the Skill tool. Don't change code without a stated cause and evidence, even now.
3. Write a test that fails because of the problem. If that would take too long, say so and let the person decide; a missing test then becomes the first follow-up item.
4. Make the smallest change that fixes it. No refactoring, no upgrades, no unrelated fixes. If it needs a contract change or a database migration, stop and say so first.
5. Run the tests for the affected area and the build. Show the results. The full verify command runs in the pipeline.

## 3. Review and release

- Write a short PR description: the problem, the cause, the fix, what was tested, what was **not** tested, and how to undo it.
- Invoke `aidd:review-pr`.
- A person other than the one who ran the agent approves, whenever there is one. Urgency never removes the human approval.
- Ask before pushing. The person merges and releases.
- After release, remind them to confirm with real signals that users are fine, and to bring the fix to the default branch if production is behind it.

## 4. Follow-up (always, also after a rollback)

Create `docs/incidents/<date>-<short-name>.md`:

| Part | Content |
|---|---|
| Summary | What happened, impact, start and end |
| Cause | The technical cause, and which change introduced it |
| Why it got through | Was the spec wrong or incomplete? Was a rule ignored? Which check should have caught it: a test, the pipeline, the review, the risk tier? |
| Follow-ups | Checkboxes with an owner: the missing test, the full fix if this one was partial, the spec change if behaviour changed (`/openspec-propose`) |
| **Guardrail** | At least one change that makes this kind of problem harder to repeat: a test, a lint or architecture rule, a line in `AGENTS.md` or `constitution.md`, or a higher risk tier for the path |

No blame, and no names in "Why it got through". `/aidd:health` lists follow-ups that stay open.
