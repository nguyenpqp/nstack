# Maintaining nstack

A guide for the agent that pulls upstream changes into nstack.

nstack is pstack plus one Matt Pocock skill plus a thin overlay. Your job is to keep it current with both upstreams while every overlay change still says something true. The scripts do the mechanics, and the README's "Update from upstream" and "Change nstack" sections explain them. [architecture.md](architecture.md) explains how the build fits together. [decisions.md](decisions.md) explains why each patch exists. This guide covers the judgment.

## Invariants

- **pstack is the baseline and wins every overlap but `diagnosing-bugs`, which its Bug fix playbook wraps.** A Pocock skill ships only when pstack has no equivalent skill, playbook, or principle, it runs without an issue tracker, and every skill it calls through the Skill tool also ships.
- **The nstack layer stays**: the interview gate, worktree rules, the per-job model table, sticky mode, the session backlog, and dispatch labels. Keep it working on top of whatever upstream changes.
- **Upstream skills stay as upstream wrote them.** New behavior goes in `overlay/files/`, in role values, or in `setup-nstack/SKILL.md`. `n-mode/SKILL.md` stays close to upstream and takes only what every delegate needs, with a pointer to a reference file for the rest. Existing patches to other upstream skills stay. A patch that only repairs a sync does not break this rule.
- **`upstream/` and `dist/` are generated.** Every change goes in `overlay/`: patches through `mkpatch`, whole new files in `overlay/files/`, ship decisions in `overlay/selection.json`.
- **One concern per patch and per commit.** Every commit builds and passes the check.

## Loop

1. Run `node scripts/sync.mjs`. If it reports no upstream change and `git status` is clean, say so and stop. A dirty `dist/` with no upstream change means someone edited `overlay/` without rebuilding, so commit that rebuild first.
2. Work through each item the report lists. Treat it as a starting list, not the whole truth. Look up a patch in the index in `decisions.md` before you change or delete it.
   - **A patch no longer applies.** Repair it with `mkpatch start` and `save`, keeping what the patch was for. If upstream now does what the patch did, delete the patch and its index row. A repair can shift the context that a later patch anchors on. The rebuild after `save` names that patch, so repair it next. Repair the root failures first, since the report lists a patch that fails only in files an earlier failed patch targets as "may be blocked".
   - **Upstream changed under a patch or a wrapping overlay file.** Read the upstream diff beside the patch. A patch that applies cleanly can still be wrong or unneeded.
   - **An overlap pair changed.** Re-read both sides. pstack keeps the slot unless it lost the capability.
   - **A new Pocock skill, or an included one that moved or vanished.** Apply the keep rule. When in doubt, decline it.
   - **A new pstack skill.** It ships automatically. Check that it does not collide with a kept Pocock skill or with the nstack layer by name, trigger, or routing.
   - **A removed pstack skill, or a `selection.json` path that is gone.** Find what in `overlay/` still points at it and fix that.
3. Read `git diff upstream/` yourself for drift that the report cannot see:
   - New Cursor names. The check fails on most of them. A one-to-one swap goes in `overlay/renames.json` `claudeCode`. Anything that changes meaning, such as a cloud agent, a Cursor-only tool, or a model slug, gets a `1*-claude-code-*` patch. Sync lists `upstream/pstack/docs/harness/claude-code.md` when it changes. nstack does not ship that file, but a new row there names a Cursor name that nstack must now rewrite.
   - New frontmatter fields. Claude Code ignores a field it does not know, so the check fails on one. Map a Cursor field to its Claude Code name in `claudeCode`, as `is_background` maps to `background`. When Claude Code adds a field, add it to the list in `check.mjs` with the docs page that names it.
   - New Cursor-only skills. nstack targets Claude Code only, so a skill that works only in Cursor goes in `selection.json` `pstack.exclude`.
   - New or renamed model slugs. `claudeCode` maps each default slug to a Claude Code value such as `opus xhigh`, and patch `100-claude-code-models` holds the panels and the `setup-nstack` rule.
   - New spawns in an upstream skill. A job with no row in `references/model-table.md` leaves the model to the chat, so add a row.
   - Edits to pstack's mode skill (`n-mode` in `dist/`, `poteto-mode` upstream) that contradict the nstack layer.
   - Renamed entry points, which `overlay/renames.json` must follow.
4. Rebuild until `node scripts/build.mjs` passes, the check included. Fix a check failure at its cause. Use `overlay/check-allow.json` only for upstream example links and names that are not meant to resolve.
5. Record any decision that changes what ships or how the nstack layer behaves in `decisions.md`, and keep its patch index in step with `overlay/patches/`. Edit the entry a decision replaces rather than adding a second one, because that file states what holds now and git keeps the rest. A routine repair needs only a commit body that says why.
6. Commit with Conventional Commits. Put the upstream bump (`upstream/`, `UPSTREAM.lock`, `dist/`) and the repairs it forces in one commit, so it builds. Give each separable decision its own commit after that. CI fails when the committed `dist/` differs from a fresh build. nstack commits and PRs credit no AI agent.

## Changing behavior

An agent's reading of a rule is the thing under test, so a behavior patch needs evidence from an agent:

1. Before you write the patch, run a tabletop on the old text: give fresh agents the scenario and the text, and record what they do. If they already do the right thing, there is nothing to patch.
2. Write the patch.
3. Run the same scenario on the new text, and record the counts in `decisions.md`.

Agents tend to follow the line that names their role, so a rule in `n-mode/SKILL.md` that overrides an upstream line needs this check most.

## Ask the human before you

- ship or drop a Pocock skill against the keep rule, or change the nstack layer;
- reverse a decision that `decisions.md` marks as the user's;
- accept an upstream license change;
- delete a patch whose purpose you cannot confirm;
- push. The user pushes.

## Done

The build and the check pass, `git status` is clean, and your reply covers:

- each upstream's old and new SHA;
- what changed upstream that matters to nstack;
- every decision, split into the ones you made and the ones waiting on the user;
- anything still open.
