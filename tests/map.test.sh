#!/bin/sh
# Checks for the map keys: connections and deployments. Run: sh tests/map.test.sh
cd "$(dirname "$0")/.." || exit 1
exec python3 -I -B - <<'PY'
import importlib.util, os, re, shutil, subprocess, sys, tempfile
E = 'examples/tiffin-wiki'; fails = 0
def check(name, problems):
    global fails
    if problems: fails += 1; print(f'not ok - {name}'); [print('    ', p) for p in problems]
    else: print(f'ok - {name}')
def expect(name, got, want): check(name, [] if got == want else [f'got  {got}', f'want {want}'])
def read(p): return open(p, encoding='utf-8').read()
def write(p, t):
    with open(p, 'w', encoding='utf-8') as f: f.write(t)

if not os.path.exists('tests/check_map.py'): sys.exit('not ok - tests/check_map.py is missing')
spec = importlib.util.spec_from_file_location('check_map', 'tests/check_map.py')
mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
check_map, HOW = mod.check_map, mod.HOW

def edited(edits, deployments=None):
    """Problems in a copy of the example after edits: {file: function(text) -> text}."""
    with tempfile.TemporaryDirectory() as d:
        w = shutil.copytree(E, f'{d}/wiki')
        for f, change in edits.items():
            old = read(f'{w}/{f}'); new = change(old)
            assert new != old, f'the edit changed nothing in {f}'
            write(f'{w}/{f}', new)
        return check_map(w, deployments)
def broken(old, new): return edited({'wiki.yaml': lambda t: t.replace(old, new, 1)})

# --- connections ---
PO = '- {to: svc.order, how: request, why: "place and cancel orders", if_down: "nobody can order"}'
expect('example is clean', check_map(E), [])
expect('missing target', broken(PO, PO.replace('svc.order', 'svc.gone')), ['place-order: target not found: svc.gone'])
expect('unknown how', broken('how: request', 'how: magic'), ['place-order: unknown how: magic'])
expect('no why', broken(PO, '- {to: svc.order, how: request}'), ['place-order: no why for svc.order'])
expect('long why', broken('place and cancel orders', 'a b c d e f g h i j k l'), ['place-order: why too long for svc.order'])
expect('duplicate', broken(PO, PO + '\n      ' + PO), ['place-order: duplicate target: svc.order'])
expect('itself', broken(PO, PO.replace('svc.order', 'place-order')), ['place-order: connects to itself'])
expect('services', broken('services: [svc.order, svc.kitchen]', 'services: [svc.kitchen]'), ['place-order: svc.order missing from services'])
expect('unreadable', broken(PO, '- svc.order'), ['place-order: unreadable connection: - svc.order'])
expect('punctuation in why', broken('place and cancel orders', "orders, slots: the day's {full} list"), [])
expect('punctuation in why is read whole', mod.pairs('- {to: a, why: "orders, slots: the day\'s {full} list", if_down: "x"}'), {'to': 'a', 'why': "orders, slots: the day's {full} list", 'if_down': 'x'})
expect('other repositories', broken(PO, PO + '\n      - {to: other/menu, how: data, why: "x"}\n      - {to: "project:helper", how: data, why: "y"}'), [])
expect('no project id', broken('project: {id: tiffin, title: "Tiffin"}\n', ''), ['no project id'])
def older(t):
    t = re.sub(r'^project: .*\n|^externals:\n(?:  - .*\n)+', '', t, flags=re.M)
    return re.sub(r'^    connections:\n(?:      - .*\n)+', '', t, flags=re.M)
expect('older wiki', edited({'wiki.yaml': older}), [])
expect('nothing connected', edited({'wiki.yaml': lambda t: re.sub(r'(  - id: order-tracking\n(?:    .*\n)*?)    connections:\n(?:      - .*\n)+', r'\1    connections: []\n', t)}), [])
expect('not on its pages', edited({'products/ordering-app/place-order/technical.md': lambda t: re.sub(r'^\| Payroll.*\n', '', t, flags=re.M)}), ['place-order: not on its pages: ext.payroll'])
expect('service features list', edited({'products/common/order-service/README.md': lambda t: re.sub(r'^- \[Place an order\].*\n  .*\n', '', t, flags=re.M)}), ['svc.order: features list lacks place-order'])
expect('system overview', broken('  - id: system-overview\n', '  - id: system-overview\n    connections: []\n'), ['system-overview: must not have connections'])

# --- the skill's rules ---
R = 'skills/write-wiki/references'
c = read(f'{R}/connections.md') if os.path.exists(f'{R}/connections.md') else ''
check('connections.md headings', [h for h in ('Schema', 'What counts', 'Finding them', "People's corrections", 'Adding them to an existing wiki') if f'\n## {h}\n' not in c])
check('connections.md is short', [f'{c.count(chr(10))} lines'] if c.count('\n') > 130 else [])
check('every how word is explained', [w for w in HOW if f'`{w}`' not in c])
check('workflows use connections.md', [f for f in ('manifest', 'before-writing', 'workflow-build', 'workflow-update', 'wiki-format') if 'connections.md' not in read(f'{R}/{f}.md')])
check('template has the keys', [k for k in ('project:', 'externals:', 'connections:') if k not in read(f'{R}/templates/wiki.yaml')])
build, update = read(f'{R}/workflow-build.md'), read(f'{R}/workflow-update.md')
def lacks(text, *parts): return [p for p in parts if p not in ' '.join(text.split())]
check('subagents get the connection rules', lacks(build, '`writing-standard.md`, `connections.md` and `diagrams-and-wireframes.md`'))
check('an interrupted build keeps what was approved', lacks(build, 'its `todo` entry also holds its approved `connections`') + lacks(read(f'{R}/manifest.md'), '`{id, title, product, area, folder, code, docs, connections, not_connected}`'))
check('a single-feature update adds connections for that feature only', lacks(update, 'In a single-feature update, offer this for that feature only'))
check('a recorded release is not a code change', lacks(c, 'other than `docs/deployments.yaml`') + (['workflow-build.md, twice'] if build.count('`docs/deployments.yaml`') < 2 else []))
check('connections are checked in the code before the user sees them', lacks(c, 'Check every one in the code before you show the list'))
check('startup wiring is not a connection', lacks(c, '**Startup wiring isn\'t a connection**'))
check('skill knows the phrase', [] if 'add connections' in read('skills/write-wiki/SKILL.md').split('---')[1] else ['add connections'])

# --- deployments ---
D = 'examples/tiffin-deployments.yaml'
if not (os.path.exists(D) and os.path.exists(f'{R}/deployments.md')): sys.exit('not ok - the deployments example or reference is missing')
def deployed(change, wiki_edits=None):
    """Problems after changing a copy of the example's deployments file."""
    with tempfile.TemporaryDirectory() as d:
        old = read(D); new = change(old)
        assert new != old, 'the edit changed nothing'
        write(f'{d}/deployments.yaml', new)
        return edited(wiki_edits, f'{d}/deployments.yaml') if wiki_edits else check_map(E, f'{d}/deployments.yaml')
def covers(value, wiki_edits=None): return deployed(lambda t: t.replace('covers: [svc.order]', f'covers: [{value}]'), wiki_edits)
ENTRY = re.search(r'  - unit: order-service\n(?:    .*\n)+', read(D))[0]
expect('deployments example is clean', check_map(E, D), [])
expect('deployment without a version', deployed(lambda t: re.sub(r'    version: .*\n', '', t, count=1)), ['deployments: order-service: no version'])
expect('deployment with a short commit', deployed(lambda t: re.sub(r'(commit: [0-9a-f]{7})\w+', r'\1', t, count=1)), ['deployments: order-service: commit is not a full SHA'])
expect('deployment covering nothing known', covers('svc.gone'), ['deployments: order-service: covers unknown: svc.gone'])
expect('deployment recorded twice', deployed(lambda t: t + ENTRY), ['deployments: duplicate: order-service in production'])
expect('deployment covering common', covers('product:common'), [])
expect('deployment covering the project', covers('project'), [])
single = {'wiki.yaml': lambda t: re.sub(r'^products:\n(?:  - .*\n)+|^    product: .*\n', '', t, flags=re.M)}
only = lambda value: lambda t: re.sub(r'covers: .*', f'covers: [{value}]', t)
expect('one product: project', deployed(only('project'), single), [])
expect('one product: product:x', deployed(lambda t: only('project')(t).replace('covers: [project]', 'covers: [product:ordering-app]', 1), single), ['deployments: order-service: covers unknown: product:ordering-app'])
expect('deployments are checked without connections', deployed(lambda t: t.replace('covers: [svc.order]', 'covers: [svc.gone]'), {'wiki.yaml': older}), ['deployments: order-service: covers unknown: svc.gone'])

shell = re.findall(r'^```sh\n(.*?)^```$', read(f'{R}/deployments.md'), re.S | re.M)
check('deployments.md has one shell example', [] if len(shell) == 1 else [f'{len(shell)} found'])
with tempfile.TemporaryDirectory() as d:
    def run(script): return subprocess.run([shutil.which('dash') or 'sh', '-c', script], cwd=d, capture_output=True, text=True)
    run('git init -q && git -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m x')
    head = run('git rev-parse HEAD').stdout.strip()
    r = run(shell[0] + '''
record_deployment order "Order: service, v2" "svc.order" production 1.0 https://example.com
record_deployment order "Order service" "svc.order" staging 1.1
record_deployment app "App" "product:ordering-app" production 3
record_deployment order "Order service" "svc.order" production 1.2
''')
    out = read(f'{d}/docs/deployments.yaml')
    expect('shell example runs quietly', (r.returncode, r.stderr), (0, ''))
    expect('shell example replaces only its own entry', re.findall(r'- unit: (\S+)\n.*\n.*\n    environment: (\S+)\n    version: "(.*)"\n    commit: (\S+)', out),
           [('order', 'staging', '1.1', head), ('app', 'production', '3', head), ('order', 'production', '1.2', head)])
    r = run(shell[0] + """record_deployment order 'a "quoted" title' svc.order production 9""")
    expect('shell example refuses quotes', (r.returncode != 0, read(f'{d}/docs/deployments.yaml') == out), (True, True))
    r = run(shell[0] + 'f=release.zip; sha=mine; record_deployment order "Order service" svc.order production 1.3; echo "$f $sha"')
    expect("shell example keeps the caller's variables", r.stdout.strip(), 'release.zip mine')
    out = read(f'{d}/docs/deployments.yaml')
    r = run(shell[0] + 'record_deployment order "Order service" svc.order "production eu" 9; a=$?; record_deployment "my app" App project production 9; echo "$a $?"')
    expect('shell example refuses spaces in unit and environment', (r.stdout.strip(), read(f'{d}/docs/deployments.yaml') == out), ('1 1', True))
check('skill knows the deployment phrase', [] if 'record the deployment' in read('skills/write-wiki/SKILL.md').split('---')[1] else ['record the deployment'])
check('deployments file never makes a wiki stale', [f for f, n in ((f'{R}/workflow-update.md', 2), (f'{R}/templates/home.md', 1), (f'{R}/wiki-format.md', 1), (f'{E}/README.md', 1))
      if read(f).count("':(exclude)docs/deployments.yaml'") < n])

# --- user docs ---
m = read('docs/map-format.md') if os.path.exists('docs/map-format.md') else ''
check('map-format covers every key', [k for k in ('project', 'externals', 'connections', 'not_connected', 'checked', 'unconfirmed', 'by_hand', 'if_down', 'covers') if f'`{k}`' not in m])
check('map-format covers every how word', [w for w in HOW if f'`{w}`' not in m])
check('versions agree', [p for p in ('.claude-plugin/plugin.json', 'gemini-extension.json') if '"version": "0.5.0"' not in read(p)])

print('# all passed' if not fails else f'# {fails} failed'); sys.exit(bool(fails))
PY
