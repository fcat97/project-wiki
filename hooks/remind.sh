#!/bin/sh
# project-wiki reminder hook (Claude Code).
#
# Reminds the user when progress.md looks stale. It only prints reminders:
# it never writes into the project and never makes the agent act. Every
# unexpected condition exits 0 silently.
#
# Settings: PROJECT_WIKI_REMINDERS=off turns reminders off.
#           PROJECT_WIKI_CONTEXT_TOKENS sets the long-conversation threshold
#           (default 150000).

[ "${PROJECT_WIKI_REMINDERS:-on}" = off ] && exit 0
command -v git >/dev/null 2>&1 || exit 0

INPUT=$(cat 2>/dev/null | tr '\n\r' '  ') || exit 0
DATA_DIR=${CLAUDE_PLUGIN_DATA:-${HOME:-/tmp}/.cache/project-wiki}
STATE_FILE="$DATA_DIR/remind-state"
TAB=$(printf '\t')

MSG_STALE='📋 Progress may be stale: %s commit(s) and %s doc(s) changed since it was last updated. Say "update progress" when ready.'
MSG_OTHER='📋 Progress may be stale: it was tracked on another history. Say "update progress" when ready.'
MSG_LONG='📋 This conversation is getting long. Decisions made here may not be in progress.md yet. Say "update progress" before it gets summarised.'
MSG_BLOCK='📋 progress.md isn'"'"'t updated. Say "update progress", or run /compact again to skip.'
SUMMARY_INSTRUCTION='When summarising, keep word for word every decision made in this conversation together with its reason, and every item deferred for later or left for the user to do.'

THRESHOLD=${PROJECT_WIKI_CONTEXT_TOKENS:-150000}
case "$THRESHOLD" in ''|*[!0-9]*) THRESHOLD=150000 ;; esac

# json_field <name>: the unescaped string value of the first "<name>" key in
# INPUT, or empty. The first occurrence is the top-level key: Claude Code
# writes top-level fields before nested arrays such as background_tasks.
json_field() {
  printf '%s' "$INPUT" | K="$1" awk '{
    s = $0
    if (!match(s, "\"" ENVIRON["K"] "\"[ \t]*:[ \t]*\"")) exit
    s = substr(s, RSTART + RLENGTH); out = ""
    while (length(s) > 0) {
      c = substr(s, 1, 1)
      if (c == "\"") break
      if (c == "\\") {
        c = substr(s, 2, 1)
        if (c == "n") c = "\n"; else if (c == "t") c = "\t"
        s = substr(s, 3)
      } else s = substr(s, 2)
      out = out c
    }
    printf "%s", out
    exit
  }'
}

# has_stamp <file>: true when one of its first 5 lines is a tracker stamp.
has_stamp() {
  head -n 5 "$1" 2>/dev/null | grep -Eq '^> Tracked at `[0-9a-f]{7,40}`'
}

# find_tracker <repo_root>: the tracker path relative to the root, or empty.
# Same rule as the skill: <wiki_dir>/progress.md, where wiki_dir comes from a
# write-wiki manifest (wiki.yaml with format: and source:), else docs/wiki.
find_tracker() {
  if has_stamp "$1/docs/wiki/progress.md"; then
    printf '%s' docs/wiki/progress.md; return
  fi
  git -C "$1" -c core.quotePath=false ls-files --cached --others --exclude-standard \
    -- 'wiki.yaml' '*/wiki.yaml' 2>/dev/null |
    while IFS= read -r y; do
      head -n 5 "$1/$y" 2>/dev/null | grep -q '^format:' || continue
      head -n 5 "$1/$y" 2>/dev/null | grep -q '^source:' || continue
      dir=$(sed -n -E 's/^wiki_dir:[[:space:]]*["'"'"']?([^"'"'"'#]*[^"'"'"'#[:space:]])["'"'"']?.*/\1/p' "$1/$y" | head -n 1)
      [ -n "$dir" ] || continue
      if has_stamp "$1/$dir/progress.md"; then printf '%s' "$dir/progress.md"; break; fi
    done
}

# tracked_sha <tracker_file>: the stamp's SHA, or empty.
tracked_sha() {
  head -n 5 "$1" 2>/dev/null |
    sed -n -E 's/^> Tracked at `([0-9a-f]{7,40})`.*/\1/p' | head -n 1
}

# doc_folders <tracker_file>: one folder per line, from the footer.
doc_folders() {
  grep -E '^<!-- track-progress doc-folders:' "$1" 2>/dev/null | tail -n 1 |
    sed -E 's/^<!-- track-progress doc-folders:[[:space:]]*//; s/[[:space:]]*-->.*$//' |
    tr ',' '\n' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' | grep -v '^$'
}

# changed_docs <root> <tracker>: uncommitted doc files changed after the
# tracker was last written, one per line, sorted.
changed_docs() {
  folders=$(doc_folders "$1/$2")
  [ -n "$folders" ] || return 0
  # shellcheck disable=SC2086 # folders are split on newlines below
  (
    IFS='
'
    set -f
    git -C "$1" -c core.quotePath=false ls-files --modified --others --exclude-standard -- $folders 2>/dev/null
    git -C "$1" -c core.quotePath=false diff --cached --name-only -- $folders 2>/dev/null
  ) | sort -u | while IFS= read -r f; do
    [ "$f" = "$2" ] && continue
    [ -f "$1/$f" ] || continue
    [ -n "$(find "$1/$f" -newer "$1/$2" 2>/dev/null)" ] && printf '%s\n' "$f"
  done
}

# stale_counts <root> <tracker> <sha>: prints "<commits> <docs>" or "other".
stale_counts() {
  full=$(git -C "$1" rev-parse -q --verify "$3^{commit}" 2>/dev/null)
  if [ -z "$full" ] || ! git -C "$1" merge-base --is-ancestor "$full" HEAD 2>/dev/null; then
    echo other; return
  fi
  commits=$(git -C "$1" rev-list --count "$full..HEAD" -- . ":(exclude)$2" 2>/dev/null) || commits=0
  docs=$(changed_docs "$1" "$2" | grep -c . )
  echo "$commits $docs"
}

state_get() {
  [ -f "$STATE_FILE" ] || return 0
  K="$1" awk -F "$TAB" '$1 == ENVIRON["K"] { v = $2 } END { printf "%s", v }' "$STATE_FILE"
}

state_set() {
  mkdir -p "$DATA_DIR" 2>/dev/null || return 0
  tmp="$STATE_FILE.$$"
  { [ -f "$STATE_FILE" ] && K="$1" awk -F "$TAB" '$1 != ENVIRON["K"]' "$STATE_FILE"
    printf '%s\t%s\n' "$1" "$2"; } > "$tmp" 2>/dev/null && mv "$tmp" "$STATE_FILE"
}

state_del() {
  [ -f "$STATE_FILE" ] || return 0
  tmp="$STATE_FILE.$$"
  K="$1" awk -F "$TAB" '$1 != ENVIRON["K"]' "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
}

# json_string <text>: <text> as a JSON string literal.
json_string() {
  # sed does the escaping: awk implementations disagree on "\\" in gsub.
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/'"$TAB"'/\\t/g' |
    awk 'BEGIN { ORS = "" } { if (NR > 1) printf "\\n"; printf "%s", $0 }' |
    { printf '"'; cat; printf '"'; }
}

# stale_message <root> <tracker>: the stale reminder if it should be shown
# now (and records it as shown), else nothing.
stale_message() {
  sha=$(tracked_sha "$1/$2")
  [ -n "$sha" ] || return 0
  counts=$(stale_counts "$1" "$2" "$sha")
  head=$(git -C "$1" rev-parse -q --verify HEAD 2>/dev/null)
  if [ "$counts" = other ]; then
    msg=$MSG_OTHER; value="other|$head"
  else
    set -- "$1" "$2" $counts
    if [ "$3" = 0 ] && [ "$4" = 0 ]; then
      # Fresh: forget the last reminder, so the next change reminds again.
      state_del "stale:$1"; return 0
    fi
    # shellcheck disable=SC2059 # the format is a constant above
    msg=$(printf "$MSG_STALE" "$3" "$4")
    value="$head|$(changed_docs "$1" "$2" | tr '\n' '|')"
  fi
  key="stale:$1"
  [ "$(state_get "$key")" = "$value" ] && return 0
  state_set "$key" "$value"
  printf '%s' "$msg"
}

# context_tokens <transcript>: the context size reported by the latest
# assistant line that carries usage, or 0 when unknown.
context_tokens() {
  [ -f "$1" ] || { echo 0; return; }
  line=$(tail -n 200 "$1" 2>/dev/null | grep '"usage"' | tail -n 1)
  [ -n "$line" ] || { echo 0; return; }
  total=0
  for k in input_tokens cache_creation_input_tokens cache_read_input_tokens; do
    n=$(printf '%s' "$line" | grep -o "\"$k\"[[:space:]]*:[[:space:]]*[0-9]*" | head -n 1 | sed 's/.*://; s/[^0-9]//g')
    total=$((total + ${n:-0}))
  done
  echo "$total"
}

# long_message <session> <transcript>: the long-conversation reminder if it
# should be shown now (and records it as shown), else nothing.
long_message() {
  [ "$(context_tokens "$2")" -gt "$THRESHOLD" ] || return 0
  [ -n "$(state_get "long:$1")" ] && return 0
  state_set "long:$1" shown
  printf '%s' "$MSG_LONG"
}

main() {
  event=$(json_field hook_event_name)
  cwd=$(json_field cwd)
  [ -n "$event" ] && [ -n "$cwd" ] && [ -d "$cwd" ] || exit 0
  root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || exit 0
  [ -n "$root" ] || exit 0
  git -C "$root" rev-parse -q --verify HEAD >/dev/null 2>&1 || exit 0
  tracker=$(find_tracker "$root")
  [ -n "$tracker" ] || exit 0
  session=$(json_field session_id)
  session=${session:--}

  case "$event" in
    Stop)
      stale=$(stale_message "$root" "$tracker")
      long=$(long_message "$session" "$(json_field transcript_path)")
      if [ -n "$stale" ] && [ -n "$long" ]; then msg="$stale
$long"; else msg="$stale$long"; fi
      [ -n "$msg" ] && printf '{"systemMessage":%s}\n' "$(json_string "$msg")"
      ;;
    PreCompact)
      long_shown=$(state_get "long:$session")
      state_del "long:$session"
      if [ "$(json_field trigger)" = manual ] && [ -z "$long_shown" ] &&
         [ -z "$(state_get "compactblock:$session")" ]; then
        sha=$(tracked_sha "$root/$tracker")
        counts=$(stale_counts "$root" "$tracker" "$sha")
        if [ "$counts" != "0 0" ]; then
          state_set "compactblock:$session" shown
          printf '{"decision":"block","reason":%s}\n' "$(json_string "$MSG_BLOCK")"
          exit 0
        fi
      fi
      printf '%s\n' "$SUMMARY_INSTRUCTION"
      ;;
  esac
  exit 0
}

main
