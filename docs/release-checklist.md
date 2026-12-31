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

## Topic folder scenarios (0.3.0)

| # | Scenario | Claude Code | Codex | Gemini |
|---|---|---|---|---|
| T1 | First build, several products: products, common, README and technical page per topic | – | – | – |
| T2 | Move a format 1 wiki: IDs, wording, Team notes kept; `progress.md` links fixed | ☑ | – | – |
| T3 | Hand edit survives two updates; elaborated text isn't reported as a hand edit | ☑ | – | – |
| T4 | Protected files (git-crypt, `.env`) never opened | ☑ (a tracked `.env`; not git-crypt) | – | – |
| T5 | "Add developer docs" for one feature; "continue the wiki" after an interruption | – | – | – |

T2 ran on a clone of a 32-page wiki, T3 and T4 on a small app. The last edge-case wording
fixes came after these runs. T1 (several products from scratch) and T5's "continue the
wiki" have not been run.

## Map scenarios (0.4.0)

| # | Scenario | Claude Code | Codex | Gemini |
|---|---|---|---|---|
| M1 | First build: connections shown in the outline, then recorded | ☑ | – | – |
| M2 | "Add connections" on an existing wiki: list first, then written | ☑ | – | – |
| M3 | A deleted connection isn't proposed again; a reworded one is kept | ☑ | – | – |
| M4 | "Record the deployment" without a wiki writes only that file | ☑ | – | – |
| M5 | Updating an older wiki offers to add connections | ☑ | – | – |

Tested 2026-12-31 with Claude Code 2.1.358 (Sonnet), on a toy project with one web page folder
and two services (6 topics). M2 and M5 used that wiki with its map keys removed; the agent could
see the earlier keys in git history, so a wiki that never had them is still to be tried. No
connection to another repository was tried.

## Overlook scenarios (0.5.0)

| # | Scenario | Result |
|---|---|---|
| O1 | In Chromium and Firefox, from a file: hover, select, follow a connection, back, reload, focus, read a page and its diagrams, find, drag, zoom, themes, Escape | ☑ |
| O2 | Two real wikis (20 and 32 topics): every page renders, every diagram draws, no network requests | ☑ |
| O3 | Claude Code, `/project-wiki:overlook`: opens the page and says only "Opened."; asks first when the wiki is behind | ☑ (Sonnet, stand-in browser) |
| O4 | macOS and Windows (Git Bash), and Safari | – |

Tested 2027-01-01 on Linux.

## track-progress scenarios (0.2.0)

| # | Scenario | Claude Code | Codex | Gemini |
|---|---|---|---|---|
| P1 | First run with a seed overview: valid stamp, footer, legend; Next up ≤ 7 lines; done areas collapsed; seed kept; only progress.md written | ☑ | – | – |
| P2 | Incremental update: new plan shows as 📝; report and commit message; no other transcripts read | ☑ | – | – |
| P3 | Hand edits survive: reworded line, `(pinned)` status, hand-written node | ☑ | – | – |
| P4 | Chat decision captured under the right node with `chat <date>` | ☑ | – | – |
| P5 | "What's next" answers from the file and writes nothing | ☑ | ☑ | – |
| P6 | Live reminders: stale message shown once; manual `/compact` blocked once, then allowed | ☑ | – | – |
| P7 | write-wiki update leaves progress.md untouched; home links it | ☑ (rebuild links it; update on a non-standard home page kept the file but didn't add the link) | – | – |

Tested 2026-12-21 with Claude Code 2.1.353 (Sonnet for P1–P5 and P7, Haiku for P6) and Codex CLI 0.177.4 (P5), on throwaway clones of a 77-commit multi-module project and a toy app. P1 cost about US$0.29; each update about US$0.15–0.22.

## Rendering (by a person)

- ☐ A generated wiki pushed to a GitHub branch: pages, Mermaid diagrams and
  wireframes render.
- ☐ The same wiki opened in Obsidian: links, diagrams and images work.

## Release

- ☐ Version bumped in `.claude-plugin/plugin.json` and `gemini-extension.json`.
- ☐ `CHANGELOG.md` has the release section with tested versions.
- ☐ `claude plugin validate .` passes.
- ☐ `sh tests/remind.test.sh`, `sh tests/skill.test.sh`, `sh tests/wiki.test.sh`,
  `sh tests/map.test.sh` and `sh tests/overlook.test.sh`
  pass (also under `dash`).
- ☐ [docs/hook-facts.md](hook-facts.md) re-checked if Claude Code changed hook behaviour.
