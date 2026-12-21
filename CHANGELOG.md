# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## Unreleased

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
