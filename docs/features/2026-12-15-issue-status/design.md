# Issue Status Design

**Issue:** #10 "The AI workflow moves each issue to In Progress, In Review and Done as work advances"
**Branch:** `feature/10-issue-status-workflow`

## Intent

Developers move each GitHub issue's built-in Status by hand today. The agent should set it at the workflow points where it changes, so the issue list shows where each piece of work stands without anyone remembering to update it.

## Goals

- **In progress** when the agent creates a branch with an issue number: `feature/`, `bug/`, `hotfix/`, `spike/`, and `chore/` branches that have one. A `chore/` branch with no issue changes no status.
- **In review** when the agent creates the pull request for that branch.
- **Done** when the pull request merges. Every PR for a branch with an issue has `Closes #<issue>` in its description, so GitHub closes the issue and sets Done. If the agent is still monitoring the PR when it merges, it checks the status and sets Done only if GitHub has not.
- The agent changes the status without asking first and reports it in one line (e.g., `Set #12 to In progress`).
- If a change fails, the agent tells the human partner what failed, how to fix it, and the manual step, then continues the workflow.

## Non-goals

- Draft, Backlog, Todo, Not planned and Duplicate transitions.
- Status changes when a PR closes without merging or work is abandoned.
- GitHub Project board fields.
- Status changes for work done outside the agent workflow.
- Checking for Done after the agent has stopped monitoring the PR (e.g., at the start of a later session).
- Option 1 of the finishing-a-development-branch skill (merge locally, no PR). The CLAUDE.md workflows always end in a pull request, so a local merge is work outside the agent workflow, and its issue status is set by hand. (Designer's call.)

## Anti-goals

- A failed status change that blocks or stops the workflow.
- Status IDs written into CLAUDE.md or the script: this kit is a template, and each copy of the repository has its own IDs.
- The rule stated in several places that drift apart.

## Constraints

- GitHub's issue Status is set through the GraphQL mutation `setIssueStatus(input: {issueId, statusId})`. Status IDs come from `repository.planningStatuses`, and the issue's node ID from `repository.issue(number:)`. The `repo` scope is enough (verified by setting #10 to In progress).
- `setIssueStatus` closes or reopens the issue when the status calls for it (per its GraphQL schema description), so setting Done on an open issue also closes it. The script needs no separate `gh issue close`.
- The status names in GitHub are `In progress`, `In review` and `Done`, with only the first word capitalized.
- Scripts run in bash (Git Bash on Windows), per the README requirements.

## Approaches

- **A. A new Issue Status section in CLAUDE.md plus a small script (chosen).** One script does the lookups and the mutation. Branch Naming, the PR steps, the finishing skill and the four skills that create branches each point to the section. The agent runs one command each time, and the GraphQL lives in one tested place.
- **B. The same section with the GraphQL written out inline.** No script, but the agent copies about 3 multi-line `gh api graphql` commands each time, which is longer and easier to get wrong.
- **C. The rules copied into each skill.** This repeats the drift problem #5 ruled out.

The human partner chose A.

## Design

### Script: `.claude/scripts/set-issue-status.sh <issue-number> "<status name>"`

- Lives in `.claude/scripts/`, next to the other agent tooling. Claude Code does not reserve that folder name, and it is committed (only `.claude/settings.local.json` is git-ignored). The human partner chose this location.
- Runs against the repository of the current directory (`gh api graphql -F owner='{owner}' -F name='{repo}'`).
- Looks up the issue's node ID, its current status, and the repository's planning statuses in one query, and matches the status by name, ignoring case.
- If the issue already has that status, prints `#<n> is already <status>` and exits 0 without changing anything. That covers the Done check: the agent runs the script and does not need a separate read.
- Otherwise it calls `setIssueStatus` and prints `Set #<n> to <status>`, using GitHub's spelling of the status name.
- On failure it prints one readable error to stderr and exits non-zero. The cases are: a missing or non-numeric issue number, a missing status name, a status name the repository doesn't have (list the names it does have), an issue that doesn't exist, and a `gh` or API error (pass GitHub's message through).

### CLAUDE.md

- **New Issue Status section** (after Commit Messages), the single source of the rule:
  - when each status is set (the Goals above), and the command to set it;
  - set it without asking, and report the script's one line;
  - on failure: report what failed, the fix (e.g., `gh auth login`, or `gh auth refresh -s repo` for a missing scope), and the manual step (open the issue and set Status in the sidebar), then continue the workflow;
  - every PR description for a branch with an issue has `Closes #<issue>`;
  - Done: if still monitoring when the PR merges, run the script with `Done`.
- **Branch Naming:** after creating a branch with an issue number, set the issue to In progress (see Issue Status).
- **New Feature step 9 and Bug Fixes step 5:** the PR description has `Closes #<issue>`, and after creating the PR, set the issue to In review (see Issue Status). After the PR merges while monitoring, set Done.

### finishing-a-development-branch skill, Option 2

- The PR description has `Closes #<issue>` when the branch has an issue, and after creating the PR, set the issue to In review (see CLAUDE.md Issue Status), next to the existing `## Commits` paragraph.

### Skills that create the work branch

- `brainstorming`, `executing-plans`, `subagent-driven-development` and `using-git-worktrees` each get a one-line pointer where they create the branch: after creating a branch with an issue number, set the issue to In progress (see CLAUDE.md Issue Status). The rule itself stays only in CLAUDE.md. The human partner chose pointers in all four skills over relying on CLAUDE.md alone.

### README.md

- The Project conventions line adds that the agent keeps issue Status current (see Issue Status in CLAUDE.md).

### This branch

- #10 is already In progress. This branch's PR has `Closes #10` and sets #10 to In review.

## Left to the builder

- Exact wording and placement of the CLAUDE.md, skill and README edits, matching each file's style.
- How the script is tested (e.g., a bash test that puts a fake `gh` on `PATH`), and how much pressure-scenario testing the changed skills need under the `writing-skills` process. Decide this in the plan.
