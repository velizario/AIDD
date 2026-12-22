# Readiness gate

Agents are only as safe as the checks around them. `/aidd:readiness-check` drafts the answers; the people responsible for the repo decide.

| Blocker | Met when |
|---|---|
| **Builds with one command** | A clean checkout builds and runs its tests with the verify command in `AGENTS.md` |
| **Tests run on every pull request** | A pipeline step does it, and a failure is visible |
| **Known test status** | Every test passes, or each failing one is disabled with a reason and a ticket. No skipping the whole suite |

Until all three are met, improve the repo in the normal way first. If you continue anyway, say so in the pull request and name who accepted it.

Also look at, without blocking: secrets in the repo, coverage of the main flows, integration tests, layers, consistent patterns, documented contracts, docs, logging, supported versions, lint.

**Secrets found in a repo:** replace them, and move them to a secret store. Until then, deny agents read access to those files in `.claude/settings.json`.

If a blocker stops being true, agent work in that repo pauses until it is fixed.
