#!/usr/bin/env bash
# Print BASE=<commit>, the published data that the checked-out change builds
# on, for $GITHUB_ENV. The workflow passes EVENT, MERGE_GROUP_BASE and
# PUSH_BEFORE.
set -euo pipefail

case "$EVENT" in
  pull_request)
    # The merge commit of the pull request; its first parent is the base
    # branch it was merged with.
    base=$(git rev-parse --verify HEAD^1)
    ;;
  merge_group)
    base=$MERGE_GROUP_BASE
    ;;
  push)
    base=$PUSH_BEFORE
    if [ "$base" = "${base//[^0]/}" ]; then
      # The push created the branch: there is no published data before it.
      base=
    fi
    ;;
  *)
    echo "::error::no baseline for the $EVENT event" >&2
    exit 1
    ;;
esac

if [ -n "$base" ]; then
  git rev-parse --verify --quiet "$base^{commit}" > /dev/null || {
    echo "::error::the baseline $base is not in the fetched history" >&2
    exit 1
  }
fi
echo "BASE=$base"
