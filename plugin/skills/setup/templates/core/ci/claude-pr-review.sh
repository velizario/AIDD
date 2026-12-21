#!/usr/bin/env bash
# Claude PR review for GitHub Actions and Bitbucket Pipelines (review mode "ci").
# Reviews the pull request diff with Claude Code in headless mode and posts the result as a PR comment.
#
# Claude access, ONE of:
#   CLAUDE_CODE_OAUTH_TOKEN   subscription token from `claude setup-token` (no API key needed)
#   ANTHROPIC_API_KEY         Anthropic API
#   CLAUDE_CODE_USE_BEDROCK=1 with AWS_REGION and AWS credentials (Amazon Bedrock)
# To post the comment:
#   GitHub:    GITHUB_TOKEN with pull-requests: write, and PR_NUMBER, PR_BASE (set by the workflow)
#   Bitbucket: BB_REVIEW_TOKEN with "Pull requests: Read" and "Pull requests: Write"
# Optional:
#   CLAUDE_REVIEW_MODEL, CLAUDE_REVIEW_MAX_USD (default 3), REVIEW_BLOCKS_MERGE ("true" fails the step on BLOCKING)

set -euo pipefail

if [ -n "${GITHUB_ACTIONS:-}" ]; then
  HOST=github
  : "${PR_NUMBER:?Set PR_NUMBER in the workflow}" "${PR_BASE:?Set PR_BASE in the workflow}"
  : "${GITHUB_TOKEN:?Pass GITHUB_TOKEN to this step}" "${GITHUB_REPOSITORY:?Missing repository name}"
  PR_URL="${GITHUB_API_URL:-https://api.github.com}/repos/${GITHUB_REPOSITORY}/pulls/${PR_NUMBER}"
  COMMENT_URL="${GITHUB_API_URL:-https://api.github.com}/repos/${GITHUB_REPOSITORY}/issues/${PR_NUMBER}/comments"
  TOKEN="$GITHUB_TOKEN"; BODY_FIELD=.body
elif [ -n "${BITBUCKET_PR_ID:-}" ]; then
  HOST=bitbucket
  : "${BITBUCKET_PR_DESTINATION_BRANCH:?Missing destination branch}" "${BITBUCKET_REPO_FULL_NAME:?Missing repository name}"
  : "${BB_REVIEW_TOKEN:?Set BB_REVIEW_TOKEN as a secured repository variable}"
  PR_NUMBER="$BITBUCKET_PR_ID"; PR_BASE="$BITBUCKET_PR_DESTINATION_BRANCH"
  PR_URL="https://api.bitbucket.org/2.0/repositories/${BITBUCKET_REPO_FULL_NAME}/pullrequests/${PR_NUMBER}"
  COMMENT_URL="${PR_URL}/comments"
  TOKEN="$BB_REVIEW_TOKEN"; BODY_FIELD=.description
else
  echo "This script runs only for pull requests in GitHub Actions or Bitbucket Pipelines."; exit 1
fi

if [ -z "${CLAUDE_CODE_OAUTH_TOKEN:-}${ANTHROPIC_API_KEY:-}${CLAUDE_CODE_USE_BEDROCK:-}" ]; then
  echo "No Claude access configured: set CLAUDE_CODE_OAUTH_TOKEN, ANTHROPIC_API_KEY or the Bedrock variables."; exit 1
fi

WORK_DIR=$(mktemp -d)
INPUT="$WORK_DIR/input.md"; CONTEXT_FILE="$WORK_DIR/context.md"
RESULT_JSON="$WORK_DIR/review.json"; REVIEW_MD="$WORK_DIR/review.md"
MAX_DIFF_BYTES=400000

# 1. Diff against the destination branch, with the PR title and description in front
#    (they hold the light-path spec for small fixes).
git fetch --no-tags origin "+refs/heads/${PR_BASE}:refs/remotes/origin/${PR_BASE}"
git diff "origin/${PR_BASE}...HEAD" > "$WORK_DIR/pr.diff"
if [ ! -s "$WORK_DIR/pr.diff" ]; then echo "Empty diff, nothing to review."; exit 0; fi

TRUNCATED=""
if [ "$(wc -c < "$WORK_DIR/pr.diff")" -gt "$MAX_DIFF_BYTES" ]; then
  head -c "$MAX_DIFF_BYTES" "$WORK_DIR/pr.diff" > "$WORK_DIR/cut" && mv "$WORK_DIR/cut" "$WORK_DIR/pr.diff"
  TRUNCATED="_Note: the diff was larger than ${MAX_DIFF_BYTES} bytes and was truncated. Consider splitting this PR._"
fi
if curl -sS --fail -H "Authorization: Bearer ${TOKEN}" "$PR_URL" > "$WORK_DIR/pr.json"; then
  { printf '# Pull request description\n\n## %s\n\n' "$(jq -r '.title // ""' "$WORK_DIR/pr.json")"
    jq -r "${BODY_FIELD} // \"\"" "$WORK_DIR/pr.json"; } > "$INPUT"
fi
{ printf '\n\n# Diff\n\n'; cat "$WORK_DIR/pr.diff"; } >> "$INPUT"

# 2. Team context, passed explicitly because project settings and CLAUDE.md are not loaded.
: > "$CONTEXT_FILE"
for f in AGENTS.md constitution.md; do
  if [ -f "$f" ]; then printf '\n\n# %s\n\n' "$f" >> "$CONTEXT_FILE"; cat "$f" >> "$CONTEXT_FILE"; fi
done

# 3. Run the review: read-only, no prompts, capped spend.
#    Bare mode ignores subscription tokens, so with one we skip project settings instead.
#    Either way, hooks and settings from the pull request never run.
if [ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ] && [ -z "${ANTHROPIC_API_KEY:-}${CLAUDE_CODE_USE_BEDROCK:-}" ]; then
  ISOLATION=(--setting-sources user)
else
  ISOLATION=(--bare)
fi
MODEL_ARGS=()
if [ -n "${CLAUDE_REVIEW_MODEL:-}" ]; then MODEL_ARGS=(--model "$CLAUDE_REVIEW_MODEL"); fi

claude "${ISOLATION[@]}" -p "$(cat ci/review-prompt.md)" \
  --append-system-prompt-file "$CONTEXT_FILE" \
  --allowedTools "Read(./**)" \
  --permission-mode dontAsk \
  --max-budget-usd "${CLAUDE_REVIEW_MAX_USD:-3}" \
  ${MODEL_ARGS[@]+"${MODEL_ARGS[@]}"} \
  --output-format json < "$INPUT" > "$RESULT_JSON"

if [ "$(jq -r '.is_error // false' "$RESULT_JSON")" = "true" ]; then
  echo "Claude returned an error: $(jq -r '.result // "unknown"' "$RESULT_JSON")"; exit 1
fi
jq -r '.result // "Claude review produced no result."' "$RESULT_JSON" > "$REVIEW_MD"
if [ -n "$TRUNCATED" ]; then printf '\n\n%s\n' "$TRUNCATED" >> "$REVIEW_MD"; fi
echo "Review cost (estimate, USD): $(jq -r '.total_cost_usd // "unknown"' "$RESULT_JSON")"

# 4. Post the review as a pull request comment.
if [ "$HOST" = github ]; then
  jq -n --rawfile body "$REVIEW_MD" '{body: $body}' > "$WORK_DIR/comment.json"
else
  jq -n --rawfile body "$REVIEW_MD" '{content: {raw: $body}}' > "$WORK_DIR/comment.json"
fi
curl -sS --fail-with-body -X POST -H "Authorization: Bearer ${TOKEN}" -H "Content-Type: application/json" \
  "$COMMENT_URL" --data @"$WORK_DIR/comment.json" > /dev/null
echo "Review posted to PR #${PR_NUMBER}."

# 5. Optionally fail the step on a blocking verdict.
if [ "${REVIEW_BLOCKS_MERGE:-false}" = "true" ] && grep -q "VERDICT: BLOCKING" "$REVIEW_MD"; then
  echo "Claude review found blocking issues."; exit 1
fi
