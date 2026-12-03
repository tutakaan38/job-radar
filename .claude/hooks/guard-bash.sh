#!/usr/bin/env bash
# PreToolUse hook for Bash (see .claude/settings.json). Turns two rules from
# CLAUDE.md into checks that don't depend on the model remembering them:
#
# 1. No AI attribution: a `git commit` or `gh pr` command whose text carries
#    an AI co-author trailer or a "generated with" footer is blocked (exit 2;
#    the reason goes back to Claude, which retries without it).
# 2. A person merges: `gh pr merge` always asks the person, in every
#    permission mode, since merging to master deploys to production.
#
# The hook reads the tool call as JSON on stdin. It only inspects the
# command text, so it needs no jq.
set -uo pipefail

input=$(cat)

if grep -qE '"command":"[^"]*(git commit|gh pr (create|edit|comment))' <<<"$input" &&
   grep -qiE 'co-authored-by:[^"]*(claude|anthropic)|generated with[^"]*claude code' <<<"$input"; then
  echo "Blocked: AI attribution in a commit or PR message. CLAUDE.md forbids the co-author trailer and the 'generated with' footer; remove them and retry." >&2
  exit 2
fi

if grep -qE '"command":"[^"]*gh pr merge' <<<"$input"; then
  cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Merging to master deploys to production: a person confirms every merge (CLAUDE.md)."}}
JSON
  exit 0
fi

exit 0
