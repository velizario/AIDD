# Installing AIDD

| Who | Steps |
|---|---|
| First person in a repo | Run the installer → `/aidd:setup` → open the pull request |
| Teammate joining later | Run the installer → open the repo in Claude Code and trust the folder |
| Starting from nothing | Run the installer → `/aidd:new-project <idea>` in an empty repo |

## 1. Your machine

You need Claude Code (signed in), Git (on Windows: Git for Windows) and Node 22.12 or newer.

**Windows (PowerShell)**

```
irm https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.ps1 | iex
```

**macOS and Linux**

```
curl -fsSL https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.sh | bash
```

It installs OpenSpec in the version AIDD needs and turns its usage statistics off, adds the AIDD and pinned Superpowers plugins, offers to remove a second copy of Superpowers, and shows what passed. It changes nothing else. Then **restart Claude Code**.

**Read it first?** These commands run a script from the internet. To look before you run it, download `install.ps1` or `install.sh` from the same address, read it, and run it from the folder. `-Check` (Windows) or `--check` only checks. On Windows you may need `powershell -ExecutionPolicy Bypass -File .\install.ps1`.

**By hand** (if scripts are blocked):

```
npm install -g @fission-ai/openspec@2.4.1
openspec config set telemetry.enabled false
claude plugin marketplace add velizario/AIDD
claude plugin install aidd@aidd
claude plugin install superpowers@aidd
```

**Check:** `/aidd:doctor` in Claude Code.

## 2. A repo

Run `/aidd:setup` in a clean working tree. It finds out the stack, the code host and whether the repo is ready for agents, shows one plan, and starts after you approve it. It works on its own branch and never pushes without asking.

| Profile | For |
|---|---|
| `java-single` | One Spring Boot service with the Maven wrapper |
| `java-maven-multimodule` | Several services in one Maven repo |
| `angular` | An Angular front end |
| `node-web` | A Node, React or Next.js app |

Afterwards:

1. Correct the drafts: `AGENTS.md`, the `context` in `openspec/config.yaml`, the reviewers in `CODEOWNERS`.
2. Restart Claude Code in the repo and trust the folder. The repo's settings apply only after that.
3. Open the pull request. It changes agent settings and pipelines, so review it as high risk (Tier 3).
4. Protect the main branch: pull request and passing checks required, no direct pushes. `/aidd:setup` can do this on GitHub.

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

1. **Machine:** run the installer again and restart Claude Code. For a newer release, use the command from the current `README.md`.
2. **Each repo:** `/aidd:update`, then merge its pull request.

In a repo with AIDD, Claude Code shows one line when it starts if a newer release exists, or if the repo and your plugin have different versions. It looks up the list of releases on GitHub at most once a day; set `AIDD_NO_UPDATE_CHECK=1` to switch that off.

## Removing

- **Machine:** uninstall `aidd@aidd` and `superpowers@aidd`, then `claude plugin marketplace remove aidd`.
- **Repo:** delete `.aidd.json`, `CLAUDE.md`, `ci/`, the AIDD entries in `.claude/settings.json` and the added pipeline steps. Keep `openspec/` if you want to keep the specs.

## Troubleshooting

Run `/aidd:doctor` first.

| Problem | Cause and fix |
|---|---|
| OpenSpec isn't found after installing | Open a new terminal. |
| `/aidd:` shows no skills | Update Claude Code and restart it. |
| Plugins or `env` settings from the repo aren't applied | The folder isn't trusted yet. Restart Claude Code there and accept the prompt. |
| `superpowers@synced` is "not loaded" | Expected: the pinned copy has the same name and wins. |
| The agent can't commit | Set `git config user.name` and `user.email`. |
| `openspec new change` fails with "Rules for '...' must be an array of strings" | A preset rule contains `: `. Fix it in the AIDD repo, not in the service repo. |
| Maven stops at the first failing module | Use `mvn -B verify -fae` to see every module. |
| `python: command not found` in the agent's shell | Harmless on Windows. The agent uses its own edit tools. |
| Java builds fail in a folder with `!` in its path | Java treats `!` as a jar separator. Use another path. |
