"""List problems in a wiki's map keys. Test tool only; the skill never runs it.

Usage: python3 -I tests/check_map.py <wiki folder> [<deployments.yaml>]
"""
import os
import re
import sys

HOW = ('request', 'event', 'data', 'library', 'file', 'opens', 'runs-in')
DEPLOYMENT_KEYS = ('unit', 'title', 'covers', 'environment', 'version', 'commit', 'date')
SLUG = r'[a-z0-9.-]+'
ELSEWHERE = re.compile(rf'project:{SLUG}|{SLUG}/{SLUG}')
PAIR = re.compile(r'(\w+): *("(?:[^"\\]|\\.)*"|[^,}]+)')


def read(path):
    if not os.path.exists(path):
        return ''
    with open(path, encoding='utf-8') as f:
        return f.read()


def pairs(text):
    """The keys and values of a one-line {key: value, ...} entry."""
    return {k: v.strip().strip('"') for k, v in PAIR.findall(text)}


def names(text):
    """The items of a one-line [a, b] list."""
    return [n.strip().strip('"') for n in text.strip().strip('[]').split(',') if n.strip()]


def load(wiki_dir):
    """Read the parts of wiki.yaml that the map uses."""
    wiki = {'project': None, 'externals': {}, 'products': [], 'topics': []}
    block = key = None
    for line in read(os.path.join(wiki_dir, 'wiki.yaml')).splitlines():
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        if top := re.match(r'(\w+):(.*)', line):
            block, key = top[1], None
            if block == 'project':
                wiki['project'] = pairs(top[2]).get('id')
        elif block == 'externals':
            entry = pairs(line)
            wiki['externals'][entry.get('id')] = entry.get('title', '')
        elif block == 'products':
            wiki['products'].append(pairs(line).get('id'))
        elif block in ('features', 'services'):
            if start := re.match(r'  - id: (\S+)', line):
                key = None
                wiki['topics'].append({'id': start[1], 'kind': block, 'folder': '',
                                       'services': [], 'connections': None})
            elif field := re.match(r'    (\w+):(.*)', line):
                key, topic = field[1], wiki['topics'][-1]
                if key == 'folder':
                    topic['folder'] = field[2].strip().strip('"')
                elif key == 'services':
                    topic['services'] = names(field[2])
                elif key == 'connections':
                    topic['connections'] = []
            elif key == 'connections':
                wiki['topics'][-1]['connections'].append(line.strip())
    return wiki


def links_into(folder, text, target):
    """Does text, on a page in folder, link to something in the target folder?"""
    for link in re.findall(r'\]\(([^)#\s]+)', text):
        path = os.path.normpath(os.path.join(folder, link))
        if path.startswith(target + '/'):
            return True
    return False


def section(text, section_id):
    """The body of the H2 with this ID, or an empty string."""
    found = re.search(rf'^## [^\n]*`{re.escape(section_id)}`\n(.*?)(?=^## |\Z)', text, re.S | re.M)
    return found[1] if found else ''


def check_topic(wiki_dir, wiki, topic):
    tid, folder = topic['id'], topic['folder']
    by_id = {t['id']: t for t in wiki['topics']}
    readme = read(os.path.join(wiki_dir, folder, 'README.md'))
    technical = read(os.path.join(wiki_dir, folder, 'technical.md'))
    connects = section(technical, f'{tid}.connections')
    problems, seen = [], set()
    for line in topic['connections']:
        entry = pairs(line) if re.fullmatch(r'- \{.*\}', line) else {}
        to = entry.get('to')
        if not to:
            problems.append(f'{tid}: unreadable connection: {line}')
            continue
        if to == tid:
            problems.append(f'{tid}: connects to itself')
            continue
        if to not in by_id and to not in wiki['externals'] and not ELSEWHERE.fullmatch(to):
            problems.append(f'{tid}: target not found: {to}')
            continue
        if to in seen:
            problems.append(f'{tid}: duplicate target: {to}')
            continue
        seen.add(to)
        if entry.get('how') not in HOW:
            problems.append(f"{tid}: unknown how: {entry.get('how', '')}")
        if not entry.get('why'):
            problems.append(f'{tid}: no why for {to}')
        elif len(entry['why'].split()) >= 12:
            problems.append(f'{tid}: why too long for {to}')
        if to in wiki['externals']:
            if technical and wiki['externals'][to].lower() not in connects.lower():
                problems.append(f'{tid}: not on its pages: {to}')
        elif to in by_id:
            target = by_id[to]
            on_readme = links_into(folder, readme, target['folder'])
            if technical and not on_readme and not links_into(folder, technical, target['folder']):
                problems.append(f'{tid}: not on its pages: {to}')
            if target['kind'] == 'services' and topic['kind'] == 'features':
                if to not in topic['services']:
                    problems.append(f'{tid}: {to} missing from services')
                page = read(os.path.join(wiki_dir, target['folder'], 'README.md'))
                if not links_into(target['folder'], section(page, f'{to}.features'), folder):
                    problems.append(f'{to}: features list lacks {tid}')
    return problems


def check_deployments(wiki, path):
    known = {'project'} | {t['id'] for t in wiki['topics']} | {f'product:{p}' for p in wiki['products']}
    if wiki['products']:
        known.add('product:common')
    problems, seen = [], set()
    for block in re.findall(r'^  - (unit: .*\n(?:    .*\n?)*)', read(path), re.M):
        entry = dict(re.findall(r'^ *(\w+): *(.*?) *$', block, re.M))
        unit = entry['unit']
        problems += [f'deployments: {unit}: no {k}' for k in DEPLOYMENT_KEYS if not entry.get(k)]
        if entry.get('commit') and not re.fullmatch(r'[0-9a-f]{40}', entry['commit']):
            problems.append(f'deployments: {unit}: commit is not a full SHA')
        problems += [f'deployments: {unit}: covers unknown: {c}'
                     for c in names(entry.get('covers', '')) if c not in known]
        place = (unit, entry.get('environment'))
        if place in seen:
            problems.append(f'deployments: duplicate: {unit} in {place[1]}')
        seen.add(place)
    return problems


def check_map(wiki_dir, deployments=None):
    wiki = load(wiki_dir)
    released = check_deployments(wiki, deployments) if deployments else []
    return check_connections(wiki_dir, wiki) + released


def check_connections(wiki_dir, wiki):
    if all(t['connections'] is None for t in wiki['topics']):
        return []
    problems = [] if wiki['project'] else ['no project id']
    for topic in wiki['topics']:
        if topic['connections'] is None:
            continue
        if topic['id'] == 'system-overview':
            problems.append('system-overview: must not have connections')
        else:
            problems += check_topic(wiki_dir, wiki, topic)
    return problems


if __name__ == '__main__':
    found = check_map(*sys.argv[1:3])
    print('\n'.join(found), end='\n' if found else '')
    sys.exit(bool(found))
