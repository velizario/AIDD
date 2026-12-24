# Set up the boundary check

An automatic check that parts of the code only use each other in the agreed direction. It runs with the verify command, so agents and people learn at once when they break it.

## 1. Agree on the rules

Propose three to five rules in plain words, from `docs/architecture.md`, the layout in `AGENTS.md` and what the code already does. Always include "no cycles". Prefer rules that hold today. For each, say how many places break it now. This adds a development dependency, so wait for my approval of the rules and the tool.

## 2. Install

Work on a branch `chore/<TICKET>-boundaries` from `main` (`NOKEY` without a ticket). Use the tool the repo already has, if it has one.

| Stack | How |
|---|---|
| TypeScript, JavaScript, Angular | `dependency-cruiser` as a development dependency, pinned. Copy [dependency-cruiser.cjs](dependency-cruiser.cjs) to `.dependency-cruiser.cjs` and adapt it. Add the script `lint:boundaries` (`depcruise --ignore-known -- <source folders>`; without `--ignore-known` if there are no known violations) and make it part of the verify command |
| Java | ArchUnit as a test dependency. Start from `../setup/templates/profiles/java-single/extras/`. In a multi-module repo, one test per service module. It runs with the normal tests |

Pin the newest stable version that supports the repo's language version; check it, don't guess.

## 3. Existing violations

Don't fix them here, and don't weaken a rule because of them. Record them, so that only new ones fail:

- **dependency-cruiser:** `npx depcruise-baseline <source folders>` writes `.dependency-cruiser-known-violations.json`. Commit it.
- **ArchUnit:** wrap the rule in `FreezingArchRule.freeze(...)`, run once with `freeze.store.default.allowStoreCreation=true` in `archunit.properties`, set it back to `false`, and commit the store.

The list may only get shorter. Tell me what is on it; the worst are candidates for `/aidd:refactor`.

## 4. Prove that it works

A check that never fails is worse than none. Show the output of each step:

1. The check passes, and the number of files it looked at is plausible.
2. Add one forbidden import. The check fails and names the right rule.
3. Undo it. The check passes again.

## 5. Finish

Add one line to `AGENTS.md`: the rules in plain words, and the command. Run the verify command. If it changes what the pipeline runs, the pull request is Tier 3. Ask before pushing.
