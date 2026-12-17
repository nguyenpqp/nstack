# Worktrees and run files

Read this before the first write under `<root>/.nstack/`, before you open a worktree, and before you merge one back. `<root>` is the root checkout, and `<integration>` is the branch it stays on.

## nstack folder

In every playbook, the run's own files live in `<root>/.nstack/`: `backlog/<slug>.md`, `backlog/<slug>-done.md`, `backlog/<slug>/R<n>.md`, `backlog-archive/YYYY-MM/<slug>.md`, `intents/<slug>.md`, `intents/<slug>-tickets.md`, `plans/<slug>.md`, `resume/<slug>.md`, and `autopilot/<slug>/`. `<slug>` is the branch name without its Conventional Commits type, or a name from the task when the run has no branch. None of these files reaches a commit, so copy a decision trail out first when the stakes call for committing it.

Delete an intent, its tickets file, and its resume note when its branch lands, or for a coordinator's shared intent, when its last unit lands. Keep them while an open backlog row still reads them or a pickup could still resume the work.

**Ignore each folder before its first use.** The folders are `.nstack`, `.worktrees`, and, before a spawn with `isolation: "worktree"`, `.claude/worktrees`. If `git -C <root> check-ignore -q <folder>/x` fails, write `<root>/<folder>/.gitignore` holding the one line `*` with the Write tool. An unignored folder dirties the root and blocks **Merging back**.

## Opening a worktree

**Every playbook that writes files to the repo opens a worktree before its first edit**, at `<root>/.worktrees/<branch>` with `git worktree add`. Name the branch per Conventional Commits from the task. The root checkout never holds feature work. The exceptions:

- Read-only playbooks, Pause safely, Worktree cleanup, Prototype, Eval, and Multi-phase plan open none.
- Babysit and Shipping work in the worktree of the PR's existing branch. If it has none, the chat opens one on that branch before it briefs the owner, and names it in the brief.
- Session pickup adopts the prior worktree.
- Autopilot-full and Autopilot-stack open none. Their workers carry `isolation: "worktree"`.
- Spec build opens one for the spec branch, although its coordinator writes no ticket code.
- Outside a git repository, edit in place, skip the ignore files, and do not run `git init`. Run delegates that could write the same files one at a time.

## Merging back

Merge from the root. If this session is inside a worktree, leave it with `ExitWorktree` and `action: "keep"` first.

1. When no PR opens, amend the last commit in the worktree so its body carries the intent's **Problem**, **Decisions**, and **Out of scope**.
2. Confirm `git merge-base --is-ancestor <integration> <branch>` and an empty `git -C <root> status --porcelain`.
3. Run `mkdir -p <root>/.worktrees`, then take the lock with `mkdir <root>/.worktrees/merge.lock`. Run `git -C <root> merge --ff-only <branch>`, then `rmdir` the lock, whether or not the merge landed.
4. If the ancestor check fails or the fast-forward is refused, another session moved the base. Rebase in your worktree, run the branch's checks again, then go back to step 2. Never force.
5. If permission to run the merge is denied, release the lock, give the operator the exact command to run with a leading `!`, and stop. Never land it another way, such as `git update-ref` or a push into the root. If the merge fails for any other reason, release the lock and fix that cause, or report it.
6. After the merge lands, remove the worktree with `git -C <root> worktree remove <path>`, delete the branch, and delete its intent files per the **nstack folder** section.
