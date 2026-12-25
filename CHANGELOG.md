# Changelog

## 0.10.0 (2026-12-25)

- `/aidd:output short`: shows only results, questions, decisions and problems. It combines a shorter writing style with Claude Code's quieter view, which hides tool calls, file changes and thinking. `/aidd:output normal` switches back. A personal setting for each repo; the work itself doesn't change.

## 0.9.1 (2026-12-25)

Faster building, from measuring ten features of a real project.

- **Tasks are thin slices** through every layer, each something a user or caller can try, instead of one layer after another.
- **Tests run less often:** slow suites once, after the last task. A run on unchanged code isn't repeated, also not one a subagent made. After fixes from the final review, only the tests concerned; the pipeline runs everything again.
- **Each scenario is tested once,** at the lowest level that can show it.
- **`## Test budget`** in a repo's `AGENTS.md` can set how much to test and run there.
- **Tier 3 alone no longer means a fresh agent per task** (added in 0.9.0): builds with subagents took about twice as long for the same amount of code. They stay for 8 or more tasks and for refactors.
- **Independent mode** updates an old assertion that the approved spec clearly contradicts, and lists it under "Please check", instead of waiting.

## 0.9.0 (2026-12-25)

- `/aidd:architecture`: finds where the code's structure makes changes slow or risky, and proposes at most three improvements with evidence. `/aidd:architecture boundaries` sets up an automatic check of which parts may use each other (dependency-cruiser or ArchUnit), tolerating known violations and proving that new ones fail.
- **Independent mode** (`"mode": "independent"` in `.aidd.json`, default `guided`): from an approved plan to an open pull request without stopping. Details that users notice are listed under "Please check". Security, personal data, stored data, new dependencies and changes to the plan are still asked; people still approve the plan and the pull request.
- **`CLAUDE.md` is a fifth shorter**, with the same rules and independent mode added. A check keeps it under 1,300 words.
- Tier 3 changes are built with a fresh agent and a review per task, whatever the number of tasks.

Prepared as 0.8.0, which was never released on its own:

- `/aidd:retro`: looks back at a finished change (decided too late, found too late, done again, waiting, overdone, rules, safety) and proposes at most three improvements. It prefers an automatic check over a new rule, and changes nothing without approval.
- `/aidd:quick-fix`: first one fast command that shows the bug, then the search for its cause.
- **Exploring:** once the approach is chosen, the agent asks about every decision that is still open, in rounds, each with a recommendation, until nothing is silently assumed.
- **Terms** settled while exploring go into a short `docs/glossary.md`, and specs use them.
- **ADRs** only for decisions that are hard to reverse, surprising later and had real alternatives.
- `/aidd:update` leaves an `ask` list that a repo emptied on purpose empty.

The first five ideas come from [mattpocock/skills](https://github.com/mattpocock/skills) (`retro`, `diagnosing-bugs`, `grilling`, `domain-modeling`), written anew for AIDD.

## 0.7.1 (2026-12-23)

Less waiting while building, and fewer gaps in specs, from measuring a real change.

- **Proving a test:** seeing it fail first is the proof. Breaking working code on purpose is for access, personal data, deleting, money, or a test never seen failing; at most five trials per task.
- **Tests that are expected to fail** run alone, with a short time limit. `AGENTS.md` has a place for the command; add it by hand in existing repos.
- **Specs** for a form or flow with several steps cover Back, reload, a lost connection, sending twice and leaving halfway.

## 0.7.0 (2026-12-23)

A clear owner for every step, and fixes from the first real `/aidd:setup`. (0.6.1 was never released; its changes are here.)

**OpenSpec and Superpowers together**

- `CLAUDE.md` names who leads each step, and marks every skill of both tools as used, replaced or not used. `scripts/check.py` fails when a new version of either brings a skill that isn't assigned.
- **Decide or ask:** agents settle technical details, and ask about anything users would notice, scope, security or data. Before, Superpowers told them to decide and OpenSpec to ask. Their own decisions are recorded in `design.md` and the pull request.
- **One final review,** `/aidd:review-pr`, done by a fresh agent. Superpowers' reviews after each task stay.
- `tasks.md` has a heading per task, so Superpowers' subagent scripts can read it.
- A plan that turns out wrong is changed with `/openspec-update-change`, after approval.
- AIDD's own finish replaces Superpowers' (which offers a local merge). Separate worktrees are only for parallel work.
- Binding build rules moved from the preset to `CLAUDE.md`, because OpenSpec treats preset guidance as optional advice.
- Tier 3 features, and features with open design choices, start with `/openspec-explore`, where Superpowers' brainstorming leads. `/openspec-propose` stops when no design was approved.

**Installation and updates**

- Rules and plugin come from the same release: `setup` and `update` pin the preset to the plugin's release commit instead of the newest one.
- `setup`, `update` and `doctor` notice when the plugin itself is outdated, and so does the start-up line (looked up at most once a day, in the background; `AIDD_NO_UPDATE_CHECK=1` switches it off).
- `node-web`: agents can't read Cloudflare's `.dev.vars` files.
- On GitHub, the pull request template goes where GitHub uses it.

## 0.6.0 (2026-12-22)

- **One-command installers** for Windows (`install.ps1`) and macOS/Linux (`install.sh`). Running them again updates.
- Java profiles: Maven deploy, release and database goals now ask first. Before this, every `mvn` command was allowed.
- `/aidd:doctor` checks an installation and suggests fixes.
- `/aidd:setup` detects the stack, host and readiness, and asks for one approval of one plan. It can switch on GitHub branch protection.
- A one-line notice when a repo and the plugin have different versions.
- `/aidd:hotfix` for urgent production problems, with a mandatory follow-up.
- `/aidd:health`: outdated specs, stale work, skipped tests, dependencies and delivery measures.
- **Team guide:** working loop, definition of ready, risk tiers, readiness gate, usage policy, incidents, metrics, roles.
- `plugin/versions.json` is the single source for the OpenSpec and Superpowers versions.
- AIDD checks itself: `scripts/check.py`, run by its own pipeline with both installers on Linux and Windows.

## 0.5.1 (2026-12-22)

- `node-web` and `angular`: agents may run only named, harmless npm scripts without asking. Deploy, publish, migrate and reset scripts always ask. Before this, `npm run *` was allowed, including a deploy script.
- `setup` checks the repo's own scripts against the permission rules.
- `new-project`: changing an approved decision needs approval; the skeleton says how database tests run.

## 0.5.0 (2026-12-21)

- New path for new projects, `/aidd:new-project`: product brainstorm (with Superpowers), brief, tech stack decision, roadmap, principles and a minimal runnable skeleton, approved phase by phase.
- New profile `node-web` for Node, React and Next.js.
- Behaviour that doesn't exist yet no longer triggers the baseline recommendation.
- `setup` accepts a new project when its verify command passes.

## 0.4.0 (2026-12-21)

First public version. Independent of organisation, product, issue tracker and code host.

- Skills: `setup`, `update`, `readiness-check`, `quick-fix`, `refactor`, `spec-baseline`, `review-pr`.
- OpenSpec preset, and Superpowers 7.0.2 pinned by commit.
- Profiles for a single Java service, a Maven multi-module repo and Angular; checks for GitHub Actions and Bitbucket Pipelines.
- Review modes: `local` (default, each developer's own Claude login) and `ci` (subscription token, API key or Bedrock).
- Organisation overlay for principles, context, reviewers and extra rules.
- Tasks blocked by failures already on the main branch stay unticked with a `BLOCKED` note.
