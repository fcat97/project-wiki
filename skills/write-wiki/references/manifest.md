# The feature map (`wiki.yaml`)

`wiki.yaml` sits in the wiki folder. It is how updates know which pages a
code change affects, and how anyone can find a section by its ID. Keep it
human-readable: plain YAML, no anchors or aliases, one entry per topic.
Template: `templates/wiki.yaml`.

## Schema

```yaml
format: 2                      # this schema's version
written: 1                     # +1 in every run that writes; see Finding hand edits
source:
  commit: <full 40-char SHA>   # the commit the wiki describes
  date: YYYY-MM-DD             # that commit's date
wiki_dir: docs/wiki            # where the wiki lives, relative to repo root
detail: full                   # readmes-only, or partial: some technical pages missing
doc_sources: [README.md]       # existing docs used as sources
project: {id: shop, title: "Shop"}        # this repository on a map of several
externals:                     # systems run by someone else
  - {id: ext.card-provider, title: "Card provider"}
products:                      # several products only
  - {id: ordering-app, title: "Ordering app"}
features:                      # one entry per feature
  - id: checkout
    title: "Checkout"
    product: ordering-app      # or common; omit with one product
    area: "Ordering"           # home page heading; optional
    folder: products/ordering-app/checkout    # relative to wiki_dir
    code: ["app/src/checkout/**"]             # see Code paths
    services: [svc.order]                     # every service involved; several services only
    connections:                              # what it relies on; see connections.md
      - {to: svc.order, how: request, why: "place the order", if_down: "nobody can pay"}
    not_connected: []                         # targets a person removed; omit when empty
    checked: <full 40-char SHA>               # single-feature updates only; see below
    docs: [docs/specs/checkout.md]            # specs, plans, guides it links
    sections:                                 # see Section entries
      - {id: checkout.journey, heading: "User journey"}
      - {id: checkout.flow, heading: "How it works, step by step", file: technical.md}
services:                      # several services only; same keys as a feature
  - id: svc.order
    title: "Order service"
    product: common
    folder: products/common/order-service
    code: ["services/order/**"]
    docs: [services/order/README.md]
    sections: [...]
retired_ids: []                # see Retired IDs
by_hand_pages: []              # home, glossary or changelog edited by a person
todo: []                       # approved topics not written yet; see below
```

**Connections** (`project`, `externals`, `connections`, `not_connected`) have their own rules in
`connections.md`. All of them are optional: an older wiki without them is still valid.
`services` lists the services *involved*, even indirectly, and must include every service in
`connections`.

`checked` says which commit one topic's pages and connections describe when a single-feature
update moved them past `source.commit`. A full update removes it everywhere.

The system overview is an entry under `features` with the ID
`system-overview`. Its `code` lists the files that define the modules and how
they are deployed (workspace and build files, `docker-compose.yml`).

Get the commit with `git rev-parse HEAD` and its date with
`git show -s --format=%cs HEAD`.

## Code paths

- Each topic lists the code it covers as **folder globs** relative to the
  repository root (`app/src/checkout/**`). Use single files only when a
  feature's code is mixed into a shared folder.
- Two topics may share a path (a shared module); a change there marks both.
- Include the files that declare the topic's settings and its deploy config
  (`wrangler.jsonc`, `Dockerfile`), because its technical page describes them.
  Never list a protected file (see `before-writing.md`).
- Don't list tests, lock files or generated code unless they are the only place
  a behaviour is defined.
- **After a rename or move** (`git diff -M` reports `R<score> old new`), follow
  the rename rules in the update workflow: rewrite a glob's prefix when a
  whole folder moved, add the new path when a file left its glob, and never
  replace a glob with a single file. A rename alone is not a content change,
  and never a deleted feature.
- Services list their whole folder; features inside a service list narrower
  paths.

## Section entries

- `sections` lists **every** heading ID in the topic's folder except the topic's
  own ID, in page order, each with its current heading text (without the ID).
- `file` is the file in the topic's folder that holds the section. Omit it for
  `README.md`.
- **Always put titles and heading text in double quotes** (`heading: "Can someone
  cancel?"`). Headings often contain `?`, `:` or `'`, which break YAML when
  unquoted. Escape a `"` inside a heading as `\"`.
- After writing `wiki.yaml`, re-read it and check it is valid YAML.
- A section split out to its own page keeps its entry and adds
  `moved_to: <sub-slug>.md`; that page's title repeats the section's ID. The
  sections on that page have `file: <sub-slug>.md`.
- `elaborated` and `by_hand` can also sit on a topic's own entry; there they mean the
  page's opening text.
- `elaborated: true` marks a section a person asked to have expanded (see
  the elaborate workflow); later updates keep its level of detail.
- `by_hand: true` marks a section a person edited (see below).
- Omit a flag when it is false.

## Finding hand edits

`before-writing.md` has the steps. Two things keep people's edits safe:

- **`written`** goes up by 1 in **every** run that writes to the wiki: build,
  update, single-feature update, elaborate, migration. The last commit that
  changed that line is the last commit written by this skill, so anything after
  it was written by a person.
- **`by_hand: true`** is set on a section when a run finds a person's edit in
  it. It stays there through later runs, because `written` moves past the edit.
  Clear it only when changed code replaces the text, and quote the old text in
  the report.

## Unfinished builds

`todo` holds the approved topics whose pages aren't written yet, as
`{id, title, product, area, folder, code, docs, connections, not_connected}`, and `{id: finish}`
last. Write it right after approval, with `project` and `externals` filled in, and move each
entry to `features` or `services` when its pages are done. A finished wiki has `todo: []`.

## Retired IDs

When a section, feature or service is removed, move every one of its IDs to
`retired_ids`. Never assign a retired ID again, even to a new section with
the same name; add a suffix instead (`checkout.coupons-2`).
