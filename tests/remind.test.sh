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

# --- summary ---------------------------------------------------------------
if [ "$FAILS" -eq 0 ]; then echo "# all passed"; exit 0; fi
echo "# $FAILS failed"; exit 1
