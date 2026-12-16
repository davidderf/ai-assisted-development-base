#!/usr/bin/env bash
# Usage: status-for-event.sh (reads the event from environment variables)
# Decides which issue status a GitHub event calls for. Prints "<issue><TAB><status>",
# or nothing when the event changes no status. Always exits 0.
# Environment: EVENT_NAME, EVENT_ACTION, REF_TYPE, BRANCH, IS_DRAFT, IS_MERGED,
# BASE_BRANCH, DEFAULT_BRANCH. BRANCH comes from whoever pushed it: it is only matched
# against a pattern, never run.
set -u

[[ ${BRANCH:-} =~ ^(feature|bug|hotfix|spike|chore)/([0-9]+)- ]] || exit 0
issue=${BASH_REMATCH[2]}

status=""
case "${EVENT_NAME:-}:${EVENT_ACTION:-}" in
  create:*)
    [ "${REF_TYPE:-}" = branch ] && status="In progress"
    ;;
  pull_request:opened | pull_request:ready_for_review)
    [ "${IS_DRAFT:-}" != true ] && [ "${BASE_BRANCH:-}" = "${DEFAULT_BRANCH:-}" ] && status="In review"
    ;;
  pull_request:closed)
    [ "${IS_MERGED:-}" = true ] && [ "${BASE_BRANCH:-}" = "${DEFAULT_BRANCH:-}" ] && status="Done"
    ;;
esac

[ -n "$status" ] && printf '%s\t%s\n' "$issue" "$status"
exit 0
