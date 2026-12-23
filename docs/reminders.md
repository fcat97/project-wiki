# Progress reminders (Claude Code only)

The plugin includes a small hook. When the file looks out of date, it shows
you one line. **It never runs the update itself**, because running it
automatically would re-read the conversation and use up your context. The
messages are:

- `📋 Progress may be stale: 3 commit(s) and 1 doc(s) changed since it was last updated. Say "update progress" when ready.`
- `📋 Progress may be stale: it was tracked on another history. Say "update progress" when ready.`
- `📋 This conversation is getting long. Decisions made here may not be in progress.md yet. Say "update progress" before it gets summarised.`
- `📋 progress.md isn't updated. Say "update progress", or run /compact again to skip.`

The last one appears once per session, when you type `/compact` while the
file is stale. Run `/compact` again to go ahead. Automatic summaries are
never stopped. Before any summary, the hook also asks the summary to keep
decisions word for word.

A repository without `progress.md` never gets reminders. The same state is
never reminded twice.

**Settings,** in the `env` block of Claude Code's `settings.json`:

- `PROJECT_WIKI_REMINDERS=off` turns reminders off.
- `PROJECT_WIKI_CONTEXT_TOKENS=150000` changes when a conversation counts as
  long. The value is a number of tokens.

Codex and Gemini have no hooks, so you get no reminders there. Say the phrase
yourself.
