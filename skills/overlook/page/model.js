/* Turns the wiki's files into a graph and a layout. No browser access, so it can be tested alone. */
const Model = (() => {
  const HOW = {
    request: 'Asks it and gets an answer', event: 'Reacts to its messages', data: 'Reads its data',
    library: 'Built with its code', file: 'Exchanges files with it', opens: 'Opens its screens', 'runs-in': 'Runs inside it',
  };
  const STATES = { '✅': 'Done', '🟡': 'In progress', '📝': 'Planned', '⏳': 'Pending', '👤': 'Needs you', '⛔': 'Dropped' };
  const OPEN = ['🟡', '📝', '⏳', '👤'];
  const words = (id) => { const s = id.replace(/^ext\./, '').replace(/[-.]/g, ' '); return s.charAt(0).toUpperCase() + s.slice(1); };
  const list = (v) => (Array.isArray(v) ? v : []);

  /** progress.md → its features, each with a state, purpose and open items. */
  function readProgress(text) {
    const features = [];
    let feature = null, depth = 0;
    for (const line of (text || '').split(/\r?\n/)) {
      const item = line.match(/^(\s*)- (.*)$/);
      if (!item) continue;
      const indent = item[1].length;
      const icon = Object.keys(STATES).find((i) => item[2].startsWith(i));
      const head = icon && item[2].slice(icon.length).match(/^\s*\*\*(.+?)\*\*\s*`([^`]+)`\s*(?:[—–-]\s*)?(.*)$/);
      if (head) {
        feature = { id: head[2], title: head[1], icon, state: STATES[icon], text: head[3], items: [] };
        depth = indent;
        features.push(feature);
      } else if (feature && indent > depth) {
        if (icon && OPEN.includes(icon)) feature.items.push({ icon, state: STATES[icon], text: item[2].slice(icon.length).trim() });
      } else feature = null;
    }
    return features;
  }

  /** The opening text of a README: what comes before its first section, without the stamp line. */
  function opening(text) {
    const body = (text || '').split(/^## /m)[0].replace(/^# .*$/m, '');
    return body.split(/\n\s*\n/).map((p) => p.trim())
      .filter((p) => p && !/^\*(Content last changed|For engineers|What it does)/.test(p) && !p.startsWith('>')).join('\n\n');
  }

  /** wiki.yaml and the pages → {project, nodes, edges, zones, problems}. */
  function build(yaml, files, deployments) {
    const wiki = yaml || {}, nodes = new Map(), edges = [], problems = [];
    const project = { id: wiki.project?.id || '', title: wiki.project?.title || '' };
    const products = list(wiki.products).map((p) => ({ id: p.id, title: p.title || words(p.id) }));
    const productTitle = (id) => products.find((p) => p.id === id)?.title || (products.length ? 'Shared' : 'Features');
    const progress = readProgress(files['progress.md']);
    let overview = null;
    const add = (t, kind) => {
      if (!t?.id) return;
      if (nodes.has(t.id)) return problems.push(`${t.id} is listed twice in wiki.yaml.`);
      const node = {
        id: t.id, kind, title: t.title || words(t.id), product: t.product || '', group: kind === 'service' ? 'Services' : productTitle(t.product),
        folder: (t.folder || '').replace(/\/$/, ''), code: list(t.code), docs: list(t.docs), raw: t,
        recorded: Array.isArray(t.connections), progress: progress.find((p) => p.id === t.id) || null, releases: [],
      };
      if (t.id === 'system-overview') overview = node; else nodes.set(t.id, node);
    };
    list(wiki.features).forEach((t) => add(t, 'feature'));
    list(wiki.services).forEach((t) => add(t, 'service'));
    const externals = list(wiki.externals);
    const topics = [...nodes.values()];

    for (const node of topics) {
      if (!node.recorded) {
        for (const to of list(node.raw.services)) {
          if (nodes.has(to) && to !== node.id) edges.push({ from: node.id, to, how: '', why: '', down: '', guess: false });
        }
        continue;
      }
      for (const c of node.raw.connections) {
        let to = c?.to, part = '';
        if (typeof to !== 'string') { problems.push(`${node.title}: a connection has no target.`); continue; }
        if (!nodes.has(to) || nodes.get(to).kind === 'project') {
          const external = externals.find((x) => x.id === to);
          const elsewhere = to.match(/^project:(.+)$/) || to.match(/^([^/]+)\/(.+)$/);
          if (external) nodes.set(to, { id: to, kind: 'external', title: external.title || words(to), group: 'Outside systems' });
          else if (elsewhere) {
            part = elsewhere[2] ? words(elsewhere[2]) : '';
            to = `project:${elsewhere[1]}`;
            if (!nodes.has(to)) nodes.set(to, { id: to, kind: 'project', title: elsewhere[1], group: 'Other projects', parts: [] });
            if (part && !nodes.get(to).parts.includes(part)) nodes.get(to).parts.push(part);
          } else { problems.push(`${node.title} relies on "${to}", which isn't in this wiki.`); continue; }
        }
        edges.push({ from: node.id, to, part, how: c.how || '', why: c.why || '', down: c.if_down || '', guess: !!c.unconfirmed });
      }
    }

    for (const d of list(deployments?.deployments)) {
      const covers = list(d.covers), all = covers.includes('project');
      for (const node of topics) {
        if (all || covers.includes(node.id) || covers.includes(`product:${node.product}`)) node.releases.push(d);
      }
    }

    for (const p of progress) {
      if (nodes.has(p.id) || p.id === overview?.id || !OPEN.includes(p.icon)) continue;
      nodes.set(p.id, { id: p.id, kind: 'planned', title: p.title, group: 'Not in the wiki yet', progress: p });
    }

    const all = [...nodes.values()], pick = (f) => all.filter(f).map((n) => n.id);
    const zones = [
      ...(products.length ? products : [{ id: null, title: 'Features' }]).map((p) => ({
        title: p.title, main: true,
        ids: pick((n) => n.kind === 'feature' && (p.id === null ? true : n.product === p.id)),
      })),
      { title: 'Shared by several products', main: true, ids: products.length ? pick((n) => n.kind === 'feature' && !products.some((p) => p.id === n.product)) : [] },
      { title: 'Services', ids: pick((n) => n.kind === 'service') },
      { title: 'Outside systems', ids: pick((n) => n.kind === 'external') },
      { title: 'Other projects', ids: pick((n) => n.kind === 'project') },
      { title: 'Not in the wiki yet', ids: pick((n) => n.kind === 'planned') },
    ].filter((z) => z.ids.length);
    return { project, nodes, edges, zones, problems, overview, unrecorded: topics.filter((n) => !n.recorded).length };
  }

  /** Rows for one zone: what relies on others above, what others rely on below. Same input, same rows. */
  function rows(ids, edges, widest) {
    const inside = new Set(ids), links = [], seen = new Set();
    for (const e of edges) {
      const key = `${e.from}>${e.to}`;
      if (inside.has(e.from) && inside.has(e.to) && e.from !== e.to && !seen.has(key)) { seen.add(key); links.push([e.from, e.to]); }
    }
    const linked = ids.filter((id) => links.some((l) => l.includes(id))), loose = ids.filter((id) => !linked.includes(id));
    // Order the topics so that few links point upwards, even when some rely on each other.
    let left = [...linked];
    const head = [], tail = [];
    while (left.length) {
      const out = (id) => links.filter((l) => l[0] === id && left.includes(l[1])).length;
      const into = (id) => links.filter((l) => l[1] === id && left.includes(l[0])).length;
      let next = left.find((id) => !out(id));
      if (next) tail.unshift(next);
      else {
        next = left.find((id) => !into(id)) || left.reduce((a, b) => (out(b) - into(b) > out(a) - into(a) ? b : a));
        head.push(next);
      }
      left = left.filter((id) => id !== next);
    }
    const order = [...head, ...tail], place = new Map(order.map((id, i) => [id, i])), rank = new Map();
    for (const id of order) {
      const above = links.filter((l) => l[1] === id && place.get(l[0]) < place.get(id)).map((l) => rank.get(l[0]) + 1);
      rank.set(id, Math.max(0, ...above));
    }
    let layers = [];
    for (const id of order) (layers[rank.get(id)] ??= []).push(id);
    // Few, wide rows: join the two neighbouring rows that are shortest together until the zone is wide enough.
    const target = Math.max(1, Math.round(Math.sqrt(order.length * 0.9)));
    while (layers.length > target && order.length > 5) {
      let at = -1;
      for (let i = 0; i + 1 < layers.length; i++) {
        const size = layers[i].length + layers[i + 1].length;
        if (size <= widest && (at < 0 || size < layers[at].length + layers[at + 1].length)) at = i;
      }
      if (at < 0) break;
      layers.splice(at, 2, [...layers[at], ...layers[at + 1]]);
    }
    // Keep linked topics near each other across rows.
    const spot = new Map(), settle = () => layers.forEach((r) => r.forEach((id, i) => spot.set(id, (i + 0.5) / r.length)));
    settle();
    for (let pass = 0; pass < 6; pass++) {
      for (const r of pass % 2 ? [...layers].reverse() : layers) {
        const pull = new Map(r.map((id) => {
          const near = links.filter((l) => l.includes(id)).map((l) => spot.get(l[0] === id ? l[1] : l[0]));
          return [id, near.reduce((a, b) => a + b, 0) / near.length];
        }));
        r.sort((a, b) => pull.get(a) - pull.get(b) || place.get(a) - place.get(b));
        r.forEach((id, i) => spot.set(id, (i + 0.5) / r.length));
      }
    }
    if (loose.length) layers.push(loose);
    layers = layers.flatMap((r) => {
      const n = Math.ceil(r.length / widest), size = Math.ceil(r.length / n);
      return Array.from({ length: n }, (_, i) => r.slice(i * size, (i + 1) * size));
    });
    return { rows: layers, linked: linked.length > 0 };
  }

  const CARD = { w: 178, h: 60, gapX: 24, gapY: 14, lineY: 62 }, PAD = 18, HEAD = 44, SPACE = 32;
  /** Boxes for zones and cards. */
  function layout(graph) {
    const cards = new Map(), boxes = [];
    const size = (zone, widest) => {
      const r = rows(zone.ids, graph.edges, widest), gap = r.linked ? CARD.lineY : CARD.gapY, most = Math.max(...r.rows.map((x) => x.length));
      const w = Math.max(PAD * 2 + most * (CARD.w + CARD.gapX) - CARD.gapX, PAD * 2 + zone.title.length * 9.5);
      return { zone, ...r, gap, w, h: HEAD + r.rows.length * (CARD.h + gap) - gap + PAD };
    };
    const put = (z, x, y, w = z.w) => {
      boxes.push({ title: z.zone.title, x, y, w, h: z.h, ids: z.zone.ids });
      z.rows.forEach((r, i) => {
        const rowW = r.length * (CARD.w + CARD.gapX) - CARD.gapX, left = z.linked ? x + (w - rowW) / 2 : x + PAD;
        r.forEach((id, j) => cards.set(id, { x: left + j * (CARD.w + CARD.gapX), y: y + HEAD + i * (CARD.h + z.gap), w: CARD.w, h: CARD.h }));
      });
    };
    // Products first: tall ones make columns, small ones stack beside them.
    const main = graph.zones.filter((z) => z.main).map((z) => size(z, Math.min(6, Math.max(3, Math.ceil(Math.sqrt(z.ids.length * 1.6)))))), tallest = Math.max(0, ...main.map((z) => z.h));
    const columns = [];
    for (const z of main) {
      const last = columns.at(-1);
      if (last && last.h + SPACE + z.h <= tallest) { last.zones.push(z); last.h += SPACE + z.h; last.w = Math.max(last.w, z.w); }
      else columns.push({ zones: [z], h: z.h, w: z.w });
    }
    let x = 0, y = 0, shelf = 0, width = 0;
    const limit = Math.max(1900, ...columns.map((c) => c.w));
    for (const c of columns) {
      if (x && x + c.w > limit) { x = 0; y += shelf + SPACE; shelf = 0; }
      let top = y;
      for (const z of c.zones) { put(z, x, top, c.w); top += z.h + SPACE; }
      x += c.w + SPACE; shelf = Math.max(shelf, c.h); width = Math.max(width, x - SPACE);
    }
    y += shelf ? shelf + SPACE : 0;
    // Then what they stand on.
    width = Math.max(width, 6 * CARD.w);
    x = 0; shelf = 0;
    const widest = Math.max(3, Math.floor((width - PAD * 2 + CARD.gapX) / (CARD.w + CARD.gapX)));
    for (const zone of graph.zones.filter((z) => !z.main)) {
      const z = size(zone, widest);
      if (x && x + z.w > width) { x = 0; y += shelf + SPACE; shelf = 0; }
      put(z, x, y); x += z.w + SPACE; shelf = Math.max(shelf, z.h);
    }
    return { cards, boxes, w: width, h: y + shelf };
  }

  /** A link on a wiki page → a path from the wiki folder, or null for a web address. */
  function resolve(from, href) {
    if (/^[a-z][a-z0-9+.-]*:|^\/\//i.test(href)) return null;
    const [path, hash = ''] = href.split('#');
    if (!path) return { path: from, hash };
    const out = from.split('/').slice(0, -1);
    for (const part of decodeURI(path).split('/')) {
      if (part === '..' && out.length && out.at(-1) !== '..') out.pop();
      else if (part && part !== '.') out.push(part);
    }
    return { path: out.join('/') + (path.endsWith('/') ? '/' : ''), hash };
  }
  return { HOW, STATES, build, layout, opening, readProgress, resolve, rows, words };
})();
if (typeof module !== 'undefined') module.exports = Model;
