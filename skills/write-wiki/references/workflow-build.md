# Workflow: build the wiki

Use when no wiki exists, or when the user explicitly asks to rebuild one.
Read first: `wiki-format.md`, `manifest.md`, `writing-standard.md`,
`diagrams-and-wireframes.md`, `project-kinds.md`, `connections.md`, and the templates.

Follow these steps in order.

## 1. Check the repository

1. Run `git rev-parse --is-inside-work-tree`. If it fails, stop: tell the user
   the skill needs a git repository, because the wiki is versioned to a commit,
   and write nothing.
2. Run `git rev-parse HEAD`. If it fails (no commits yet), stop and say so.
3. Run `git status --porcelain`. If there are uncommitted changes, warn the
   user that the wiki will describe the last commit only, not their
   uncommitted work. Continue if they're happy with that.
   **Read the committed version only.** For every path `git status
   --porcelain` lists, read `git show HEAD:<path>` instead of the file on
   disk, and ignore untracked paths (`??`) entirely. Give the same
   instruction to every subagent. If that is impractical (many changed
   files), ask the user to commit or stash first.
4. Run `git symbolic-ref -q HEAD`. If it fails (detached HEAD), mention which
   commit the wiki will describe. This is not an error.
5. Note the full `HEAD` SHA and its date (`git show -s --format=%cs HEAD`).
6. Wiki folder: `docs/wiki/` unless the user names another. If the folder
   already exists and isn't empty but has no `wiki.yaml`, ask before writing
   into it (a lone `progress.md` is fine: it belongs to track-progress).
7. **An unfinished build:** if `wiki.yaml` exists and its `todo` isn't empty,
   offer to continue. Do the checks in `before-writing.md`, then go to step 4 and
   write only what is in `todo`. Read every file with
   `git show <source.commit>:<path>` and stamp that commit. If anything outside
   the wiki, other than `docs/deployments.yaml`, changed since that commit, offer an update when the build is finished.

## 2. Survey

Follow `project-kinds.md`:

1. **List the protected files first** (`before-writing.md`, check 1) and never open
   them.
2. Detect the project kind or kinds.
3. Find the existing docs and read the ones that explain purpose and users.
4. Find the features, services, main screens, deeplinks and main flows from
   structure, routes, API specs and manifests. Open code only to confirm or to
   trace a main flow.
5. Find the products, and place every topic (`wiki-format.md`, Products and
   common).
6. Match the existing specs, plans, decision records and guides to topics. They
   carry the detail, so the pages can stay short.
7. Find what each topic relies on (`connections.md`), and the project's ID: the repository
   folder's name as a slug, unless the user has another.
8. Size it at summary level (`project-kinds.md`, "Sizing the outline").

## 3. Propose the outline and wait

Show the user, in this form, and nothing else yet:

```
Project: <name> — <one sentence on what it is and for whom>
Wiki folder: docs/wiki/   ·   Describes commit <short sha> (<date>)

ORDERING APP — office staff order lunch
  place-order       Order from today's menu for a pickup slot
    · saved-favourites   Reorder a favourite meal in one tap
  order-tracking    See when lunch is being prepared and ready
KITCHEN — chefs plan and publish menus
  daily-menu        Set what's on today
SHARED (common)
  system-overview   How all the parts fit together
  order-service, kitchen-service     used by both products

6 topics, 2 pages each: one for the business team, one for engineers
Main screens with wireframes: Menu, Order status
Specs, plans and guides found: 7, linked from the pages, not copied
Project ID: tiffin
Connections: 13, 1 of them a guess
  <the list, in the form shown in connections.md>
Rough effort: <see below>

Reply "go", or tell me what to rename, move, merge, split or drop.
To save time and cost, say "READMEs only" and add the technical pages later.
```

- Each topic line shows its proposed ID and one sentence. With one product,
  replace the product headings with one "FEATURES" heading, or with areas if there
  are more than about six features.
- If placing a topic was a close call, say in one line why it went where it did.
- **Rough effort:** one past build cost about US$1.65 a page at API prices. Multiply
  by the number of pages (two per topic), show it as "very roughly US$…", and give
  the "READMEs only" figure next to it.

**Write nothing until the user approves.** Apply their changes and show the
outline again if the changes were large.

## 4. Write the pages

**First write `wiki.yaml`** with every approved topic under `todo`, and a last entry
`{id: finish}` for the home page, glossary and changelog, so an interrupted build
can continue. Fill in `project` and `externals` now too: the user has approved them. For each
topic, its `todo` entry also holds its approved `connections`, and `not_connected` for any the
user struck out of the outline. A rebuild starts from the old map instead: it carries over
`retired_ids` and existing IDs, and raises the old `written`. Otherwise `written` starts at 1; raise it each time you resume. Move each topic
out of `todo` as soon as its pages are done.

**If a topic in `todo` already has a page on disk,** read it first and keep its Team
notes, confirmed statements and hand edits; record them with `by_hand` when you write
the topic's entry. If the build was never committed, git can't show the edits: ask the
user which pages they edited, and treat those as by hand.

For each topic, write `README.md` and then `technical.md` from the templates,
following `wiki-format.md` and `writing-standard.md`, with diagrams and wireframes
per `diagrams-and-wireframes.md`. With "READMEs only", set
`detail: readmes-only`, skip `technical.md`, and replace the "For engineers" link
with a plain "*Technical page not written yet.*" Every rule and check about
technical pages is then skipped, here and in later updates.

Write the services and the system overview **first**: they own the shared settings
and connections, so the features can link to them.

**Split the work when the host supports subagents.** Give one subagent per
topic (batch small ones in threes); the same subagent writes both pages of a
topic, so they can't disagree. Give each one: the approved outline with every
folder (so links and IDs are consistent), its topic's entry and proposed ID, the
code paths and documents it covers, the commit SHA, the protected-file list, the
paths of the templates and of `wiki-format.md`, `writing-standard.md`, `connections.md` and
`diagrams-and-wireframes.md`, its approved connections, and the committed-version rule from step 1.
Each subagent **writes its own pages and wireframe SVGs into the wiki folder**
and returns only: its section list for `wiki.yaml` (IDs, headings and files), any
connection that differs from the approved ones and why, the setting names it wrote full rows for, glossary terms, contradictions,
unconfirmed statements, and anything it couldn't document. Only you write
`wiki.yaml`. Don't have page text or SVGs sent back to you; on a
large project that fills your context. Without subagents, write the
topics one at a time, finishing both pages before starting the next.

**Wait for every subagent to finish** and collect its result before moving
on. Never end your turn, report, or run the self-check while a subagent is
still running: in non-interactive runs the session can end and its work is
lost.

Then, yourself:

1. Check that each connection is recorded once, on the side that relies on the other, and
   shows on the pages `connections.md` names; and that each setting has exactly one full row. Turn any second row into a link.
2. Write `README.md` (home) with the stamp, summary, products and feature map.
3. Write `glossary.md` from the terms the READMEs use, and link each term to it where
   a README first uses it.
4. Write `CHANGELOG.md` with one entry: date, short commit, "Wiki created."
5. Finish `wiki.yaml`: full SHA, date, `wiki_dir`, `doc_sources`, `project`, `externals`, every
   topic with its code paths, approved connections and section IDs (put any change to the
   connections in the report), `retired_ids` (empty on a first build), `todo: []`.

**Adding technical pages later** ("add developer docs", "write technical docs for
<feature>"):

1. Do the checks in `before-writing.md`. If code other than protected
   files and `docs/deployments.yaml` changed since `source.commit`, suggest updating first. If the user declines,
   read files with `git show <source.commit>:<path>` and stamp that commit.
2. List the topics that need one: no `technical.md`, or one without a `.parts`
   section (left by a move from the older layout). Include a missing system
   overview if the project should have one. Show the rough effort and wait for
   approval.
3. Write each page from the template. Existing sections keep their IDs: check their
   facts, then **condense them** to the template's length. A long file list becomes
   the few entries `.where` allows, and links a table now covers leave `.sources`.
4. **Clean the same topic's README:** move class names, file paths, endpoints and
   settings to the technical page. Leave hand edits and Team notes alone.
5. Settings belong to the program that reads them, so add missing rows to a
   service's `.settings`, even if that service's other sections aren't written yet.
6. Restore the "For engineers" links, stamp the changed pages, add an "Expanded" line
   to the changelog, and set `detail`: `full` once every topic has a `technical.md` with a `.parts`
   section, otherwise `partial`.

**Rebuild over an existing wiki** (only when explicitly asked): do the checks in
`before-writing.md` first. For a `format: 1` wiki, find hand edits as in
`workflow-migrate.md`, step 1, and delete its old folders once the new pages are written. Keep (a) every "Team notes" section, unchanged, and (b)
every statement whose `*(unconfirmed)*` tag a person removed, where the feature still
exists and its code hasn't changed. In the outline, say which other hand edits the
rebuild would drop, and quote them in the report. Raise `written` from its old value.
Keep `project`, `by_hand` connections and `not_connected` as they are.
Keep existing IDs for sections that still exist, and move the IDs of sections
that no longer exist to `retired_ids`. Leave `progress.md` alone: it
belongs to track-progress and is not a wiki page. Everything else is
regenerated.

## Self-check

Before reporting, check every page. On a large wiki, check by searching
(for example, list every heading line with `grep` and compare it with
`wiki.yaml`) rather than reading every page in full. When `detail` is `partial`, the
checks on technical pages apply only to those with a `.parts` section:

- [ ] Every README has a brief that names the product, and no class names, file
      paths, endpoints or settings (search for names in backticks and for `.kt`,
      `.ts`, `.py` and similar). Section IDs, the stamp, the home page's git command,
      and links under "Opens from" are fine.
- [ ] Every technical page leads with a diagram of the parts, and nothing goes
      function by function.
- [ ] Every technical page is within the length limit in `wiki-format.md`.
- [ ] Facts agree between pages: times, limits, statuses, examples and sketches. A
      timer, notification or failure on a README also appears on its technical page.
- [ ] README and technical page link to each other in every topic folder.
- [ ] Frontend features have screens with wireframes and "Opens from".
- [ ] Each setting has one full row in the whole wiki; each spec, plan and guide
      link has a state.
- [ ] Every connection's target exists and shows on the topic's pages; each service's "Features
      that rely on it" lists every feature connected to it.
- [ ] Every H1–H3 on topic pages, and every H4 added by "elaborate", ends with its ID; IDs are
      unique and match `wiki.yaml` exactly.
- [ ] Code appears only where extremely needed: each block ≤ ~5 lines with a
      reason sentence. No secrets anywhere: search the wiki for `key`,
      `token`, `secret`, `password`, `BEGIN`, `PRIVATE`, `://` followed by
      `user:pass@`, and value shapes such as `sk-`, `ghp_`, `AKIA`, `xox`, and
      look at each hit (the "Settings and secrets" headings and setting names are
      expected). Wireframes use invented example data, never real
      records from fixtures or seed files.
- [ ] No protected file was opened, and none is linked as a source.
- [ ] Every inferred intent is tagged `*(unconfirmed)*`; every doc claim is
      cited; contradictions are listed.
- [ ] Mermaid blocks are valid by inspection (types, quoting, no bare `end`).
- [ ] Every relative link and image path resolves to a file that exists.
- [ ] Home page lists every topic; stamps show the commit in `wiki.yaml`.
- [ ] Summary level (about 10–40 topics) unless the user asked otherwise.

Fix anything that fails before reporting.

## Report

Tell the user:

- the wiki folder, and how many topics were written for each product;
- how many statements are tagged *unconfirmed*, and the most important ones
  for them to check;
- any contradictions between docs and code, and specs or guides that are outdated;
- anything you couldn't document and why;
- a suggested commit message: `docs(wiki): build wiki at <short sha>`;
- that they should commit the wiki **before** editing it by hand, so later updates
  can tell their edits apart, and that the next update needs it committed.
