# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## 0.5.0 · 2027-01-01

- **See the wiki as a map.** Say **"show the overlook"** and your browser opens a map of every
  feature, service, outside system and other project, with what relies on what. Click a card for
  its docs, open work, releases and source folders, or focus on one to see only its neighbours.
- `/project-wiki:overlook` does the same. If the wiki or `progress.md` is behind the code, it asks
  whether to update first.
- **Nothing to install.** The map is one file, `overlook.html`, in your wiki folder. It works
  offline, makes no network requests, and can be committed or sent to a teammate.

## 0.4.0 · 2026-12-31

- **The wiki records what relies on what.** Each feature and service lists its connections to
  other features, services, outside systems and your other repositories, in a fixed form that a
  tool can draw as a map. See [docs/map-format.md](docs/map-format.md).
- **New phrase: "add connections"** fills them in for a wiki you already have, after showing you
  the list. Your corrections are kept, and a connection you delete isn't proposed again.
- **Deployed versions** go in `docs/deployments.yaml`, written by your release script or when you
  say **"record the deployment"**. It is the one file the skill may write outside the wiki folder.
- Older wikis stay valid without any of this.

## 0.3.0 · 2026-12-23

- **One folder per feature.** `README.md` explains it to the business team, and
  `technical.md` shows engineers how it works: diagrams, connections, environment
  variables, secrets required, and links to tests, deployment guides, specs and plans.
- **Grouped by product.** The home page says which product does what. Features that
  several products share go in `common`. Single-product projects have no extra level.
- **Specs, plans and guides are linked with a state**, such as Current or Partly
  outdated, checked against the code.
- **New phrases:** "add developer docs" and "continue the wiki". The outline also
  offers "READMEs only", to spend less.
- **Older wikis are moved** to the new layout after you approve. IDs, wording and team
  notes are kept, and links in `progress.md` are corrected.
- **Protected files stay closed.** Ignored and encrypted config files are never opened.
- **Fixed:** updates could mistake the skill's own text for your edits, and could forget
  your edits after one update, then overwrite them without telling you.
- Tried by Claude Code agents on throwaway copies of two real projects: moving and
  extending a 32-page wiki, and a first build with an update. Codex and Gemini were not
  tested with this version.

## 0.2.0 · 2026-12-21

- **New `track-progress` skill.** It keeps `docs/wiki/progress.md`: one tree
  of features, tasks and subtasks. Each item shows its status, what it's for,
  links to its design, plan and wiki page, and the decisions that shaped it,
  including decisions made in the conversation. Say "update progress" or
  "what's next".
- **Reminders in Claude Code.** A hook shows one line when `progress.md`
  looks stale: new commits, changed docs, or a long conversation. It also
  stops a hand-typed `/compact` once, so decisions can be saved first, and asks
  every summary to keep decisions word for word. It never runs the update
  itself. Turn it off with `PROJECT_WIKI_REMINDERS=off`.
- **`write-wiki` changes.** It leaves `progress.md` alone, and the home page
  links to it.
- Tested with Claude Code 2.1.353 on Linux, and Codex CLI 0.177.4 for "what's
  next". Gemini was not tested.

## 0.1.0 · 2026-12-14

First release of the `write-wiki` skill.

- Build a business-level wiki of a codebase: features and sub-features,
  user journeys, screens with wireframes and deeplinks, request flows,
  service maps, and where each feature lives in the code.
- Update it incrementally from the commit it records, keeping hand edits
  unless the code behind them changed.
- Stable section IDs, and "elaborate `<id>`" to deepen one section.
- Tested with Claude Code 2.1.346 and Codex CLI 0.174.0 on three real projects.
  Gemini CLI not tested.
