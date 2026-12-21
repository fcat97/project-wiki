# The progress file

`progress.md` is read by the project's owner, who wants to know three things in under a minute: what's done, what's next, and why each feature exists. Write every line for that reader.

It must render with no build step on GitHub, GitLab and in Obsidian:

- relative links with descriptive text;
- `<details>` for collapsed areas;
- ISO dates `YYYY-MM-DD`.

Template: [templates/progress.md](templates/progress.md).

## Location

`<wiki_dir>/progress.md`. `wiki_dir` comes from `wiki.yaml` when a wiki exists; otherwise it is `docs/wiki/`. The tracker works without a wiki: it just has no wiki links.

## Shape, in this order

1. `# <Product name> progress`
2. A blank line.
3. **The stamp**, exactly this shape, on line 3:

   ```
   > Tracked at `<short SHA>` on `<branch>` · YYYY-MM-DD
   ```

   The SHA is HEAD's short SHA (7+ hex characters) at the time of the update. Tools read this line, so never change its shape.
4. The legend line:

   ```
   > Legend: ✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision
   ```

5. `## Next up`: at most about 7 lines. In this order:
   - what's 🟡 in progress;
   - what's 👤 waiting on the owner;
   - the next 📝 proposed work.

   Each line links to the node's plan or doc.
6. `## Tree`: the areas that are not fully done.
7. A `<details><summary>✅ Done areas (N)</summary>` block holding the fully done areas, in the same tree form.
8. **The footer**, exactly this shape, as the last line:

   ```
   <!-- track-progress doc-folders: <path>, <path> -->
   ```

   The paths are the doc folders the tracker reads, relative to the repository root. Tools read this line too.

## Nodes

The tree is a nested Markdown list, at most four levels deep: area → feature → task → subtask.

- **Only list items.** No tables, and no "summarised" or "see the overview" sections.
- **Every feature is a node,** done ones included: they sit inside the `<details>` block. A done feature still needs its "what it's for" line, because that line is how the owner remembers why it exists.
- **Every pending item is its own node.** List each deferred finding or open question by name. Never a count.
- **The status icon comes first** on every feature, task and subtask line. Areas have no status and no ID.

- **Area:** `- **<Area name>**`, which groups features.
- **Feature:** `- <status> **<Name>** \`<id>\` — <what it's for> · [design](…) [plan](…) [wiki](…)`
  - "What it's for" is one line, in the owner's terms: the problem it solves or who it serves, not how it works.
  - Include only the links that exist.
- **Task or subtask:** `- <status> <Name> · <source>`, where the source is where the task comes from, for example `Plan 7 Task 2`, linked to the plan's task heading when it has an anchor.
- **Pending items** (deferred review findings, open questions) are tasks with ⏳ and a source such as `deferred minor, Plan 7 review`.

## IDs

- A feature's ID is its `write-wiki` feature ID when `wiki.yaml` has one. Otherwise it is a new lowercase hyphenated slug in the same style.
- IDs never change, and a dropped feature's ID is never reused.
- Areas, tasks and subtasks have no IDs.

## Decisions

A decision is a child line of the node it shaped:

```
- 💡 YYYY-MM-DD — <what was decided> · why: <the reason> · <source>
```

- The source is a link to a doc and its anchor (`[spec](…#5-user-experience)`), or `chat YYYY-MM-DD` when it was decided in a conversation.
- One line each. If the reason needs more, the decision belongs in a design doc; link to it.
- Decisions that shaped the whole project go under a top-level `- **Project**` node at the start of the tree.
- Record a decision once. If a later decision replaces it, add the new one and append ` (replaced YYYY-MM-DD)` to the old line. Don't delete it.

## Status icons

| Icon | Meaning |
|---|---|
| ✅ | done |
| 🟡 | in progress |
| 📝 | planned |
| ⏳ | pending: deferred, open question, blocked |
| 👤 | needs the owner: something only they can do |
| ⛔ | dropped, with a short reason |
| 💡 | decision (not a status) |

## What an update may change

- **May:**
  - change status icons;
  - rewrite the "Next up" block;
  - rewrite the stamp;
  - add nodes and decisions;
  - move a fully done area into or out of the `<details>` block;
  - update the footer when doc folders were added.
- **May not,** unless the user asks in that run:
  - rewrite a node's name or "what it's for" line;
  - delete a node or a decision;
  - change an ID.
- **`(pinned)`** at the end of a node's line keeps its status, whatever the evidence says.
- Text the owner added by hand (a note under a node, a node with no evidence) stays as it is.
