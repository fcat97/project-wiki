# Hook facts the reminders rely on

Checked with Claude Code 2.1.353 on Linux, 2026-12-21.

The checks used a throwaway probe plugin loaded with `claude --plugin-dir`. The probe ran in an interactive session driven through a pseudo-terminal, and its screen output was captured.

Re-check these facts when a new Claude Code release changes hook behaviour.

## F1: `systemMessage` from a `Stop` hook is shown to the user. **Verified.**

The hook printed `{"systemMessage":"PROBE-SYSMSG-7731"}` and exited 0. The interactive session then showed this under the reply:

```
  ⎿  Stop says: PROBE-SYSMSG-7731
```

The model doesn't receive it as an instruction: the turn ended normally.

## F2: A `PreCompact` hook can block a manual `/compact` and show why. **Verified, both channels.**

| Channel | What the user saw |
|---|---|
| exit 2 with the message on stderr | `Compaction blocked by PreCompact hook: ["${CLAUDE_PLUGIN_ROOT}/hooks/probe.sh"]: PROBE-EXIT2-4412 blocked` |
| exit 0 with `{"decision":"block","reason":"PROBE-JSONBLOCK-5520"}` | `Compaction blocked by PreCompact hook: ["${CLAUDE_PLUGIN_ROOT}/hooks/probe.sh"]: PROBE-JSONBLOCK-5520` |

In both cases the conversation was not compacted.

`remind.sh` uses the JSON form, so the hook always exits 0.

## F3: `PreCompact` stdout on exit 0 reaches the summary. **Verified.**

The hook printed `In the summary, include the exact phrase ZEBRA-QUILL-9081 verbatim.` The compact summary stored in the transcript began with `Summary:\nZEBRA-QUILL-9081`.

The user also sees that stdout, dimmed, after compaction:

```
PreCompact [...] completed successfully: <stdout>
```

## F4: Input shapes. **Captured.**

The JSON is compact: no spaces after `:` or `,`.

`Stop`:

```json
{"session_id":"…","transcript_path":"/home/…/<session>.jsonl","cwd":"/tmp/pw-probe-repo","prompt_id":"…","permission_mode":"auto","effort":{"level":"medium"},"model":"…","context_window":{"context_window_size":1000000},"hook_event_name":"Stop","stop_hook_active":false,"last_assistant_message":"ok","background_tasks":[],"session_crons":[]}
```

`PreCompact`:

```json
{"session_id":"…","transcript_path":"…","cwd":"…","prompt_id":"…","hook_event_name":"PreCompact","trigger":"manual","custom_instructions":null}
```

Transcript assistant lines carry the context size as:

```json
"usage":{"input_tokens":2,"cache_creation_input_tokens":526,"cache_read_input_tokens":34291,"output_tokens":4,…}
```

The context size is `input_tokens + cache_creation_input_tokens + cache_read_input_tokens` of the latest assistant line.

## F5: Hooks on Windows. **Not verified** (no Windows machine available).

Claude Code on Windows is documented to need Git for Windows, so `sh` should be available. This is unconfirmed.
