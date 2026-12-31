# Workflow: update the wiki

Use when a wiki exists and the user asks to bring it up to date ("update the
wiki"), or to update one feature ("update the wiki for checkout").
**`format: 1` in `wiki.yaml`?** Do the migration first
(`workflow-migrate.md`), then come back.
**`todo` not empty?** The build never finished: offer to continue it (build
workflow, step 1.7).

Read first: `wiki-format.md`, `manifest.md`, `writing-standard.md`,
`diagrams-and-wireframes.md`, `connections.md`, and the templates. Read `project-kinds.md` if
new features may need surveying.

Below, `WIKI` is the wiki folder (`wiki_dir` in `wiki.yaml`) and `C` is
`source.commit` from `wiki.yaml`.

## 1. Check the repository

1. Not a git repository, or no commits → stop and explain. Then do the three checks
   in `before-writing.md`; exclude the protected files from every command below.
2. The wiki folder must be committed (`before-writing.md`, check 2).
3. Uncommitted changes outside the wiki → warn that the update describes the
   last commit only, and continue if the user is happy with that.
   **Read the committed version only.** For every path `git status
   --porcelain` lists, read `git show HEAD:<path>` instead of the file on
   disk, and ignore untracked paths (`??`) entirely. Give the same
   instruction to every subagent. If that is impractical (many changed
   files), ask the user to commit or stash first.
4. **Is `C` still in history?** Run `git cat-file -e C^{commit}` and
   `git merge-base --is-ancestor C HEAD`. If either fails (history rewritten,
   shallow clone, different branch), stop and tell the user. Offer a full
   rebuild (the build workflow, carrying over Team notes and confirmed
   statements), and write nothing unless they accept. For a shallow clone,
   also suggest `git fetch --unshallow`.
5. If `git diff --name-only C..HEAD -- . ':(exclude)WIKI' ':(exclude)docs/deployments.yaml'` lists nothing, no
   code has changed since the wiki was written: it is up to date. Say so and
   stop (unless the user asked to update a named feature; then continue with
   that feature only). Don't offer to bump the stamps: the wiki is current. If some topics
   have no `connections` key, mention that "add connections" fills them in.

## 2. Find what changed

1. Run `git diff -M --name-status C..HEAD -- . ':(exclude)WIKI' ':(exclude)docs/deployments.yaml'`
   (that file records releases, not code). If git warns
   that "inexact rename detection was skipped" (many files changed), run it
   again with `git -c diff.renameLimit=0 diff …`, so moved files show up as
   renames instead of deletions plus new files.
2. **Renames** (`R<score> old new`): a rename on its own is not a content
   change and never means a feature was deleted. If the score is under 100,
   the file also changed: treat the new path as modified. Update the paths:
   - **A whole folder moved** (every file under a glob now lives under one new
     folder): rewrite the glob's prefix (`app/checkout/**` → `app/payments/checkout/**`).
   - **A file moved but is still inside the same glob:** nothing to change.
   - **A file left its glob:** keep the glob and add the file's new path (or
     its new folder's glob) to the same feature. Never replace a glob with a
     single file; that shrinks what the feature covers.
   - **A renamed doc** in `doc_sources`: update the entry and every link to it.
   - On the pages, update the moved paths named in "Where to start", "The parts" and
     "Sources" too. They're plain text, so no link check will catch them.
3. **Map each changed path to features and services** using the `code`
   globs in `wiki.yaml`. A doc listed in `doc_sources` that changed marks
   every feature citing it.
4. **Unmatched paths:** decide whether each one is part of an existing
   topic (add its folder to that topic's `code`), the start of a new
   one, a new spec, plan or guide (add it to the topic it shaped), or irrelevant
   (tests, formatting, dependency bumps). New topics need the user's approval
   (step 4).
5. **What technical pages describe goes stale quietly.** Also check (skip this, and
   never create a `technical.md`, when `detail` is `readmes-only`):
   - **Settings:** search the diff of each changed topic for added, removed or
     changed setting reads and defaults, and fix the full row. Then check the
     READMEs for a limit that repeats the old default.
   - **Build and deploy config:** new, removed or re-wired modules and programs
     change the system overview and `.parts` diagrams.
   - **Specs, plans and guides** marked *Current*: if the code they describe
     changed, compare again or mark them *Not checked*.
   - **Links to tests, specs and files** must still resolve at `HEAD`.
   - **Connections:** work out again what each changed topic relies on (`connections.md`). This
     applies when `detail` is `readmes-only` too.
6. **Deleted code:** if all the code that only this topic uses is gone (ignore paths
   it shares with others), propose removing it, and every connection to it in this wiki.
7. For "update the wiki for <feature>": skip the mapping and treat that one
   feature as changed, comparing its pages with its current code. Because
   the rest of the wiki was not checked, **don't move `source.commit` or the
   home stamp** in step 5; only that feature's page stamps move to `HEAD`, and its
   entry gets `checked: <full HEAD SHA>`.

## 3. Protect hand edits

1. Take the edited sections found by `before-writing.md`, check 3, plus those already
   flagged `by_hand`.
2. `progress.md` is kept by track-progress. It is not a wiki page: never edit it
   (except for link targets when a page moves), delete it, list it in `wiki.yaml`, or
   treat its changes as hand edits. If it exists and the home page doesn't link to
   it yet, add this line under "Glossary, history and progress" (or at the end of
   the home page) and mention it in your report:
   `- [Progress](progress.md): where each feature stands, what's next, and why`
3. For each affected page, apply these rules to the edited sections:
   - **The code behind the section changed: code wins.** Rewrite the section
     to match the code, quote the old hand-written text in your report so
     nothing is lost silently, and remove the `by_hand` flag. "The code behind the section" means code whose
     change affects what that section says. A change elsewhere in the same
     feature doesn't count. If you're unsure, keep the hand edit and flag it
     in the report instead of overwriting it.
   - **The code didn't change:** keep the hand edit exactly as it is.
   - **A removed `*(unconfirmed)*` tag** is a confirmation. Keep it removed
     unless the code behind that statement changed; if it did, re-check the
     statement and mention it in the report.
   - **"Team notes"**: never edit, in any case (the exceptions are the
     section's ID on its heading line, step 5.3, and the target of a link to a
     wiki page that moved).

## 4. Show the update plan and wait

Show the user, and write nothing yet:

```
Wiki describes <short C> → updating to <short HEAD> (<N> code commits)

Update:  place-order        menu items can now carry allergy labels
         order-tracking     paths moved to app/tracking/ (no content change)
Add:     loyalty-points     NEW feature: staff earn points per order
Remove:  gift-cards         its code was deleted in <short sha>
Hand edits overwritten (code changed): place-order.rules.cancellation
Hand edits kept: daily-menu.rules.holidays, order-tracking (opening text), home page
Connections: + place-order → svc.loyalty    request   earn points on each order
             − place-order → svc.gift       its code was deleted
No change needed: 14 other pages
```

If any topic has no `connections` key, offer to add the missing ones in this update, and
show them in the form `connections.md` gives. In a single-feature update, offer this for that
feature only, and mention that "add connections" does the rest: the other topics still
describe the older commit.

**Write only after the user approves.** If code changed but none of it
matters to the product (tests, build config), say so and offer to move only
`source.commit` and the home stamp to `HEAD`, so later updates start from
there.

## 5. Apply the update

1. **Edit only the affected sections of affected pages**, in place, following
   the format, writing standard and code policy. Don't regenerate whole
   pages. A behaviour change usually touches both the README and the technical
   page: check both. New topics: write their pages as in the build workflow.
2. **Elaborated sections** (`elaborated: true` in `wiki.yaml`) keep their level
   of detail when rewritten.
3. **ID maintenance pass.** Run this on **every** topic page,
   including pages with no code change, and edit only heading lines and
   `wiki.yaml`. It is the one exception to keeping hand edits byte-for-byte:
   - existing sections keep their IDs, even if you rename the heading (update
     `heading` in `wiki.yaml`);
   - new sections get new IDs;
   - a heading a person added without an ID gets one now;
   - an ID label a person deleted is restored from `wiki.yaml` (match by
     heading text, or by position if the text changed too);
   - a "Team notes" heading without an ID gets `` `<topic>.team-notes` ``
     appended (`` `<topic>.tech-notes` `` on a technical page); headings *inside* Team notes get no IDs and no `wiki.yaml`
     entries;
   - removed sections, and every ID of a removed feature, move to
     `retired_ids`.
4. Removed topics: **if the folder holds Team notes or hand edits, quote them in the
   update plan**, and delete them only if the user approves that; quote them again in
   the report. Then delete the folder and its wireframes, and remove them from
   the home map and from links on other pages. A feature that moved to another
   product keeps its IDs: move its folder and fix the links to it, as in
   `workflow-migrate.md`, step 4, including those in `progress.md`.
5. Update the home page if topics or products were added or removed. When a
   single-product project gains a second product, propose the new grouping in the
   update plan (`features/<topic>/` becomes `products/<product>/<topic>/`).
6. **Raise `written` by 1**, in every run that writes, including a single-feature
   update. Set `source.commit` and `source.date` in `wiki.yaml` to `HEAD` (not for a
   single-feature update; see step 2.7), and remove every `checked`. Update the
   stamp line on every page whose content you changed (commit and that
   commit's date), and the home page stamp. Leave untouched pages' stamps
   alone.
7. Add a `CHANGELOG.md` entry in product terms (New / Changed / Removed /
   Expanded), never a file list. A rename-only change doesn't need a
   changelog line.

## Self-check

Run the build workflow's self-check on every page you touched, plus:

- [ ] Hand edits in sections whose code didn't change are byte-for-byte
      unchanged, apart from heading-line ID fixes from the ID maintenance pass.
- [ ] Team notes are byte-for-byte unchanged, apart from the ID on their
      heading line and the targets of links to moved pages.
- [ ] No existing ID changed; no retired ID reused; `wiki.yaml` matches the
      pages exactly.
- [ ] Code paths in `wiki.yaml` point at files that exist at `HEAD`.
- [ ] `written` went up by exactly 1, and every hand edit found is flagged
      `by_hand` or quoted in the report.

## Report

Tell the user:

- the commit range covered, and the pages updated, added and removed;
- **every hand edit you overwrote**, quoting the old text and saying what
  changed in the code, and how many you kept;
- confirmations you re-checked because the code changed;
- connections added and removed, guesses to confirm, and people's corrections you kept or
  replaced;
- after removing a topic: that other repositories may still point to it;
- settings added, removed or changed, and specs or guides now outdated;
- new *unconfirmed* statements and contradictions;
- a suggested commit message: `docs(wiki): update wiki to <short sha>`.
