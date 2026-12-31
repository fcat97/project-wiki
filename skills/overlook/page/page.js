(() => {
  const $ = (s, root = document) => root.querySelector(s), $$ = (s, root = document) => [...root.querySelectorAll(s)];
  const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
  const plain = (s) => s.replace(/&lt;/g, '<').replace(/&amp;/g, '&');
  const count = (n, one, many = one + 's') => `${n} ${n === 1 ? one : many}`;

  /* ---------- the wiki's files ---------- */
  const files = {}, facts = {}, broken = [];
  $$('script[data-file]').forEach((s) => { files[s.dataset.file] = plain(s.textContent); });
  $$('script[data-fact]').forEach((s) => { facts[s.dataset.fact] = plain(s.textContent); });
  const yaml = (name) => {
    try { return jsyaml.load(facts[name] || ''); } catch (e) {
      broken.push(`${name} can't be read: ${e.reason || e.message}${e.mark ? ` (line ${e.mark.line + 1})` : ''}.`); return null;
    }
  };
  const info = yaml('facts') || {}, manifest = yaml('wiki.yaml') || {}, deployments = yaml('deployments.yaml');
  const graph = Model.build(manifest, files, deployments), plan = Model.layout(graph);
  const problems = [...broken, ...graph.problems];
  const homeTitle = (files['README.md'] || '').match(/^# (.+)$/m)?.[1].replace(/\s*`[^`]*`$/, '').replace(/ wiki$/i, '');
  const project = graph.project.title || homeTitle || info.folder || 'This project';
  document.title = `${project} overlook`;
  const nodes = graph.nodes, outs = (id) => graph.edges.filter((e) => e.from === id), ins = (id) => graph.edges.filter((e) => e.to === id);
  const HOME = '@project';

  /* ---------- where you are: kept in the address, so reload, back and bookmarks work ---------- */
  let at = { view: 'map', id: '', tab: 'overview', doc: '' }, finding = false;
  const read = () => {
    const q = new URLSearchParams(location.hash.slice(1)), id = q.get('id') || '';
    const known = nodes.has(id) || id === HOME;
    return { view: q.get('view') === 'focus' && nodes.has(id) ? 'focus' : 'map', id: known ? id : '', tab: q.get('tab') || 'overview', doc: known && q.get('doc') || '', part: q.get('part') || '' };
  };
  const go = (change, { replace = false } = {}) => {
    const next = { ...at, part: '', ...change }, q = new URLSearchParams();
    if (next.view === 'focus' && nodes.has(next.id)) q.set('view', 'focus');
    if (next.id) { q.set('id', next.id); if (next.tab !== 'overview') q.set('tab', next.tab); if (next.doc) q.set('doc', next.doc); if (next.part) q.set('part', next.part); }
    const hash = `#${q}`;
    if (hash === location.hash || (hash === '#' && !location.hash)) return;
    if (replace) history.replaceState(null, '', hash); else history.pushState(null, '', hash);
    draw();
  };
  const pick = (id) => go({ id, tab: at.id && nodes.has(id) && at.tab === 'connections' ? 'connections' : 'overview', doc: '' });

  /* ---------- Markdown ---------- */
  const md = markdownit({ html: false, linkify: false });
  md.validateLink = (url) => !/^\s*(javascript|vbscript|data|file):/i.test(url);
  const fence = md.renderer.rules.fence;
  md.renderer.rules.fence = (t, i, ...rest) => t[i].info.trim().startsWith('mermaid')
    ? `<div class="diagram" data-diagram="${esc(t[i].content)}"><span class="quiet">Drawing the diagram…</span></div>` : fence(t, i, ...rest);
  md.renderer.rules.table_open = () => '<div class="scroll"><table>';
  md.renderer.rules.table_close = () => '</table></div>';
  md.renderer.rules.heading_open = (t, i) => {
    const inline = t[i + 1], last = inline.children.at(-1), raw = inline.children.map((c) => c.content).join('');
    let id = raw.trim().toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
    const section = last?.type === 'code_inline' && inline.children.length > 1 ? last.content : '';
    if (section) { inline.children.pop(); }
    return `<${t[i].tag} data-anchor="${esc(id)}"${section ? ` data-section="${esc(section)}"` : ''}>`;
  };
  md.core.ruler.push('tidy', (state) => {
    for (const t of state.tokens) for (const c of t.children || []) if (c.type === 'text') c.content = c.content.replace(/<\/?(details|summary|br)\s*\/?>/g, ' ');
  });
  const topicAt = (path) => [...nodes.values(), graph.overview].find((n) => n?.folder && (path === `${n.folder}/README.md` || path === n.folder || path === `${n.folder}/`));
  /** Markdown from a wiki page → HTML whose links work from this page. */
  function html(text, from) {
    const box = document.createElement('template');
    box.innerHTML = md.render(text.replace(/^<!--.*?-->$/gms, ''));
    for (const a of box.content.querySelectorAll('a')) {
      const to = Model.resolve(from, a.getAttribute('href'));
      if (!to) { a.target = '_blank'; a.rel = 'noopener noreferrer'; continue; }
      const page = files[to.path] !== undefined ? to.path : files[`${to.path.replace(/\/$/, '')}/README.md`] !== undefined ? `${to.path.replace(/\/$/, '')}/README.md` : '';
      if (page) { a.href = '#'; a.dataset.page = page; a.dataset.part = to.hash; } else { a.href = encodeURI(to.path); a.target = '_blank'; a.rel = 'noopener'; }
    }
    for (const img of box.content.querySelectorAll('img')) {
      const to = Model.resolve(from, img.getAttribute('src'));
      if (to) img.setAttribute('src', encodeURI(to.path)); else img.replaceWith(`[${img.alt || 'image'}]`);
    }
    return box.innerHTML;
  }

  /* ---------- diagrams: unpacked only when one is shown ---------- */
  let drawer, drawn = 0;
  const loadDrawer = () => (drawer ??= (async () => {
    const bytes = Uint8Array.from(atob($('#mermaid').textContent.replace(/\s/g, '')), (c) => c.charCodeAt(0));
    const script = document.createElement('script');
    script.textContent = await new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).text();
    document.head.append(script);
    return window.mermaid;
  })());
  async function drawDiagrams(root) {
    for (const box of $$('[data-diagram]', root)) {
      const code = box.dataset.diagram;
      try {
        const m = await loadDrawer();
        m.initialize({ startOnLoad: false, securityLevel: 'strict', theme: dark() ? 'dark' : 'neutral', fontFamily: getComputedStyle(document.body).fontFamily });
        const { svg } = await m.render(`diagram-${++drawn}`, code);
        if (box.isConnected) box.innerHTML = svg;
      } catch {
        box.innerHTML = `<p class="quiet">This diagram can't be drawn here. Its text:</p><pre>${esc(code)}</pre>`;
      }
    }
    $$('body > [id^="ddiagram-"]').forEach((e) => e.remove());
  }

  /* ---------- lines ---------- */
  const heads = `<defs>${['o', 'i'].map((c) => `<marker id="head-${c}" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto"><path d="M0 0L8 4L0 8z" style="fill:var(--${c === 'o' ? 'out' : 'in'});stroke:none"/></marker>`).join('')}</defs>`;
  function curve(a, b, shift = 0) {
    if (shift) { a = { ...a, x: a.x + shift }; b = { ...b, x: b.x + shift }; }
    const ac = [a.x + a.w / 2, a.y + a.h / 2], bc = [b.x + b.w / 2, b.y + b.h / 2], dx = bc[0] - ac[0], dy = bc[1] - ac[1];
    if (Math.abs(dy) < a.h) {
      const d = Math.sign(dx) || 1, p = ac[0] + d * a.w / 2, q = bc[0] - d * (b.w / 2 + 3), near = Math.abs(q - p) < 60;
      if (near) return `M${p} ${ac[1]}C${(p + q) / 2} ${ac[1]} ${(p + q) / 2} ${bc[1]} ${q} ${bc[1]}`;
      // Go round the cards in between.
      const y = Math.min(a.y, b.y), lift = y - 26, from = ac[0] + d * a.w * .3, to = bc[0] - d * b.w * .3;
      return `M${from} ${a.y}C${from} ${lift} ${to} ${lift} ${to} ${b.y - 3}`;
    }
    const d = Math.sign(dy), lean = Math.max(-.32, Math.min(.32, dx / 1400)), p = [ac[0] + lean * a.w, ac[1] + d * a.h / 2], q = [bc[0] - lean * b.w, bc[1] - d * (b.h / 2 + 3)], k = Math.max(16, Math.abs(q[1] - p[1]) * .5);
    return `M${p}C${p[0]} ${p[1] + d * k} ${q[0]} ${q[1] - d * k} ${q}`;
  }

  /* ---------- map ---------- */
  const note = (n) => {
    if (n.kind === 'planned') return n.progress.state;
    const o = new Set(outs(n.id).map((e) => e.to)).size, i = new Set(ins(n.id).map((e) => e.from)).size;
    if (n.kind === 'external' || n.kind === 'project') return `used by ${i}`;
    if (!n.recorded && !o && !i) return 'not recorded yet';
    const text = o && i ? `relies on ${o}, used by ${i}` : o ? `relies on ${o}` : i ? `used by ${i}` : 'works on its own';
    return n.progress && n.progress.icon !== '✅' ? `${n.progress.icon} ${text}` : text;
  };
  const px = (b) => `left:${b.x}px;top:${b.y}px;width:${b.w}px;height:${b.h}px`;
  $('#world').innerHTML = plan.boxes.map((b) => `<div class="zone" style="${px(b)}"><h2>${esc(b.title)}</h2></div>`).join('')
    + '<svg class="lines" id="rest" width="1" height="1"></svg><svg class="lines" id="lit" width="1" height="1"></svg>'
    + plan.boxes.flatMap((b) => b.ids).map((id) => {
      const n = nodes.get(id);
      return `<button class="card ${n.kind}" data-id="${esc(id)}" title="${esc(n.title)}" style="${px(plan.cards.get(id))}"><b>${esc(n.title)}</b><small>${esc(note(n))}</small></button>`;
    }).join('');
  $('#rest').innerHTML = graph.edges.map((e) => `<path class="r${e.guess ? ' guess' : ''}" d="${curve(plan.cards.get(e.from), plan.cards.get(e.to))}"/>`).join('');
  let cam = { x: 0, y: 0, s: 1 };
  function aim(fly) {
    const w = $('#world');
    w.classList.toggle('fly', !!fly);
    w.style.transform = `translate(${cam.x}px,${cam.y}px) scale(${cam.s})`;
    w.style.setProperty('--inv', Math.min(1.3, Math.max(1, .92 / cam.s)));
    w.classList.toggle('far', cam.s < .6);
  }
  function fit(b, fly = true) {
    const m = $('#map').getBoundingClientRect(), panel = $('#panel').classList.contains('on') ? (at.doc ? 780 : 400) : 0;
    const sheet = innerWidth <= 760 && panel, wide = !sheet && m.width - panel > 340 ? m.width - panel : m.width, w = wide - 64, h = (sheet ? m.height * .48 : m.height) - 100, s = Math.min(1.15, Math.max(.3, Math.min(w / b.w, h / b.h)));
    cam = { s, x: 32 + (w - b.w * s) / 2 - b.x * s, y: 24 + Math.max(0, h - b.h * s) / 2 - b.y * s };
    aim(fly);
  }
  const fitAll = (fly) => fit({ x: 0, y: 0, w: plan.w, h: plan.h }, fly);
  function zoom(x, y, by) {
    const s = Math.min(2, Math.max(.25, cam.s * by));
    cam = { s, x: x - (x - cam.x) * s / cam.s, y: y - (y - cam.y) * s / cam.s };
    aim();
  }
  function light(id) {
    const o = nodes.has(id) ? outs(id) : [], i = nodes.has(id) ? ins(id) : [], w = $('#world');
    w.classList.toggle('lit-mode', nodes.has(id));
    $$('.card', w).forEach((c) => {
      const k = c.dataset.id, isOut = o.some((e) => e.to === k), isIn = i.some((e) => e.from === k);
      c.classList.toggle('sel', k === at.id); c.classList.toggle('out', isOut); c.classList.toggle('in', isIn);
      c.classList.toggle('lit', isOut || isIn || k === id);
      if (k === at.id) c.setAttribute('aria-current', 'true'); else c.removeAttribute('aria-current');
    });
    const line = (e, c) => `<path class="${c}${e.guess ? ' guess' : ''}" d="${curve(plan.cards.get(e.from), plan.cards.get(e.to), c === 'i' && o.some((x) => x.to === e.from) ? 14 : 0)}" marker-end="url(#head-${c})"/>`;
    $('#lit').innerHTML = heads + o.map((e) => line(e, 'o')).join('') + i.map((e) => line(e, 'i')).join('');
  }
  function around(id) {
    const cards = [id, ...outs(id).map((e) => e.to), ...ins(id).map((e) => e.from)].map((k) => plan.cards.get(k));
    const x = Math.min(...cards.map((c) => c.x)), y = Math.min(...cards.map((c) => c.y)) - 26;
    return { x, y, w: Math.max(...cards.map((c) => c.x + c.w)) - x, h: Math.max(...cards.map((c) => c.y + c.h)) - y };
  }

  /* ---------- focus ---------- */
  const reason = (e) => [e.part && `${e.part}:`, e.why || Model.HOW[e.how] || '', e.guess && '(unconfirmed)'].filter(Boolean).join(' ');
  function side(id, edges, end) {
    const me = nodes.get(id), groups = new Map();
    for (const e of edges) {
      const n = nodes.get(e[end]), g = n.kind === 'feature' && n.group === me.group ? 'Same product' : n.group;
      if (!groups.has(g)) groups.set(g, []);
      groups.get(g).push([n, e]);
    }
    return [...groups].map(([g, list]) => `<h4>${esc(g === 'Same product' && !manifest.products?.length ? 'Features' : g)}</h4><div class="group">${list.map(([n, e]) =>
      `<button class="nb ${n.kind}" data-id="${esc(n.id)}" data-guess="${e.guess ? 1 : ''}" title="${esc(`${n.title}: ${reason(e)}`)}"><b>${esc(n.title)}</b><small>${esc(reason(e))}</small></button>`).join('')}</div>`).join('');
  }
  const crowd = (n) => (n > 12 ? ' dense two' : n > 6 ? ' dense' : '');
  const nothing = (n) => (n.kind === 'external' || n.kind === 'project' ? 'This wiki doesn\'t say what it relies on.' : n.kind === 'planned' ? 'Not known until it has a wiki page.' : n.recorded ? 'Works on its own.' : 'Connections not recorded yet.');
  function drawFocus() {
    const n = nodes.get(at.id), box = $('#focus'), o = outs(n.id), i = ins(n.id);
    const room = $('#panel').classList.contains('on') && innerWidth > 1100 ? (at.doc ? 800 : 424) : 24;
    box.style.paddingRight = `${room}px`; box.classList.toggle('tight', box.clientWidth - room < 860);
    box.innerHTML = `<div class="fgrid"><svg class="lines" width="1" height="1"></svg>
      <div class="col L${crowd(i.length)}"><h3>Relies on it: ${i.length}</h3>${side(n.id, i, 'from') || '<p class="quiet">Nothing here relies on this.</p>'}</div>
      <div class="hub"><span class="quiet">${esc(n.group)}</span><h2>${esc(n.title)}</h2>${lead(n)}${n.folder ? `<button class="go" data-doc="${esc(n.folder)}/README.md">Read the page</button>` : ''}</div>
      <div class="col R${crowd(o.length)}"><h3>It relies on: ${o.length}</h3>${side(n.id, o, 'to') || `<p class="quiet">${nothing(n)}</p>`}</div></div>`;
    focusLines();
  }
  const lead = (n) => {
    const text = n.folder ? Model.opening(files[`${n.folder}/README.md`]) : n.progress?.text || '';
    if (!text) return n.kind === 'project' ? '<p class="quiet">Another project. Only what this wiki says about it is shown.</p>' : n.kind === 'external' ? '<p class="quiet">Run by someone else.</p>' : '';
    const t = document.createElement('div'); t.innerHTML = html(text, `${n.folder || '.'}/README.md`);
    const words = t.textContent.trim().replace(/\s+/g, ' '), ends = [...words.matchAll(/[.!?](?= [A-Z]|$)/g)].map((m) => m.index + 1), cut = ends.filter((e) => e <= 230).at(-1) || ends[0] || 230;
    return `<p>${esc(words.slice(0, cut))}</p>`;
  };
  function focusLines() {
    const grid = $('.fgrid'); if (!grid) return;
    const o = grid.getBoundingClientRect(), q = (el) => { const r = el.getBoundingClientRect(); return { x: r.x - o.x, y: r.y - o.y, w: r.width, h: r.height }; }, hub = q($('.hub', grid));
    const line = (x1, y1, x2, y2, c, guess) => { const k = (x2 - x1) * .5; return `<path class="${c}${guess ? ' guess' : ''}" marker-end="url(#head-${c})" d="M${x1} ${y1}C${x1 + k} ${y1} ${x2 - k} ${y2} ${x2} ${y2}"/>`; };
    const port = (i, n) => hub.y + hub.h * (.2 + .6 * (n < 2 ? .5 : i / (n - 1)));
    const draw = (sel, c) => { const col = $(sel, grid), all = $$('.nb', grid.querySelector(sel)), edge = col.classList.contains('two') ? all.filter((_, i) => i < 0) : all; return edge.map((el, i) => { const b = q(el), g = el.dataset.guess; return c === 'i' ? line(b.x + b.w, b.y + b.h / 2, hub.x - 4, port(i, edge.length), c, g) : line(hub.x + hub.w, port(i, edge.length), b.x - 4, b.y + b.h / 2, c, g); }).join('')
      + (col.classList.contains('two') ? (() => { const b = q(col), y = hub.y + hub.h / 2; return c === 'i' ? line(b.x + b.w + 4, y, hub.x - 4, y, c) : line(hub.x + hub.w, y, b.x - 6, y, c); })() : ''); };
    $('svg.lines', grid).innerHTML = heads + draw('.L', 'i') + draw('.R', 'o');
  }

  /* ---------- details ---------- */
  const fact = (k, v) => (v ? `<dt>${k}</dt><dd>${v}</dd>` : '');
  const day = (d) => (d instanceof Date ? d.toISOString().slice(0, 10) : String(d ?? ''));
  const release = (d) => `${esc(d.title || d.unit)} ${esc(d.version)}${d.environment && d.environment !== 'production' ? ` in ${esc(d.environment)}` : ''}, ${esc(day(d.date))}`;
  const freshness = () => {
    const n = info.behind;
    if (n === undefined) return '';
    if (n === 'unknown') return '<span class="warn">can\'t compare</span> with the code';
    return (n ? `<span class="warn">${count(n, 'commit')} behind</span> the code` : '<span class="ok">matched the code</span>') + ` on ${esc(day(info.built))}`;
  };
  const inline = (text, from = 'progress.md') => html(text, from).replace(/^<p>|<\/p>\s*$/g, '');
  const docName = (p) => { const s = p.split('/').pop().replace(/\.md$/, '').replace(/^\d{4}-\d\d-\d\d-/, '').replace(/[-_]/g, ' '); return /^readme$/i.test(s) ? `${p.split('/').slice(-2, -1)[0] || 'Project'} README` : s.charAt(0).toUpperCase() + s.slice(1); };
  const up = () => '../'.repeat(String(manifest.wiki_dir || 'docs/wiki').split('/').filter((p) => p && p !== '.').length);
  const toRepo = (p, label = docName(p)) => `<a class="item" href="${esc(encodeURI(up() + p))}" target="_blank" rel="noopener"><b>${esc(label)}</b><small>${esc(p)}</small></a>`;
  const toPage = (path, title, text) => `<button class="item" data-doc="${esc(path)}"><b>${esc(title)}</b><small>${esc(text)}</small></button>`;
  const pagesOf = (n) => Object.keys(files).filter((f) => f.startsWith(`${n.folder}/`) && !/\/(README|technical)\.md$/.test(f));
  const tabs = {
    overview(n) {
      if (n.kind === 'project') return `<p>This is another project. Only what this wiki says about it is shown here.</p>${n.parts.length ? `<h4>Parts of it that are used</h4>${n.parts.map((p) => `<div class="item"><b>${esc(p)}</b></div>`).join('')}` : ''}${links(n)}`;
      if (n.kind === 'external') return `<p>An outside system, run by someone else.</p>${links(n)}`;
      const items = n.progress?.items || [];
      const text = n.kind === 'planned' ? n.progress.text : Model.opening(files[`${n.folder}/README.md`]);
      return `<div class="md">${text ? html(text, n.kind === 'planned' ? 'progress.md' : `${n.folder}/README.md`) : '<p>This topic has no page yet.</p>'}</div>`
        + (n.kind === 'planned' ? '<p class="quiet">This isn\'t in the wiki yet. It comes from progress.md.</p>' : '')
        + (items.length ? `<h4>Open work: ${items.length}</h4>${items.map((i) => `<div class="item"><small>${i.icon} ${i.state}</small><div class="md">${inline(i.text)}</div></div>`).join('')}` : '');
    },
    docs(n) {
      const own = [files[`${n.folder}/README.md`] !== undefined && toPage(`${n.folder}/README.md`, 'What it is', 'README, for everyone'),
        files[`${n.folder}/technical.md`] !== undefined && toPage(`${n.folder}/technical.md`, 'How it works', 'Technical page, for engineers'),
        ...pagesOf(n).map((f) => toPage(f, docName(f), f.slice(n.folder.length + 1)))].filter(Boolean);
      return `<h4>In this wiki</h4>${own.join('') || '<p class="quiet">No pages yet.</p>'}${n.docs.length ? `<h4>Specs and guides</h4>${n.docs.map((d) => toRepo(d)).join('')}` : ''}`;
    },
    connections: (n) => links(n),
    source: (n) => (n.code.length ? `<h4>Where its code is</h4>${n.code.map((c) => `<div class="item path">${esc(c)}</div>`).join('')}` : '<p class="quiet">No folders are listed for this topic.</p>'),
  };
  function links(n) {
    const row = (e, end) => { const t = nodes.get(e[end]); return `<button class="item" data-id="${esc(t.id)}"><b>${esc(t.title)}${e.part && end === 'to' ? `: ${esc(e.part)}` : ''}</b><small>${esc([e.why || '', e.part && end === 'from' ? `through ${e.part}` : ''].filter(Boolean).join(', ') || t.group)}</small>${e.how ? `<small>${esc(Model.HOW[e.how] || e.how)}${e.guess ? '. Unconfirmed' : ''}</small>` : ''}${e.down ? `<small>If it's down: ${esc(e.down)}</small>` : ''}</button>`; };
    const o = outs(n.id), i = ins(n.id), other = n.kind === 'project' || n.kind === 'external';
    return (n.recorded === false ? '<p>Connections aren\'t recorded yet. Say <b>add connections</b> to fill them in.</p>' : '')
      + (other ? '' : `<h4 class="R">It relies on: ${o.length}</h4>${o.map((e) => row(e, 'to')).join('') || `<p class="quiet">${nothing(n)}</p>`}`)
      + `<h4 class="L">Relies on it: ${i.length}</h4>${i.map((e) => row(e, 'from')).join('') || '<p class="quiet">Nothing here relies on this.</p>'}`;
  }
  function homePanel() {
    const list = [['README.md', 'About this project', 'The wiki\'s home page'], ...(graph.overview ? [[`${graph.overview.folder}/README.md`, 'System overview', 'How the parts fit together'], [`${graph.overview.folder}/technical.md`, 'System overview, for engineers', 'Modules, running and deploying']] : []),
      ['progress.md', 'Progress', 'What\'s done and what\'s next'], ['CHANGELOG.md', 'What changed', 'By wiki update'], ['glossary.md', 'Glossary', 'Words this project uses']].filter((d) => files[d[0]] !== undefined);
    const live = (Array.isArray(deployments?.deployments) ? deployments.deployments : []);
    return (problems.length ? `<h4 class="warn">Problems: ${problems.length}</h4>${problems.map((p) => `<div class="item">${esc(p)}</div>`).join('')}` : '')
      + (graph.unrecorded ? `<p>${count(graph.unrecorded, 'topic has', 'topics have')} no connections recorded yet. Say <b>add connections</b> to fill them in.</p>` : '')
      + `<h4>Read</h4>${list.map((d) => toPage(...d)).join('')}`
      + (live.length ? `<h4>Released</h4>${live.map((d) => `<div class="item"><b>${esc(d.title || d.unit)} ${esc(d.version)}</b><small>${esc(d.environment)}, ${esc(day(d.date))}</small></div>`).join('')}` : '');
  }
  let shown = '';
  function drawPanel() {
    const p = $('#panel'), n = nodes.get(at.id), home = at.id === HOME, key = JSON.stringify([at.id, at.tab, at.doc, dark()]);
    p.classList.toggle('on', !!at.id); p.classList.toggle('reading', !!at.doc); p.inert = !at.id;
    if (!at.id || key === shown) return;
    const had = p.contains(document.activeElement); shown = key;
    const head = home ? { group: 'Project', title: project } : n;
    const names = home ? [] : ['overview', ...(n.folder ? ['docs'] : []), ...(n.kind === 'feature' || n.kind === 'service' ? ['connections', 'source'] : [])];
    const tab = at.doc ? 'docs' : names.includes(at.tab) ? at.tab : 'overview';
    const facts = home ? fact('Wiki', freshness()) : n.kind === 'feature' || n.kind === 'service'
      ? fact('Status', n.progress && `${n.progress.icon} ${n.progress.state}`) + fact('Released', n.releases.map(release).join('<br>')) + fact('Wiki', freshness()) : n.kind === 'planned' ? fact('Status', `${n.progress.icon} ${n.progress.state}`) : '';
    const body = at.doc ? `<button class="box-button" data-back>Back</button><article class="md" style="margin-top:16px">${files[at.doc] === undefined ? '<p>This page isn\'t in the wiki.</p>' : html(files[at.doc], at.doc)}</article>` : home ? homePanel() : tabs[tab](n);
    p.innerHTML = `<button class="close" aria-label="Close details">×</button><div class="ph"><div class="quiet">${esc(head.group)}</div><h2>${esc(head.title)}</h2>${facts ? `<dl class="facts">${facts}</dl>` : ''}</div>`
      + (names.length > 1 ? `<div class="tabs" role="tablist">${names.map((t) => `<button role="tab" aria-selected="${t === tab}" data-tab="${t}">${t[0].toUpperCase() + t.slice(1)}</button>`).join('')}</div>` : '<div class="tabs"></div>')
      + `<div class="pb" tabindex="-1">${body}</div>`;
    if (had) $('.pb', p).focus({ preventScroll: true });
    drawDiagrams(p).then(toPart); toPart();
  }
  function toPart() {
    if (!at.part) return;
    $$('#panel [data-anchor]').find((h) => h.dataset.section === at.part || h.dataset.anchor === at.part || `${h.dataset.anchor}` === decodeURIComponent(at.part))?.scrollIntoView();
  }

  /* ---------- find ---------- */
  let cursor = 0;
  const input = $('#finder input');
  const everything = [...nodes.values(), ...(graph.overview ? [{ id: '@overview', title: graph.overview.title, group: project }] : [])];
  function hits() {
    const q = input.value.trim().toLowerCase(), score = (n) => { const t = n.title.toLowerCase(); return t.startsWith(q) ? 0 : t.includes(q) ? 1 : `${n.group} ${n.id}`.toLowerCase().includes(q) ? 2 : 9; };
    const found = everything.filter((n) => score(n) < 9).sort((a, b) => score(a) - score(b)).slice(0, 9);
    cursor = Math.max(0, Math.min(cursor, found.length - 1));
    $('#hits').innerHTML = found.map((n, i) => `<button class="hit${i === cursor ? ' cur' : ''}" data-id="${esc(n.id)}">${esc(n.title)}<span>${esc(n.group)}</span></button>`).join('') || '<p class="quiet" style="padding:4px 18px">Nothing matches. Try a shorter word.</p>';
  }
  function find(on) {
    finding = on; $('#finder').classList.toggle('on', on);
    if (on) { input.value = ''; cursor = 0; hits(); input.focus(); } else $('#find').focus();
  }
  const choose = (id) => { find(false); if (id === '@overview') openPage(`${graph.overview.folder}/README.md`); else pick(id); };

  /* ---------- everything together ---------- */
  const dark = () => document.documentElement.dataset.theme === 'dark';
  function theme(name, keep) {
    document.documentElement.dataset.theme = name; $('#theme').textContent = name === 'dark' ? 'Light' : 'Dark';
    if (keep) { try { localStorage.setItem('overlook-theme', name); } catch { /* not kept */ } }
  }
  function openPage(path, part = '') {
    const topic = topicAt(path) || [...nodes.values()].find((n) => n.folder && path.startsWith(`${n.folder}/`));
    go({ id: topic && nodes.has(topic.id) ? topic.id : HOME, tab: 'docs', doc: path, part });
  }
  let last = null;
  function draw() {
    const before = last; at = read(); last = at;
    $$('.view').forEach((v) => v.classList.toggle('on', v.id === at.view));
    $$('[data-view]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.view === at.view));
    const n = nodes.get(at.id);
    $('#trail').innerHTML = `<button data-home>${esc(project)}</button>${n ? `<i>/</i><button data-id="${esc(n.id)}">${esc(n.title)}</button>` : ''}`;
    drawPanel(); light(at.id);
    if (at.view === 'focus') { if (before?.id !== at.id || before.view !== 'focus' || before.doc !== at.doc) drawFocus(); }
    else if (!before || before.id !== at.id || before.view !== at.view || !!before.doc !== !!at.doc) { if (n) fit(around(at.id), !!before); else fitAll(!!before); }
  }
  let moved = false;
  document.addEventListener('click', (e) => {
    if (moved) { moved = false; e.preventDefault(); return; }
    const a = e.target.closest('a[data-page]');
    if (a) { e.preventDefault(); openPage(a.dataset.page, a.dataset.part); if (a.dataset.page === at.doc) { at.part = a.dataset.part; toPart(); } return; }
    if (e.target.id === 'finder') return find(false);
    const b = e.target.closest('button');
    if (!b) { if (e.target.closest('#map') && !e.target.closest('.tools') && at.id) go({ id: '', doc: '' }); return; }
    const d = b.dataset;
    if (b.classList.contains('hit')) choose(d.id);
    else if (d.id) pick(d.id);
    else if (d.doc) go({ tab: 'docs', doc: d.doc });
    else if (d.tab) go({ tab: d.tab, doc: '' }, { replace: true });
    else if ('back' in d) go({ doc: '', tab: at.id === HOME ? 'overview' : 'docs' });
    else if (d.view) { if (d.view === 'focus' && !nodes.has(at.id)) { const busiest = [...nodes.keys()].reduce((x, y) => (ins(y).length + outs(y).length > ins(x).length + outs(x).length ? y : x), nodes.keys().next().value); if (busiest) go({ view: 'focus', id: busiest, tab: 'overview', doc: '' }); } else go({ view: d.view }); }
    else if ('home' in d) go({ view: 'map', id: at.id === HOME ? '' : HOME, tab: 'overview', doc: '' });
    else if (b.id === 'warn') go({ view: 'map', id: HOME, tab: 'overview', doc: '' });
    else if (b.classList.contains('close')) go({ view: 'map', id: '', doc: '' });
    else if (b.id === 'find') find(true);
    else if (b.id === 'theme') { theme(dark() ? 'light' : 'dark', true); drawPanel(); }
    else if (b.id === 'zoom-fit') fitAll(true);
    else if (b.id === 'zoom-in' || b.id === 'zoom-out') { const m = $('#map').getBoundingClientRect(); zoom(m.width / 2, m.height / 2, b.id === 'zoom-in' ? 1.25 : .8); }
  });
  document.addEventListener('dblclick', (e) => { const c = e.target.closest('.card'); if (c) go({ view: 'focus', id: c.dataset.id }); });
  const map = $('#map');
  // Hovering or tabbing to a card previews its connections.
  const preview = (id) => { if (!nodes.has(at.id)) light(id || at.id); };
  map.addEventListener('pointerover', (e) => { if (!held) preview(e.target.closest('.card')?.dataset.id); });
  map.addEventListener('pointerleave', () => preview(''));
  map.addEventListener('focusin', (e) => {
    const c = e.target.closest('.card'); if (!c || !c.matches(':focus-visible')) return;
    preview(c.dataset.id); map.scrollTo(0, 0);
    const r = c.getBoundingClientRect(), m = map.getBoundingClientRect();
    if (r.left < m.left || r.right > m.right || r.top < m.top || r.bottom > m.bottom) { const b = plan.cards.get(c.dataset.id); cam.x = m.width / 2 - (b.x + b.w / 2) * cam.s; cam.y = m.height / 2 - (b.y + b.h / 2) * cam.s; aim(true); }
  });
  let held = null;
  const touches = new Map();
  map.addEventListener('pointerdown', (e) => {
    moved = false; if (e.target.closest('.tools')) return;
    touches.set(e.pointerId, e); held = { x: e.clientX, y: e.clientY, cx: cam.x, cy: cam.y };
  });
  addEventListener('pointermove', (e) => {
    if (!held || !touches.has(e.pointerId)) return;
    if (touches.size === 2) {
      const spread = () => { const [a, b] = [...touches.values()]; return Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY); }, was = spread();
      touches.set(e.pointerId, e); const [a, b] = [...touches.values()], m = map.getBoundingClientRect();
      moved = true; zoom((a.clientX + b.clientX) / 2 - m.x, (a.clientY + b.clientY) / 2 - m.y, spread() / was); held = { x: e.clientX, y: e.clientY, cx: cam.x, cy: cam.y }; return;
    }
    touches.set(e.pointerId, e);
    const dx = e.clientX - held.x, dy = e.clientY - held.y;
    if (!moved && Math.hypot(dx, dy) < 5) return;
    moved = true; map.classList.add('drag'); cam.x = held.cx + dx; cam.y = held.cy + dy; aim();
  });
  const release_ = (e) => { touches.delete(e.pointerId); if (!touches.size) { held = null; map.classList.remove('drag'); if (moved) setTimeout(() => { moved = false; }, 30); } };
  addEventListener('pointerup', release_); addEventListener('pointercancel', release_);
  map.addEventListener('wheel', (e) => {
    e.preventDefault();
    const m = map.getBoundingClientRect(), wheel = e.deltaMode === 1 || (!e.deltaX && Math.abs(e.deltaY) >= 50), dy = e.deltaMode === 1 ? e.deltaY * 33 : e.deltaY;
    if (e.ctrlKey || wheel) zoom(e.clientX - m.x, e.clientY - m.y, Math.exp(-dy * (e.ctrlKey && !wheel ? .01 : .0016)));
    else { cam.x -= e.deltaX; cam.y -= e.deltaY; aim(); }
  }, { passive: false });
  input.addEventListener('input', () => { cursor = 0; hits(); });
  addEventListener('keydown', (e) => {
    if (finding) {
      if (e.key === 'Escape') { e.preventDefault(); find(false); }
      else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); cursor += e.key === 'ArrowDown' ? 1 : -1; hits(); }
      else if (e.key === 'Enter') { e.preventDefault(); const c = $('.hit.cur'); if (c) choose(c.dataset.id); }
      else if (e.key === 'Tab') { e.preventDefault(); }
      return;
    }
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    if (e.key === '/') { e.preventDefault(); find(true); }
    else if (e.key === 'Escape') { if (at.doc) go({ doc: '', tab: at.id === HOME ? 'overview' : 'docs' }); else if (at.view === 'focus') go({ view: 'map' }); else if (at.id) go({ id: '' }); }
  });
  addEventListener('popstate', draw); addEventListener('hashchange', draw);
  addEventListener('resize', () => { if (at.view === 'focus') drawFocus(); else if (nodes.has(at.id)) fit(around(at.id), false); else fitAll(false); });
  $('#panel').addEventListener('transitionend', () => { if (at.view === 'focus') focusLines(); });

  let saved; try { saved = localStorage.getItem('overlook-theme'); } catch { /* not kept */ }
  const system = matchMedia('(prefers-color-scheme:dark)');
  theme(saved || (system.matches ? 'dark' : 'light'));
  system.addEventListener('change', () => { if (!saved) { theme(system.matches ? 'dark' : 'light'); drawPanel(); } });
  if (problems.length) { $('#warn').hidden = false; $('#warn').textContent = count(problems.length, 'problem'); }
  draw();
})();
