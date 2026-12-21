#!/bin/sh
# Tests for hooks/remind.sh. Run: sh tests/remind.test.sh (also under dash).
# Each test builds a throwaway git repo and feeds the hook fixture JSON.

HERE=$(cd "$(dirname "$0")" && pwd)
HOOK="$HERE/../hooks/remind.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FAILS=0
N=0

export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid
export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
unset PROJECT_WIKI_REMINDERS PROJECT_WIKI_CONTEXT_TOKENS

# --- helpers --------------------------------------------------------------

new_data() { N=$((N + 1)); DATA="$TMP/data-$N"; mkdir -p "$DATA"; }

# mkrepo <name> -> creates a repo with one commit, prints its path
mkrepo() {
  r="$TMP/$1"
  mkdir -p "$r/src" && git -C "$r" init -q && git -C "$r" checkout -q -b main 2>/dev/null
  echo a > "$r/src/a.txt" && git -C "$r" add -A && git -C "$r" commit -qm init
  printf '%s' "$r"
}

commit_change() { # <repo> <count>
  i=0
  while [ "$i" -lt "$2" ]; do
    i=$((i + 1)); echo "$i" >> "$1/src/a.txt"
    git -C "$1" commit -qam "change $i"
  done
}

head_sha() { git -C "$1" rev-parse --short=7 HEAD; }

# write_tracker <repo> <sha> [folders] -> docs/wiki/progress.md
write_tracker() {
  mkdir -p "$1/docs/wiki"
  cat > "$1/docs/wiki/progress.md" <<EOF
# Test progress

> Tracked at \`$2\` on \`main\` · 2026-12-21
> Legend: ✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision

## Next up
- 🟡 something

<!-- track-progress doc-folders: ${3:-docs/plans} -->
EOF
}

json_escape() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

# stop_json <cwd> [session] [transcript]
stop_json() {
  printf '{"session_id":"%s","transcript_path":"%s","cwd":"%s","hook_event_name":"Stop","stop_hook_active":false}' \
    "${2:-s1}" "$(json_escape "${3:-$TMP/none.jsonl}")" "$(json_escape "$1")"
}

# precompact_json <cwd> <trigger> [session] [transcript]
precompact_json() {
  printf '{"session_id":"%s","transcript_path":"%s","cwd":"%s","hook_event_name":"PreCompact","trigger":"%s","custom_instructions":null}' \
    "${3:-s1}" "$(json_escape "${4:-$TMP/none.jsonl}")" "$(json_escape "$1")" "$2"
}

# run_hook <json> -> sets OUT and RC
run_hook() {
  OUT=$(printf '%s' "$1" | CLAUDE_PLUGIN_DATA="$DATA" sh "$HOOK" 2>"$TMP/stderr")
  RC=$?
}

ok() { echo "ok - $1"; }
bad() { echo "not ok - $1: $2"; FAILS=$((FAILS + 1)); }

expect_silent() { # <name>
  if [ "$RC" -eq 0 ] && [ -z "$OUT" ] && [ ! -s "$TMP/stderr" ]; then ok "$1"
  else bad "$1" "rc=$RC out=[$OUT] err=[$(cat "$TMP/stderr")]"; fi
}

expect_contains() { # <name> <text>
  case "$OUT" in
    *"$2"*) if [ "$RC" -eq 0 ]; then ok "$1"; else bad "$1" "rc=$RC"; fi ;;
    *) bad "$1" "missing [$2] in out=[$OUT] err=[$(cat "$TMP/stderr")]" ;;
  esac
}

expect_lacks() { # <name> <text>
  case "$OUT" in
    *"$2"*) bad "$1" "unexpected [$2] in out=[$OUT]" ;;
    *) if [ "$RC" -eq 0 ]; then ok "$1"; else bad "$1" "rc=$RC"; fi ;;
  esac
}

# --- Stop: staleness ------------------------------------------------------

new_data; R=$(mkrepo no-tracker); commit_change "$R" 2
run_hook "$(stop_json "$R")"; expect_silent "no tracker"

new_data; mkdir -p "$TMP/plain"
run_hook "$(stop_json "$TMP/plain")"; expect_silent "not a repo"

new_data; R=$(mkrepo fresh); write_tracker "$R" "$(head_sha "$R")"
git -C "$R" add -A && git -C "$R" commit -qm "progress"
write_tracker "$R" "$(head_sha "$R")"
run_hook "$(stop_json "$R")"; expect_silent "fresh"

new_data; R=$(mkrepo tracker-only); write_tracker "$R" "$(head_sha "$R")"
git -C "$R" add -A && git -C "$R" commit -qm "docs(progress): update"
run_hook "$(stop_json "$R")"; expect_silent "tracker-only commit"

new_data; R=$(mkrepo stale-commit); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 3
run_hook "$(stop_json "$R")"
expect_contains "stale by commit" '"systemMessage"'
expect_contains "stale by commit (count)" '3 commit(s) and 0 doc(s)'
expect_contains "stale by commit (copy)" 'Say \"update progress\" when ready.'

new_data; R=$(mkrepo stale-doc); write_tracker "$R" "$(head_sha "$R")"
touch -t 202001010000 "$R/docs/wiki/progress.md"
mkdir -p "$R/docs/plans" && echo plan > "$R/docs/plans/p.md"
run_hook "$(stop_json "$R")"; expect_contains "stale by doc" '0 commit(s) and 1 doc(s)'

new_data; R=$(mkrepo doc-older); write_tracker "$R" "$(head_sha "$R")"
mkdir -p "$R/docs/plans" && echo plan > "$R/docs/plans/p.md"
touch -t 202001010000 "$R/docs/plans/p.md"
run_hook "$(stop_json "$R")"; expect_silent "doc older than tracker"

new_data; R=$(mkrepo tracker-in-folder); write_tracker "$R" "$(head_sha "$R")" "docs"
run_hook "$(stop_json "$R")"; expect_silent "tracker inside a doc folder is not a changed doc"

new_data; R=$(mkrepo repeat); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 3
run_hook "$(stop_json "$R")"; run_hook "$(stop_json "$R")"; expect_silent "repeat suppressed"
commit_change "$R" 1
run_hook "$(stop_json "$R")"; expect_contains "new state reminds again" '4 commit(s)'

new_data; R=$(mkrepo missing-sha); write_tracker "$R" deadbeef
run_hook "$(stop_json "$R")"; expect_contains "missing sha" 'tracked on another history'

new_data; R=$(mkrepo untracked); write_tracker "$R" "$(head_sha "$R")"
run_hook "$(stop_json "$R")"; expect_silent "untracked tracker"

new_data; R="$TMP/empty"; mkdir -p "$R" && git -C "$R" init -q; write_tracker "$R" 1234567
run_hook "$(stop_json "$R")"; expect_silent "empty repo"

new_data; R=$(mkrepo detached); write_tracker "$R" "$(head_sha "$R")"
git -C "$R" checkout -q --detach; commit_change "$R" 1
run_hook "$(stop_json "$R")"; expect_contains "detached HEAD" '1 commit(s)'

new_data; R=$(mkrepo "my repo"); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 3
run_hook "$(stop_json "$R")"; expect_contains "space in path" '3 commit(s) and 0 doc(s)'

new_data; R=$(mkrepo subdir); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 2
run_hook "$(stop_json "$R/src")"; expect_contains "cwd in a subfolder" '2 commit(s)'

new_data; run_hook 'not json'; expect_silent "bad json"
new_data; run_hook ''; expect_silent "empty stdin"

new_data; R=$(mkrepo off); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 3
OUT=$(stop_json "$R" | PROJECT_WIKI_REMINDERS=off CLAUDE_PLUGIN_DATA="$DATA" sh "$HOOK" 2>"$TMP/stderr"); RC=$?
expect_silent "reminders off"

# --- long conversations and PreCompact ------------------------------------

SUMMARY='When summarising, keep word for word every decision made in this conversation together with its reason, and every item deferred for later or left for the user to do.'

# mk_transcript <file> <context tokens>: a transcript whose last assistant
# line reports <context tokens>; 0 writes no usage at all.
mk_transcript() {
  {
    echo '{"type":"user","message":{"role":"user","content":"hi"}}'
    if [ "$2" -gt 0 ]; then
      echo '{"type":"assistant","message":{"usage":{"input_tokens":5,"cache_creation_input_tokens":5,"cache_read_input_tokens":5,"output_tokens":1}}}'
      printf '{"type":"assistant","message":{"usage":{"input_tokens":2,"cache_creation_input_tokens":1000,"cache_read_input_tokens":%s,"output_tokens":4,"output_tokens_details":{"thinking_tokens":0}}}}\n' $(($2 - 1002))
    else
      echo '{"type":"assistant","message":{"content":"no usage here"}}'
    fi
    echo '{"type":"system","subtype":"turn_duration"}'
  } > "$1"
}

fresh_repo() { R=$(mkrepo "$1"); write_tracker "$R" "$(head_sha "$R")"; }
stale_repo() { R=$(mkrepo "$1"); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 2; }

T_LONG="$TMP/long.jsonl"; mk_transcript "$T_LONG" 160000
T_MID="$TMP/mid.jsonl"; mk_transcript "$T_MID" 20000
T_NONE="$TMP/nousage.jsonl"; mk_transcript "$T_NONE" 0

new_data; fresh_repo long
run_hook "$(stop_json "$R" s1 "$T_LONG")"; expect_contains "long conversation" 'getting long'
expect_contains "long conversation (copy)" 'Decisions made here may not be in progress.md yet. Say \"update progress\" before it gets summarised.'
run_hook "$(stop_json "$R" s1 "$T_LONG")"; expect_silent "long once per session"
run_hook "$(stop_json "$R" s2 "$T_LONG")"; expect_contains "long again in another session" 'getting long'
run_hook "$(precompact_json "$R" auto s1 "$T_LONG")"
run_hook "$(stop_json "$R" s1 "$T_LONG")"; expect_contains "long again after compact" 'getting long'

new_data; fresh_repo short
run_hook "$(stop_json "$R" s1 "$T_MID")"; expect_silent "short conversation"

new_data; fresh_repo nousage
run_hook "$(stop_json "$R" s1 "$T_NONE")"; expect_silent "no usage line"

new_data; fresh_repo threshold
OUT=$(stop_json "$R" s1 "$T_MID" | PROJECT_WIKI_CONTEXT_TOKENS=10000 CLAUDE_PLUGIN_DATA="$DATA" sh "$HOOK" 2>"$TMP/stderr"); RC=$?
expect_contains "threshold setting" 'getting long'

new_data; fresh_repo badthreshold
OUT=$(stop_json "$R" s1 "$T_LONG" | PROJECT_WIKI_CONTEXT_TOKENS=lots CLAUDE_PLUGIN_DATA="$DATA" sh "$HOOK" 2>"$TMP/stderr"); RC=$?
expect_contains "bad threshold falls back to the default" 'getting long'

new_data; stale_repo both
run_hook "$(stop_json "$R" s1 "$T_LONG")"
expect_contains "both reminders (stale)" 'Progress may be stale'
expect_contains "both reminders (long)" 'getting long'
case "$OUT" in *systemMessage*systemMessage*) bad "both reminders in one message" "$OUT" ;; *) ok "both reminders in one message" ;; esac

new_data; stale_repo pc-auto
run_hook "$(precompact_json "$R" auto s1 "$T_LONG")"
if [ "$RC" -eq 0 ] && [ "$OUT" = "$SUMMARY" ]; then ok "precompact auto"; else bad "precompact auto" "rc=$RC out=[$OUT]"; fi

new_data; stale_repo pc-manual
run_hook "$(precompact_json "$R" manual s1 "$T_MID")"
expect_contains "precompact manual blocks" '"decision":"block"'
expect_contains "precompact manual blocks (copy)" "📋 progress.md isn't updated. Say \\\"update progress\\\", or run /compact again to skip."
run_hook "$(precompact_json "$R" manual s1 "$T_MID")"
if [ "$OUT" = "$SUMMARY" ]; then ok "precompact manual blocks once"; else bad "precompact manual blocks once" "out=[$OUT]"; fi

new_data; fresh_repo pc-fresh
run_hook "$(precompact_json "$R" manual s1 "$T_MID")"
if [ "$OUT" = "$SUMMARY" ]; then ok "precompact manual fresh"; else bad "precompact manual fresh" "out=[$OUT]"; fi

new_data; stale_repo pc-after-long
run_hook "$(stop_json "$R" s1 "$T_LONG")"
run_hook "$(precompact_json "$R" manual s1 "$T_LONG")"
if [ "$OUT" = "$SUMMARY" ]; then ok "precompact manual after long reminder"; else bad "precompact manual after long reminder" "out=[$OUT]"; fi

new_data; R=$(mkrepo pc-none)
run_hook "$(precompact_json "$R" manual s1 "$T_LONG")"; expect_silent "precompact no tracker"

# --- review fixes -----------------------------------------------------------

new_data; R=$(mkrepo reedit); mkdir -p "$R/docs/plans"; write_tracker "$R" "$(head_sha "$R")"
touch -t 202001010000 "$R/docs/wiki/progress.md"; echo one > "$R/docs/plans/p.md"
run_hook "$(stop_json "$R")"; expect_contains "doc edit reminds" '1 doc(s)'
touch "$R/docs/wiki/progress.md"                      # the user ran "update progress"
run_hook "$(stop_json "$R")"; expect_silent "fresh after update"
touch -t 203001010000 "$R/docs/plans/p.md"           # edited again, after the update
run_hook "$(stop_json "$R")"; expect_contains "same doc edited again after an update reminds" '1 doc(s)'

new_data; R=$(mkrepo example-only); mkdir -p "$R/examples/demo"
write_tracker "$R" deadbeef; mv "$R/docs/wiki/progress.md" "$R/examples/demo/progress.md"
printf 'format: 1\nsource:\n  commit: deadbeef\nwiki_dir: docs/wiki\n' > "$R/examples/demo/wiki.yaml"
git -C "$R" add -A && git -C "$R" commit -qm example
run_hook "$(stop_json "$R")"; expect_silent "stamped progress.md outside the wiki folder is ignored"

new_data; R=$(mkrepo custom-dir); mkdir -p "$R/handbook"
printf 'format: 1\nsource:\n  commit: abc\nwiki_dir: handbook\n' > "$R/handbook/wiki.yaml"
write_tracker "$R" "$(head_sha "$R")"; mv "$R/docs/wiki/progress.md" "$R/handbook/progress.md"
commit_change "$R" 2
run_hook "$(stop_json "$R")"; expect_contains "tracker in a custom wiki_dir" '2 commit(s)'

new_data; R=$(mkrepo nested-key); write_tracker "$R" "$(head_sha "$R")"; commit_change "$R" 2
J=$(printf '{"session_id":"s1","cwd":"%s","hook_event_name":"Stop","background_tasks":[{"cwd":"/tmp","session_id":"other"}]}' "$(json_escape "$R")")
run_hook "$J"; expect_contains "first occurrence of a key wins over a nested one" '2 commit(s)'

crlf=$(grep -c "$(printf '\r')" "$HOOK"); attr=$(cd "$HERE/.." && git check-attr eol -- hooks/remind.sh | sed 's/.*: //')
if [ "$crlf" = 0 ] && [ "$attr" = lf ]; then ok "hook has LF endings and .gitattributes pins eol=lf"; else bad "hook line endings" "crlf=$crlf eol=$attr"; fi

# --- summary ---------------------------------------------------------------
if [ "$FAILS" -eq 0 ]; then echo "# all passed"; exit 0; fi
echo "# $FAILS failed"; exit 1
