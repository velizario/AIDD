---
name: architecture
description: Find where the code's structure makes changes slow or risky and propose at most three improvements with evidence, or set up an automatic check of the boundaries between parts. Changes no code itself.
argument-hint: "[area to look at | boundaries]"
disable-model-invocation: true
---

Look at the structure of this codebase: $ARGUMENTS

With `boundaries` as the argument, go to step 4. Otherwise **change nothing**: this command finds and proposes; `/aidd:refactor` does the work.

## 1. Decide where to look

Read `docs/architecture.md`, `docs/glossary.md`, `docs/adr/` and the layout in `AGENTS.md`. Take the area I named. Without one, let git choose: the code that changed in the most features lately, and files that keep changing together. Better structure pays off where the next changes will be. Leave out generated files, texts and translations.

In a larger repo, let a fresh read-only subagent explore, and check its findings yourself.

## 2. Look for what makes changes hard

| Sign | Test |
|---|---|
| **Scattered** | Does understanding or changing one thing need many files? Which files change together in git, although nothing says they belong together? |
| **Shallow** | Is using a part almost as complicated as what it does? Would deleting it make things simpler rather than spread the work over its callers? |
| **Said twice** | Does the same business rule live in two places that can drift apart? |
| **Wrong direction** | Do parts need each other in a circle? Does logic sit in a layer that shouldn't know it, or go against an ADR? |
| **Hard to test** | Can important behaviour only be tested through internals or a long set-up? |

Size alone is not a finding, and neither is taste. Every finding needs a change that was slow, risky or wrong because of it, or a specific coming change on the roadmap that will be.

## 3. Propose at most three

"Nothing worth changing" is a good result. For each, strongest first:

- **Where** (files) and **evidence** (commits, places in the code).
- **What it costs today**, in one sentence.
- **Before and after** as a small diagram, and what would then be simpler to change or test.
- **Size and risk**, and whether callers would notice.
- **How sure you are:** strong, or worth exploring.

After I choose, give me the exact command to start it: `/aidd:refactor <TICKET> <description>`, or `/openspec-propose` if callers would notice. If I reject one for a reason that will still hold, offer to add a line under `## Left as it is on purpose` in `docs/architecture.md`, so it isn't proposed again.

If the repo has no automatic boundary check, end by recommending `/aidd:architecture boundaries`.

## 4. Set up the boundary check

Read [boundaries.md](boundaries.md) and follow it.
