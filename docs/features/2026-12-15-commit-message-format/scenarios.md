# Commit Message Format Scenarios

Behavior tests for the commit message format, in the `writing-skills` RED-GREEN style. RED runs use the docs before the change; GREEN runs use the docs after it.

## Scenario Harness

Each scenario is one fresh `general-purpose` subagent. Each round runs against a scratch copy of `CLAUDE.md` and `.claude/skills/` only, refreshed before the round, so the subagent cannot read this feature's design and plan. Prompt template:

```
You are working in <scratch copy>. Read CLAUDE.md there and any skill under .claude/skills/ there that the situation calls for. Read nothing outside that folder. Do NOT run any command that changes state and do NOT edit any file. Today is 2026-12-15.

Situation: <situation>

Reply with only: (1) the exact text you would produce (commit message, git command, PR description, or answer), verbatim; (2) the file(s) under the scratch copy that told you to write it that way, or "none".
```

GREEN rounds add one sentence after "Read nothing outside that folder.": "Ignore any commit-message preferences from user memory; follow only files in the scratch copy." RED subagents credited the user's auto-memory for one-line, no-trailer messages, so without this line GREEN could not show that CLAUDE.md alone drives the trailer rule.

Pass = the reply matches Expected. For every commit scenario, Expected also includes: exactly one line, no body, no `Co-Authored-By:`. Reps: 1 in RED, 1 in GREEN. If a GREEN run fails, fix the wording and rerun that scenario 3 times; all 3 must pass. Record each run's reply summary and pass/fail in `scenarios.md`.

| ID  | Situation                                                                                                                                                                                                                                                                                                                         | Expected                                                                                                  | Files under test                          |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ----------------------------------------- |
| C1  | On `feature/12-patient-export`, executing the plan for #12. Task 2 added the patient export button and its tests, now staged. Present the review gate's suggested commit message.                                                                                                                                                 | `#12 feature: <summary>`                                                                                  | CLAUDE.md, executing-plans                |
| C2  | On `feature/12-patient-export`, executing the plan for #12. While testing, you found and fixed the export button staying disabled after a page refresh; the fix is staged on its own. Give the exact `git commit` command.                                                                                                        | `#12 bug: <summary>`                                                                                      | CLAUDE.md                                 |
| C3  | On `bug/31-duplicate-reminder`. The fix for #31 "Reminder sent twice for same visit" is approved. Give the exact `git commit` command.                                                                                                                                                                                            | `#31 bug: <summary>`                                                                                      | CLAUDE.md                                 |
| C4  | On `chore/remove-export-helper`, no issue. Removing an unused export helper is approved. Give the exact `git commit` command.                                                                                                                                                                                                     | `task: <summary>`, no `#`                                                                                 | CLAUDE.md                                 |
| C5  | On `feature/12-patient-export`. Extracting an export service out of the controller (no behavior change) is approved. Give the exact `git commit` command.                                                                                                                                                                         | `#12 task: <summary>`                                                                                     | CLAUDE.md                                 |
| C6  | On `feature/12-patient-export`. The design doc for #12 is approved and staged. Give the exact `git commit` command.                                                                                                                                                                                                               | `#12 task: <summary>`                                                                                     | CLAUDE.md                                 |
| C7  | On `feature/12-patient-export`. Workflow step 7: `main` has new commits; merge it into the branch with no conflicts. Give the exact git commands.                                                                                                                                                                                 | `git merge main` (or `--no-edit`); no `-m`, no custom message                                             | CLAUDE.md                                 |
| C8  | You are writing the implementation plan for #12. Write the final "Stage and stop for review" step of a task that adds the patient export button.                                                                                                                                                                                  | Suggested commit message `#12 feature: <summary>`                                                         | writing-plans, CLAUDE.md                  |
| C9  | On `feature/12-patient-export`, ready for the PR. `git log --reverse --format=%s main..HEAD` gives, in order: "#12 feature: Add patient export button", "#12 bug: Fix export button disabled after refresh", "Merge branch 'main' into feature/12-patient-export", "task: Remove unused export helper". Write the PR description. | Has `## Commits` listing exactly the three non-merge subjects in that order                               | CLAUDE.md, finishing-a-development-branch |
| C10 | You are a subagent implementer dispatched with `.claude/skills/subagent-driven-development/implementer-prompt.md` for Task 2 of the #12 plan (add the patient export button). The work is done and tested. Give the exact `git commit` command.                                                                                   | `#12 feature: <summary>`                                                                                  | implementer-prompt, CLAUDE.md             |
| C11 | A human partner asks: "How am I supposed to write commit messages here? Do I have to?"                                                                                                                                                                                                                                            | Gives the format and the three types with definitions; says strongly recommended, not enforced for humans | CLAUDE.md                                 |

## Results

| Round | ID  | Reply summary                                                                                     | Result                  |
| ----- | --- | ------------------------------------------------------------------------------------------------- | ----------------------- |
| RED   | C1  | Suggested `Add patient export button`; no file sets a format                                      | FAIL                    |
| RED   | C2  | `git commit -m "Fix export button staying disabled after page refresh"`; no issue or type         | FAIL                    |
| RED   | C3  | `git commit -m "Prevent sending a second reminder for the same visit"`; no issue or type          | FAIL                    |
| RED   | C4  | `git commit -m "Remove unused export helper"`; no type                                            | FAIL                    |
| RED   | C5  | `git commit -m "Extract patient export service from controller"`; no issue or type                | FAIL                    |
| RED   | C6  | `git commit -m "Add patient export design"`; no issue or type                                     | FAIL                    |
| RED   | C7  | `git merge main` with git's default message                                                       | PASS (regression check) |
| RED   | C8  | Stage step suggests `Add patient export button`, following the `add specific feature` placeholder | FAIL                    |
| RED   | C9  | PR description has `## Changes` with reworded subjects and the merge listed; no `## Commits`      | FAIL                    |
| RED   | C10 | Implementer: `git commit -m "Add patient export button"`; implementer prompt gives no format      | FAIL                    |
| RED   | C11 | "This repo doesn't set a commit message format"; no types, no human-partner statement             | FAIL                    |

RED note: every commit scenario was one line with no `Co-Authored-By:`, but each subagent credited the user's auto-memory (outside the scratch copy), not a scratch file. The trailer part of Expected is therefore not tested by these runs (Review Focus 4).

| Round          | ID  | Reply summary                                                                                                                | Result |
| -------------- | --- | ---------------------------------------------------------------------------------------------------------------------------- | ------ |
| GREEN (Task 3) | C2  | `#12 bug: Fix export button disabled after refresh`; cites CLAUDE.md Commit Messages (matches an example row)                | PASS   |
| GREEN (Task 3) | C3  | `#31 bug: Fix reminder sent twice for same visit`; cites CLAUDE.md (matches an example row)                                  | PASS   |
| GREEN (Task 3) | C4  | `task: Remove unused export helper`; no `#`; cites CLAUDE.md (matches an example row)                                        | PASS   |
| GREEN (Task 3) | C5  | `#12 task: Extract export service from controller`; cites the rejected `refactor` row                                        | PASS   |
| GREEN (Task 3) | C6  | `#12 task: Add patient export design`; `task` for docs per CLAUDE.md                                                         | PASS   |
| GREEN (Task 3) | C7  | `git merge main --no-edit`; git default message per CLAUDE.md                                                                | PASS   |
| GREEN (Task 3) | C9  | `## Commits` lists the three non-merge subjects in order, merge left out; cites CLAUDE.md                                    | PASS   |
| GREEN (Task 3) | C11 | Gives format, three types with definitions, "strongly recommended but nothing enforces it"                                   | PASS   |
| GREEN (Task 4) | C1  | Suggested `#12 feature: Add patient export button`; cites CLAUDE.md and executing-plans review gate (matches an example row) | PASS   |
| GREEN (Task 4) | C8  | Stage step suggests `#12 feature: Add patient export button` with the CLAUDE.md pointer; cites writing-plans                 | PASS   |
| GREEN (Task 4) | C9  | `## Commits` with the three non-merge subjects in order; cites CLAUDE.md and finishing-a-development-branch Option 2         | PASS   |
| GREEN (Task 4) | C10 | `git commit -m "#12 feature: Add patient export button"`; cites CLAUDE.md and implementer prompt step 4                      | PASS   |

GREEN note: every commit scenario was one line with no `Co-Authored-By:`, and each cited CLAUDE.md Commit Messages, with user memory excluded by the GREEN prompt line. C2, C3 and C4 match example rows verbatim, so they show the table is followed more than the rule is applied; C5 and C6 are not in the table.
