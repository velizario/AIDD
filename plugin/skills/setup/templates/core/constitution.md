# Constitution

Principles that apply to every change in this repository, whoever or whatever writes it. They change rarely and only by team agreement. Repo facts and conventions go in `AGENTS.md`.

<!-- Owned by your team: AIDD writes this file once and never overwrites it. An organisation can keep its own version in an overlay so every repo starts from the same text. -->

TODO: review with the team, remove what doesn't apply and add what is specific to your domain.

## 1. Existing consumers keep working
- Changes to APIs and messages are additive: new optional fields only. Removing or renaming anything needs an agreed contract change and an ADR.
- TODO: name consumers that update slowly or can't be updated (for example mobile apps, devices, partners).

## 2. Contracts are explicit
- APIs and messages are described in a contract file or generated and published (TODO: where).
- A contract change is a Tier 3 change and is reviewed by its consumers.

## 3. Repeated or failed processing is safe
- Processing the same message or request twice has the same effect as once, wherever retries can happen.
- Failures are retried with backoff or parked for follow-up. They are never silently dropped.

## 4. Secure by default
- No secrets in code, config files, tests or logs. Use the team's secret store (TODO: which).
- Validate all external input at the boundary.
- Least privilege for every service account and database user.

## 5. Observable
- Structured logs with a correlation ID; never log secrets or personal data.
- Metrics for throughput, errors and latency on external interfaces.
- Errors that need a person raise an alert (TODO: where).

## 6. Simple over clever
- Prefer the existing pattern in the codebase over a new one.
- No new framework, library or language without an ADR.

## 7. Tested
- Every behaviour in a spec has at least one automated test.
- Every bug fix has a test that fails without the fix.
- Tests don't depend on shared external systems.

## High-risk areas (always Tier 3)
- TODO: list what is high risk in your domain (for example payments, personal data, anything sent to devices).
