#!/bin/sh
# Checks for skills/track-progress. Run: sh tests/skill.test.sh
cd "$(dirname "$0")/.." || exit 1
S=skills/track-progress
FAILS=0
ok() { echo "ok - $1"; }
bad() { echo "not ok - $1: $2"; FAILS=$((FAILS + 1)); }

for f in SKILL.md references/progress-format.md references/evidence.md references/templates/progress.md; do
  if [ -s "$S/$f" ]; then ok "exists $f"; else bad "exists $f" missing; fi
done

if [ -s "$S/SKILL.md" ]; then
  len=$(python3 -I -c "import sys,re;t=open(sys.argv[1]).read();d=re.search(r'description: >-\n((?:  .*\n)+)',t).group(1);print(len(' '.join(d.split())))" "$S/SKILL.md" 2>/dev/null)
  if [ -n "$len" ] && [ "$len" -le 1024 ]; then ok "description length $len"; else bad "description length" "[$len]"; fi
  grep -q '^name: track-progress$' "$S/SKILL.md" && ok "skill name" || bad "skill name" "no 'name: track-progress'"
  lines=$(wc -l < "$S/SKILL.md")
  if [ "$lines" -lt 200 ]; then ok "SKILL.md under 200 lines ($lines)"; else bad "SKILL.md length" "$lines"; fi
  for phrase in "update progress" "track progress" "what's next"; do
    grep -qi "$phrase" "$S/SKILL.md" && ok "trigger: $phrase" || bad "trigger: $phrase" missing
  done
fi

out=$(grep -rnE '\]\((\.\./){2,}|/home/|\]\([^)]*docs/superpowers|\]\([^)]*write-wiki/' "$S" 2>/dev/null)
if [ -z "$out" ]; then ok "self-contained"; else bad "self-contained" "$out"; fi

# Template <-> hook agreement: the template's stamp and footer are readable
# by hooks/remind.sh.
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
R="$TMP/repo"; mkdir -p "$R/src" "$TMP/data"
git -C "$R" init -q && echo a > "$R/src/a" && git -C "$R" add -A && git -C "$R" commit -qm init
if [ -s "$S/references/templates/progress.md" ]; then
  mkdir -p "$R/docs/wiki"
  sha=$(git -C "$R" rev-parse --short=7 HEAD)
  sed "s/<short sha>/$sha/g" "$S/references/templates/progress.md" > "$R/docs/wiki/progress.md"
  J="{\"session_id\":\"s\",\"transcript_path\":\"/none\",\"cwd\":\"$R\",\"hook_event_name\":\"Stop\"}"
  out=$(printf '%s' "$J" | CLAUDE_PLUGIN_DATA="$TMP/data" sh hooks/remind.sh)
  [ -z "$out" ] && ok "template judged fresh" || bad "template judged fresh" "$out"
  echo b >> "$R/src/a" && git -C "$R" commit -qam two
  out=$(printf '%s' "$J" | CLAUDE_PLUGIN_DATA="$TMP/data" sh hooks/remind.sh)
  case "$out" in *"1 commit(s)"*) ok "template judged stale after a commit" ;; *) bad "template judged stale after a commit" "$out" ;; esac
  grep -q '^<!-- track-progress doc-folders: .* -->$' "$S/references/templates/progress.md" && ok "template footer" || bad "template footer" missing
else
  bad "template judged fresh" "no template"
fi

if [ "$FAILS" -eq 0 ]; then echo "# all passed"; exit 0; fi
echo "# $FAILS failed"; exit 1
