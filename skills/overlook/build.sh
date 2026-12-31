#!/bin/sh
# Makes overlook.html, a map of the wiki, in the wiki's own folder.
#
#   sh build.sh [--open | --open-anyway] [--output FILE] [WIKI_FOLDER]
#
# --open builds the page, opens it and prints nothing. If the wiki or progress.md is behind the
# code, it only says so. --open-anyway opens it even then. With neither, it prints the file's path.
#
# Without a folder it looks for wiki.yaml in docs/wiki, then in the rest of the repository.
# It needs only a POSIX shell and the usual text tools. git is used when it is there.
set -eu
LC_ALL=C; export LC_ALL
PAGE=$(CDPATH= cd -- "$(dirname -- "$0")/page" && pwd)
say() { printf '%s\n' "$*" >&2; }

OPEN='' ANYWAY='' OUT='' WIKI=''
while [ $# -gt 0 ]; do
  case $1 in
    --open) OPEN=1 ;;
    --open-anyway) OPEN=1 ANYWAY=1 ;;
    --output) [ $# -ge 2 ] || { say "--output needs a file name."; exit 2; }; OUT=$2; shift ;;
    -*) say "Unknown option: $1"; exit 2 ;;
    *) WIKI=$1 ;;
  esac
  shift
done

if [ -z "$WIKI" ]; then
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || ROOT=.
  if [ -f "$ROOT/docs/wiki/wiki.yaml" ]; then WIKI=$ROOT/docs/wiki
  else
    WIKI=$(find "$ROOT" -name node_modules -prune -o -name .git -prune -o -name wiki.yaml -print | sort |
      while IFS= read -r f; do
        if head -n 8 "$f" | grep -q '^format:' && head -n 8 "$f" | grep -q '^source:'; then dirname "$f"; break; fi
      done)
  fi
fi
if [ -z "$WIKI" ] || [ ! -f "$WIKI/wiki.yaml" ]; then
  say 'No wiki here. Say "document this project as a wiki" first.'; exit 1
fi
WIKI=$(CDPATH= cd -- "$WIKI" && pwd)
OUT=${OUT:-$WIKI/overlook.html}
TMP=$OUT.tmp.$$
trap 'rm -f "$TMP"' EXIT
trap 'exit 1' HUP INT TERM

# File contents go in as text, never as markup: the page turns &lt; and &amp; back.
text() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g'; }
attribute() { printf '%s' "$1" | text | sed 's/"/\&quot;/g'; }
pack() { # pack <kind> <name> < content
  printf '<script type="text/plain" data-%s="%s">' "$1" "$(attribute "$2")"; text; printf '</script>\n'
}

ROOT=$(git -C "$WIKI" rev-parse --show-toplevel 2>/dev/null) || ROOT=''
# since <commit>: how many commits changed anything but the wiki, or "unknown".
since() {
  if git -C "$ROOT" merge-base --is-ancestor "${1:-none}" HEAD 2>/dev/null; then
    git -C "$ROOT" rev-list --count "$1..HEAD" -- "$ROOT" ":(exclude,top)${WIKI#"$ROOT"/}" ':(exclude,top)docs/deployments.yaml'
  else echo unknown; fi
}
BEHIND='' LATE=''
if [ -n "$ROOT" ]; then
  BEHIND=$(since "$(sed -n 's/^  commit: *\([0-9a-f]\{7,40\}\).*/\1/p' "$WIKI/wiki.yaml" | head -n 1)")
  if [ -f "$WIKI/progress.md" ]; then
    LATE=$(since "$(head -n 5 "$WIKI/progress.md" | sed -n 's/^> Tracked at `\([0-9a-f]\{7,40\}\)`.*/\1/p' | head -n 1)")
  fi
fi
if [ -n "$OPEN" ] && [ -z "$ANYWAY" ]; then
  case "${BEHIND:-0} ${LATE:-0}" in
    '0 0') ;;
    *) [ "${BEHIND:-0}" = 0 ] || printf 'wiki behind: %s\n' "$BEHIND"
       [ "${LATE:-0}" = 0 ] || printf 'progress behind: %s\n' "$LATE"
       exit 0 ;;
  esac
fi
facts() {
  printf 'built: %s\n' "$(date +%Y-%m-%d)"
  [ -n "$ROOT" ] || return 0
  printf 'behind: %s\n' "$BEHIND"
  printf 'folder: "%s"\n' "$(basename "$ROOT" | sed 's/[\\"]//g')"
}
pages() { # the wiki's own Markdown, without files git ignores
  if [ -n "$ROOT" ]; then git -C "$WIKI" ls-files -z --cached --others --exclude-standard -- '*.md' | tr '\000' '\n'
  else (cd "$WIKI" && find . -name '*.md' | sed 's|^\./||'); fi | sort -u
}

{
  cat "$PAGE/head.html"
  printf '<style>\n'; cat "$PAGE/page.css"; printf '</style>\n'
  cat "$PAGE/body.html"
  facts | pack fact facts
  pack fact wiki.yaml < "$WIKI/wiki.yaml"
  if [ -n "$ROOT" ] && [ -f "$ROOT/docs/deployments.yaml" ]; then pack fact deployments.yaml < "$ROOT/docs/deployments.yaml"; fi
  pages | while IFS= read -r f; do
    if [ -f "$WIKI/$f" ] && [ ! -L "$WIKI/$f" ]; then pack file "$f" < "$WIKI/$f"; fi
  done
  printf '<script type="text/plain" id="mermaid">\n'; cat "$PAGE/vendor/mermaid.min.js.gz.b64"; printf '</script>\n'
  for js in vendor/js-yaml.min.js vendor/markdown-it.min.js model.js page.js; do
    printf '<script>\n'; cat "$PAGE/$js"; printf '\n</script>\n'
  done
  printf '</body>\n</html>\n'
} > "$TMP"
mv -f "$TMP" "$OUT"
[ -n "$OPEN" ] || printf '%s\n' "$OUT"

if [ -n "$OPEN" ]; then
  if command -v wslview >/dev/null 2>&1; then wslview "$OUT"
  elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$OUT"
  elif command -v open >/dev/null 2>&1; then open "$OUT"
  elif command -v cygpath >/dev/null 2>&1; then start "" "$(cygpath -w "$OUT")"
  else false; fi >/dev/null 2>&1 || say "Open it in your browser: $OUT"
fi
