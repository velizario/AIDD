---
name: health
description: Read-only health report for a repo that uses AIDD - specs that no longer match the code, stale changes, skipped tests, outdated dependencies, open follow-ups, and a few delivery measures from git.
argument-hint: "[days to look back, default 30]"
---

Write a health report for this repo, looking back $ARGUMENTS days (30 if not given). **Read-only:** change no files, open no tickets, and don't fetch from production systems.

Give evidence for every finding (file, change name, commit or number). If you can't check something, say so; never estimate a number.

## 1. Specs and code

- **Drift:** for each capability in `openspec/specs/`, find the code it describes (the archived change's `design.md` often maps it). List capabilities whose code changed after the spec last did. For the five most changed, compare the spec with the code and list concrete differences. For the rest, say they were not compared.
- **No spec:** areas with several recent changes and no living spec. These are the next candidates for `/aidd:spec-baseline`.
- **Edited by hand:** changes to `openspec/specs/` that didn't come with an archived change.

## 2. Unfinished work

- Changes in `openspec/changes/` with no commit for 14 days.
- Changes merged to the default branch but not archived.
- Tasks still marked `BLOCKED`, how long, and whether the cause on the default branch is fixed.
- Open items in `docs/incidents/` and open `TODO`s in `AGENTS.md` and `constitution.md`.

## 3. Tests and dependencies

- Skipped, disabled or quarantined tests: how many, which have no reason or ticket, and which are new in this period.
- Outdated dependencies with the project's own tool (for example `npm outdated`, `npm audit`, or the Maven versions plugin). These use the network: tell me first. List major versions behind and known vulnerabilities; don't upgrade anything.

## 4. Delivery measures

From git, for the default branch and this period:

| Measure | How |
|---|---|
| Merged changes | Merge commits, or squash commits that name a pull request |
| Agent share | Share of those with a `Co-Authored-By: Claude` line. It only counts commits that kept the line |
| Time to merge | Median from a branch's first commit to its merge, where git still shows both |
| Reverts and hotfixes | Commits that revert another, and `hotfix/` merges |
| Path mix | Archived changes by type: feature, bug, refactor, optimisation, baseline |

With fewer than 10 merged changes, show the numbers but draw no conclusions. These measures describe the process, never a person: don't break them down by author.

## 5. Report

1. One sentence: healthy, needs attention, or at risk, and why.
2. The three most useful actions, each with the AIDD command or step that does it.
3. The findings by section, empty sections as "Nothing found".
4. If an earlier report exists in `docs/health/`, what changed since.

Then ask whether to save it as `docs/health/<date>.md`.
