---
name: write-wiki
description: >-
  Write, update or expand a wiki of the current codebase, one folder per
  feature or service, grouped by product: a README for the business and
  product team (what it is, user journey, screens, rules) and a technical page
  for engineers (diagrams, how parts connect, environment variables and
  secrets needed, links to tests, deployment guides, specs and plans),
  versioned to a git commit. Use when the user says "document this project as a
  wiki", "create the project wiki", "update the wiki", "update the wiki for
  <feature>", "add developer docs", "write technical docs for <feature>",
  "continue the wiki", "add connections", "elaborate <section id>" or
  "record the deployment". Do not use for editing a single README, API
  reference docs, code comments, or notes of a conversation (to track
  progress, plans and decisions, use track-progress).
---

# Write wiki

You write and maintain a wiki that explains a software project to two groups:
the **business and product team**, and **engineers**, including one in their first
week. Every feature or service has its own folder: `README.md` says what it is, and
`technical.md` beside it shows how it works. Folders are grouped by product. The
wiki lives in the project (default `docs/wiki/`), is stamped with the git commit it
describes, and is updated incrementally as the code changes.

## When to use

- **Build:** there's no wiki yet and the user asks for one.
- **Update:** a wiki exists (`wiki.yaml` in the wiki folder) and the user asks
  to bring it up to date, or to update one feature.
- **Add technical pages:** the wiki has READMEs only, or a moved older wiki has
  thin technical pages.
- **Add connections:** a wiki exists, but `wiki.yaml` doesn't say what each topic relies on.
- **Elaborate:** the user asks to expand a section, usually by its ID
  (`checkout.saved-cards`) or by name.
- **Record the deployment:** the user released something by hand and wants it noted.

Not for: READMEs, API reference docs, code comments, conversation notes.
To track progress, plans and decisions, use the track-progress skill.

`progress.md` in the wiki folder belongs to track-progress, not to this skill.
It is not a wiki page: link to it, but never edit, delete or list it in
`wiki.yaml`, and never treat its changes as hand edits. One exception: when pages
move, correct the targets of its links to them.

`overlook.html` there is the map, built from the wiki by the overlook skill. Never read, edit or
list it. After any run that wrote to the wiki, rebuild it with that skill's `build.sh` (without
`--open`) if the file exists. If it doesn't, end the report with: say "show the overlook" to see the map.

## Pick the workflow

1. Look for `docs/wiki/wiki.yaml`. If it's not there, search the repository
   for a `wiki.yaml` whose first lines contain `format:` and `source:`; its
   folder is the wiki folder.
2. Choose, taking the first that fits:
   - "Record the deployment" → [references/deployments.md](references/deployments.md),
     "Record the deployment". It needs no wiki; skip step 3.
   - No wiki exists, whatever the request →
     [references/workflow-build.md](references/workflow-build.md), from step 1.
   - The user explicitly asks to rebuild from scratch → build workflow, "Rebuild over
     an existing wiki".
   - `wiki.yaml` says `format: 1` →
     [references/workflow-migrate.md](references/workflow-migrate.md). It ends by
     asking the user to commit. Stop there; do what they first asked for when
     they come back.
   - Its `todo` list isn't empty, or the user says "continue the wiki" → build
     workflow, step 1.7.
   - "Add developer docs" or "write technical docs for <feature>" → build workflow,
     "Adding technical pages later".
   - "Add connections" → [references/connections.md](references/connections.md), "Adding
     them to an existing wiki".
   - The request names an ID or asks to expand or elaborate a section →
     [references/workflow-elaborate.md](references/workflow-elaborate.md).
   - A wiki exists → [references/workflow-update.md](references/workflow-update.md).
     This includes "create the wiki" when one already exists: tell the user a
     wiki is already there and update it.
3. Read the workflow file and every reference it lists **before** doing
   anything else. They are the full rules:
   - [references/before-writing.md](references/before-writing.md): protected files, and keeping people's edits safe. **Every run starts here**
   - [references/wiki-format.md](references/wiki-format.md): folder layout, products and common, page shapes, settings, spec states, section IDs, version stamps, certainty, code policy
   - [references/manifest.md](references/manifest.md): the `wiki.yaml` feature map
   - [references/connections.md](references/connections.md): what relies on what, across topics and repositories
   - [references/writing-standard.md](references/writing-standard.md): how to write for newcomers
   - [references/diagrams-and-wireframes.md](references/diagrams-and-wireframes.md): Mermaid diagrams, parts and flow diagrams, service maps, wireframes
   - [references/project-kinds.md](references/project-kinds.md): how to survey each kind of project
   - Templates for every file: `references/templates/`

**If you cannot read these files** (the host may not allow reading the
skill's own folder), tell the user once that the skill needs read access to
its folder and how to grant it on their host (for example, approve the read
when asked, or add the skill folder to the allowed directories). Then
continue with the rules in this file, and say in your report that the full
references were unavailable.

## Rules that always apply

- **Two readers, two files.** READMEs use business language only: no class names,
  file paths, endpoints or settings. Those belong on `technical.md`.
- **Pictures first on technical pages**, starting with what runs where.
- **Main topics only, and short.** A technical page is 400–700 words outside diagrams.
  Never describe function by function or class by class.
- **Link, don't retell.** Specs, plans and guides already hold the detail. Link
  them with a state (current, partly outdated, replaced, not built, not checked).
- **One home per fact.** Each setting has one full row in the whole wiki; other
  pages link to it.
- **Group by product.** Something is `common` only when people of several products
  use it themselves, or a service serves several products.
- **No code walkthroughs.** Default: no code. A short excerpt (≤ ~5 lines)
  only when a reader truly can't understand the feature without it, with a
  sentence saying why. Never copy secrets.
- **Code first, docs second.** Describe what the code does. Use existing docs
  for why and for whom, and cite them. Tag every inferred intent
  `*(unconfirmed)*`. List doc/code contradictions; never resolve them
  silently.
- **Section IDs.** Every heading on topic pages ends with its
  stable ID in backticks. IDs never change and are never reused.
- **Committed state only.** The wiki describes a commit, recorded in
  `wiki.yaml` and on the pages.
- **Summary level by default:** about 10–40 topics, one diagram per
  main flow, a wireframe per main screen, unless the user asks for more.
- **Approval before writing.** Show the outline (build), the update plan
  (update) or the new text (elaborate), and write only after the user
  approves.
- **Code wins on update.** When the code behind a hand-edited section
  changed, rewrite the section and quote the old text in your report. Never
  touch "Team notes".

## Never

- Write anything outside the wiki folder. The one exception is `docs/deployments.yaml`, and
  only for "record the deployment".
- Write to `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or any other file agents
  load automatically.
- Commit, push, or publish. Suggest a commit message instead.
- Document uncommitted changes, or files outside the repository.
- Open ignored or encrypted config files (`.env`, git-crypt, sops), even for names.
- Copy secrets (keys, tokens, passwords, connection strings) into the wiki.
- Reuse a retired ID or change an existing one.
- Present a guess as fact.
