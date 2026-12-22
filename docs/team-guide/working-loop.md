# Working loop

| Work | Path | Command |
|---|---|---|
| A new product | New project | `/aidd:new-project` |
| New or changed behaviour, or anything callers can see, including removing it | Feature | `/openspec-propose` |
| A small, clear bug in one or two files | Bug | `/aidd:quick-fix` |
| Better structure or speed that callers can't notice | Refactor | `/aidd:refactor` |
| Writing down how existing code behaves | Baseline | `/aidd:spec-baseline` |
| Production is broken now | Hotfix | `/aidd:hotfix` |

When unsure between bug and feature, use feature. The paths stop and point to another one if the work turns out bigger.

## The loop

1. **Ready:** a person checks the ticket ([definition-of-ready.md](definition-of-ready.md)).
2. **Propose:** the agent writes the proposal, specs, design and tasks. It writes no code yet.
3. **Review the proposal:** a person reads it: proposal, then specs, then tasks. **These minutes matter most.** A mistake found here costs almost nothing.
4. **Build:** the agent works through the tasks, test first, one commit per task.
5. **Check:** `/aidd:review-pr`, then the pipeline.
6. **Approve:** people review by [risk tier](risk-tiers.md): the spec change first, then the code.
7. **Archive and merge:** `/openspec-archive-change` as the last commit, so the specs on the main branch always match the code.
8. **Learn:** if the agent went wrong, change a rule, a test or a template, not just the code.

Run `/aidd:health` once a month, and before planning larger work.
