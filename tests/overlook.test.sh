#!/bin/sh
# Checks for skills/overlook. Run: sh tests/overlook.test.sh
# The page's own logic is checked when node is installed; users never need it.
cd "$(dirname "$0")/.." || exit 1
S=skills/overlook B=$PWD/skills/overlook/build.sh FAILS=0
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
ok() { echo "ok - $1"; }
bad() { echo "not ok - $1: $2"; FAILS=$((FAILS + 1)); }
is() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "got [$2], want [$3]"; fi; }
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

# --- the build script ---
R="$TMP/my repo"; W="$R/docs/wiki"; mkdir -p "$R/docs"; cp -R examples/tiffin-wiki "$W"; cp examples/tiffin-deployments.yaml "$R/docs/deployments.yaml"
printf 'hidden words\n' > "$W/secret.md"; printf 'secret.md\n' > "$R/.gitignore"
printf '# Odd\n\n</script><script>alert(1)</script> &amp; <b>\n' > "$W/odd \"name\".md"
echo a > "$R/code"; git -C "$R" init -q; git -C "$R" add -A; git -C "$R" commit -qm one
sha=$(git -C "$R" rev-parse HEAD); sed "s/^  commit: .*/  commit: $sha/" "$W/wiki.yaml" > "$TMP/y"; mv "$TMP/y" "$W/wiki.yaml"
git -C "$R" commit -qam wiki; echo b > "$R/code"; git -C "$R" commit -qam two
P="$W/overlook.html"
is "finds the wiki and prints the file" "$(cd "$R" && sh "$B")" "$(cd "$W" && pwd)/overlook.html"
grep -q '^behind: 1$' "$P" && ok "counts only code commits" || bad "counts only code commits" "$(grep '^behind' "$P")"
grep -q 'hidden words' "$P" && bad "ignored files stay out" "found" || ok "ignored files stay out"
grep -q '<script>alert(1)' "$P" && bad "page text can't become markup" "found" || ok "page text can't become markup"
grep -q 'data-file="odd &quot;name&quot;.md"' "$P" && ok "odd file names" || bad "odd file names" missing
grep -q 'data-fact="deployments.yaml"' "$P" && ok "includes deployments" || bad "includes deployments" missing
is "leaves nothing else behind" "$(git -C "$R" status --porcelain)" "?? docs/wiki/overlook.html"
cp "$P" "$TMP/first"; (cd "$R" && sh "$B" >/dev/null); cmp -s "$P" "$TMP/first" && ok "same wiki, same file" || bad "same wiki, same file" differs
sed 's/^  commit: .*/  commit: 1111111111111111111111111111111111111111/' "$W/wiki.yaml" > "$TMP/y"; cp "$TMP/y" "$W/wiki.yaml"
(cd "$R" && sh "$B" >/dev/null); grep -q '^behind: unknown$' "$P" && ok "unknown commit" || bad "unknown commit" "$(grep '^behind' "$P")"

# opening: a stand-in browser records what it was asked to open
mkdir "$TMP/bin"; for c in wslview xdg-open open; do printf '#!/bin/sh\necho "$1" >> "%s/opened"\n' "$TMP" > "$TMP/bin/$c"; chmod +x "$TMP/bin/$c"; done
show() { rm -f "$TMP/opened" "$P"; said=$(cd "$R" && PATH="$TMP/bin:$PATH" sh "$B" "$@" 2>&1); }
stamp() { # stamp <wiki commit> <progress commit>
  sed "s/^  commit: .*/  commit: $1/" "$W/wiki.yaml" > "$TMP/y"; cp "$TMP/y" "$W/wiki.yaml"
  sed "s/^> Tracked at \`[0-9a-f]*\`/> Tracked at \`$2\`/" "$W/progress.md" > "$TMP/y"; cp "$TMP/y" "$W/progress.md"
}
now=$(git -C "$R" rev-parse HEAD); short=$(git -C "$R" rev-parse --short HEAD); none=1111111111111111111111111111111111111111
stamp "$now" "$short"; show --open; is "up to date: opens and says nothing" "$said|$(cat "$TMP/opened" 2>/dev/null)" "|$P"
git -C "$R" commit -qam 'wiki only'; show --open; is "wiki commits don't count" "$said" ""
echo c > "$R/code"; git -C "$R" commit -qam three
show --open; is "both behind: asks, opens nothing" "$said|$(ls "$TMP/opened" "$P" 2>/dev/null)" "wiki behind: 1
progress behind: 1|"
show --open-anyway; is "opens anyway" "$said|$(cat "$TMP/opened" 2>/dev/null)" "|$P"
now=$(git -C "$R" rev-parse HEAD); short=$(git -C "$R" rev-parse --short HEAD)
stamp "$sha" "$short"; show --open; is "only the wiki behind" "$said" "wiki behind: 2"
stamp "$now" "${sha%????????????????????????????????}"; show --open; is "only progress behind" "$said" "progress behind: 2"
stamp "$none" "$short"; show --open; is "wiki on another history" "$said" "wiki behind: unknown"
stamp "$now" "$short"; mv "$W/progress.md" "$TMP/p"; show --open; is "no progress file is fine" "$said" ""; mv "$TMP/p" "$W/progress.md"
cp -R examples/tiffin-wiki "$TMP/plain"; sh "$B" "$TMP/plain" >/dev/null 2>&1 && [ -s "$TMP/plain/overlook.html" ] && ok "works without git" || bad "works without git" failed
mkdir "$TMP/none"; (cd "$TMP/none" && sh "$B" >/dev/null 2>&1); is "no wiki" "$?" 1

# --- the skill and its files ---
python3 -I - "$TMP/plain/overlook.html" <<'PY' || FAILS=$((FAILS + 1))
import base64, gzip, hashlib, re, sys
S = 'skills/overlook'; bad = 0
def check(name, problems):
    global bad
    bad += bool(problems); print(f"{'not ok' if problems else 'ok'} - {name}", *problems, sep='\n     ' if problems else '')
read = lambda p: open(p, encoding='utf-8').read()
skill = read(f'{S}/SKILL.md'); d = ' '.join(re.search(r'description: >-\n((?:  .*\n)+)', skill)[1].split())
check('description', [len(d)] if len(d) > 1024 or 'show the overlook' not in d else [])
page = read(sys.argv[1]); own = ''.join(read(f'{S}/page/{f}') for f in ('head.html', 'body.html', 'page.css', 'model.js', 'page.js'))
check('loads nothing from elsewhere', re.findall(r'(?:src|href)="https?:[^"]*|url\(https?:|fetch\(|XMLHttpRequest', own) + ([] if "default-src 'none'" in page else ['no policy']))
raw = {'mermaid.min.js.gz.b64': gzip.decompress(base64.b64decode(read(f'{S}/page/vendor/mermaid.min.js.gz.b64')))}
note = read(f'{S}/page/vendor/README.md')
for f in ('markdown-it.min.js', 'js-yaml.min.js'): raw[f] = open(f'{S}/page/vendor/{f}', 'rb').read()
check('libraries are the released files', [f for f, b in raw.items() if hashlib.sha256(b).hexdigest() not in note])
W = 'skills/write-wiki'
check('write-wiki ignores the map', [f for f, n in (('before-writing.md', 2), ('workflow-migrate.md', 1)) if read(f'{W}/references/{f}').count("':(exclude)WIKI/overlook.html'") != n])
sys.exit(bool(bad))
PY

# --- the page's logic ---
if command -v node >/dev/null 2>&1; then node tests/overlook.model.cjs || FAILS=$((FAILS + 1)); else echo "skip - page logic: node isn't installed"; fi
if [ "$FAILS" -eq 0 ]; then echo "# all passed"; exit 0; fi
echo "# $FAILS failed"; exit 1
