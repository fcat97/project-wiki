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
4. **Is `C` still in history?** Run `git cat-file -e C^{commit}` and
   `git merge-base --is-ancestor C HEAD`. If either fails (history rewritten,
   shallow clone, different branch), stop and tell the user. Offer a full
   rebuild (the build workflow, carrying over Team notes and confirmed
   statements), and write nothing unless they accept. For a shallow clone,
   also suggest `git fetch --unshallow`.
5. If `C` equals `HEAD`, the wiki is already up to date. Say so and stop
   (unless the user asked to update a named feature; then continue with that
   feature only).

## 2. Find what changed

1. Run `git diff -M --name-status C..HEAD -- . ':!WIKI'`.
2. **Renames** (`R<score> old new`): update the matching code paths in
   `wiki.yaml` to the new location. A rename on its own is not a content
   change and never means a feature was deleted. If the score is under 100,
   the file also changed: treat the new path as modified.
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
   feature as changed, comparing its pages with its current code.

## 3. Find hand edits

1. `W = git log -1 --format=%H -G'^[[:space:]]+commit:' -- WIKI/wiki.yaml` is the last
   commit where the wiki was written by this skill.
2. `git diff W..HEAD -- WIKI ':!WIKI/wiki.yaml'` shows what people changed by
   hand since then.
3. For each affected page, note which sections have hand edits. Then apply
   these rules:
   - **The code behind the section changed: code wins.** Rewrite the section
     to match the code, and quote the old hand-written text in your report so
     nothing is lost silently.
   - **The code didn't change:** keep the hand edit exactly as it is.
   - **A removed `*(unconfirmed)*` tag** is a confirmation. Keep it removed
     unless the code behind that statement changed; if it did, re-check the
     statement and mention it in the report.
   - **"Team notes"**: never edit, in any case.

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

**Write only after the user approves.** If nothing relevant changed, say so
and offer to bump only the stamps to `HEAD`.

## 5. Apply the update

1. **Edit only the affected sections of affected pages**, in place, following
   the format, writing standard and code policy. Don't regenerate whole
   pages. New features: write their pages as in the build workflow.
2. **Elaborated sections** (`elaborated: true` in `wiki.yaml`) keep their level
   of detail when rewritten.
3. **Keep the section IDs right:**
   - existing sections keep their IDs, even if you rename the heading (update
     `heading` in `wiki.yaml`);
   - new sections get new IDs;
   - a heading a person added without an ID gets one now;
   - an ID label a person deleted is restored from `wiki.yaml` (match by
     heading text, or by position if the text changed too);
   - removed sections, and every ID of a removed feature, move to
     `retired_ids`.
4. Removed features: delete their page and wireframes, and remove them from
   the home map and from related links on other pages.
5. Update the home page maps if features or services were added or removed.
6. Set `source.commit` and `source.date` in `wiki.yaml` to `HEAD`. Update the
   stamp line on every page whose content you changed (commit and that
   commit's date), and the home page stamp. Leave untouched pages' stamps
   alone.
7. Add a `CHANGELOG.md` entry in product terms (New / Changed / Removed /
   Expanded), never a file list. A rename-only change doesn't need a
   changelog line.

## Self-check

Run the build workflow's self-check on every page you touched, plus:

- [ ] Hand edits in sections whose code didn't change are byte-for-byte unchanged.
- [ ] Team notes are byte-for-byte unchanged.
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
