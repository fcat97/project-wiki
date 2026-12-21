# Wiki format

The rules for what a wiki written by this skill contains and how each page is
shaped. Templates for every file are in `templates/`. The wiki is read by
**new developers and product managers** who want to understand the project
quickly, so every page is written for the product manager first and the
developer second.

The wiki must render with no build step on GitHub, GitLab and in Obsidian:
relative `.md` links with descriptive link text, never `[[wikilinks]]`;
Mermaid for diagrams; SVG files for wireframes; ISO dates `YYYY-MM-DD`.

## Folder layout

Default location `docs/wiki/` in the project. If the user picks another
folder on first build, record it as `wiki_dir` in `wiki.yaml` and use it from
then on.

```
docs/wiki/
  README.md                     home page
  features/<area>/<feature>.md  one page per feature
  features/<area>/<feature>/<sub-slug>.md   sub-feature or elaborated section moved to its own page
  services/<service>.md         only when the project has several services
  glossary.md
  CHANGELOG.md
  progress.md                   kept by track-progress, not a wiki page (optional)
  assets/wireframes/<screen-slug>.svg
  wiki.yaml                     the feature map (see manifest.md)
```

Folder and file names are lowercase, hyphenated slugs of the area, feature,
service or screen name (`Order tracking` → `order-tracking`).

**Checklist**
- Use the folder recorded in `wiki.yaml`, or `docs/wiki/` on first build.
- Group features into areas; one folder per area.
- Create `services/` only for multi-service projects.

## Home page

Template: `templates/home.md`. In this order:

1. Title: `<Product name> wiki`.
2. The version stamp block (see Version stamps).
   If the survey found that the product **doesn't build or a main feature is
   broken** at this commit, add a short `> [!WARNING]` right after the stamp
   saying so in plain words, with links to the pages that explain it. A
   newcomer must not have to dig to learn whether the product works.
3. A 2–4 sentence product summary: what it is, who uses it, the main value.
4. "How to read this wiki", kept as in the template.
5. The feature map: areas as H3, each feature as one line saying what
   question its page answers.
6. Services (multi-service only): a Mermaid service map, then one line per
   service.
7. Links to the glossary and changelog.

The home page and glossary carry no section IDs; IDs belong to feature and
service pages.

**Checklist**
- Every feature and service page is linked from the map; no dead entries.
- Every map entry has its one-line question after the link, not just a link.
- The summary names the product **and who uses it**. If no doc says who, give
  your best reading from the code (language, screens, wording) tagged
  `*(unconfirmed)*`. Never leave the audience out: a product manager's first
  question is who it's for.
- The stamp shows the same commit as `wiki.yaml`.

## Feature pages

Template: `templates/feature.md`. Sections in this order; omit a section that
doesn't apply rather than leaving it empty:

1. Title with the feature ID, then the stamp line (see Version stamps).
2. **Brief** (no heading): 2–4 sentences. What it lets which users do, and the
   most important limit.
3. **User journey**: numbered steps in plain words; a flowchart if it branches.
4. **Screens** (frontend): one H3 per main screen with its wireframe, a
   one-sentence purpose, and how it opens (deeplink, URL route, or "in-app
   only").
5. **How a request flows** (backend): plain paragraph, sequence diagram from
   incoming request (or trigger) to response (or result), takeaway, main
   failure paths in words.
6. **Sub-features**: one H2 each. A sub-feature that needs more than one
   diagram or runs past ~60 lines moves to
   `features/<area>/<feature>/<sub-slug>.md`; the H2 keeps its ID and becomes
   a 2-sentence summary with a link.
7. **Rules and edge cases**: question-shaped H3s ("What happens if the card is
   declined?").
8. **Related**: links to features and services, each with how it relates.
9. **Where it lives**: one line naming where to start ("Start with
   `PlaceOrderHandler`: it holds every ordering rule"; one per side when
   app and service both matter), then class or file names, each with one
   sentence on its role.
10. **Sources**: code paths and docs used.
11. **Open questions and contradictions**: product questions first (what
    the product should do, who decides, risks to users), then a short
    "For developers" list for code-level issues (stale imports, unused code).
12. **Team notes** (only if people added one).

A feature spanning several services links to every service page involved, and
each of those service pages links back.

**Checklist**
- The brief alone would let a product manager explain the feature.
- Business language in the body; technical names only in "Where it lives",
  "Sources" and diagrams.
- Frontend features have screens; backend features have a request flow.
- Every section that doesn't apply is omitted.

## Service pages

Template: `templates/service.md`. For multi-service projects only: what the
service is responsible for in business terms, the features it takes part in,
what it calls and what calls it (and how: request, event, queue, shared
data), external dependencies, and where it lives. A service that lives in
another repository appears only as a node in diagrams and a row in "What it
calls", never as a page.

**Checklist**
- Every feature listed links back to this service from its own page.
- Calls in both directions are consistent with the other service pages.

## Section IDs

Every feature, sub-feature, service, and every heading on a feature or
service page has an ID, so a reader can point anyone, including any AI
assistant, at an exact section.

- **Form:** dotted, lowercase segments of `a-z`, `0-9` and `-`. Feature IDs
  are the feature slug (`checkout`). Service IDs are `svc.` plus the service
  slug (`svc.order`). Section IDs extend the page ID.
- **Standard suffixes on feature pages:** `.journey`, `.screens`
  (each screen `.screens.<screen-slug>`), `.flow`, `.rules` (each question
  `.rules.<question-slug>`), `.related`, `.where`, `.sources`,
  `.open-questions`, `.team-notes`. A sub-feature is `<feature>.<sub-slug>`;
  its subsections are `<feature>.<sub-slug>.<suffix>`.
- **Standard suffixes on service pages:** `.responsibility`, `.features`,
  `.calls`, `.called-by`, `.dependencies`, `.where`.
- **Team notes:** the "Team notes" heading gets `<page id>.team-notes` like
  any section (an update adds it if a person left it off). Headings people
  write *inside* Team notes get no IDs and are not listed in `wiki.yaml`.
- **Where it shows:** as inline code at the very end of the heading line:
  ``## User journey `checkout.journey` ``. The page title carries the
  feature or service ID, and addresses the title and brief together.
- **Stable forever:** once assigned, an ID never changes, even when the heading
  is renamed or the section moves to another page. A deleted section's ID
  moves to `retired_ids` in `wiki.yaml` and is never reused.
- **A renamed heading** keeps its ID; update its `heading` in `wiki.yaml`.
- **A heading a person added without an ID** gets a new ID on the next update,
  built from its heading slug under the right parent.
- **An ID label a person deleted** is restored from `wiki.yaml` by matching
  the heading text (or its position if the text also changed).
- Every ID on a page is listed in `wiki.yaml`, and every ID in `wiki.yaml`
  appears on a page.

**Checklist**
- Every H1–H3 on feature and service pages ends with its ID in backticks,
  except headings inside Team notes.
- No ID appears twice in the wiki, except that a split-out page's title repeats
  the ID of the heading it was moved from; none reuses a retired ID.
- `wiki.yaml` matches the pages exactly.

## Version stamps

- `wiki.yaml` records the full SHA of the commit the wiki describes, and that
  commit's date.
- The home page shows it in the stamp block, with the short SHA (7
  characters), and the hint
  `git rev-list --count <short sha>..HEAD -- . ':(exclude)<wiki folder>'`, because
  a static page can't compute how far behind it is. The wiki folder is
  excluded because the commit that saves the wiki always comes after the
  commit it describes; without the exclusion the count is never 0.
- Each feature and service page has a stamp line: "*Content last changed at
  commit `abc1234` (committed 2026-04-01). Checked against the commit on the
  home page.*" It shows the commit at which that page's content last changed,
  and the date is **that commit's date**. An update that finds nothing to
  change on a page leaves its stamp alone; the home page stamp says which
  commit the whole wiki was checked against. The wording matters: readers
  seeing an older commit on a page must not think the page is out of date.
- Changelog headings use the date of the commit the run described, not the
  day the run happened, so dates agree across the wiki.
- The wiki describes the **committed** state at that commit. Uncommitted
  changes are never documented.

**Checklist**
- Home stamp, `wiki.yaml` and the pages touched in this run show the same commit.

## Certainty and sources

Knowledge comes from two places, in this order:

1. **The code**: what the product actually does today.
2. **Existing docs**: README files, `docs/`, specs, product requirement
   documents (PRDs), architecture decision records (ADRs), API specs, comments
   that explain intent. Mostly useful for *why* a feature exists and *who* it
   is for.

Rules:

- **Guesses are tagged.** Any statement of business intent, purpose, audience
  or reason that you inferred from the code and no doc confirms ends with
  `*(unconfirmed)*`. Example: "Orders over £50 skip the review step, likely to
  speed up trusted corporate accounts *(unconfirmed)*."
- **What the code shows is not a guess.** "Orders over £50 skip the review
  step" needs no tag; it's in the code and cited under Sources.
- **Docs are cited.** A "why" taken from a doc links to that doc under Sources.
- **Contradictions are flagged, not resolved silently.** When a doc and the
  code disagree, describe what the code does and add a line under "Open
  questions and contradictions" naming the doc and the difference.
- **Confirmed statements are kept.** A person confirms a guess by deleting its
  tag. Never re-add a tag a person removed unless the code behind that
  statement changed.

**Checklist**
- Every inferred intent carries `*(unconfirmed)*`.
- Every doc-based claim is cited.
- Every doc/code mismatch is listed.

## Code policy

The wiki describes the product. It is not a copy of the codebase. Agents
writing documentation tend to paste code; don't.

- **Default: no code.** Explain behaviour in plain language instead.
- **Names are fine as pointers.** Class, file and folder names appear in
  "Where it lives", "Sources" and diagrams, each with one sentence on its role.
- **An excerpt only when extremely needed**: when a reader genuinely cannot
  understand the feature without it, such as a deeplink URL pattern or the
  shape of a public API payload a product manager must know. At most about 5
  lines, in a fenced block, with a sentence right before it saying why it's
  there.
- **Never** method bodies, signatures lists, line-by-line logic, stack traces,
  or code in "Where it lives".
- **Never copy secrets**: API keys, tokens, passwords, private URLs with
  credentials, connection strings, or values from `.env` and similar files,
  even inside an excerpt. Describe them instead ("an API key for the payment
  provider, set in the environment").

**Checklist**
- Count the non-Mermaid code blocks; each has a reason sentence and is ≤ ~5 lines.
- No secret-looking value appears anywhere in the wiki.

## Team notes

A feature page may end with `## Team notes `<feature>.team-notes``. People
write it. Never edit, move, reword or delete it, in any workflow, including a
rebuild (carry it over unchanged). The only change allowed is adding the
section's ID to its heading line if a person left it off.

**Checklist**
- Team notes are byte-for-byte unchanged after every run, apart from the ID
  on their heading line.

## Changelog

`CHANGELOG.md` (template `templates/changelog.md`) gets one entry per run
that changed pages, newest first, headed with the date and short commit. Each
line says what changed **in the product**, in plain words, and links the page
("**New:** Saved cards: shoppers can store a card for faster checkout"). Never
list files. The first build's entry is a single line: "Wiki created."

**Checklist**
- One entry per run that changed pages; product terms only.
