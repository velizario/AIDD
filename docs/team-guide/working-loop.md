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
9. **Learn:** after a Tier 3 change, or one that annoyed you, run `/aidd:retro`. It proposes at most three improvements to checks and instructions; you choose.

## Which tool does what

| | Owns | For example |
|---|---|---|
| **OpenSpec** | Every decision, and everything we keep | Specs, design, tasks, archive |
| **Superpowers** | The working method inside a step | Brainstorming, test first, debugging, a fresh agent and a review per task |
| **AIDD** | The moves between steps | Which path, approvals, final review, pull request |

The exact rules are in each repo's `CLAUDE.md`.

## Guided or independent

`mode` in `.aidd.json` says how much the agent does alone. Change it with a pull request.

| | `guided` (default) | `independent` |
|---|---|---|
| After you approve the plan | Asks about open details, and before pushing | Works until the pull request is open |
| Details users notice that the spec leaves open, and old tests that the approved spec contradicts | Asks | Decides, and lists them under **Please check** |
| Security, personal data, stored data, new dependencies, changes to the plan | Asks | Asks |
| Approving the plan and the pull request, merging | A person | A person |

Independent mode moves your attention from the middle to the ends: read the plan and **Please check** carefully.

Run `/aidd:health` once a month, and before planning larger work. Run `/aidd:architecture` after every few features.
