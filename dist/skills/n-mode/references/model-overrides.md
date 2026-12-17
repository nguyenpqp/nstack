# Model overrides

Two additions to `model-table.md`: who fixes a bug that review found, and what a `/setup-nstack` rule changes. "The table" below is the one in that file.

## Fix of a bug that review found

Take the fix from the tier the code ran on. A Sonnet value reads the code playbook's line, and an Opus value reads `hard tasks`. A fix climbs at most two steps and stops at `opus xhigh`. A bug that survives the second fix goes to **Attack the Premise** and then to the user, never to a third fix. A failure that no review found, such as a red **Verify** or a failing test, stays on the code's tier, and a fix that fails this way stays on its fix's row.

| Code tier | First fix | Second fix |
|---|---|---|
| Mechanical edit | `sonnet high` | `opus medium` |
| Implementation | `opus medium` | `opus high` |
| Moderate | `opus high` | `opus xhigh` |
| Hard | `opus xhigh` | `opus xhigh` |
| Hardest | `opus xhigh` | `opus xhigh` |

## Budgets and role lines

These pairs hold at the `large` budget, which also applies when no rule file exists. The code playbook's line is `feature, refactoring`, `bug-fix`, `perf-issue`, or `hillclimb`. Another budget moves every effort in the table by the steps it moves the role lines. A row replaces the default that a routed skill names for the same role. A role line replaces the model in every row of its role, and a role with no line keeps the row's value. A role line whose effort differs from what the rule's budget gives its default was set by hand, and its effort replaces the effort in those rows too. The budget's result here is the one after setup moves an effort the account lacks to a detected one, so a line setup moved is not set by hand. A rule whose `# budget` line names one effort, as in `large (xhigh)`, predates budgets that move efforts, so none of its role lines counts as set by hand. A `deep review` line that names a model other than `fable` raises the effort of each `deep review` row one step, since `fable high` does the work of `opus xhigh`. The default line is `deep review: fable high`, so `deep review: opus high` runs a `fable high` row on `opus xhigh` and a `fable medium` row on `opus high`. An effort set by hand, such as `deep review: opus max`, still wins. Never raise or lower an effort the table and the role lines give.
