---
name: new-project
description: Start a new project from an idea - brainstorm the product, write the brief, choose the tech stack, slice the work, and build a minimal runnable skeleton, with your approval after each phase. For empty or nearly empty repositories.
argument-hint: "[idea, or path to a file with notes]"
disable-model-invocation: true
---

Start a new project from: $ARGUMENTS

This path ends where the normal AIDD paths begin: a repo that builds, has a passing test, and has a list of features ready for `/openspec-propose`. **You need my approval after every phase.** Never combine two phases in one approval. If a later phase shows that an approved decision must change (a version, a tool, the scope), stop, say why, and get my OK before you change the document.

If the argument is a file, read it. Notes and earlier suggestions are input, not decisions: only what is marked as decided is decided.

## 0. Check where we are

- If the repo already contains an application, stop: for a new feature recommend `/openspec-explore`, for adding AIDD recommend `/aidd:readiness-check`.
- **Resume.** Look for the outputs below. If some exist and are approved (each carries a `Status:` line), summarise them in a few lines and continue with the first phase that isn't done.
- Work on the branch `chore/new-project`, taken from the default branch. Never push without asking.

| Phase | Output |
|---|---|
| 1. Product | `docs/product/brief.md` |
| 2. Tech stack | `docs/adr/0001-tech-stack.md` |
| 3. Slices | `docs/product/roadmap.md` |
| 4. Principles | `constitution.md` |
| 5. Skeleton | the runnable application |

## 1. Brainstorm the product

Invoke **superpowers:brainstorming** with the Skill tool and use its way of asking: one question at a time, playing back what you understood, separating what I said from what you propose. These points replace its own instructions:

- **Product only.** Who it is for, their problem, what success looks like, what they do step by step, rules, what is out of scope. If I bring up technology, note it for phase 2 and return to the product.
- **Push for a small first version.** Find the one complete loop that is useful on its own, and argue for moving everything else later.
- **Ask about what is expensive to change later:** roles and who may see what, personal data (above all about children, health or payments) and the laws that apply, languages, money, who moderates or approves.
- **Where it goes:** `docs/product/brief.md`, never `docs/superpowers/`.
- **How it ends:** after I approve the brief, return to phase 2 here. Do not invoke superpowers:writing-plans; OpenSpec does the planning.

The brief has: `Status: draft | approved <date>`, the idea in two sentences, users and their problem, goals and how we'll know, the first version (the complete loop, step by step), later, out of scope, roles and permissions, personal data and legal points, business rules, open questions. Keep it under two pages. Mark every call you made yourself as **Proposed**.

You are not a lawyer: list legal points as things to check, not as advice.

## 2. Choose the tech stack

1. From the brief, write down the 4 to 6 criteria that matter for *this* product, for example search visibility, mobile use, data rules, hosting budget, what I already know. Ask me about budget, hosting and my experience if the brief doesn't say.
2. Compare two or three real options in one table against those criteria. Name what each makes hard. Recommend one and say why.
3. Check current stable versions and support status on the web before you name any. If you can't, say that the versions are unchecked.
4. Prefer few, common, well-documented parts, one language, and one command that verifies everything. Agents and people both work better on those.

After I choose, write `docs/adr/0001-tech-stack.md`: status, context, decision with versions, options considered, consequences.

## 3. Slice the work

Write `docs/product/roadmap.md`: an ordered table of small vertical slices, each something a user can see working. For each: name (kebab-case, usable as an OpenSpec change name), what a user can do afterwards, what it depends on, risk tier. Slice 1 is the smallest step towards the complete loop. Plan only the first version in detail; list the rest by name.

Do not create OpenSpec changes here.

## 4. Principles

Draft `constitution.md` from `../setup/templates/core/constitution.md` (or an organisation overlay if I name one). Fill it from the brief: replace the TODOs, remove what doesn't apply, and list this product's high-risk areas. Keep it to one page.

## 5. Build the skeleton

The smallest application on the chosen stack that proves the setup works. **No product features.** It has:

- The framework's official starter, with versions pinned by a lockfile.
- One page or endpoint that answers, and one automated test that checks it.
- **One verify command** that runs lint, type check, tests and build. For Node projects: `npm run verify`.
- How tests that need the database will run, locally and in the pipeline, if the principles or the first slice require such tests.
- The database connection only if the first slice needs it, with a local way to run it and an `.env.example`. No real secrets, and `.env*` in `.gitignore` (except the example).
- A README with prerequisites, how to run it, and the verify command.

Say what you will install before you install it. Then invoke **superpowers:verification-before-completion**, run the verify command, start the app once, and show the results. Commit in small steps with the `NOKEY:` prefix.

## 6. Hand over

1. Summarise what was decided and what is still open.
2. Tell me to run `/aidd:setup <profile>` next, on this same branch (`node-web` for Node, React and Next.js; if no profile fits, say so).
3. After that, the first slice starts with `/openspec-propose NOKEY <first slice>`, or with `/openspec-explore` if design choices are open or it is Tier 3.
