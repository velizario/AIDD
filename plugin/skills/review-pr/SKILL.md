---
name: review-pr
description: Review the current branch against the target branch using the team's review checklist, before opening a pull request. The same checklist can run in CI.
argument-hint: "[target-branch, default main]"
---

Target branch: $ARGUMENTS

Review the changes on the current branch against the target branch above. If no target branch was given, use `main`, or `master` if `main` doesn't exist.

1. Run `git fetch origin` and get the diff with `git diff origin/<target>...HEAD`. If there is no `origin` or it can't be reached, use the local `<target>` branch and say so.
   If the branch was not cut from the target (for example it is stacked on another unmerged branch), review only this branch's own commits and say which range you reviewed.
2. Read `ci/review-prompt.md` and follow its instructions exactly, using the diff as the change under review. Read surrounding code, the OpenSpec change in `openspec/changes/`, the living specs in `openspec/specs/`, `AGENTS.md` and `constitution.md` as needed.
3. Print the review in the format `ci/review-prompt.md` asks for.

Do not edit any files during the review. After the review, ask me whether to fix the findings.
