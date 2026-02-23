#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# branch-pilot — Session Start Branch Status
# Detects current branch, determines workflow phase, and shows status.
# Non-blocking (informational only).
#
# Exit code: always 0 (never blocks)
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

# Only run inside a git repository
if ! git rev-parse --is-inside-work-tree &>/dev/null; then
  exit 0
fi

BRANCH=$(git branch --show-current 2>/dev/null || echo "")

# Skip if no branch (detached HEAD) or on main/master
if [ -z "$BRANCH" ] || [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
  exit 0
fi

# ─────────────────────────────────────────────────────────────────────────────
# Gather state
# ─────────────────────────────────────────────────────────────────────────────
# Commits ahead of main
BASE_BRANCH="main"
if ! git rev-parse --verify "$BASE_BRANCH" &>/dev/null; then
  BASE_BRANCH="master"
  if ! git rev-parse --verify "$BASE_BRANCH" &>/dev/null; then
    exit 0
  fi
fi

AHEAD=$(git rev-list --count "${BASE_BRANCH}..HEAD" 2>/dev/null || echo 0)
CHANGED=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
UNPUSHED=$(git rev-list --count "@{upstream}..HEAD" 2>/dev/null || echo 0)

# ─────────────────────────────────────────────────────────────────────────────
# Determine phase
# ─────────────────────────────────────────────────────────────────────────────
PHASE="develop"

if [ "$AHEAD" -eq 0 ] && [ "$CHANGED" -eq 0 ]; then
  PHASE="plan"
elif [ "$CHANGED" -eq 0 ] && [ "$UNPUSHED" -gt 0 ]; then
  PHASE="ship"
elif [ "$CHANGED" -eq 0 ] && [ "$UNPUSHED" -eq 0 ] && [ "$AHEAD" -gt 0 ]; then
  # Check CI status if gh is available
  if command -v gh &>/dev/null; then
    CI_STATUS=$(gh run list --branch "$BRANCH" --limit 1 --json status,conclusion -q '.[0].status' 2>/dev/null || echo "")
    CI_CONCLUSION=$(gh run list --branch "$BRANCH" --limit 1 --json status,conclusion -q '.[0].conclusion' 2>/dev/null || echo "")

    if [ "$CI_STATUS" = "in_progress" ] || [ "$CI_STATUS" = "queued" ]; then
      PHASE="monitor"
    elif [ "$CI_STATUS" = "completed" ] && [ "$CI_CONCLUSION" = "success" ]; then
      PHASE="done"
    elif [ "$CI_STATUS" = "completed" ] && [ "$CI_CONCLUSION" = "failure" ]; then
      PHASE="develop"  # CI failed, back to fixing
    fi
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Build status line
# ─────────────────────────────────────────────────────────────────────────────
STATUS_PARTS="Branch: ${BRANCH} | Phase: ${PHASE}"

if [ "$AHEAD" -gt 0 ]; then
  STATUS_PARTS="${STATUS_PARTS} | ${AHEAD} commits ahead"
fi

if [ "$CHANGED" -gt 0 ]; then
  STATUS_PARTS="${STATUS_PARTS} | ${CHANGED} changed files"
fi

if [ "$UNPUSHED" -gt 0 ]; then
  STATUS_PARTS="${STATUS_PARTS} | ${UNPUSHED} unpushed"
fi

# Phase-specific suggestion
case "$PHASE" in
  plan)
    SUGGESTION="Start planning your implementation."
    ;;
  develop)
    SUGGESTION="Use /ship when ready to deploy."
    ;;
  ship)
    SUGGESTION="Ready to ship! Run /ship to typecheck, build, push, and deploy."
    ;;
  monitor)
    SUGGESTION="CI is running. Use /watch for live monitoring."
    ;;
  done)
    SUGGESTION="CI passed. Create a PR with: gh pr create"
    ;;
  *)
    SUGGESTION="Use /phase for detailed status."
    ;;
esac

cat <<EOF
{
  "additionalContext": "Branch Pilot — ${STATUS_PARTS}\n${SUGGESTION}"
}
EOF

exit 0
