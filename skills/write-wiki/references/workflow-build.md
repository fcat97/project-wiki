# Workflow: build the wiki

Use when no wiki exists, or when the user explicitly asks to rebuild one.
Read first: `wiki-format.md`, `manifest.md`, `writing-standard.md`,
`diagrams-and-wireframes.md`, `project-kinds.md`, and the templates.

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
   into it.

## 2. Survey

Follow `project-kinds.md`:

1. Detect the project kind or kinds.
2. Find the existing docs and read the ones that explain purpose and users.
3. Find the features, services, main screens, deeplinks and main flows from
   structure, routes, API specs and manifests. Open code only to confirm or to
   trace a main flow.
4. Size it at summary level (`project-kinds.md`, "Sizing the outline").

## 3. Propose the outline and wait

Show the user, in this form, and nothing else yet:

```
Product: <name> — <one sentence on what it is and for whom>
Kind: <e.g. Android app + 2 backend services in one repo>
Wiki folder: docs/wiki/   ·   Describes commit <short sha> (<date>)

Areas and features (<N> pages):
  Ordering
    place-order       Place an order — browse the day's menu and order for a pickup slot
      · saved-favourites   Reorder a favourite meal in one tap
    order-tracking    Track an order — see when it's being prepared and ready
  Kitchen
    daily-menu        Publish the daily menu — kitchen sets what's on today

Services (<N> pages): svc.order, svc.kitchen
Main screens with wireframes: Menu, Order status
Docs used: README.md, docs/prd-ordering.md
```

Each feature line shows its proposed ID and one sentence. Say the user can
rename, merge, split or drop anything, or ask for more detail. **Write
nothing until the user approves.** Apply their changes and show the outline
again if the changes were large.

## 4. Write the pages

For each feature (and service), write its page from the template, following
`wiki-format.md` and `writing-standard.md`, with diagrams and wireframes per
`diagrams-and-wireframes.md`.

**Split the work when the host supports subagents.** Give one subagent per
feature (batch features expected to be under ~20 lines in threes). Give each
one: the approved outline (so links and IDs are consistent), its feature's
outline entry and proposed ID, the code paths it covers, the commit SHA,
the paths of the templates, `wiki-format.md`, `writing-standard.md` and
`diagrams-and-wireframes.md`, and the committed-version rule from step 1.
Each subagent **writes its own page and wireframe SVGs into the wiki folder**
and returns only: its section list for `wiki.yaml` (IDs and headings),
glossary terms, contradictions, unconfirmed statements, and anything it
couldn't document. Don't have page text or SVGs sent back to you; on a
large project that fills your context. Without subagents, write the
features one at a time, finishing each page before starting the next.

**Wait for every subagent to finish** and collect its result before moving
on. Never end your turn, report, or run the self-check while a subagent is
still running: in non-interactive runs the session can end and its work is
lost.

Then write, yourself:

1. Service pages (multi-service), making sure "What it calls" and "What calls
   it" agree across services and with the feature pages.
2. `README.md` (home) with the stamp, summary, feature map and service map.
3. `glossary.md` from the terms the pages use.
4. `CHANGELOG.md` with one entry: date, short commit, "Wiki created."
5. `wiki.yaml` with the full SHA, date, `wiki_dir`, `doc_sources`, every
   feature and service with code paths and every section ID, and
   `retired_ids: []`.

**Rebuild over an existing wiki** (only when explicitly asked): before
writing, read the old pages and keep (a) every "Team notes" section,
unchanged, and (b) every statement whose `*(unconfirmed)*` tag a person
removed, where the feature still exists and its code hasn't changed. Keep
existing IDs for sections that still exist, and move the IDs of sections
that no longer exist to `retired_ids`. Carry `progress.md` over unchanged: it
belongs to track-progress and is not a wiki page. Everything else is
regenerated.

## Self-check

Before reporting, check every page. On a large wiki, check by searching
(for example, list every heading line with `grep` and compare it with
`wiki.yaml`) rather than reading every page in full:

- [ ] Brief, journey and sources present; the brief names the product.
- [ ] Frontend features have screens with wireframes and "Opens from";
      backend features have a request flow with the main failure path.
- [ ] Every H1–H3 on feature and service pages ends with its ID; IDs are
      unique and match `wiki.yaml` exactly.
- [ ] Code appears only where extremely needed: each block ≤ ~5 lines with a
      reason sentence. No secrets anywhere: search the wiki for `key`,
      `token`, `secret`, `password`, `BEGIN`, `PRIVATE`, `://` followed by
      `user:pass@`, and value shapes such as `sk-`, `ghp_`, `AKIA`, `xox`, and
      look at each hit. Wireframes use invented example data, never real
      records from fixtures or seed files.
- [ ] Every inferred intent is tagged `*(unconfirmed)*`; every doc claim is
      cited; contradictions are listed.
- [ ] Mermaid blocks are valid by inspection (types, quoting, no bare `end`).
- [ ] Every relative link and image path resolves to a file that exists.
- [ ] Home page lists every page; stamps show the commit in `wiki.yaml`.
- [ ] Summary level (about 10–40 feature pages) unless the user asked otherwise.

Fix anything that fails before reporting.

## Report

Tell the user:

- the wiki folder and how many feature and service pages were written;
- how many statements are tagged *unconfirmed*, and the most important ones
  for them to check;
- any contradictions between docs and code;
- anything you couldn't document and why;
- a suggested commit message: `docs(wiki): build wiki at <short sha>`;
- that the next update needs the wiki committed first.
