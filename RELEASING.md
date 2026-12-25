# Releasing a new AIDD version

Instructions for the AI that changes this repo. After every change, say what will be released and ask: **"Shall I carry out the release steps, or will you do them yourself?"** Then:

- **You do them:** carry out the steps in order. Stop and report if one fails or the pipeline isn't green. If you can't do a step from where you run (often 4 and 5, which need the person's own machine), give it to them ready to copy.
- **They do them:** give the steps in your reply, short and ready to copy.

Fill in every `<...>` and leave out steps that don't apply.

## Steps

**1. Commit and push**, in the AIDD folder:

```
git add -A
git commit -m "AIDD <version>: <what changed>"
git push
```

**2. Wait until the pipeline is green** (GitHub → Actions → Check).

**3. Publish the version**, in the same folder. The installer uses this tag:

```
claude plugin tag ./plugin --push
```

**4. Update your machine**, then restart Claude Code. On Windows (PowerShell):

```
irm https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.ps1 | iex
```

On macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/velizario/AIDD/aidd--v0.10.0/install.sh | bash
```

**5. Update each project:** open it in Claude Code with nothing uncommitted, run `/aidd:update`, and merge its pull request when its pipeline is green.

**Only documents outside `plugin/` and `presets/` changed?** Step 1 is enough: no new version is needed.

## Before you ask

For a new version, do this yourself:

1. Change `version` in `plugin/.claude-plugin/plugin.json` and the version in the install commands in `README.md`, `INSTALL.md` and this file. Add a `CHANGELOG.md` entry.
2. `python scripts/check.py` passes (needs PyYAML, Claude Code and OpenSpec). The pipeline runs it on every push, and tests both installers on Linux and Windows.
3. After a change to the rules, take one change through propose and apply in a test repo. The checks can't tell whether an agent follows the rules.

Changing the OpenSpec or Superpowers version: change `plugin/versions.json`, then fix what `scripts/check.py` reports.
