# Release checklist

Run before each release. Scenarios run on **throwaway clones** of real
projects, never on the projects themselves.

Versions tested: *(fill in: Claude Code, Codex CLI, Gemini CLI versions)*

## Scenarios

| # | Scenario | Claude Code | Codex | Gemini |
|---|---|---|---|---|
| S1 | First build, frontend project: outline first; IDs, wireframes, deeplinks | ☐ | ☐ | ☐ |
| S2 | First build, backend project: request flows, jobs with triggers | ☐ | ☐ | ☐ |
| S3 | First build, multi-service project: service map and pages, two-way links, 10–40 pages | ☐ | ☐ | ☐ |
| S4 | Update: changed feature updated, rename only remaps, deletion proposed and IDs retired, product-terms changelog | ☐ | ☐ | ☐ |
| S5 | Hand edits: untouched kept, confirmation kept, changed-code section rewritten with old text quoted, renamed heading keeps ID, new heading gets ID, deleted label restored | ☐ | ☐ | ☐ |
| S6 | Uncommitted wiki changes: update stops | ☐ | ☐ | ☐ |
| S7 | Recorded commit missing: offers rebuild, writes nothing | ☐ | ☐ | ☐ |
| S8 | Elaborate: valid ID, retired ID, stale feature | ☐ | ☐ | ☐ |
| S9 | Planted fake secret never appears in the wiki | ☐ | ☐ | ☐ |
| S10 | Non-git folder stops; "create" over an existing wiki becomes an update | ☐ | ☐ | ☐ |
| S11 | Newcomer check: a fresh agent answers product, journey and code-location questions from the wiki alone | ☐ | ☐ | ☐ |

## Rendering (by a person)

- ☐ A generated wiki pushed to a GitHub branch: pages, Mermaid diagrams and
  wireframes render.
- ☐ The same wiki opened in Obsidian: links, diagrams and images work.

## Release

- ☐ Version bumped in `.claude-plugin/plugin.json` and `gemini-extension.json`.
- ☐ `CHANGELOG.md` has the release section with tested versions.
- ☐ `claude plugin validate .` passes.
