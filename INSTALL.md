# Installing AIDD

Two levels: each developer machine once, then each repo once.

## 1. Developer machine

| Tool | Needed |
|---|---|
| Claude Code | Current version, signed in |
| Git | On Windows: Git for Windows. Claude Code runs shell commands in its Git Bash. |
| OpenSpec | Exactly **2.4.1**: `npm install -g @fission-ai/openspec@2.4.1` (Node 22.12+), or the standalone build without Node |

`claude plugin list` must not show Superpowers from another marketplace; uninstall that copy first.

```
claude plugin marketplace add velizario/AIDD
claude plugin install aidd@aidd
claude plugin install superpowers@aidd
```

Optional, to turn OpenSpec's usage statistics off: `openspec config set telemetry.enabled false`. Repos set up with AIDD turn telemetry off for both tools inside Claude Code.

**Check:** start `claude` and type `/aidd:`. Eight skills are offered: `new-project`, `setup`, `update`, `readiness-check`, `quick-fix`, `refactor`, `spec-baseline`, `review-pr`.

## 2. Repository

**Starting from nothing?** Run `/aidd:new-project <idea>` in the empty repo first. It ends by asking you to run step 2 below, and replaces step 1.

1. **Readiness first.** Run `/aidd:readiness-check` (read-only). Three things must be true before agents work in a repo: it builds with one command, tests run on every PR, and every test passes or is quarantined with a ticket.
2. **Run `/aidd:setup <profile>`** in a clean working tree.

   | Profile | For |
   |---|---|
   | `java-single` | One Spring Boot service with the Maven wrapper |
   | `java-maven-multimodule` | Several services in one Maven repo |
   | `angular` | An Angular front end |
   | `node-web` | A Node, React or Next.js app |

   It asks for the review mode (section 3) and an optional organisation overlay (see the README), works on its own branch and never pushes without asking.
3. **Correct the drafts:** `AGENTS.md`, the `context` in `openspec/config.yaml`, the reviewers in `CODEOWNERS`.
4. **Restart Claude Code** in the repo and trust the folder. The repo's plugin and `env` settings apply only after that.
5. **Protect the main branch** on your code host: no direct pushes, passing checks, at least one approval.
6. **Open the pull request.** It changes agent settings and pipelines, so review it as high risk (Tier 3).

## 3. Review mode: where Claude runs

| Mode | What happens | Needs |
|---|---|---|
| `local` (default) | The pipeline builds, tests and validates specs, without Claude. Developers run `/aidd:review-pr` with their own Claude login before opening a PR. | Nothing extra |
| `ci` | The pipeline also reviews every PR and posts a comment. | A Claude credential stored as a secret |

`local` relies on people running the review. `ci` can't be forgotten.

### Credentials for `ci`

Use one:

- **Subscription token, no API key:** run `claude setup-token` on your machine and store the result as the secret `CLAUDE_CODE_OAUTH_TOKEN`. It is valid for one year, needs a paid Claude plan, and every review counts against that person's plan limits. Suited to a personal project or a trial.
- **`ANTHROPIC_API_KEY`:** billed per use, not tied to a person. Better for teams.
- **Amazon Bedrock:** `CLAUDE_CODE_USE_BEDROCK=1`, `AWS_REGION` and AWS credentials.

Never commit a credential or paste it into a chat.

### On GitHub

Repository settings → Secrets and variables → Actions: add the Claude credential. The workflow uses GitHub's own token to post the comment. Pull requests from forks are skipped, because they don't receive secrets.

### On Bitbucket

Repository settings → Pipelines → Repository variables, as *Secured*: the Claude credential, and `BB_REVIEW_TOKEN` (a repository access token with Pull requests Read and Write).

Optional on both: `CLAUDE_REVIEW_MODEL`, `CLAUDE_REVIEW_MAX_USD` (default 3), `REVIEW_BLOCKS_MERGE=true` to fail the check on blocking findings. On GitHub, add them to the `env` block of `claude-review.yml`.

## Updating

- **Machine:** `claude plugin marketplace update aidd`, `claude plugin update aidd@aidd`, restart Claude Code.
- **Repo:** run `/aidd:update` and merge its pull request.
- **Superpowers:** pinned in `.claude-plugin/marketplace.json`. Change `ref` and `sha` together, after testing.
- **OpenSpec:** upgrade every machine and the version in the pipeline files together, then run `openspec update` in each repo.

## Removing

- **Machine:** uninstall `aidd@aidd` and `superpowers@aidd`, then `claude plugin marketplace remove aidd`.
- **Repo:** delete `.aidd.json`, `CLAUDE.md`, `ci/`, the AIDD entries in `.claude/settings.json` and the added pipeline steps. Keep `openspec/` if you want to keep the specs.

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| `/aidd:` shows no skills | Update Claude Code and restart it. |
| Plugins or `env` settings from the repo aren't applied | The folder isn't trusted yet. Restart Claude Code there and accept the prompt. |
| `superpowers@synced` is "not loaded" | Expected: the pinned copy has the same name and wins. |
| The agent can't commit | Set `git config user.name` and `user.email`. |
| `openspec new change` fails with "Rules for '...' must be an array of strings" | A preset rule contains `: `. Fix it in the AIDD repo, not in the service repo. |
| Maven stops at the first failing module | Use `mvn -B verify -fae` to see every module. |
| `python: command not found` in the agent's shell | Harmless on Windows. The agent uses its own edit tools. |
| Java builds fail in a folder with `!` in its path | Java treats `!` as a jar separator. Use another path. |
