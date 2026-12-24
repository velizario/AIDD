---
name: retro
description: Look back at a finished change - what was decided too late, found too late, redone or waited for - and propose at most three improvements to the project's checks, instructions or AIDD itself. Changes nothing without approval.
argument-hint: "[change name, default the last archived change]"
disable-model-invocation: true
---

Look back at the change $ARGUMENTS (the last archived one if not given). **Change nothing until I approve.** This is about how the work ran, not a second code review, and never about a person.

## 1. Gather the evidence

- `openspec/changes/archive/*<change>/`: above all `## Decisions made while building` in `design.md`, and what the proposal left open.
- Git: the branch's commits, their order and times. Look for fixes after reviews and for files changed again and again.
- The subagent notes in `.superpowers/sdd/`, if they are still there: reports, findings, rulings. They can be incomplete or gone.
- The pull request's comments and pipeline runs, if a tool for them is available.
- Ask me one question: what annoyed or surprised you?

Read session logs only if I say so; they can hold private data. Say which sources were missing. Never fill a gap with a guess, and mark times worked out from commits as estimates.

## 2. Look for these

| Look for | Ask |
|---|---|
| **Decided too late** | Which decisions made while building would users notice? What question, asked before the proposal, would have settled them? |
| **Found too late** | What did the final review, the pipeline or a person find that a test, a task review or the spec should have caught? |
| **Done again** | What was rebuilt or fixed more than once, and what caused it? |
| **Waiting** | Which slow command ran often? Which permission question came again and again? |
| **Overdone** | What was built or checked that nobody asked for and nobody needed? |
| **Rules** | Which rule was ignored, misunderstood or never needed? |
| **Safety** | Did a check get weaker? Was something done that can't be undone, without anyone deciding it? |

## 3. Propose at most three improvements

Choose what would have saved the most, or prevented the most harm. Something that happened once needs no rule, unless it was serious. "Nothing worth changing" is a good result.

For each: **what happened**, with evidence (commit, file or quote); **the exact change**; **where it goes**; **what it costs**; and **how we'll see that it worked**.

Take the first place that fits:

1. **An automatic check:** a test, a lint rule or a pipeline step. A check can't be forgotten.
2. **Less:** remove, shorten or correct a line in `AGENTS.md`.
3. **A line in `AGENTS.md`,** if only this project needs it. A principle goes in `constitution.md`.
4. **AIDD itself,** if every project would need it. Never edit the files AIDD manages (`CLAUDE.md`, `ci/review-prompt.md`, the pull request template): the next update replaces them. Write a short, ready-to-send suggestion instead, without names, customer details or code from this project.

Also check the improvements of earlier retros (commits that start with `<KEY>: Learn from`): did they help? One that didn't is a candidate for removal.

## 4. After I choose

Make only the approved changes, on a branch `chore/<TICKET>-retro-<change>` from `main` (`NOKEY` without a ticket). Commit each one as `<KEY>: Learn from <change>: <what changed>`. Run the verify command from `AGENTS.md`, and ask before pushing.
