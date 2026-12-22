# Risk tiers

The tier depends on **what a change touches**, not on its size. The highest match wins.

| Tier | Examples | Needs |
|---|---|---|
| **1: low** | Tests, docs, specs, logging, refactors with no visible change, small contained fixes, patch updates | Pipeline passes, review has no blocking findings, one quick look by a person |
| **2: medium** | New features or changed logic inside one service, new endpoints, minor updates | Tier 1, plus a review by someone who didn't run the agent |
| **3: high** | Contract changes, login and permissions, database migrations, money, personal data, pipelines, `.claude/`, `CLAUDE.md`, infrastructure, major updates, and anything the constitution lists as high risk | Tier 2, plus approval by the owner of that area; consumers are told about contract changes |

**Working alone?** You can't review as a second person. For Tier 2 and 3, let some time pass, start a fresh session, run `/aidd:review-pr`, and read the spec change and the diff yourself.

## Making it real

- `CODEOWNERS` names the owners of Tier 3 paths.
- Branch protection requires the pipeline and the approvals. Without it, tiers are only a promise.
- The review suggests a tier; a person confirms it.

Relax a tier only when your own numbers support it over several months, and write the decision down.
