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
| `/aidd:setup <profile>` | Install AIDD in a repo (`java-single`, `java-maven-multimodule`, `angular`, `node-web`) |
| `/aidd:update` | Refresh a repo's managed AIDD files to this plugin version |

Setup and releases are described in the repository README one level up.
