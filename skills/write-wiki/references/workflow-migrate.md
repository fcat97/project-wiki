# Workflow: move an older wiki to topic folders

Use when `wiki.yaml` says `format: 1`. Older wikis keep pages in
`features/<area>/<feature>.md` and `services/<service>.md`, with technical
sections mixed into the feature pages. This run gives every topic its own folder
and moves its technical sections to `technical.md`.

**It moves text; it doesn't rewrite it.** The wiki keeps describing the same
commit. Missing technical detail is added afterwards, as a separate run.

Read first: `wiki-format.md`, `manifest.md` and the templates.

## 1. Check

1. Do checks 1 and 2 of `before-writing.md`.
2. Find hand edits with the **old** baseline:
   `W = git log -1 --format=%H -G'^[[:space:]]+commit:' -- WIKI/wiki.yaml`, then
   `git diff W..HEAD -- WIKI ':(exclude)WIKI/wiki.yaml' ':(exclude)WIKI/progress.md' ':(exclude)WIKI/overlook.html'`.
   Each edited section gets `by_hand: true` (see `before-writing.md`, check 3). An
   older wiki can't tell a person's edit from text written by "elaborate" or a
   single-feature update, so treat all of them as by hand, and say so in the
   report. Edits from before `W` can't be found; say that too.

## 2. Show the plan and wait

Decide the products and place every topic (`wiki-format.md`, Products and
common). Then show, and write nothing yet:

```
Your wiki uses the older layout. I'll give every topic its own folder.
No wording changes, and section IDs stay the same.

Products: Ordering app (2 features), Kitchen (1), shared (2 services)

features/ordering/place-order.md  →  products/ordering-app/place-order/README.md
                                     + technical.md (request flow, where it lives, sources)
services/order.md                 →  products/common/order-service/ …
…
Links to fix: 41 in the wiki, 12 in progress.md, 1 in Team notes
Links from outside the wiki that will break: docs/onboarding.md:14

Reply "go", or tell me what to move or rename.
```

If the user doesn't want to move, stop and change nothing. Don't update a
format 1 wiki in its old layout.

## 3. Move the pages

1. Create each topic's folder and move the page there as `README.md`. Pages split
   out before (`<feature>/<sub-slug>.md`) move into the same folder.
2. Move these sections, **heading, ID and text unchanged**, to a new
   `technical.md` with the template's title (`<topic>.tech`), stamp line and link
   back: `.flow`, `.where`, `.sources`, and on services `.calls`, `.called-by`,
   `.dependencies`. Put the last three as H3s under a new "What it connects to"
   heading (`.connections`). The same sections of a sub-feature or a split-out page
   (`<feature>.<sub-slug>.flow`) move as H3s under the matching section.
3. In "Open questions and contradictions", move the items under "For developers", if
   there is such a list, to a new `.tech-questions` section and drop that label. If the section was edited
   by hand, leave it whole.
4. Leave everything else on the README, even if it names code. "Add developer docs"
   cleans that up later.
5. Add the "For engineers" link line under each brief. Keep Team notes at the end
   of the README, and add the ID to their heading if it's missing.
6. Give both files the stamp the old page had.

## 4. Fix the links

- **In the wiki:** change the targets of relative links and image paths on every
  page, including links to repository files, because the folders are deeper now. A
  link to a section that moved points to `technical.md`, also from its own page.
  Where moved text says "above" or "below" about something now on the other page,
  turn that word into a link.
- **In Team notes and `progress.md`:** change **only the target inside the
  parentheses** of links whose page moved or whose own page moved. Never a word of
  text, a status or a decision. This skill writes to `progress.md` only when pages
  move; leave its stamp and footer alone.
- **Links outside the wiki folder** that point into it: list them for the user;
  don't edit them.
- Leave no stub pages at the old paths. IDs still find every section.

## 5. Write the map

Write `wiki.yaml` as format 2: `written: 1`, `detail: partial`, the same `source`,
`products`, and each topic's `folder`, `product` and `area` (the old area name, unless
it repeats the product's name). Every section
keeps its ID and gains `file` where it moved. Replace `page` and long `moved_to`
paths with file names in the topic's folder. Carry over `elaborated` and
`retired_ids`, and set `by_hand`. Rewrite the home page's feature map to the new
template; keep its summary and warning word for word, and move its service map to
"For engineers" until a system overview exists. Don't write new pages in this run. Fix the glossary's and
changelog's links. Add no changelog entry: the product didn't change.

## Self-check

- [ ] Every ID from the old `wiki.yaml` is still on a page or in `retired_ids`.
- [ ] No text was lost: compare the words of each old page (`git show
      HEAD:<old path>`) with its README and technical page together. Only heading
      levels, link targets, the title and link lines may differ.
- [ ] `git diff` on `progress.md` shows only link targets.
- [ ] Every relative link and image in the wiki and `progress.md` resolves.
- [ ] No files are left in the old `features/<area>/` or `services/` folders.

## Report

- how many topics moved, to which products;
- sections flagged as edited by hand, and that edits older than the last full
  update couldn't be detected;
- links outside the wiki that need fixing, with file and line;
- a suggested commit message: `docs(wiki): move to topic folders`. **Stop here**, and ask
  the user to commit this on its own, so git keeps the history of the moved files;
- the next step after that commit: "update the wiki", then "add developer docs" to fill in diagrams,
  connections, settings, tests, decisions and specs on the technical pages.
