# Working loop

| Work | Path | Command |
|---|---|---|
| A new product | New project | `/aidd:new-project` |
| New or changed behaviour, or anything callers can see, including removing it | Feature | `/openspec-explore`, then `/openspec-propose` |
| A small, clear bug in one or two files | Bug | `/aidd:quick-fix` |
| Better structure or speed that callers can't notice | Refactor | `/aidd:refactor` |
| Writing down how existing code behaves | Baseline | `/aidd:spec-baseline` |
| Production is broken now | Hotfix | `/aidd:hotfix` |

When unsure between bug and feature, use feature. The paths stop and point to another one if the work turns out bigger.

## The loop

1. **Ready:** a person checks the ticket ([definition-of-ready.md](definition-of-ready.md)).
2. **Explore:** for Tier 3, or when design choices are open. The agent asks questions, compares approaches and recommends one; a person approves the design. Small, clear features skip this.
3. **Propose:** the agent writes the proposal, specs, design and tasks. It writes no code yet.
4. **Review the proposal:** a person reads it: proposal, then specs, then tasks. **These minutes matter most.** A mistake found here costs almost nothing.
5. **Build:** the agent works through the tasks, test first, one commit per task. It decides technical details itself and asks about anything users would notice, the scope, security or data.
6. **Check:** the full verify command and `/aidd:review-pr`, done by a fresh agent, then the pipeline.
7. **Approve:** people review by [risk tier](risk-tiers.md): the spec change first, then the decisions the agent made itself, then the code.
8. **Archive and merge:** `/openspec-archive-change` as the last commit, so the specs on the main branch always match the code.
9. **Learn:** if the agent went wrong, change a rule, a test or a template, not just the code.

## Which tool does what

| | Owns | For example |
|---|---|---|
| **OpenSpec** | Every decision, and everything we keep | Specs, design, tasks, archive |
| **Superpowers** | The working method inside a step | Brainstorming, test first, debugging, a fresh agent and a review per task |
| **AIDD** | The moves between steps | Which path, approvals, final review, pull request |

The exact rules are in each repo's `CLAUDE.md`, which also says what happens to every skill of both tools.

Run `/aidd:health` once a month, and before planning larger work.
