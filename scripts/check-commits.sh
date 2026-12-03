#!/usr/bin/env bash
# Checks the commits between two refs against the commit rules in CLAUDE.md:
# a Conventional Commits subject with a lowercase type (`fix: …`,
# `feat(api): …`) and no AI attribution trailer or footer.
# Usage: scripts/check-commits.sh <base> <head>   (merge commits are skipped)
set -euo pipefail

base=${1:?base ref}
head=${2:?head ref}
subject_re='^[a-z]+(\([a-z0-9._/-]+\))?!?: [^ ]'
failed=0

for sha in $(git rev-list --no-merges "$base..$head"); do
  subject=$(git log -1 --format=%s "$sha")
  body=$(git log -1 --format=%b "$sha")
  if ! [[ $subject =~ $subject_re ]]; then
    echo "::error::$sha: subject isn't a Conventional Commit with a lowercase type: $subject"
    failed=1
  fi
  if grep -qiE '^co-authored-by:.*(claude|anthropic)|generated with.*claude code' <<<"$body"; then
    echo "::error::$sha: AI attribution in the message (CLAUDE.md forbids it): $subject"
    failed=1
  fi
done

if [[ $failed == 0 ]]; then
  echo "All commits in $base..$head follow the rules."
fi
exit $failed
