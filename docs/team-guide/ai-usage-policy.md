# AI usage policy (template)

Status: DRAFT. Fill in the TODOs and have it approved by whoever is responsible for security, legal and customer contracts.

## Tools

| Tool | Used for | Access |
|---|---|---|
| Claude Code | Writing, testing, reviewing and explaining code; specs and docs | TODO: plan or provider |
| AIDD, OpenSpec, Superpowers | The way of working | Installed by the AIDD installer, versions pinned, usage statistics off |

Other AI coding tools need approval from TODO.

**Check first:** do your contracts allow this source code to be processed by the chosen provider? TODO: answer and date.

## Data

Agents may see source code, tests, specs, docs and tickets. They must never see production secrets, personal data of real people, or production database copies. Whoever pastes logs or data into a prompt removes those first.

## What agents may do

| Allowed | Not allowed |
|---|---|
| Edit code on a branch, run builds and tests | Push to protected branches |
| Open pull requests and comment, when asked | Approve or merge them |
| Propose infrastructure changes | Apply them, deploy, or touch production |

These limits are backed by `.claude/settings.json`, branch protection and access rights. Permission rules reduce mistakes; they are not a security boundary, so don't give an agent's machine credentials it must not use.

## Responsibility

The person who merges a change is responsible for it, whoever or whatever wrote it. Agent-written commits keep their `Co-Authored-By` line. New dependencies go through the usual licence and security checks.

Reviewed every TODO months, and after any security incident.
