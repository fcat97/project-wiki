# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## Unreleased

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
