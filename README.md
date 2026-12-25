# AIDD

AI-driven development for teams that use Claude Code. Agents write the code; people decide what gets built, review it and stay accountable.

AIDD combines three things:

- **[OpenSpec](https://github.com/Fission-AI/OpenSpec)** decides *what* to build and keeps the record: proposals and living specs.
- **[Superpowers](https://github.com/obra/superpowers)** controls *how* the agent works: brainstorming before larger features, test-first, root-cause debugging, verification, subagents for large changes.
- **AIDD** adds the work paths, the rules for which tool owns which phase, guardrails, review and setup.

It is independent of organisation and product. It supports GitHub and Bitbucket, any issue tracker, and has profiles for Java, Angular and Node (React, Next.js) repos.

## Work paths

```
New project:                /aidd:new-project <idea> → brief → tech stack → roadmap → skeleton → /aidd:setup
Feature / contract change:  /openspec-explore (Tier 3 or open choices) → /openspec-propose ABC-123 <description> → review → /openspec-apply-change → PR → approval → /openspec-archive-change → merge
Small bug:                  /aidd:quick-fix ABC-123
Refactor / optimisation:    /aidd:refactor ABC-123 <description> → review → /openspec-apply-change → PR → archive
Spec baseline:              /aidd:spec-baseline plan (once), then /aidd:spec-baseline <capability>
Production is broken:       /aidd:hotfix <what is broken> → restore → smallest fix → follow-up
Local review:               /aidd:review-pr
Monthly check of a repo:    /aidd:health
After a larger change:      /aidd:retro
Structure of the code:      /aidd:architecture
Show less on screen:        /aidd:output short
Check the installation:     /aidd:doctor
```

Without a ticket, use `NOKEY`.

## Install

Windows (PowerShell):

```
irm https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.ps1 | iex
```

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.sh | bash
```

Then restart Claude Code and run `/aidd:setup` in a repo, or `/aidd:new-project` in an empty one. Details, reading the script first and the manual way: **[INSTALL.md](INSTALL.md)**.

New to a team? Start with the **[team guide](docs/team-guide/README.md)**: risk tiers, definition of ready, usage policy, incidents, metrics and roles.

## Adapting it to an organisation

Nothing organisation-specific belongs in this repository. Keep it in an **overlay**: a folder in your own private repo or drive with any of these files, which `/aidd:setup` uses instead of the templates:

| File | Holds |
|---|---|
| `constitution.md` | Your principles and high-risk areas |
| `openspec-context.yaml` | Facts for every proposal: platform, tracker, monitoring, consumers |
| `CODEOWNERS` | Your reviewers |
| `AGENTS-extra.md` | Rules added to every repo's `AGENTS.md` |

## Repository layout

```
.claude-plugin/marketplace.json   the marketplace: this plugin, and Superpowers pinned to a reviewed commit
plugin/skills/                    the skills
plugin/skills/setup/templates/    core files and stack profiles for repos
presets/aidd.yaml                 the OpenSpec preset
plugin/versions.json              the OpenSpec and Superpowers versions everything must match
docs/team-guide/                  how a team works with AIDD
install.ps1, install.sh           machine installers
scripts/check.py                  checks of this repo, also run by its pipeline
```

## Releasing

1. Bump `version` in `plugin/.claude-plugin/plugin.json`, the version in the install command in `INSTALL.md` and `README.md`, and add a `CHANGELOG.md` entry.
2. `python scripts/check.py` passes (needs PyYAML, Claude Code and OpenSpec). The pipeline runs it on every push, and tests both installers on Linux and Windows.
3. One change goes through propose and apply in a test repo. The checks can't tell whether an agent follows the rules.
4. When the pipeline is green: `claude plugin tag ./plugin --push`. The install command uses this tag.

Changing the OpenSpec or Superpowers version: change `plugin/versions.json`, then fix what `scripts/check.py` reports.
