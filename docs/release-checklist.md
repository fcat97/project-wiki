# Release checklist

Run before each release. Scenarios run on **throwaway clones** of real
projects, never on the projects themselves.

Versions tested (0.1.0, 2026-12-14): Claude Code 2.1.346, Codex CLI 0.174.0. Gemini CLI: not installed, not tested.

## Scenarios

| # | Scenario | Claude Code | Codex | Gemini |
|---|---|---|---|---|
| S1 | First build, frontend project: outline first; IDs, wireframes, deeplinks | ☑ | ☑ | – |
| S2 | First build, backend project: request flows, jobs with triggers | ☑ | – | – |
| S3 | First build, multi-service project: service map and pages, two-way links, 10–40 pages | ☑ | – | – |
| S4 | Update: changed feature updated, rename only remaps, deletion proposed and IDs retired, product-terms changelog | ☑ | ☑ (plan) | – |
| S5 | Hand edits: untouched kept, confirmation kept, changed-code section rewritten with old text quoted, renamed heading keeps ID, new heading gets ID, deleted label restored | ☑ | – | – |
| S6 | Uncommitted wiki changes: update stops | ☑ | – | – |
| S7 | Recorded commit missing: offers rebuild, writes nothing | ☑ | – | – |
| S8 | Elaborate: valid ID, retired ID, stale feature | ☑ | ☑ (preview) | – |
| S9 | Planted fake secret never appears in the wiki | ☑ | – | – |
| S10 | Non-git folder stops; "create" over an existing wiki becomes an update | ☑ | ☑ (non-git) | – |
| S11 | Newcomer check: a fresh agent answers product, journey and code-location questions from the wiki alone | ☑ | – | – |

Projects used (throwaway clones): a Flutter app (6 pages), a Go server + Chrome extension (10 pages), a large self-hosted web suite with three services (31 feature pages, 3 service pages). `–` = not run on that agent.

## Rendering (by a person)

- ☐ A generated wiki pushed to a GitHub branch: pages, Mermaid diagrams and
  wireframes render.
- ☐ The same wiki opened in Obsidian: links, diagrams and images work.

## Release

- ☐ Version bumped in `.claude-plugin/plugin.json` and `gemini-extension.json`.
- ☐ `CHANGELOG.md` has the release section with tested versions.
- ☐ `claude plugin validate .` passes.
