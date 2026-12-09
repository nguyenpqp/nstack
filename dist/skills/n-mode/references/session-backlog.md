# Session backlog

The chat that runs n-mode owns the backlog. Delegates never write it.

## Where it lives

Each run keeps its own backlog in `<root>/.nstack/backlog/`, where `<root>` is the root checkout, under the run's `<slug>`, the same one its intent and plan use. A run with no branch names the slug from its opening request. `<slug>.md` holds the open rows. Done rows move to `<slug>-done.md` beside it, so the file read each turn stays small, and **Clean up** moves old done rows to `backlog-archive/`. Before the first write, apply the **nstack folder** section of `worktree.md`, so no backlog file reaches a commit. A run's backlog spans every branch of that run.

Several chats can run n-mode on one root checkout at once, so each backlog file has one writer, the chat of its run, per **Separate Before Serializing Shared State**. Another run's files are read-only to you: read them for the checks below, and never write, tick, or start their rows. Create `<slug>.md` only when no file of that name exists, since an existing one belongs to another run unless this run is picking it up.

## Each turn

At the start of each turn while a row is open, list the open title lines with `grep -n '^- \[ \]'` on this run's `<slug>.md` and read in full only the rows the turn touches. A new message then goes into it before any other work. When a new run starts and other files in `backlog/` hold open rows, name them by file in its first reply and leave them alone, since their run may still be live. Only Session pickup adopts another run's backlog: it counts that file's open rows as open work and keeps writing that file. The resume note of Pause safely names this run's backlog file.

A `backlog.md` and `backlog-done.md` directly in `.nstack/`, left from the single-file layout, may hold rows of several runs. Read them in every check below as another run's files, name their open rows like those of `backlog/`, and start none of them. When the user asks to split them, the message makes no row and skips the check. Move each row into the files of the run the user names for it, in the old order and keeping its number, which no other row of the old files shares. Write another run's file only when it does not exist yet. Otherwise its live chat may be writing it, so leave those rows for that chat to move and say so. Delete each old file once it is empty.

## A row

```
- [ ] R3 Export order CSV (in progress, feat/export-csv) · added 2026-11-01
  - Ask: "also export the orders table as CSV"
  - Touches: src/orders/OrdersTable.tsx, src/lib/format.ts
  - Work: an Export button on OrdersTable downloads the filtered rows as UTF-8 CSV with a BOM, reusing the table's formatters.
  - Done when: on /orders in the dev server, Export downloads a file whose rows match the table.
- [ ] R6 Settle the other export formats (queued, after R3, discuss) · added 2026-11-02
  - Ask: "once CSV is done, let's talk through the other export formats"
  - Touches: .nstack/intents/orders-export.md
  - Work: decide which formats come next and whether they share the CSV code path.
  - Done when: the user's answers are in the intent or split into new rows.
```

- The title line carries what a grep needs: the ID, the state (queued, in progress, or done), any tags, the branch once there is one, and after the parentheses, `· added <YYYY-MM-DD>` with the local date the row was written, since `.nstack/` has no git history. Tags stay inside the parentheses, so a date never reads as one. Number rows past the highest number in this run's two files and its files in `backlog-archive/`, and never reuse one. IDs count per run, so name another run's row by its file and ID, such as `export-csv.md` R2. A confirmed row has a todo with the same ID.
- **Ask** quotes the user. **Touches** lists what the work will change, one path, glob, or module each, so an overlap is a grep. **Work** says concretely what will change and how, not the ask restated, and **Done when** names the check that proves it. Fill **Touches** during the check and the rest when the row is confirmed. Rewrite them when the work changes course.
- Past about three lines, **Work** keeps a one-line summary and points at the row's intent file, or else `<root>/.nstack/backlog/<slug>/R<n>.md`.
- Tick `[x]` only with an **Evidence** line: a commit SHA, a verify result, or a PR link. A dropped row is ticked and done too, with `dropped: <reason>` as its **Evidence**, its todo closes, and the reply says so. Then set its title line's state to done, keeping its branch, append ` · closed <YYYY-MM-DD>`, and move the row to `<slug>-done.md` with only its title line, **Ask**, and **Evidence**. Delete its `backlog/<slug>/R<n>.md` if it has one, since the moved row no longer points at it. Undoing a drop makes a new row that quotes the archived **Ask**.

## Order and tags

The file order is the queue, and a new row goes below the other open rows. A row of this run can start when it is queued, no tag holds it, and its **Touches** share no path with a row in progress in any run's file or with any branch in flight. At the end of every turn and whenever a row closes, start each such row in file order, on its own branch, worktree, and delegate, alongside the work already running, so no free row sits idle. A started row follows its matched playbook, with the row as its answer sheet. A row in progress keeps going unless the user says to stop it, and a stopped row goes back to queued with its branch. When a row starts, rerun the backlog and in-flight parts of the check, since the code may have moved, and raise any new conflict before you brief its delegate.

Tags combine, and each one holds the row:

- `draft`: not checked yet. It never outlives the turn.
- `waiting: <question>`: waits on the user. Meanwhile prepare it read-only: find the code and sketch the plan for each answer, so it starts the moment they reply. Write no code for it until then.
- `after R<n>`: waits for R<n> to close. When you close a row, grep the open rows for `after R<n>`, drop the tag, and move those rows to the top of the queue, since "after R3" means right after it.
- `after <branch>`: waits for a branch that has no row in this run's file, named in full: the opening request's branch, since that request has no row, or another run's branch. When the opening request's branch lands, treat it as a closed row: grep the open rows for the tag, drop it, and move those rows to the top of the queue. Another run never edits your file, so at the start of each turn check each other run's branch your rows wait for yourself. It has landed when `git -C <root> merge-base --is-ancestor <branch> <integration>` passes. Once it lands or the row on it in that run's files is done, drop the tag and move those rows to the top of the queue.
- `later`: waits until the user calls it. The run's final reply asks about each one.
- `discuss`: the work is a conversation, not code. **Work** lists the decisions to settle, and **Done when** is the answers recorded in the intent or split into new rows. When it comes up, run its Interview round with the user, even under a full-autonomy grant, since they asked to talk it through.

## What makes a row

Only a message the user types after the run's opening request, and only one that asks for a change or gives feedback. A message that only asks a question makes no row, even when it voices an opinion. It gets a plan and a wait per **Confirm anything but a direct request** in `SKILL.md`, and the user's yes makes the row. Work you find yourself never becomes a row: put it in the todo list, the reply, and any Pause safely resume note. A row from any message but a direct request waits for the user's OK, per that rule. A row from a direct request waits only for a question about their own words or a risk to work they already have, which only they can settle, so **Never Block on the Human** does not skip it. You confirm every other such row yourself.

- A message that changes the work of a row still queued, with no branch or delegate on it, updates that row instead: add the quote to its **Ask**, tag it `draft`, and check it again. It keeps its number, place, todo, and file.
- A message that changes the work of a row in progress, or asks for other work, makes its own row.
- A message that only reorders, holds, frees, or drops rows, such as "do R5 first", "leave R4 for later", or "drop R2", makes no row and skips the check. Move, tag, or drop those rows at once and show the change at the end of the reply, so the user can undo it. Ask only when it names no row clearly.
- A message that asks to clean up the backlog makes no row and skips the check. Follow **Clean up**.

## Check, then confirm

Right after the turn's grep, write each new ask as a row tagged `draft`, plus any tag the message implies, such as `after R3`, with its **Ask**. Work in flight keeps going.

1. **Check it.** Find where the work lands and fill **Touches**. Search the code yourself for a narrow ask, and send a broad one to one `nstack:n-agent` told not to edit, on the Explore and search row, that returns only the files and the finding (the **principle-guard-the-context-window** skill). Then check it against:
   - the open rows: grep the **Touches** lines of every `<root>/.nstack/backlog/*.md`, and of a leftover `backlog.md`, for each path, and read only the rows that match;
   - the archive: grep `backlog/*-done.md`, a leftover `backlog-done.md`, and `backlog-archive/` for the ask's key terms, since a dropped ask asked again meets a decision already made;
   - the intent: its **Outcome**, **Out of scope**, and the user's **Decisions**;
   - work in flight: `git diff --stat` against its base of every branch that `git -C <root> worktree list` shows checked out, for the same paths. That covers this run's rows and opening request and every other run's;
   - shipped work: `git log --oneline -5 --` on each path, to see whether the ask undoes a recent commit.

   Pair each risk with the handling you recommend. A path shared with this run's row in progress becomes `after R<n>`. One shared with another run's row in progress, or with any branch in flight that has no row in this run's file, becomes `after <branch>`. Either way, the two never meet in a merge. A clash with a queued row of this run asks which one wins and updates the loser in place. A clash with another run's queued row holds neither: name it among the risks. Whichever starts first takes the path, and the other meets it in progress when its own start reruns this check. A wide ask splits into rows.
2. **Decide whether it needs the user.** It does when the message was not a direct request, per **Confirm anything but a direct request** in `SKILL.md`, when its words leave open a product or preference call that would change the **Work**, or when step 1 found a high risk: it undoes shipped work, overrides a decision the user made, clashes with another row so one must win, or hits the Always-pause list in **Autonomy** in `SKILL.md`. Under a full-autonomy grant, an open call the grant covers, and the wait on a message that was not a direct request, get your default, reported in the reply, and only the high risks wait.
3. **When it does not, confirm it yourself.** Restate the row in the reply with its **Touches**, **Work**, **Done when**, tags, place in the queue, and each risk with its handling, or none. Drop `draft`, add or update its todo, and go on. A correction from the user later updates the row in place.
4. **When it does, ask without stalling.** Swap `draft` for `waiting: <question>`. First hand every row that can start to a background delegate, since `AskUserQuestion` holds this chat until the user answers while delegates keep working. Then ask per the Interview playbook (`../playbooks/interview.md`): the facts, the row as you would write it with the decisions you made yourself, the risk and its handling, and your recommended answer first. Every waiting row of the turn shares that call, one question per row and up to four, with more in a second call. On the answer, fill the row, drop `waiting`, and add its todo. A correction loops back to step 1.

## Sort each row against the intent

When the run keeps no intent file, sort against the design its reply stated.

- An ask inside the intent's **Outcome** folds into the current run, and every later delegate brief carries it.
- A confirmed ask that contradicts the design amends the intent in the next commit, stops the delegate on the affected step, and hands that step to a fresh delegate with consolidated scope per **Subagents** in `SKILL.md`.
- A confirmed row that extends what the intent records, such as a **Decisions** line it widens, amends that line in the row's own commit, so the intent never trails the code.
- An ask outside the **Outcome** is its own unit. A row whose **Work** fits in about three lines stands in for its intent and starts as soon as it can. A larger row gets its own Interview round and intent when it comes up, with the row as its answer sheet, asking only what the row leaves open, and those questions share the turn's one `AskUserQuestion` call.

## Show it

End a reply with the title lines of the rows that changed this turn, plus every row tagged `waiting`, so an unanswered question never drops out of sight. Skip the block when it would be empty. When the user asks for progress and in the run's final reply, list every title line from this run's two files, plus a count of its rows in `backlog-archive/`. List archived rows only when the user asks for history.

## Clean up

Only when the user asks. Clean this run's `<slug>-done.md`, plus any other run's done file the user names, since a live run may be writing its own. Move each row closed before the current month, or before the cutoff the user names, to `<root>/.nstack/backlog-archive/YYYY-MM/<slug>.md` for its closed month and its run's slug, whole and in order. Append to an archive file that already exists, and take rows out of the done file only after the append, so a stop midway leaves a duplicate and never a lost row. A row already in its archive file only comes out of the done file, so a rerun does not archive it twice. Never delete a row's last copy: numbering and the archive grep both read these files. A row with no `closed` date stays where it is, since its age is unknown. Report how many rows moved and how many stayed. Leave open rows alone, and name each one added before the cutoff, so the user can drop it.
