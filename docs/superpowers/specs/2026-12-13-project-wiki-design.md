# project-wiki — Design

*Date: 2026-12-13 · Status: approved by user*

## 1. Intent

When a new developer or product manager joins a project, they need to learn
quickly what the product does, what its features are, how a user moves
through them, and where each feature lives in the code. Today that knowledge
is spread across the code itself, scattered docs, and people's heads.

**project-wiki** is an agent skill that reads a codebase (and whatever
documentation it already has) and writes a **business-level wiki** of the
project: every major feature and its sub-features, organised, each explained
for someone new. The wiki is stamped with the git commit it describes and can
be **updated incrementally** from that commit to the latest one.

**Audience (stated by the user):** new developers and product managers.
**Success:** a newcomer can open the wiki and within about an hour explain
what the product does, find any feature, and know where to start in the code.

## 2. Goals, non-goals, anti-goals

**Goals**
- Document the whole project as features → sub-features, grouped by area.
- Each feature page has: a brief, the user's journey, associated class names,
  and diagrams (flow, sequence, or other) where they help explain it.
- Frontend projects: deeplinks (if any) and a wireframe sketch of each screen.
- Backend projects: the flow from incoming request to outgoing response.
- Microservice projects: how each service relates to the others.
- The whole wiki carries a version aligned to a git commit.
- Incremental update from the recorded commit to the latest commit.
- Readable in a web browser and as plain Markdown, with every feature above
  working in both.
- Written in human-friendly language (see §9).

**Non-goals (v1)**
- Not a code walkthrough. The wiki is a reference for the product, not a
  copy of the codebase; agents tend to paste lots of code into docs, and that
  must not happen. Class/file names are allowed as pointers, each with one
  line on its role. A code snippet, signature or config excerpt is included
  **only when it is extremely needed** to understand the feature (e.g. a
  deeplink URL pattern, a public API payload shape a PM must know), kept to a
  few lines, with a sentence saying why it's there. The default is no code
  (user clarification, 2026-12-13).
- No helper scripts, no runtime dependencies (user chose approach A, §4).
- No interviewing the user for business context during generation (user
  decision: infer from code and existing docs, mark guesses).
- No cross-repository wiki: a service in its own repo gets its own wiki.
- The skill does not commit, push, or publish. It suggests a commit message.
- Not part of JotIt: a separate skill in its own repo (user decision).

**Anti-goals (failure even if it "works")**
- Pages that read like generated API docs or a file tree with prose attached.
- Presenting a guess about business intent as fact.
- A wiki that is silently out of date: the reader can't tell which commit it
  describes.
- An update that wipes out corrections people made by hand.
- Writing anything into `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or other files
  agents load automatically.

## 3. Constraints

- **Rendering:** Markdown + Mermaid + SVG images. Must render with no build
  step on GitHub and GitLab (browser) and in Obsidian; in VS Code via its
  Markdown preview (Mermaid needs an extension there; state this in the README).
- **Portability:** one provider-neutral `SKILL.md` (Agent Skills format) as
  the single source of truth, installable in Claude Code (plugin), Codex
  (skill), and Gemini CLI (extension). Thin host wrappers only. *(Builder's
  call to mirror how JotIt is packaged; no files shared with JotIt.)*
- **No runtime dependencies**; must work on Linux, macOS, Windows. The agent
  may run `git` (required) and read files.
- **Context limits:** whole-project runs on large codebases cannot fit in one
  context. The skill must split work (see §10).

## 4. Approaches considered

| | Approach | Trade-off | Outcome |
|---|---|---|---|
| A | **Instructions only + feature map.** `SKILL.md`, references and page templates; the agent does all the work. A manifest in the wiki maps each feature to the code paths it covers and records the source commit. | No install friction, portable across agents. Quality depends on the agent following instructions; nothing validates output mechanically, so `SKILL.md` needs explicit checklists. | **Chosen by user.** |
| B | A + helper scripts (affected-feature detection from git, link/Mermaid/SVG validation). | More reliable updates and fewer broken diagrams; needs Python/Node and maintenance across three hosts. | Deferred. Validation script is a candidate for later if broken diagrams prove a real problem. |
| C | Full generator tool parsing code per language and building a docs site. | Language-bound, heavy, pulls the wiki toward code structure instead of business features. | Rejected. |

## 5. User experience

### 5.1 Triggers

| Phrase (examples) | Does |
|---|---|
| "document this project as a wiki", "create the project wiki" | First build (§5.2). |
| "update the wiki", "bring the wiki up to date" | Incremental update (§7). |
| "update the wiki for <feature>" | Re-examine one feature regardless of git changes. |
| "elaborate `<id>`", "expand `checkout.saved-cards`" | Deepen one section (§6.6). |

Plus each host's explicit invocation (e.g. `/project-wiki:write-wiki`,
`$write-wiki`). If a wiki already exists, a "create" request is treated as an
update unless the user explicitly asks to rebuild.

### 5.2 First build flow

1. **Check state.** Confirm it's a git repo, note `HEAD`, and warn if the
   working tree has uncommitted changes: the wiki describes the **committed**
   state at `HEAD` only.
2. **Survey.** Detect project kind(s) (§8), languages, entry points, routes,
   screens, services, and existing docs (§6).
3. **Propose the outline** at **summary level by default (user decision):**
   features grouped by business capability, roughly 10–40 feature pages, one
   diagram per main flow (not per endpoint), a wireframe per main screen.
   Exhaustive coverage only if the user asks. Show the user the feature tree (areas →
   features → sub-features), the services (if any), and the pages that will be
   created. Each feature line gets a one-sentence description. The user can
   rename, merge, split, or drop features. **Nothing is written before the
   outline is approved.**
4. **Write.** Produce pages per §6, splitting work per feature (§10).
5. **Self-check** against the checklist in §9.
6. **Report.** Say what was written, how many statements are marked
   *unconfirmed*, any doc/code contradictions found, and suggest a commit
   message such as `docs(wiki): build wiki at a1e6c86`. The user reviews the
   pages via their normal diff tools.

*(Builder/Claude's call: an outline approval instead of full-text previews,
because a first build may produce dozens of pages.)*

## 6. Wiki structure

Default location `docs/wiki/` in the project, committed with the code
*(Claude's call; user may choose another path on first build, recorded in the
manifest)*.

```
docs/wiki/
  README.md            Home: what the product is, who uses it, feature map,
                       service map (if any), version stamp
  features/<area>/<feature>.md
  services/<service>.md     only for multi-service projects
  glossary.md          every domain term, explained once
  CHANGELOG.md         what changed per update, in product terms
  assets/wireframes/<screen>.svg
  wiki.yaml            the feature map / manifest (§7.1)
```

### 6.1 Home page (`README.md`)
- 2–4 sentence product summary: what it is, who it's for, the main value.
- **Version stamp:** "Describes commit `a1e6c86` (2026-12-13)". Also a line
  telling the reader how to check how far behind the wiki is
  (`git rev-list --count a1e6c86..HEAD`), since a static page can't compute it.
- Feature map: areas → features, one line each saying what question the page
  answers, linked.
- Service map (multi-service): Mermaid graph of services and their
  connections (sync calls, events/queues, shared data stores), each node
  linked to its service page.
- A short "How to read this wiki" note explaining the *unconfirmed* tag.

### 6.2 Feature page shape

Ordered for the product manager first, developer details last:

1. **Title + version line** ("Last updated at commit `…`").
2. **Brief:** 2–4 sentences: what the feature does, for whom, the key limit.
3. **User journey:** the steps a user takes, in plain words; a Mermaid
   flowchart when there are branches.
4. **Screens** (frontend): wireframe SVG per screen, plus its deeplink(s) /
   URL routes.
5. **How a request flows** (backend): Mermaid sequence diagram from incoming
   request to outgoing response, naming the components and external systems
   it passes through, with a plain-language walk-through. Includes main
   failure paths (e.g. payment declined) in words.
6. **Sub-features:** each with its own short section (brief, journey/flow if
   distinct). A sub-feature large enough to need its own diagrams gets its own
   page, linked from here *(builder's call on the threshold)*.
7. **Rules and edge cases:** question-shaped headings ("What happens if the
   card is declined?").
8. **Related features / services:** links.
9. **Where it lives:** class/file names, each with one sentence on its role.
   No code snippets here.
10. **Sources:** code paths and docs used; docs cited for any "why".
11. **Open questions / contradictions:** guesses awaiting confirmation that
    matter, and any doc-vs-code mismatches.

Sections that don't apply are omitted, not left empty.

### 6.3 Service page (multi-service)
What the service is responsible for in business terms, which features it
takes part in (links), what it calls and what calls it (sync/async, which
data), its external dependencies, and where it lives.

### 6.4 Diagrams and wireframes
- **Diagrams:** Mermaid only (flowchart, sequence, state, graph) so they
  render on GitHub, GitLab and Obsidian. Keep each under roughly 15 nodes;
  split rather than cram.
- **Wireframes:** low-fidelity SVG written by the agent: grey boxes, labels, real-ish
  text from the UI's strings, a white background rectangle so they're legible
  in dark themes. Derived from layout/component code. Captioned "Sketch, not
  pixel-accurate." Linked from Markdown as images.

### 6.5 Stable section IDs (user decision)
Every feature, sub-feature, service, and section (heading) on a feature or
service page gets an ID, so a person can point anyone, including any LLM, at
an exact section ("elaborate `checkout.saved-cards`").

- **Readable, dotted, hierarchical:** `checkout`, `checkout.saved-cards`,
  `checkout.saved-cards.journey`. Service IDs are prefixed `svc.`
  (`svc.payments`). Lowercase letters, digits and hyphens per segment.
- **Stable forever:** assigned once, never changed when a heading is renamed
  or a section moves, never reused after deletion. Retired IDs are kept in
  the manifest so nobody reuses them.
- **Visible on the page** as inline code right after the heading text:
  ``## Saved cards `checkout.saved-cards` `` *(rendered as a small code label)*.
  Any agent can find a section by searching the wiki for its ID, without
  this skill.
- **Listed in the manifest** with page path and current heading, so an agent
  can jump straight to it.
- **Browser links:** headings also get normal anchors
  (`features/payments/checkout.md#saved-cards-checkoutsaved-cards`, as
  GitHub/GitLab slug them). These may change if a heading is renamed; the
  ID is the stable reference. Obsidian resolves in-page links differently,
  so there the visible ID is the reliable handle. *(Builder's call whether to
  add an explicit HTML anchor `<a id="checkout.saved-cards"></a>` before each
  heading for a stable browser URL; keep it only if it renders cleanly on
  GitHub, GitLab and Obsidian.)*
- The home page and "Related" links use page links; the README explains how
  to use IDs in prompts.

### 6.6 Elaborate a section (user decision)
Trigger: "elaborate `<id>`" (or a feature/section name the skill can match
to one ID; if ambiguous, it asks).

1. Resolve the ID via the manifest. Unknown or retired ID → say so and list
   the closest matches.
2. **Freshness check (Claude's call):** if the feature's code changed since
   the wiki's recorded commit, tell the user and suggest updating that
   feature first, since elaborating on stale content would mix versions.
   Proceed only on their say-so.
3. Re-read the feature's code and sources and write a deeper version of that
   one section: more journey detail, edge cases, extra diagrams, a wireframe
   for a secondary screen. Same writing standard and code policy as
   everywhere else.
4. **Size:** if the expanded section stays readable on the page, replace it in
   place. If it grows too large *(builder's call on the threshold)*, move it
   to its own page; the original section keeps its ID and becomes a short
   summary linking to the new page, and new child sections get child IDs
   (`checkout.saved-cards.expiry`).
5. **Preview the new text** (it's small enough to show in full) and write on
   approval.
6. Mark the section as elaborated in the manifest so later updates keep that
   level of detail when they rewrite it, add a changelog line ("Expanded
   *Saved cards*: expiry and removal rules"), and run the self-check on the
   touched page(s).

Hand edits inside the section follow §7.3: they're kept unless the code
behind them changed.

## 7. Versioning and incremental updates

### 7.1 The manifest (`wiki.yaml`)
Records: wiki format version, the source commit and date, wiki location, and
for every feature/service: its id, page path, title, and the code paths
(folders or file globs) it covers. Also lists docs used as sources, every
section ID (§6.5) with its page and current heading and whether it has been
elaborated (§6.6), and retired IDs. Exact schema is the builder's call; it
must stay human-readable.

### 7.2 Update flow
1. Read `wiki.yaml`; get the recorded commit `C` and current `HEAD`.
2. If `C` is not in the current history (rebase, squash, shallow clone): tell
   the user and offer a full rebuild (outline step included). Don't guess.
3. `git diff --name-status C..HEAD` (plus renames). Map changed paths to
   features via the manifest. Changed docs that are cited as sources also
   mark their features.
4. Changed paths that match **no** feature: decide whether they're a new
   feature, part of an existing one, or irrelevant (tests, build config).
   New features are proposed to the user before being written.
5. Features whose code was **deleted**: propose removal; on approval delete
   the page and record it in the changelog.
6. Show the user the update plan (pages to update / add / remove, one line
   each on why). On approval, rewrite only the affected sections of affected
   pages; update home page maps if needed.
   Existing section IDs are kept; new sections get new IDs; removed sections'
   IDs move to the retired list. Elaborated sections keep their depth.
7. Update `wiki.yaml` commit, version stamps on touched pages, the home page
   stamp, and add a `CHANGELOG.md` entry in product terms ("Checkout now
   supports saved cards"), not file lists.
8. Same self-check and report as §5.2.

If nothing relevant changed, say so and only bump the commit stamp (with
approval).

### 7.3 Preserving human edits
- People confirm a guess by removing its *unconfirmed* tag. An update keeps
  confirmed statements unless the code behind them changed, in which case it
  re-checks them and flags the change in the report.
- A page may have a **"Team notes"** section that the skill never edits.
- Updates edit affected sections in place rather than regenerating whole
  pages.
- **Detecting hand edits (Claude's call):** no markers in pages. The skill
  finds hand edits from git: any change to wiki pages in commits after the
  last commit that changed the source commit in `wiki.yaml`. The update
  therefore requires the wiki folder to be committed; if it has uncommitted
  changes, the skill stops and asks the user to commit or discard them first.
- **Hand edit vs changed code (user decision): code wins.** When the code
  behind a hand-edited section changes, the update rewrites the section to
  match the code and quotes the old hand-written text in its report, so
  nothing is lost silently. Hand edits in sections whose code didn't change
  are never touched.
- **Explicit rebuild over an existing wiki (Claude's call):** "Team notes"
  sections and confirmed statements are carried over where the feature still
  exists; everything else is regenerated.

## 8. Project kinds

The survey detects one or more kinds; a project can be several (e.g. a
monorepo with a web app and services).

- **Frontend (web/mobile/desktop):** features from screens/routes/navigation.
  Deeplinks from the router config, Android manifest intent filters, iOS
  universal/app links, etc. Wireframes per screen.
- **Backend:** features from endpoints/handlers/jobs/consumers, grouped by
  business capability, not by controller. Request→response flow per main
  operation. Background jobs and scheduled tasks are documented as features
  too, with trigger instead of request.
- **Microservices in one repo:** one wiki; a service page per service, a
  service map on the home page, and feature pages for cross-service features
  that link to every service involved (and each service page links back).
- **Microservice in its own repo:** its own wiki; relationships to other
  services are inferred from outgoing clients, API specs, message topics and
  config, and shown as external nodes, without reading other repos.
- **Other (CLI, library, infra):** the same feature-first structure; the
  "journey" is the user's task, and the flow is command/call → result. The
  skill adapts rather than refusing.

## 9. Sources, certainty, and writing

### 9.1 Where knowledge comes from (user decision)
1. **Code first:** what the product actually does.
2. **Existing docs second:** README, specs, PRDs, ADRs, JotIt notes, API
   specs, comments that explain intent. Used mainly for the *why* and who
   it's for, always cited.
3. **Guesses are marked:** any business intent or purpose inferred from code
   and not confirmed by a doc is tagged *(unconfirmed)* inline.
4. **Contradictions are flagged:** when docs and code disagree, the page
   describes the code and notes the mismatch under "Open questions /
   contradictions".

### 9.2 Human-friendly writing (user requirement)
The skill ships its own writing standard (adapted from the same principles as
JotIt, but its own file). Core rules:
- Write for a smart reader with zero context; name the product on every page.
- Answer first; background after.
- Explain every term on first use or link to the glossary; spell out acronyms.
- Concrete beats abstract: example values, real screen labels.
- Short paragraphs, plain sentences, one idea each.
- Say why, with its source; never upgrade a guess into a fact.
- Business language in the body; technical names only in "Where it lives"
  and diagrams.
- No padding ("This page describes…").
- Includes a before/after example in the writing standard.

### 9.3 Self-check checklist (before reporting)
Every feature page: has a brief, journey, sources; contains code only where
it is extremely needed, each excerpt a few lines with a reason given; diagrams are
valid Mermaid syntax by inspection; image links resolve; all internal links
resolve; every inferred intent is tagged; version stamp present. Home page
maps list every page; manifest matches pages on disk; every heading on
feature/service pages shows its ID; IDs are unique, match the manifest, and
none reuses a retired ID.

## 10. Scale

- Survey and outline are done by the main agent from structure, routes,
  manifests and docs, without reading every file.
- Page writing is split per feature: where the host supports subagents, one
  per feature (or a few small features together) with the outline, the
  feature's code paths, the templates and the writing standard as input; the
  main agent then writes the home page, glossary and changelog and runs the
  self-check. Without subagents, features are written one at a time.

## 11. Packaging (repo layout)

```
project-wiki/
  skills/write-wiki/SKILL.md
  skills/write-wiki/references/   writing standard, page templates,
                                  project-kind guides, wireframe guide,
                                  manifest format
  .claude-plugin/  gemini-extension.json   host wrappers
  examples/        a sample generated wiki (frontend + backend)
  docs/            install guides per host
  README.md  CHANGELOG.md  LICENSE
```

Name `project-wiki` / skill `write-wiki` is a working name *(Claude's call;
easy to change before first release)*.

## 12. Acceptance

Run the skill on at least three real projects of different kinds (a frontend
app, a backend service, and a multi-service or mixed monorepo), then:
- *(Claude's call)* a fresh agent with no project context, given only the
  wiki, answers a fixed set of questions per project (what does the product
  do, how does a user do X, where is feature Y in the code); the user
  spot-checks the answers and one or two pages per project;
- make a few commits, run an update, confirm only affected pages change and
  a hand edit plus a removed *unconfirmed* tag survive;
- open the wiki on GitHub and in Obsidian and confirm diagrams and wireframes
  render.

## 13. Left to the builder

- Exact `wiki.yaml` schema, template wording, and file naming/slugs.
- Threshold for splitting a sub-feature into its own page.
- How many features one subagent handles.
- Which sample projects to use for the examples and acceptance.
