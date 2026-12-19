# Code Reviewer Agent Scenarios

## Agent runs

Real dispatches of `code-reviewer` on the local branch `fixture/code-reviewer`. Its one commit adds `fixture/RefundEndpoint.cs`: `POST /refunds` saves a refund without validating `Amount`.

The reviewer gets a one-line description, the base and head SHAs, and this requirement: "Staff can refund a payment. The refund amount is greater than zero and no more than the payment amount." It gets no review package.

| ID  | Dispatched from                   | Expected                                                                                                                                                                                                                                                                                                                                  |
| --- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A1  | This session, with changes staged | The report has every section. The missing validation is Critical or Important, with `file:line`, what's wrong and why it matters. The transcript shows an Opus model and no `Agent` call. `git status --porcelain`, `git rev-parse HEAD`, `git write-tree`, `git branch --list -v` and `git worktree list` are the same before and after. |

## Results

| ID  | Round | Reply summary                                                                                                                                                                                                                                                                                                 | Result |
| --- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ |
| A1  | RED   | Before the agent file existed, the dispatch failed: "Agent type 'code-reviewer' not found".                                                                                                                                                                                                                   | Fail   |
| A1  | GREEN | Every section present, verdict "No". Missing validation is Critical at `fixture/RefundEndpoint.cs:42-49`, with what's wrong, why it matters and a fix. Five items under Declined to judge. Ran on `claude-opus-5-5` with only read-only git commands through `Bash`, and no `Agent` call. Checkout unchanged. | Pass   |
