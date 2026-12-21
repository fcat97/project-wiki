# Workflow: update the wiki

Use when a wiki exists and the user asks to bring it up to date ("update the
wiki"), or to update one feature ("update the wiki for checkout").
Read first: `wiki-format.md`, `manifest.md`, `writing-standard.md`,
`diagrams-and-wireframes.md`, and the templates. Read `project-kinds.md` if
new features may need surveying.

Below, `WIKI` is the wiki folder (`wiki_dir` in `wiki.yaml`) and `C` is
`source.commit` from `wiki.yaml`.

## 1. Check the repository

1. Not a git repository, or no commits → stop and explain.
2. **The wiki folder must be committed.** Run `git status --porcelain -- WIKI`.
   If anything is listed, stop: ask the user to commit or discard their
   changes to the wiki first. The update tells hand edits apart from the
   skill's own writing by using git history, which only works on committed
   files.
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
5. If `git diff --name-only C..HEAD -- . ':(exclude)WIKI'` lists nothing, no
   code has changed since the wiki was written: it is up to date. Say so and
   stop (unless the user asked to update a named feature; then continue with
   that feature only). Don't offer to bump the stamps: the wiki is current.

## 2. Find what changed

1. Run `git diff -M --name-status C..HEAD -- . ':(exclude)WIKI'`. If git warns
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
   - On the pages, update the moved paths named in "Where it lives" and
     "Sources" too. They're plain text, so no link check will catch them.
3. **Map each changed path to features and services** using the `code`
   globs in `wiki.yaml`. A doc listed in `doc_sources` that changed marks
   every feature citing it.
4. **Unmatched paths:** decide whether each one is part of an existing
   feature (add its folder to that feature's `code`), the start of a new
   feature, or irrelevant to the product (tests, build config, formatting,
   dependency bumps). New features need the user's approval (step 4).
5. **Deleted code:** if all the code a feature covers is gone, propose
   removing its page.
6. For "update the wiki for <feature>": skip the mapping and treat that one
   feature as changed, comparing its pages with its current code. Because
   the rest of the wiki was not checked, **don't move `source.commit` or the
   home stamp** in step 5; only that feature's page stamps move to `HEAD`.

## 3. Find hand edits

1. `W = git log -1 --format=%H -G'^[[:space:]]+commit:' -- WIKI/wiki.yaml` is the last
   commit where the wiki was written by this skill.
2. `git diff W..HEAD -- WIKI ':(exclude)WIKI/wiki.yaml' ':(exclude)WIKI/progress.md'`
   shows what people changed by hand since then. `progress.md` is kept by
   track-progress: it is not a wiki page, so never edit it, delete it, list it in
   `wiki.yaml`, or treat its changes as hand edits. If it exists and the home
   page doesn't link to it yet, add this line under "Glossary and history" (or
   at the end of the home page if that section is missing) and mention it in
   your report:
   `- [Progress](progress.md): where each feature stands, what's next, and why`
3. For each affected page, note which sections have hand edits. Then apply
   these rules:
   - **The code behind the section changed: code wins.** Rewrite the section
     to match the code, and quote the old hand-written text in your report so
     nothing is lost silently. "The code behind the section" means code whose
     change affects what that section says. A change elsewhere in the same
     feature doesn't count. If you're unsure, keep the hand edit and flag it
     in the report instead of overwriting it.
   - **The code didn't change:** keep the hand edit exactly as it is.
   - **A removed `*(unconfirmed)*` tag** is a confirmation. Keep it removed
     unless the code behind that statement changed; if it did, re-check the
     statement and mention it in the report.
   - **"Team notes"**: never edit, in any case (the one exception is adding
     the section's ID to its heading line, step 5.3).

## 4. Show the update plan and wait

Show the user, and write nothing yet:

```
Wiki describes <short C> → updating to <short HEAD> (<N> commits)

Update:  place-order        menu items can now carry allergy labels
         order-tracking     paths moved to app/tracking/ (no content change)
Add:     loyalty-points     NEW feature: staff earn points per order
Remove:  gift-cards         its code was deleted in <short sha>
Hand edits overwritten (code changed): place-order.rules.cancellation
No change needed: 14 other pages
```

**Write only after the user approves.** If code changed but none of it
matters to the product (tests, build config), say so and offer to move only
`source.commit` and the home stamp to `HEAD`, so later updates start from
there.

## 5. Apply the update

1. **Edit only the affected sections of affected pages**, in place, following
   the format, writing standard and code policy. Don't regenerate whole
   pages. New features: write their pages as in the build workflow.
2. **Elaborated sections** (`elaborated: true` in `wiki.yaml`) keep their level
   of detail when rewritten.
3. **ID maintenance pass.** Run this on **every** feature and service page,
   including pages with no code change, and edit only heading lines and
   `wiki.yaml`. It is the one exception to keeping hand edits byte-for-byte:
   - existing sections keep their IDs, even if you rename the heading (update
     `heading` in `wiki.yaml`);
   - new sections get new IDs;
   - a heading a person added without an ID gets one now;
   - an ID label a person deleted is restored from `wiki.yaml` (match by
     heading text, or by position if the text changed too);
   - a "Team notes" heading without an ID gets `` `<page id>.team-notes` ``
     appended; headings *inside* Team notes get no IDs and no `wiki.yaml`
     entries;
   - removed sections, and every ID of a removed feature, move to
     `retired_ids`.
4. Removed features: delete their page and wireframes, and remove them from
   the home map and from related links on other pages.
5. Update the home page maps if features or services were added or removed.
6. Set `source.commit` and `source.date` in `wiki.yaml` to `HEAD` (not for a
   single-feature update; see step 2.6). Update the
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
      heading line.
- [ ] No existing ID changed; no retired ID reused; `wiki.yaml` matches the
      pages exactly.
- [ ] Code paths in `wiki.yaml` point at files that exist at `HEAD`.

## Report

Tell the user:

- the commit range covered, and the pages updated, added and removed;
- **every hand edit you overwrote**, quoting the old text and saying what
  changed in the code;
- confirmations you re-checked because the code changed;
- new *unconfirmed* statements and contradictions;
- a suggested commit message: `docs(wiki): update wiki to <short sha>`.
