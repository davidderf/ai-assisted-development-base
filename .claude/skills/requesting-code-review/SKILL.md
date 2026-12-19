---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

# Requesting Code Review

Dispatch a code reviewer subagent to catch issues before they cascade. The reviewer gets precisely crafted context for evaluation — never your session's history.

**Core principle:** Review early, review often.

## When to Request Review

**Mandatory:**

- After completing major feature
- Before merge to main

**Optional but valuable:**

- When stuck (fresh perspective)
- Before refactoring (baseline check)
- After fixing complex bug

**Executing a plan?** executing-plans does not review the branch; this skill is the project workflow's Correctness Review (CLAUDE.md), run once after the last task. Don't add a review of your own after each task: your human partner reviews each task's staged changes.

## How to Request

**1. Get the range** — the whole branch, never `HEAD~1`:

```bash
BASE_SHA=$(git merge-base main HEAD)
HEAD_SHA=$(git rev-parse HEAD)
```

If the work came from a plan, also build the review package:
`bash ../subagent-driven-development/scripts/review-package PLAN_FILE BASE_SHA HEAD_SHA`
by its absolute path, from the working tree. Give the reviewer the path it
prints so it reads one file instead of re-deriving the diff.

**2. Dispatch the `code-reviewer` agent:**

Dispatch the `code-reviewer` agent without naming a model: the agent sets
its own, and a model named in the dispatch overrides it. The agent already
has its review instructions, so the prompt holds only this context:

- Always:
  - Description: a brief summary of what you built
  - Plan or requirements: what it should do
  - Base and head SHAs
- With a plan, also:
  - Review package path
  - Design and plan paths
  - The plan's Review Focus section, verbatim
  - The ledger's `Ruling:` lines, so it can weigh decisions already made

If your harness can't load agents from `.claude/agents/`, dispatch a
general-purpose subagent on the most capable available model instead, naming
the model. Its prompt is the body of `.claude/agents/code-reviewer.md`
followed by the context above.

Do not replace the dispatch with your own read of the diff.

**3. Re-grade, then present to your human partner:**

The reviewer's severity labels are advice. Re-grade each finding by
effect: what a reasonable person using this software gets if it ships,
not whether the spec names the input that triggers it. Every item on the
reviewer's "Declined to judge" list gets a grade too. Present the findings
to your human partner, most severe first, each with your grade and a
recommendation: fix now, or file an issue (a Bug if it shows unexpected
behavior, otherwise tech debt). They decide.

**4. Act on their decisions:**

- Each fix is verified by TDD: write the test that reproduces the
  finding, watch it fail, make it pass, then run the whole suite. A fix
  without a test that failed first is not verified.
- Stage the fixes and stop for review before commit, like any change.
- File every deferred finding as a GitHub issue and list the links:
  unexpected behavior as a Bug with the `writing-bug-issues` skill,
  everything else (design or code quality, missing tests, refactoring) as
  a Task with the `tech debt` label with the `writing-task-issues` skill.
- Push back if the reviewer is wrong (with reasoning).
- No second review pass unless your human partner asks for one: the
  failing-then-passing tests answer "addressed", the green suite answers
  "broke nothing".

## Common Rationalizations

| Excuse                                                                 | Reality                                                                                                                                                                                                                               |
| ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "I'll just review the diff myself instead of dispatching a reviewer"   | You're the coordinator — reviewing the diff inline burns the context window you need to keep driving the work. Dispatch a reviewer subagent: the diff and the evaluation live in its context, and only the findings come back to you. |
| "The reviewer needs my whole session history to understand the change" | Hand it precisely crafted context, never your session's history. That keeps the reviewer on the work product, not your thought process.                                                                                               |
| "The reviewer said Minor, so it's Minor"                               | The label graded the spec's silence. Grade what the person gets.                                                                                                                                                                      |
| "The fix is obvious, no need for a failing test first"                 | The failing test is the only proof the finding was real and is now gone.                                                                                                                                                              |
| "I'll fix the minors too while I'm in there"                           | Every fix is your human partner's call. Present it; they decide fix or issue.                                                                                                                                                         |

## Red Flags

**Never:**

- Skip review because "it's simple"
- Ignore Critical issues
- Proceed with unfixed Important issues your human partner hasn't deferred to an issue
- Argue with valid technical feedback

**If reviewer wrong:**

- Push back with technical reasoning
- Show code/tests that prove it works
- Request clarification
