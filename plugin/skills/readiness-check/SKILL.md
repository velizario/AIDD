---
name: readiness-check
description: Draft the AIDD readiness scorecard for this repo by reading its build, pipeline, tests and configuration. Read-only; it changes nothing in the repo.
---

Draft the AIDD readiness scorecard for this repository. **Do not change any file in the repo.** Do not run commands that call external systems.

1. Use the structure below: three hard blockers, then ten scored items, then an improvement list.
2. Check the three hard blockers and give evidence for each:
   - **B1 Build runs with one command:** find the verify command (in `AGENTS.md`, the README or the build files). If the build tool is available, run it once and report the result. Say what setup it needs.
   - **B2 Tests run on every PR:** read the CI pipeline files (`.github/workflows/` or `bitbucket-pipelines.yml`). Is there a pull-request step that builds and runs the tests? Note any `-DskipTests`, `--watch` or skipped test steps, also in any other build files.
   - **B3 Known test status:** list the test files per module. In a multi-module Maven repo run the build with `-fae` (fail at end), otherwise Maven stops at the first failing module and the others never run. If you ran the build, report passing and failing tests per module. List any disabled or skipped tests and whether they name a reason and a ticket.
3. Score each item 0, 1 or 2 with a one-line note: secrets kept out of the repo, coverage of core flows, integration tests, clear layers, consistent patterns, contracts documented, docs for newcomers, logging and metrics, supported toolchain, lint or static checks in CI.
   - For secrets: name the file and key only. **Never print a secret's value.**
4. Print the scorecard (blockers, scores, a suggested improvement list) and say clearly whether the three blockers are met. The AI Delivery Lead and the tech lead decide; you only draft.
