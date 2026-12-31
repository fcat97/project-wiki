# Wiki format

The rules for what a wiki written by this skill contains and how each page is
shaped. Templates for every file are in `templates/`.

The wiki has two kinds of reader, and each file is written for one of them:

- **`README.md` files** are for the **business and product team**.
- **`technical.md` files** are for **engineers**, including one in their first
  week.

The wiki must render with no build step on GitHub, GitLab and in Obsidian:
relative `.md` links with descriptive link text, never `[[wikilinks]]`;
Mermaid for diagrams; SVG files for wireframes; ISO dates `YYYY-MM-DD`.

## Folder layout

Default location `docs/wiki/` in the project. If the user picks another
folder on first build, record it as `wiki_dir` in `wiki.yaml` and use it from
then on.

```
docs/wiki/
  README.md                        home: which product does what
  products/<product>/<topic>/
    README.md                      what it is, for the business team
    technical.md                   how it works, for engineers
    <sub-slug>.md                  a section moved to its own page (optional)
  products/common/<topic>/         shared by several products
  glossary.md
  CHANGELOG.md
  progress.md                      kept by track-progress, not a wiki page (optional)
  overlook.html                    the map, built by the overlook skill, not a wiki page (optional)
  assets/wireframes/<screen-slug>.svg
  wiki.yaml                        the feature map (see manifest.md)
```

A project with **one product** uses `features/<topic>/` instead of
`products/<product>/<topic>/`, and has no `common`.

A **topic** is one of:

- a **feature**: something people do with the product;
- a **service**: a program of this repository that runs by itself on a server,
  when the project has several of them;
- the **system overview** (`system-overview`): how all the parts fit together.
  Write it when two or more programs of this repository work together, or there are
  several products. It is also the home for installing and running the whole thing.

A module, library or shared package is **not** a topic. It gets one line in the
system overview's module table and appears in the diagrams of the features that
use it. Write a topic for one only if the user asks.

Folder and file names are lowercase, hyphenated slugs (`Order tracking` →
`order-tracking`). A service's folder ends in what it is (`order-service`,
`voice-job`).

**Checklist**
- Use the folder recorded in `wiki.yaml`, or `docs/wiki/` on first build.
- Every topic folder has a `README.md` and a `technical.md`, unless the user
  chose READMEs only.

## Products and common

A **product** has its own users, its own goal and its own way in (an app, a
window, a web address). Platforms are not products: the Android, desktop and
web versions of one app are one product. A way in with a single feature that
mostly leads people to another product belongs to that product.

Place each topic at the first match:

1. **`common`** if people using two or more products do this same thing
   themselves, under the same rules (signing in with a shared account), or if
   the page compares products. Before deciding, search every product's code for
   it.
2. **`common`** for a service that serves two or more products, and for the
   system overview.
3. Otherwise, the product where the first step of its journey happens. A service
   that serves one product goes in that product.

Shared code, a shared server, or an effect seen in another product never makes a
feature common. If more than a quarter of the features land in `common`, the
products are probably drawn wrongly: check them again.

Within a product, group features under **areas** (Library, Reading, Store) on
the home page when there are more than about six. Areas are headings, never
folders.

## Home page

Template: `templates/home.md`. For the business and product team. In this order:

1. Title: `<Project name> wiki`.
2. The version stamp block (see Version stamps).
   If the survey found that a product **doesn't build or a main feature is
   broken** at this commit, add a short `> [!WARNING]` right after the stamp
   saying so in plain words, with links to the pages that explain it. A
   newcomer must not have to dig to learn whether the product works.
3. A 2–4 sentence summary: what it is, who uses it, the main value.
4. **Products** (several products): a table saying who uses each one and what it
   is for, then a small diagram of what the products hand to each other. Name
   things people know, not servers.
5. **The feature map**: one H2 per product, then `common`; each feature is one
   line saying what question its page answers. Services and the system overview
   come last, under "For engineers".
6. Links to the glossary, the changelog, and `progress.md` when it exists.
7. "How to read this wiki", kept as in the template.

The home page and glossary carry no section IDs; IDs belong to topic pages.

**Checklist**
- Every topic is linked from the home page; no dead entries.
- Every entry has its one-line question after the link, not just a link.
- The summary names the product **and who uses it**. If no doc says who, give
  your best reading from the code (language, screens, wording) tagged
  `*(unconfirmed)*`.
- The stamp shows the same commit as `wiki.yaml`.

## Feature README

Template: `templates/feature.md`. For the business and product team: **no class
names, file paths, endpoints or settings** (deeplinks and web addresses that
people open are fine). Sections in this order; omit a
section that doesn't apply rather than leaving it empty:

1. Title with the feature ID, then the stamp line (see Version stamps).
2. **Brief** (no heading): 2–4 sentences. What it lets which users do, and the
   most important limit.
3. **The link line**: "*For engineers: [how it works](technical.md)*", plus
   "*Status: [progress](…)*" when `progress.md` lists the feature.
4. **User journey**: numbered steps in plain words; a flowchart if it branches.
5. **Screens** (frontend): one H3 per main screen with its wireframe, a
   one-sentence purpose, and how it opens (deeplink, URL route, or "in-app
   only").
6. **Sub-features**: one H2 each. One that needs more than one diagram or runs
   past ~60 lines moves to `<sub-slug>.md` in the same folder; the H2 keeps its
   ID and becomes a 2-sentence summary with a link.
7. **Rules and edge cases**: question-shaped H3s ("What happens if the card is
   declined?").
8. **Related**: links to other features, each with how it relates. Include every feature
   this one connects to (`connections.md`); it may list more.
9. **Open questions**: what the product should do, who decides, risks to users.
10. **Team notes** (only if people added one).

A service's README (`templates/service.md`) is short: the brief and link line,
what it is responsible for and not, what stops working for users when it is
down, and the features that rely on it.

**Checklist**
- The brief alone would let a product manager explain the feature.
- Nothing on the page needs a developer to explain it.

## Technical page

Template: `templates/technical.md`. For engineers. An engineer in their first
week should be able to read it in ten minutes and know how the feature works,
what it needs, and where to start.

**Pictures first.** Every section that can lead with a diagram or a table does;
prose only adds what the picture can't show.

**Keep it short.** Aim for 400–700 words outside diagrams, and never more than about
900. No table over about 8 rows, except settings: there, put the ones
people must set first. If it's longer, link more and explain less.

**Main topics only.** Describe programs, modules and the messages between them.
Never go function by function or class by class.

**Link, don't retell.** When a spec, plan, README or guide already explains
something, link to it with one sentence on what the reader will find there. Write
more only where no document covers it.

Sections in this order; omit what doesn't apply:

1. Title with ID `<topic>.tech`, stamp line, a link back to the README.
2. **In one minute** (no heading): two or three sentences on how it works, then
   a small table of **other names** for the same thing (folder name, cloud name,
   older name), only when they really differ.
3. **Where to start** `.where`: the one file to open first and why, then **at most
   five** more files or folders, each with a few words.
4. **The parts, and where each runs** `.parts`: a flowchart with one box per
   running program, main modules inside. Then a table: part, what it is for,
   where it lives.
5. **How it works, step by step** `.flow`: a sequence diagram from the request
   or trigger to the result, with the main failure path, with checks in the order the code makes them. Timers and
   notifications the README mentions appear here too. A state diagram only
   when something has a lifecycle. If another topic owns the flow, link to it
   instead of drawing it again.
6. **What it connects to** `.connections`: a table of other services and outside
   systems: which direction, how, why, and what happens when it's down. On a feature page,
   list each service with a link, and only what this feature uses it for. Include
   every service and outside system in the topic's `connections` (`connections.md`); it may
   list more, such as incoming calls and databases.
7. **Settings and secrets** `.settings`: see Settings below.
8. **Run and test** `.tests`: links to the main tests, what can be faked locally,
   and the command if a doc or build file states it. Never claim a command was
   run.
9. **Deploy** `.deploy`: what is deployed, where it runs, and a link to the
   guide. No copied steps. **Every feature page has this**: a feature that ships
   inside a service or app says so and links that guide. Say so if the guide disagrees with the code.
10. **Decisions** `.decisions`: one line each: what was chosen, why, and a link to
   the spec, decision record or `progress.md` entry that says so. Add what was
   **built differently from the spec**. Never invent a decision or a reason.
11. **Specs and plans** `.specs`: a table with the state of each (see Specs and
    plans).
12. **Sources** `.sources`: only code or docs that support a claim and aren't named
    above. Usually omitted.
13. **Open questions for engineers** `.tech-questions`: contradictions between
    docs and code, stale code.

The **system overview's** technical page leads with the service map
(`.parts`), then a module map and a table with one line per module (what it is
for, which features use it), then how to run each part, the settings that belong
to no other topic, and every deployment guide.

**Checklist**
- `.parts` has a diagram; a flow that crosses programs has a sequence diagram.
- No list of functions, classes, routes or database columns.
- Nothing copied from a spec that a link would cover.
- The README links here, and this page links back.

## Settings and secrets

- **One full row per setting**, in the topic of the program that reads it: the
  service's if it is a service, otherwise the feature's, otherwise the system
  overview's. Documenting a feature may add rows to a service's page. Search the wiki for the name before adding a row.
- **Columns:** name, what it does, default and the file that sets it, what happens
  without it (only when there is no default), where to set it (name the file or
  console, not just "environment"), secret or not.
- **Other pages that need it** list the name, its effect there, and a link to
  the full row, not the default: two copies will disagree. A limit users notice is
  stated on the README as a rule.
- A value that must match in two programs says so in the row.
- **Secrets:** the name, what it unlocks, and where to get it (a doc, or "ask a
  maintainer"). Never a value, not even an example that looks real.
- Take names from code that reads them, typed declarations, `*.example` files and
  docs. **Never open a protected file**, not even for the names (see
  `before-writing.md`).

## Specs and plans

Every link to a spec, plan or deployment guide carries a state:

| State | Use it when |
|---|---|
| Current | you compared a main claim with the code, and it matches |
| Partly outdated | a main claim no longer matches; name it in a few words |
| Replaced | a newer document or design took over; link it |
| Not built | the code for it doesn't exist |
| Not checked | you didn't compare it with the code (the normal state) |

Check a document only when it is cheap to do, or a page relies on it. Don't copy the
document's own status line; it is often wrong. Use "Not checked"
rather than guess. List at most about five documents per topic, most useful
first. A document belongs to the topic it shaped most; other topics link there.

## Section IDs

Every topic, sub-feature, and every H1–H3 on a topic page (and any H4 that
"elaborate" adds) has an ID, so a reader can point anyone, including any AI
assistant, at an exact section.

- **Form:** dotted, lowercase segments of `a-z`, `0-9` and `-`. Feature IDs
  are the feature slug (`checkout`). Service IDs are `svc.` plus the service
  slug (`svc.order`). Section IDs extend the page ID.
- **Standard suffixes on a README:** `.journey`, `.screens` (each screen
  `.screens.<screen-slug>`), `.rules` (each question `.rules.<question-slug>`),
  `.related`, `.open-questions`, `.team-notes`. A sub-feature is
  `<feature>.<sub-slug>`; its subsections are `<feature>.<sub-slug>.<suffix>`.
  A service README has `.responsibility`, `.when-down` and `.features`.
- **Standard suffixes on a technical page:** `.tech` (its title), `.parts`,
  `.flow`, `.connections`, `.settings`, `.tests`, `.deploy`, `.decisions`,
  `.specs`, `.where`, `.sources`, `.tech-questions`, `.tech-notes` (its Team
  notes). The system overview adds `.modules`. Never use a standard suffix as a
  sub-feature's slug.
- **Older wikis** may also have `.calls`, `.called-by` and `.dependencies` on
  service pages. Keep them as H3s under "What it connects to".
- **Team notes:** the "Team notes" heading gets `<page id>.team-notes` like
  any section (an update adds it if a person left it off); on a technical page
  it is `<topic>.tech-notes`. Headings people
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
- Every H1–H3 on topic pages ends with its ID in backticks,
  except headings inside Team notes.
- No ID appears twice in the wiki, except that a split-out page's title repeats
  the ID of the heading it was moved from; none reuses a retired ID.
- `wiki.yaml` matches the pages exactly.

## Version stamps

- `wiki.yaml` records the full SHA of the commit the wiki describes, and that
  commit's date.
- The home page shows it in the stamp block, with the short SHA (7
  characters), and the hint
  `git rev-list --count <short sha>..HEAD -- . ':(exclude)<wiki folder>' ':(exclude)docs/deployments.yaml'`, because
  a static page can't compute how far behind it is. The wiki folder is
  excluded because the commit that saves the wiki always comes after the
  commit it describes; without the exclusion the count is never 0.
- Each README, technical page and split-out page of a topic has a stamp line: "*Content last changed at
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
- Home stamp, `wiki.yaml` and the pages touched in this run show the same commit
  (except after a single-feature update, where only that feature's pages move).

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
  step" needs no tag; it's in the code, and the technical page says where.
- **Docs are cited.** A "why" taken from a doc names that doc in the sentence or
  on the topic's technical page.
- **Contradictions are flagged, not resolved silently.** When a doc and the
  code disagree, describe what the code does and add a line under "Open
  questions for engineers" naming the doc and the difference. If it affects users
  or needs a business decision, put it in the README's "Open questions".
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
- **Names are fine as pointers on technical pages.** Program, module, folder and
  a few key file names, each with a few words on its role. None in a README.
- **An excerpt only when extremely needed**: when a reader genuinely cannot
  understand the feature without it, such as a deeplink URL pattern or the
  shape of a public API payload a product manager must know. At most about 5
  lines, in a fenced block, with a sentence right before it saying why it's
  there.
- **Never** method bodies, signatures lists, line-by-line logic, stack traces,
  or lists of functions.
- **Never copy secrets**: API keys, tokens, passwords, private URLs with
  credentials, connection strings, or values from `.env` and similar files,
  even inside an excerpt. Describe them instead ("an API key for the payment
  provider, set in the environment").

**Checklist**
- Count the non-Mermaid code blocks; each has a reason sentence and is ≤ ~5 lines.
- No secret-looking value appears anywhere in the wiki.

## Team notes

A topic page may end with a "Team notes" section. People
write it. Never edit, move, reword or delete it, in any workflow, including a
rebuild (carry it over unchanged). Removing a whole topic is the one exception: quote
its notes in the plan, and delete them only if the user approves. Only two changes are allowed: adding the
section's ID to its heading line if a person left it off, and correcting a link's
target when the linked wiki page has moved.

**Checklist**
- Team notes are byte-for-byte unchanged after every run, apart from the ID on
  their heading line and the targets of links to moved pages.

## Changelog

`CHANGELOG.md` (template `templates/changelog.md`) gets one entry per run
that changed pages, newest first, headed with the date and short commit. Each
line says what changed **in the product**, in plain words, and links the page
("**New:** Saved cards: shoppers can store a card for faster checkout"). Never
list files. The first build's entry is a single line: "Wiki created."

**Checklist**
- One entry per run that changed pages; product terms only.
