// Checks for skills/overlook/page/model.js. Run through tests/overlook.test.sh.
const assert = require('node:assert/strict'), fs = require('node:fs');
const M = require('../skills/overlook/page/model.js'), Y = require('../skills/overlook/page/vendor/js-yaml.min.js');
const E = `${__dirname}/../examples/tiffin-wiki`, read = (f) => fs.readFileSync(`${E}/${f}`, 'utf8');
const files = { 'progress.md': read('progress.md') }, wiki = () => Y.load(read('wiki.yaml'));
const releases = Y.load(fs.readFileSync(`${E}/../tiffin-deployments.yaml`, 'utf8'));
let failed = 0;
const test = (name, f) => { try { f(); console.log(`ok - ${name}`); } catch (e) { failed++; console.log(`not ok - ${name}: ${e.message}`); } };
const withLinks = (id, connections) => { const w = wiki(); w.features.find((t) => t.id === id).connections = connections; return M.build(w, files); };
const zone = (g, t) => g.zones.find((z) => z.title === t)?.ids;

test('the example has no problems', () => { const g = M.build(wiki(), files, releases); assert.deepEqual(g.problems, []); assert.equal(g.edges.length, 13); assert.equal(g.overview.id, 'system-overview'); });
test('zones', () => { const g = M.build(wiki(), files); assert.deepEqual(zone(g, 'Kitchen'), ['daily-menu']); assert.deepEqual(zone(g, 'Services'), ['svc.order', 'svc.kitchen']); assert.equal(zone(g, 'Outside systems').length, 3); });
test('planned work without a page gets a card', () => { const g = M.build(wiki(), files); assert.ok(zone(g, 'Not in the wiki yet').every((id) => g.nodes.get(id).kind === 'planned')); });
test('releases reach what they cover', () => { const g = M.build(wiki(), files, releases); assert.equal(g.nodes.get('place-order').releases[0].unit, 'android-app'); assert.equal(g.nodes.get('svc.order').releases[0].unit, 'order-service'); assert.equal(g.nodes.get('daily-menu').releases.length, 0); });
test('other projects: one card each, with their exact name', () => {
  const g = withLinks('place-order', [{ to: 'my-bot/menu-reader', how: 'request', why: 'x' }, { to: 'project:my-bot', how: 'data', why: 'y', unconfirmed: true }]);
  assert.deepEqual(zone(g, 'Other projects'), ['project:my-bot']); assert.equal(g.nodes.get('project:my-bot').title, 'my-bot'); assert.deepEqual(g.nodes.get('project:my-bot').parts, ['Menu reader']);
  assert.deepEqual(g.edges.filter((e) => e.to === 'project:my-bot').map((e) => e.guess), [false, true]);
});
test('a missing target is a problem, not a line', () => { const g = withLinks('place-order', [{ to: 'gone', how: 'data', why: 'x' }]); assert.equal(g.problems.length, 1); assert.equal(g.edges.filter((e) => e.from === 'place-order').length, 0); });
test('no connections key: services are drawn without a reason', () => { const g = withLinks('place-order', undefined); assert.equal(g.unrecorded, 1); assert.deepEqual(g.edges.filter((e) => e.from === 'place-order').map((e) => [e.to, e.why]), [['svc.order', ''], ['svc.kitchen', '']]); });
test('an empty list means it was checked', () => { const g = withLinks('place-order', []); assert.equal(g.unrecorded, 0); assert.ok(g.nodes.get('place-order').recorded); });
test('an empty or broken wiki.yaml still gives a page', () => { for (const y of [null, undefined, {}, { features: 'x', services: null }]) { const g = M.build(y, {}); const l = M.layout(g); assert.ok(l.w > 0 && l.h >= 0); } });
test('no two cards overlap, and the layout is repeatable', () => {
  const ids = Array.from({ length: 40 }, (_, i) => `t${i}`);
  const w = { products: [{ id: 'a', title: 'A' }, { id: 'b', title: 'B' }], features: ids.map((id, i) => ({ id, product: i % 3 ? 'a' : 'b', connections: [1, 7, 11].map((n) => ({ to: `t${(i * n + n) % 40}`, how: 'data', why: 'x' })).filter((c) => c.to !== id) })) };
  const one = M.layout(M.build(w, {})), c = [...one.cards.values()];
  assert.equal(c.length, 40);
  c.forEach((a, i) => c.slice(i + 1).forEach((b) => assert.ok(a.x + a.w <= b.x || b.x + b.w <= a.x || a.y + a.h <= b.y || b.y + b.h <= a.y)));
  assert.deepEqual([...M.layout(M.build(w, {})).cards], [...one.cards]);
});
test('what relies on others sits above them', () => assert.deepEqual(M.rows(['a', 'b', 'c'], [{ from: 'c', to: 'b' }, { from: 'b', to: 'a' }], 6).rows, [['c'], ['b'], ['a']]));
test('links', () => {
  assert.deepEqual(M.resolve('products/x/y/README.md', '../../../glossary.md#menu'), { path: 'glossary.md', hash: 'menu' });
  assert.deepEqual(M.resolve('products/x/y/README.md', '../../../../specs/a.md'), { path: '../specs/a.md', hash: '' });
  assert.equal(M.resolve('README.md', 'https://example.com'), null);
  assert.deepEqual(M.resolve('a/README.md', '#here'), { path: 'a/README.md', hash: 'here' });
});
test('progress: state, purpose and open items', () => {
  const [f] = M.readProgress('- **Area**\n  - 🟡 **Track** `track` — follow it\n    - ✅ Done\n    - 👤 Ask\n      - 💡 2027-01-01 — x\n  - ✅ **Other** `other` — y\n');
  assert.equal(f.state, 'In progress'); assert.equal(f.text, 'follow it'); assert.deepEqual(f.items.map((i) => i.text), ['Ask']);
});
process.exit(failed ? 1 : 0);
