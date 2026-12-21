# AIDD

AI-driven development for teams that use Claude Code. Agents write the code; people decide what gets built, review it and stay accountable.

AIDD combines three things:

- **[OpenSpec](https://github.com/Fission-AI/OpenSpec)** decides *what* to build and keeps the record: proposals and living specs.
- **[Superpowers](https://github.com/obra/superpowers)** controls *how* the agent works: test-first, root-cause debugging, verification, subagents for large changes.
- **AIDD** adds the work paths, the rules for which tool owns which phase, guardrails, review and setup.

It is independent of organisation and product. It supports GitHub and Bitbucket, any issue tracker, and has profiles for Java, Angular and Node (React, Next.js) repos.

## Work paths

```
New project:                /aidd:new-project <idea> → brief → tech stack → roadmap → skeleton → /aidd:setup
Feature / contract change:  /openspec-propose ABC-123 <description> → review → /openspec-apply-change → PR → approval → /openspec-archive-change → merge
Small bug:                  /aidd:quick-fix ABC-123
Refactor / optimisation:    /aidd:refactor ABC-123 <description> → review → /openspec-apply-change → PR → archive
Spec baseline:              /aidd:spec-baseline plan (once), then /aidd:spec-baseline <capability>
Local review:               /aidd:review-pr
```

Without a ticket, use `NOKEY`.

## Install

See **[INSTALL.md](INSTALL.md)**. In short:

```
claude plugin marketplace add velizario/AIDD
claude plugin install aidd@aidd
claude plugin install superpowers@aidd
```

Then, in a repo that passes `/aidd:readiness-check`, run `/aidd:setup <profile>`.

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
```

## Releasing

1. Bump `version` in `plugin/.claude-plugin/plugin.json` and add a `CHANGELOG.md` entry.
2. `claude plugin validate .` and `claude plugin validate ./plugin` pass.
3. The preset loads in OpenSpec: in a test repo linked to it, `openspec new change release-check` succeeds. A file that parses as YAML is not enough: a rule containing `: ` becomes a mapping and OpenSpec rejects the preset.
4. One change goes through propose and apply in a test repo.
5. `claude plugin tag ./plugin --push`.
