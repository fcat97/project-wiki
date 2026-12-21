---
name: write-wiki
description: >-
  Write, update or expand a business-level wiki of the current codebase for
  new developers and product managers: every major feature and sub-feature
  with a brief, the user's journey, screens and deeplinks, request flows,
  service relationships, diagrams, wireframes and the classes involved,
  versioned to a git commit. Use when the user says "document this project
  as a wiki", "create the project wiki", "update the wiki", "bring the wiki
  up to date", "update the wiki for <feature>" or "elaborate <section id>".
  Do not use for editing a README, writing API reference docs, adding code
  comments, or taking notes of a conversation (to track progress, plans and
  decisions, use track-progress).
---

# Write wiki

You write and maintain a wiki that explains a software project **from a
business perspective**, for new developers and product managers who want to
understand it quickly. It lives in the project (default `docs/wiki/`), is
stamped with the git commit it describes, and is updated incrementally as the
code changes.

## When to use

- **Build:** there's no wiki yet and the user asks for one.
- **Update:** a wiki exists (`wiki.yaml` in the wiki folder) and the user asks
  to bring it up to date, or to update one feature.
- **Elaborate:** the user asks to expand a section, usually by its ID
  (`checkout.saved-cards`) or by name.

Not for: READMEs, API reference docs, code comments, conversation notes.
To track progress, plans and decisions, use the track-progress skill.

`progress.md` in the wiki folder belongs to track-progress, not to this skill.
It is not a wiki page: never edit, delete or list it in `wiki.yaml`, and never
treat its changes as hand edits.

## Pick the workflow

1. Look for `docs/wiki/wiki.yaml`. If it's not there, search the repository
   for a `wiki.yaml` whose first lines contain `format:` and `source:`; its
   folder is the wiki folder.
2. Choose:
   - The request names an ID or asks to expand or elaborate a section →
     [references/workflow-elaborate.md](references/workflow-elaborate.md).
   - No wiki exists → [references/workflow-build.md](references/workflow-build.md).
   - A wiki exists → [references/workflow-update.md](references/workflow-update.md).
     This includes "create the wiki" when one already exists: tell the user a
     wiki is already there and update it. Rebuild from scratch only if the
     user explicitly asks for a rebuild (the build workflow covers what a
     rebuild carries over).
3. Read the workflow file and every reference it lists **before** doing
   anything else. They are the full rules:
   - [references/wiki-format.md](references/wiki-format.md): folder layout, page shapes, section IDs, version stamps, certainty, code policy
   - [references/manifest.md](references/manifest.md): the `wiki.yaml` feature map
   - [references/writing-standard.md](references/writing-standard.md): how to write for newcomers
   - [references/diagrams-and-wireframes.md](references/diagrams-and-wireframes.md): Mermaid diagrams, request flows, service maps, wireframes
   - [references/project-kinds.md](references/project-kinds.md): how to survey frontend, backend, multi-service and other projects
   - Templates for every file: `references/templates/`

**If you cannot read these files** (the host may not allow reading the
skill's own folder), tell the user once that the skill needs read access to
its folder and how to grant it on their host (for example, approve the read
when asked, or add the skill folder to the allowed directories). Then
continue with the rules in this file, and say in your report that the full
references were unavailable.

## Rules that always apply

- **Business first.** Write for a product manager first and a developer
  second. Briefs, journeys, screens and flows in plain language; class and
  file names in "Where it lives", "Sources" and diagrams.
- **No code walkthroughs.** Default: no code. A short excerpt (≤ ~5 lines)
  only when a reader truly can't understand the feature without it, with a
  sentence saying why. Never copy secrets.
- **Code first, docs second.** Describe what the code does. Use existing docs
  for why and for whom, and cite them. Tag every inferred intent
  `*(unconfirmed)*`. List doc/code contradictions; never resolve them
  silently.
- **Section IDs.** Every heading on feature and service pages ends with its
  stable ID in backticks. IDs never change and are never reused.
- **Committed state only.** The wiki describes a commit, recorded in
  `wiki.yaml` and on the pages.
- **Summary level by default:** about 10–40 feature pages, one diagram per
  main flow, a wireframe per main screen, unless the user asks for more.
- **Approval before writing.** Show the outline (build), the update plan
  (update) or the new text (elaborate), and write only after the user
  approves.
- **Code wins on update.** When the code behind a hand-edited section
  changed, rewrite the section and quote the old text in your report. Never
  touch "Team notes".

## Never

- Write anything outside the wiki folder.
- Write to `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or any other file agents
  load automatically.
- Commit, push, or publish. Suggest a commit message instead.
- Document uncommitted changes, or files outside the repository.
- Copy secrets (keys, tokens, passwords, connection strings) into the wiki.
- Reuse a retired ID or change an existing one.
- Present a guess as fact.
