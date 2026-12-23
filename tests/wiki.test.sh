#!/bin/sh
# Checks for skills/write-wiki and its example wiki. Run: sh tests/wiki.test.sh
cd "$(dirname "$0")/.." || exit 1
exec python3 -I - <<'PY'
import os, re, sys
S = 'skills/write-wiki'; E = 'examples/tiffin-wiki'; fails = 0
def check(name, problems):
    global fails
    if problems: fails += 1; print(f'not ok - {name}'); [print('    ', p) for p in problems]
    else: print(f'ok - {name}')
def read(p): return open(p, encoding='utf-8').read()
def md(root): return sorted(os.path.join(d, f) for d, _, fs in os.walk(root) for f in fs if f.endswith('.md'))
def unfenced(t): return re.sub(r'^(```|````).*?^\1$', '', t, flags=re.S | re.M)
def broken(p, t):
    out = []
    for link in re.findall(r'\]\(([^)<>\s]+)\)', unfenced(t)):
        if re.match(r'[a-z]+:|#', link): continue
        if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(p), link.split('#')[0]))): out.append(f'{p}: {link}')
    return out

skill = read(f'{S}/SKILL.md')
d = re.search(r'description: >-\n((?:  .*\n)+)', skill).group(1); n = len(' '.join(d.split()))
check(f'description length {n}', [] if n <= 1024 else ['over 1024'])
check('SKILL.md under 200 lines', [] if skill.count('\n') < 200 else [skill.count('\n')])
check('trigger phrases', [p for p in ('document this project as a', 'update the wiki', 'add developer docs', 'elaborate') if p not in d])
check('files named in the skill exist', broken(f'{S}/SKILL.md', skill)
      + [f'{p}: {m}' for p in md(f'{S}/references') if '/templates/' not in p
         for m in re.findall(r'`((?:templates/|workflow-|before-writing|project-kinds|wiki-format|manifest|writing-standard|diagrams)[\w./-]*\.\w+)`', read(p))
         if not os.path.exists(f'{S}/references/{m}')])
check('old layout only in the migration', [p for p in md(S) if 'workflow-migrate' not in p and re.search(r'features/<area>|services/<service>\.md', read(p))])

pages = md(E); check('example links resolve', [b for p in pages for b in broken(p, read(p))])
topics = [os.path.join(d) for d, _, fs in os.walk(f'{E}/products') if 'README.md' in fs]
check('every topic has both pages, linked both ways', [t for t in topics if not os.path.exists(f'{t}/technical.md')
      or '](technical.md)' not in read(f'{t}/README.md') or '](README.md)' not in read(f'{t}/technical.md')])
home = read(f'{E}/README.md')
check('home lists every topic', [t for t in topics if os.path.relpath(t, E) + '/README.md' not in home])

y = read(f'{E}/wiki.yaml'); listed = {}
for folder, body in re.findall(r'folder: (\S+)\n(.*?)(?=\n  - id:|\nservices:|\nretired_ids:)', y, re.S):
    for i, h, rest in re.findall(r'\{id: ([^,]+), heading: "([^"]*)"([^}]*)\}', body):
        f = re.search(r'file: ([\w.-]+)', rest); listed[i] = (h, f'{folder}/{f.group(1) if f else "README.md"}')
found = {}; bad = []; ids = set(re.findall(r'^  - id: (\S+)', y, re.M))
for p in pages:
    if '/products/' not in p: continue
    notes = False
    for line in unfenced(read(p)).splitlines():
        if not re.match(r'#{1,3} ', line): continue
        m = re.match(r'#{1,3} (.*?) `([a-z0-9.-]+)`$', line)
        if not m:
            if not notes: bad.append(f'{p}: no ID: {line}')
            continue
        if line.startswith('## '): notes = m[2].endswith(('.team-notes', '.tech-notes'))
        split_title = line.startswith('# ') and m[2] in found
        if m[2] in found and not split_title and not found[m[2]][2]: bad.append(f'duplicate {m[2]}')
        if m[2] not in found or not line.startswith('# '): found[m[2]] = (m[1], os.path.relpath(p, E), line.startswith('# '))
check('every heading has a unique ID', bad)
check('wiki.yaml matches the pages', [f'not in wiki.yaml: {i}' for i in found if i not in listed and i not in ids]
      + [f'not on a page: {i}' for i in listed if i not in found]
      + [f'{i}: {listed[i]} != {found[i][:2]}' for i in listed if i in found and listed[i] != found[i][:2]])

def words(t): return len(re.sub(r'<!--.*?-->', '', unfenced(t), flags=re.S).split())
tech = [f'{t}/technical.md' for t in topics]
check('technical pages are short', [f'{p}: {words(read(p))} words' for p in tech if words(read(p)) > 900])
check('technical pages show parts, start and deploy', [f'{p}: {s}' for p in tech for s in ('.where`', '.parts`', '.deploy`') if s not in read(p)])
check('every workflow starts with the safety checks', [w for w in ('build', 'update', 'elaborate', 'migrate') if 'before-writing.md' not in read(f'{S}/references/workflow-{w}.md')])
check('format 2 template keys', [k for k in ('format: 2', 'written:', 'by_hand_pages:', 'todo:') if k not in read(f'{S}/references/templates/wiki.yaml')])

rows = {}
for p in pages:
    for name in re.findall(r'^\| `([A-Z][A-Z0-9_]+)` \|(?:[^|\n]*\|){5}\s*$', read(p), re.M): rows.setdefault(name, []).append(p)
used = {n for p in pages for n in re.findall(r'^\| `([A-Z][A-Z0-9_]+)` \|', read(p), re.M)}
check('each setting has one full row', [f'{n}: {rows.get(n, [])}' for n in sorted(used) if len(rows.get(n, [])) != 1])
check('no code names in READMEs', [f'{p}: {m}' for t in topics for p in [f'{t}/README.md']
      for m in re.findall(r'`([^`\n]+)`', unfenced(read(p))) if re.search(r'\.(kt|ts|py|java|conf)\b|src/|^[A-Z][a-z]+[A-Z]|^[A-Z_]{4,}$', m)])
print('# all passed' if not fails else f'# {fails} failed'); sys.exit(bool(fails))
PY
