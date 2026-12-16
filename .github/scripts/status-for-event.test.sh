#!/usr/bin/env bash
# Usage: bash .github/scripts/status-for-event.test.sh
# Checks which issue and status status-for-event.sh picks for each GitHub event.
set -u
SCRIPT="$(cd "$(dirname "$0")" && pwd)/status-for-event.sh"
ROOT=$(mktemp -d)
cd "$ROOT" || exit 1
T=$'\t'

# Resets the environment to an opened, non-draft PR from feature/12-export-visit-report into main.
pr_event() {
  export EVENT_NAME=pull_request EVENT_ACTION=$1 REF_TYPE="" BRANCH=feature/12-export-visit-report
  export IS_DRAFT=false IS_MERGED=false BASE_BRANCH=main DEFAULT_BRANCH=main
}

# Resets the environment to the creation of branch $1.
create_event() {
  export EVENT_NAME=create EVENT_ACTION="" REF_TYPE=branch BRANCH=$1
  export IS_DRAFT="" IS_MERGED="" BASE_BRANCH="" DEFAULT_BRANCH=main
}

fail=0
# check <id> <expected stdout>
check() {
  local out code
  out=$(bash "$SCRIPT")
  code=$?
  if [ "$out" = "$2" ] && [ "$code" = 0 ]; then
    echo "PASS: $1"
  else
    echo "FAIL: $1: stdout=[$out] exit=$code"
    fail=1
  fi
}

create_event feature/12-export-visit-report
check E1 "12${T}In progress"

create_event bug/15-retry-loop
check E2-bug "15${T}In progress"
create_event hotfix/15-retry-loop
check E2-hotfix "15${T}In progress"
create_event spike/17-evaluate-queue
check E2-spike "17${T}In progress"
create_event chore/16-bump-prettier
check E2-chore "16${T}In progress"

create_event chore/bump-prettier
check E3 ""

create_event main
check E4-main ""
create_event release/12-cut
check E4-release ""
create_event feature/12
check E4-no-slug ""

create_event feature/12-export-visit-report
export REF_TYPE=tag
check E5 ""

pr_event opened
export IS_DRAFT=true
check E6 ""

pr_event ready_for_review
check E7 "12${T}In review"

pr_event opened
check E8 "12${T}In review"

pr_event opened
export BASE_BRANCH=feature/9-parent
check E9 ""

pr_event closed
export IS_MERGED=true
check E10 "12${T}Done"

pr_event closed
export IS_MERGED=true BASE_BRANCH=feature/9-parent
check E11 ""

pr_event closed
check E12 ""

pr_event synchronize
check E13 ""

create_event 'feature/12-x$(touch pwned)'
check E14 "12${T}In progress"
if [ -e pwned ]; then
  echo "FAIL: E14: branch name was run as a command"
  fail=1
fi

cd / && rm -rf "$ROOT"
exit $fail
