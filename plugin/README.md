# aidd plugin

Claude Code plugin for AIDD, an AI-driven development framework. It adds the work paths that sit next to OpenSpec and Superpowers, and installs the framework in repos.

| Skill | What it does |
|---|---|
| `/aidd:new-project <idea>` | Start a new project: brainstorm, brief, tech stack, roadmap, skeleton |
| `/aidd:quick-fix <TICKET>` | Bug path: root cause first, light spec, fix test first |
| `/aidd:refactor <TICKET> <description>` | Refactor and optimisation path: OpenSpec change with no spec deltas, behaviour pinned by tests first |
| `/aidd:spec-baseline plan` or `<capability>` | Capture how existing code behaves as living specs plus tests |
| `/aidd:review-pr [target]` | Local review with the same checklist as the CI review |
| `/aidd:readiness-check` | Draft the readiness scorecard for a repo, read-only |
| `/aidd:hotfix <what is broken>` | Production is broken: restore first, smallest safe fix, mandatory follow-up |
| `/aidd:health [days]` | Read-only report: outdated specs, stale work, skipped tests, dependencies, delivery measures |
| `/aidd:retro [change]` | Looks back at a finished change and proposes at most three improvements; changes nothing without approval |
| `/aidd:architecture [area \| boundaries]` | Finds where the code's structure hurts and proposes at most three improvements, or sets up an automatic check of the boundaries between parts |
| `/aidd:output [short \| normal]` | Your own setting for this repo: `short` shows only results, questions, decisions and problems |
| `/aidd:doctor` | Check the installation on this machine and in this repo |
| `/aidd:setup [profile]` | Install AIDD in a repo (`java-single`, `java-maven-multimodule`, `angular`, `node-web`) |
| `/aidd:update` | Refresh a repo's managed AIDD files to this plugin version |

Setup and releases are described in the repository README one level up.
