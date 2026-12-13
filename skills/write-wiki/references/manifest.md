# The feature map (`wiki.yaml`)

`wiki.yaml` sits in the wiki folder. It is how updates know which pages a
code change affects, and how anyone can find a section by its ID. Keep it
human-readable: plain YAML, no anchors or aliases, one entry per feature.
Template: `templates/wiki.yaml`.

## Schema

```yaml
format: 1                      # this schema's version
source:
  commit: <full 40-char SHA>   # the commit the wiki describes
  date: YYYY-MM-DD             # that commit's date
wiki_dir: docs/wiki            # where the wiki lives, relative to repo root
doc_sources: [README.md]       # existing docs used as sources
features:                      # one entry per feature page
  - id: checkout
    title: Checkout
    area: Ordering
    page: features/ordering/checkout.md     # relative to wiki_dir
    code: ["app/src/checkout/**"]           # see Code paths
    services: [svc.order]                   # multi-service only
    sections:                               # see Section entries
      - {id: checkout.journey, heading: "User journey"}
services:                      # multi-service only
  - id: svc.order
    title: Order service
    page: services/order.md
    code: ["services/order/**"]
    sections: [...]
retired_ids: []                # see Retired IDs
```

Get the commit with `git rev-parse HEAD` and its date with
`git show -s --format=%cs HEAD`.

## Code paths

- Each feature lists the code it covers as **folder globs** relative to the
  repository root (`app/src/checkout/**`). Use single files only when a
  feature's code is mixed into a shared folder.
- Two features may share a path (a shared module); a change there marks both.
- Don't list tests, build files, lock files or generated code unless they are
  the only place a behaviour is defined.
- **After a rename or move** (`git diff -M` reports `R<score> old new`), follow
  the rename rules in the update workflow: rewrite a glob's prefix when a
  whole folder moved, add the new path when a file left its glob, and never
  replace a glob with a single file. A rename alone is not a content change,
  and never a deleted feature.
- Services list their whole folder; features inside a service list narrower
  paths.

## Section entries

- `sections` lists **every** heading ID on the page except the page's own ID,
  in page order, each with its current heading text (without the ID).
- **Always put the heading text in double quotes** (`heading: "Can someone
  cancel?"`). Headings often contain `?`, `:` or `'`, which break YAML when
  unquoted. Escape a `"` inside a heading as `\"`.
- After writing `wiki.yaml`, re-read it and check it is valid YAML.
- A section moved to its own page (`features/<area>/<feature>/<sub-slug>.md`)
  keeps its entry and adds `moved_to: <that path>`; that page's title repeats
  the section's ID. The sections on that page stay in the feature's list and
  add `page: <that path>`.
- `elaborated: true` marks a section a person asked to have expanded (see
  the elaborate workflow); later updates keep its level of detail. Omit the
  key when false.

## Retired IDs

When a section, feature or service is removed, move every one of its IDs to
`retired_ids`. Never assign a retired ID again, even to a new section with
the same name; add a suffix instead (`checkout.coupons-2`).
