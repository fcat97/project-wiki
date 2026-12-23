# Workflow: elaborate a section

Use when the user asks to expand one section, usually by its ID ("elaborate
`checkout.saved-cards`") or by name ("go deeper on saved cards").
Do the checks in `before-writing.md` first.

Read first: `wiki-format.md`, `manifest.md`, `writing-standard.md`,
`diagrams-and-wireframes.md`.

If `wiki.yaml` says `format: 1`, do the migration first (`workflow-migrate.md`).

## 1. Find the section

1. Read `wiki.yaml`. Find the ID among the features' and services' `id` and
   `sections`. A feature or service ID on its own means its brief and
   overview.
2. **Not found:**
   - **Retired** (in `retired_ids`): say that the section was removed, and
     list the three closest current IDs.
   - **Unknown:** say so and list the three closest IDs by spelling and
     meaning.
   Stop until the user picks one.
   A technical ID when the wiki has READMEs only: offer "add developer docs" for that
   feature instead.
3. **Given a name instead of an ID:** match it against headings in
   `wiki.yaml`. If exactly one matches, use it and tell the user its ID. If
   several match, list them with their IDs and ask which one.

## 2. Check it's current

Run `git diff --name-only <the page's stamp commit>..HEAD -- <the feature's code
paths>` (if the page's stamp is older than `source.commit`, use `source.commit`).
If anything is listed, the feature has changed since the wiki was written.
Tell the user, and suggest updating that feature first ("update the wiki for
<feature>"), because expanding stale content would mix two versions of the
product. Continue only if the user says to.

## 3. Write the deeper version

Re-read the feature's code and sources and write a deeper version of **that
one section only**. If the section was already elaborated and moved to its own
page (`moved_to` in `wiki.yaml`), deepen that page; if there's genuinely
nothing more the code and docs can say, tell the user instead of padding. Add what a newcomer would want next:

- more journey steps and real screen labels;
- edge cases and rules, as question-shaped subsections;
- an extra diagram for a flow the summary skipped;
- a wireframe for a secondary screen;
- the reason behind a rule, from a doc (cited) or tagged `*(unconfirmed)*`.

On a **technical page**, add what an engineer would want next: a second diagram,
another failure path, what a module inside the part is responsible for, or how to
run it locally. Stay with main topics, not functions. If a spec or guide already
says it, link to the right heading instead of copying.

Same writing standard, same code policy (deeper doesn't mean more code). Keep
any hand edits in the section that the code still supports, and never touch
Team notes.

**Size:**

- If the expanded section stays at about 80 lines or fewer, replace it in place.
- If it's longer, move it to its own page,
  `<sub-slug>.md` in the topic's folder, starting with a title that
  carries the same ID. The original heading keeps its ID and becomes a
  2-sentence summary with a link to the new page. New subsections get child
  IDs (`checkout.saved-cards.expiry`).

## 4. Preview and wait

Show the full new text (and the summary that replaces it, if split), plus the
`wiki.yaml` and changelog changes. **Write only after the user approves.**

## 5. Write

1. Write the section (and new page, if split).
2. In `wiki.yaml`: set `elaborated: true` on the section; add any child
   sections; if split, add `moved_to: <new page>` to the section and
   `file: <new page>` to each section on the new page. **Raise `written` by 1**, so
   this text isn't mistaken for a person's edit later. Don't change
   `source.commit`.
3. Update the page's stamp line to the commit in `wiki.yaml` and its date, unless the
   page already shows a newer commit.
4. Add a changelog entry: "**Expanded:** [<section>](<link>): <what detail
   was added>". If the newest entry is for the same commit, add the line there.

## Self-check

- [ ] Only the chosen section (and its new page) changed.
- [ ] The original ID is still on the page; child IDs are new, unique and in
      `wiki.yaml`.
- [ ] Code policy held: no new code beyond an extremely needed excerpt.
- [ ] No secrets: run the build workflow's secret search on the changed
      page(s).
- [ ] Links and images resolve; Mermaid is valid by inspection.

## Report

Tell the user what was added, where it is (with its ID), any new
*unconfirmed* statements, and a suggested commit message:
`docs(wiki): expand <id>`.
