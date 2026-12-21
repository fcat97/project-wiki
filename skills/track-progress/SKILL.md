---
name: track-progress
description: >-
  Keep one progress file for a project: a tree of features, tasks and
  subtasks showing what is done, in progress, planned, pending or waiting on
  the owner, what each feature is for, links to its design, plan and wiki
  page, and the decisions that shaped it, including decisions made in the
  current conversation. Use when the user says "update progress", "track
  progress", "record this decision in progress", or asks "what's next" or
  "where does the project stand". Do not use for writing wiki pages (use
  write-wiki), meeting notes, or issue tracking with assignees and dates.
---

# Track progress

You keep `progress.md`, a single Markdown file. It lets the project's owner see at a glance:

- where each piece of work stands;
- what to pick up next;
- what each feature was for, and why it was built the way it was.

The file lives in the wiki folder (default `docs/wiki/progress.md`) and is committed with the project, so git is its history.

## When to use

- **Update:** "update progress", "track progress", "record this decision in progress". Run the update workflow below.
- **First run:** the same phrases when no tracker exists yet.
- **What's next:** "what's next", "where does the project stand". Read only; write nothing.

## Read first

Before writing anything, read both references. They are the full rules.

- [references/progress-format.md](references/progress-format.md): the file's shape, the stamp and footer, the node lines, decisions, and what an update may change.
- [references/evidence.md](references/evidence.md): where each status comes from, and how to read only what changed.
- The template: [references/templates/progress.md](references/templates/progress.md).

**If you cannot read these files,** tell the user once that the skill needs read access to its own folder, then continue with the rules in this file.

## Find the tracker

1. If `docs/wiki/wiki.yaml` exists, use its `wiki_dir`. Otherwise look for a `wiki.yaml` whose first lines contain `format:` and `source:`. Otherwise use `docs/wiki/`.
2. The tracker is `<wiki_dir>/progress.md`. If it exists, use the update workflow; if not, use the first-run workflow.

## Update workflow

1. Read the tracker. Note the stamp SHA, the doc folders in the footer, and every node and decision.
2. Read the evidence **since the stamp SHA only**, as [references/evidence.md](references/evidence.md) describes. Use git history, changed docs and plan checkboxes.
3. Read the current conversation for:
   - decisions, each with its reason;
   - items deferred for later;
   - steps only the owner can do;
   - work started or finished.

   If the conversation was summarised, use the summary. **Never** open saved transcripts of this or any other conversation.
4. Apply the update rules (below) and write the file.
5. Report (format below).

## First-run workflow

1. Find the project's doc folders: `docs/`, `docs/superpowers/specs`, `docs/superpowers/plans`, `adr/`, `rfcs/`, and any folder of design or plan documents.
2. If a hand-made overview or roadmap exists (for example `docs/PROJECT-OVERVIEW.md` or `ROADMAP.md`), offer to use it as the seed. Use it only if the user agrees, and never delete or edit it.
3. Read the docs, the full git history, the wiki's `wiki.yaml` (for feature IDs and page links) and the current conversation. Build the tree from the template.
4. Write the stamp with HEAD's short SHA and the current branch. Write the footer listing the doc folders you used.
5. Report.

## What's next (read only)

Answer from the tracker:

- the "Next up" block;
- the 👤 nodes that are waiting on the owner;
- the 🟡 nodes that are in progress.

If the stamp is behind HEAD, say how many commits behind, and suggest "update progress". Write nothing.

## Update rules

- **What an update may change.**
  - Change status icons, the "Next up" block, and the stamp.
  - Add new nodes and decisions.
  - Never rewrite an existing node's name or "what it's for" line, and never delete a node, unless the user asks in this run.
  - Work that has gone away gets `⛔` and a short reason.
- **`(pinned)`.** A node whose line ends with `(pinned)` keeps its status whatever the evidence says.
- **Evidence beats a hand-set status.** When you override one, list it in the report so the owner can pin it if you were wrong.
- **When evidence conflicts,** pick the more conservative status (🟡 over ✅, ⏳ over ✅) and list the conflict in the report.
- **No evidence** means the node keeps the status it already has.
- **Branch:** update on the branch that is checked out.
- **Everything is a node in the tree.**
  - Every feature gets its own node with its "what it's for" line, done ones included: they go inside the `<details>` block, not into a summary.
  - Every pending item (each deferred finding, each open question) is its own ⏳ node. Never write a count such as "Deferred minors (13)".
  - No tables, and no "summarised" sections. The owner relies on the tree to remember what each done feature was for.
- **Glance-able:**
  - "Next up" has at most about 7 lines.
  - A fully done area collapses into the `<details>` block at the bottom.
  - At most four levels: area → feature → task → subtask.

## Report

Reply with, in this order:

1. **Status changes:** `node: old → new`, one per line.
2. **Decisions added:** one line each.
3. **Overrides and conflicts:** statuses you changed against a hand edit, and evidence that disagreed.
4. **Unsure:** anything you guessed.
5. **Suggested commit:** `docs(progress): <one-line summary>`.

Keep it short. The owner reviews the details with `git diff`.

## Reminders

In Claude Code, the plugin's hook may remind the user that the tracker looks stale. A reminder is never a request to update: update only when the user asks.

## Never

- Write anything except the tracker file.
- Write to `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or other files agents load automatically.
- Commit, push or publish. Suggest a commit message instead.
- Copy secrets (keys, tokens, passwords, connection strings) into the tracker.
- Copy design or plan content into the tracker. One line per node; link to the detail.
- Re-read older conversation transcripts.
- Present a guess as fact. Mark it in the report under "Unsure".
