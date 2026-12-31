// The page's hands and eyes. Every picture and every rule is in page.wasm,
// written in Flow; this file passes on clicks and puts numbers into the page.
import { inkFor } from './ink.js';
import shaders from './shaders.js';
import { slips, pictures } from './pop.js';

const $ = (q, at = document) => at.querySelector(q);
const $$ = (q, at = document) => [...at.querySelectorAll(q)];
const still = matchMedia('(prefers-reduced-motion: reduce)');
const slim = matchMedia('(max-width: 640px)');
const ratio = () => Math.min(3, Math.max(1, devicePixelRatio || 1));

let draw = null, quiet = false;
const nothing = () => 0;
function say(fd, list, n, wrote) { // what the module prints goes to the console
  const v = new DataView(flow.memory.buffer);
  let text = '', size = 0;
  for (let i = 0; i < n; i++) {
    const at = v.getUint32(list + i * 8, true), len = v.getUint32(list + i * 8 + 4, true);
    text += new TextDecoder().decode(new Uint8Array(flow.memory.buffer, at, len));
    size += len;
  }
  v.setUint32(wrote, size, true);
  if (text.trim()) console.error(text.trim());
  return 0;
}
const { instance } = await WebAssembly.instantiateStreaming(fetch('page.wasm'), {
  env: { page_draw: (id, at, n) => quiet || draw(id, at, n), emscripten_notify_memory_growth: nothing },
  wasi_snapshot_preview1: { fd_write: say, fd_read: nothing, fd_close: nothing, fd_seek: nothing, environ_sizes_get: nothing, environ_get: nothing, proc_exit: (code) => { throw new Error(`the program stopped with ${code}`); } },
});
// Keep frame callbacks on the direct path. Observe input at the Wasm boundary.
const flow = { ...instance.exports };
for (const panel of $$('.flow-inspect')) {
  const prefix = panel.dataset.module + '_';
  const output = $('output', panel);
  for (const [name, call] of Object.entries(instance.exports)) {
    if (!name.startsWith(prefix) || typeof call !== 'function' ||
        /_(start|clock|size|tick|places?|step|star_x|star_y|grains|at|narrow|small|still)$/.test(name)) continue;
    flow[name] = (...args) => {
      const result = call(...args);
      const label = name + '(' + args.join(', ') + ')' + (result === undefined ? '' : ' = ' + result);
      if (output.textContent !== label) output.textContent = label;
      return result;
    };
  }
}
flow._initialize?.();
draw = inkFor(flow.memory, shaders);
const said = () => new Float32Array(flow.memory.buffer, flow.page_said(), 256);

// ---- Pieces of the page ------------------------------------------------------

function show(el, on) {
  el.setAttribute('aria-hidden', on ? 'false' : 'true');
  el.toggleAttribute('inert', !on);
}

// Of several scenes in one place, scene `i` fades in and the others fade out.
function scene(box, i) {
  if (!box) return;
  [...box.children].forEach((el, k) => {
    if (!el.matches('.ink-scene, .race-swap-pane, .source-word')) return;
    show(el, k === i);
    el.style.transition = 'opacity .16s ease, visibility .16s';
    el.style.visibility = k === i ? '' : 'hidden';
    el.style.opacity = k === i ? '' : 0;
  });
}

// A row of tabs with one light that slides to the chosen label.
function tabs(row, pick) {
  const all = $$('[role=tab]', row);
  let at = Math.max(0, all.findIndex((t) => t.getAttribute('aria-selected') === 'true'));
  let left = [0, 0], right = [0, 0], moving = false, last = 0;
  const ends = () => [all[at].offsetLeft, all[at].offsetLeft + all[at].offsetWidth];
  const paint = () => all.forEach((t) => {
    t.style.setProperty('--spot-o', t.offsetLeft + 'px');
    t.style.setProperty('--spot-l', left[0] + 'px');
    t.style.setProperty('--spot-r', right[0] + 'px');
  });
  const settle = () => { const e = ends(); left = [e[0], 0]; right = [e[1], 0]; paint(); };
  function step(now) {
    const dt = Math.min(0.032, (now - last) / 1000 || 0.016), e = ends();
    last = now;
    const pull = (s, goal, rate) => {
      const d = s[0] - goal, k = s[1] + rate * d, f = Math.exp(-rate * dt);
      return [goal + (d + k * dt) * f, (s[1] - rate * k * dt) * f];
    };
    const ahead = e[0] > left[0];
    left = pull(left, e[0], ahead ? 17 : 26);
    right = pull(right, e[1], ahead ? 26 : 17);
    if (Math.abs(left[0] - e[0]) < 0.3 && Math.abs(right[0] - e[1]) < 0.3) { moving = false; settle(); return; }
    paint();
    requestAnimationFrame(step);
  }
  function go(i) {
    if (i === at) return;
    all.forEach((t, k) => {
      t.setAttribute('aria-selected', String(k === i));
      t.toggleAttribute('data-current', k === i);
      t.tabIndex = k === i ? 0 : -1;
    });
    at = i;
    if (still.matches) settle();
    else if (!moving) { moving = true; last = performance.now(); requestAnimationFrame(step); }
  }
  all.forEach((t, i) => t.addEventListener('click', () => { go(i); pick(i); }));
  row.addEventListener('keydown', (e) => {
    const by = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
    if (!by) return;
    e.preventDefault();
    const i = (at + by + all.length) % all.length;
    go(i);
    all[i].focus();
    pick(i);
  });
  settle();
  document.fonts.ready.then(settle);
  new ResizeObserver(settle).observe(row);
  return go;
}

// ---- Frames ------------------------------------------------------------------

const parts = [];
let last = 0;

// `tick(ms, now)` runs while the part is on screen, for `rest` ms after the
// last thing that happened to it.
function part(el, { rest = 2500, size, tick }) {
  const p = { on: false, until: 0, ahead: 0, rest, tick, wake() { p.until = performance.now() + rest; if (still.matches) jump(); }, jump };
  function jump() { // straight to where the motion ends
    const at = (ms) => { p.ahead += ms; tick(Math.min(ms, 33), performance.now() + p.ahead); };
    at(0); // drawn, because the first picture makes the textures
    quiet = true;
    try { for (let i = 0; i < 90; i++) at(33); } finally { quiet = false; }
    p.ahead += 3000;
    at(0);
  }
  if (size) new ResizeObserver(() => { size(); p.wake(); }).observe(el);
  new IntersectionObserver(([e]) => { p.on = e.isIntersecting; if (p.on) p.wake(); }, { rootMargin: '120px' }).observe(el);
  slim.addEventListener('change', () => { size?.(); p.wake(); });
  parts.push(p);
  return p;
}

function frame(now) {
  const ms = Math.min(100, now - last);
  last = now;
  if (!still.matches && !document.hidden) {
    for (const p of parts) if (p.on && now < p.until) {
      try { p.tick(ms, now + p.ahead); } catch (e) { p.on = false; p.until = 0; p.tick = nothing; console.error(e); } // one fault stops one picture
    }
  }
  requestAnimationFrame(frame);
}

const forever = Infinity;
const box = (el) => el.getBoundingClientRect();
const fix = (x, n = 2) => x.toFixed(n);

// ---- Hero ----------------------------------------------------------------------

{
  const head = $('#top'), field = $('#cv-hero-gl'), mark = $('.bs-lockup-drop'), star = $('.star-link'), gem = $('#cv-star');
  flow.hero_start();
  const places = () => {
    const f = box(field), m = box(mark), s = box(star);
    flow.hero_size(f.width, f.height, ratio());
    flow.hero_places(m.left, m.top, m.width, m.height, box(head).top);
    flow.star_places(box(gem).width, s.left, s.top, s.width, s.height);
  };
  const me = part(head, { rest: forever, size: places, tick: (ms) => { places(); flow.hero_tick(ms); gem.setAttribute('data-lit', ''); } });
  const at = (e) => { const f = box(field); return [e.clientX - f.left, e.clientY - f.top, e.clientX, e.clientY]; };
  head.addEventListener('pointermove', (e) => flow.hero_hover(...at(e)));
  head.addEventListener('pointerdown', (e) => flow.hero_press(...at(e)));
  head.addEventListener('pointerleave', () => flow.hero_leave());
  star.addEventListener('pointerenter', () => flow.star_over(1));
  star.addEventListener('pointerleave', () => flow.star_over(0));
  star.addEventListener('pointerdown', () => flow.star_press(1));
  star.addEventListener('pointerup', () => flow.star_press(0));
  star.addEventListener('click', () => flow.star_click());
  tabs($('.bs-tabs', head), (i) => scene($('.start-pages', head), i));
  $$('.start-command', head).forEach((b) => b.addEventListener('click', async () => {
    const word = $('.bs-dec-text', b);
    try {
      await navigator.clipboard.writeText($$('.start-line', b).map((l) => l.textContent).join('\n'));
      word.textContent = 'copied';
    } catch { word.textContent = 'copy failed'; }
    setTimeout(() => { word.textContent = 'copy'; }, 1400);
  }));
}

// ---- Bars ----------------------------------------------------------------------

{
  const at = $('#bench'), canvas = $('#cv-bench-gl');
  flow.bench_start();
  const me = part(canvas, {
    rest: forever,
    size: () => { const b = box(canvas); flow.bench_size(b.width, b.height, ratio()); },
    tick: (ms) => { flow.bench_tick(ms); canvas.style.opacity = 1; $('.bs-fallback-bars', at).style.display = 'none'; },
  });
  const sets = JSON.parse($('#bench-rows').textContent);
  const lines = $$('.bs-row-text', at), heads = $$('.bench-headlines p', at);
  // The markup holds no measurements of ours, so the first tab is filled too.
  function fill(i) {
    const set = sets[i];
    heads[0].innerHTML = heads[i + 1].innerHTML;
    $('.bs-ch-left .bs-dec-text', at).textContent = set.head;
    $('.bs-ch-rival .bs-dec-text', at).textContent = set.rival + ' (100%)';
    $$('.bs-col-head > .bs-ch-right:last-child .bs-dec-text', at)[0].textContent = set.rival;
    lines.forEach((line, k) => {
      const row = set.rows[k];
      line.style.opacity = row ? 1 : 0;
      line.setAttribute('aria-hidden', String(!row));
      if (!row) return;
      $$('.bs-roll > span:not(.bm-layer)', line).forEach((s) => { s.textContent = row.what; });
      const put = (q, n, unit) => { $(q + ' .bn-copy', line).textContent = n; $(q + ' .bs-dec-text', line).textContent = unit; };
      put('.bs-gain', row.gain, row.word);
      put('.bs-val-blood', row.ours, row.unit);
      put('.bs-val-rival', row.theirs, row.unit);
    });
  }
  fill(0);
  tabs($('.bs-chart-tabs', at), (i) => { flow.bench_pick(i); fill(i); me.wake(); });
}

// ---- Moon, command, stars, charts -------------------------------------------------

{
  const at = $('#meta'), sky = $('.sky-paper', at), levels = [0, 2, 3].map((i) => $('#derives-level-' + i));
  const craters = $$('.crater', at), stars = $$('.draggable-star', at), globe = $('.chart-globe', at);
  const reads = $$('.derive-readouts .readout', at), words = (el) => $(':scope > .source-word', el) ? el : $('.source-wordset', el);
  const sight = $('#derives-level-0 svg > g:last-child'), star_sight = $('.star-sight > g:last-child'), guides = $('.star-sight .guides');
  const ALPHABET = { x: (x) => (x + 40.5) / 340 * 400 };
  flow.derives_start();
  const me = part(sky, {
    size: () => flow.derives_size(box(sky).width, ratio()),
    tick: (ms, now) => {
      flow.derives_tick(now, ms);
      const s = said();
      levels.forEach((el, k) => {
        const i = [0, 2, 3][k] * 4, ink = s[i];
        el.style.opacity = ink;
        el.style.visibility = ink > 0 ? 'visible' : 'hidden';
        el.style.transform = `translate(${fix(s[i + 1], 4)}%,${fix(s[i + 2], 4)}%) scale(${fix(s[i + 3], 4)}) translate(-50%,-50%)`;
      });
      sight.setAttribute('transform', `translate(${fix(s[16])} ${fix(s[17])})`);
      sight.setAttribute('opacity', fix(s[18], 3));
      star_sight.setAttribute('transform', `translate(${fix(s[26])} ${fix(s[27])})`);
      $('.star-values', at).style.setProperty('--column', fix(s[20], 3));
      $('.json-tail > div:last-child', at).style.transform = `translate3d(0,${fix(s[19] * 100)}%,0)`;
      $('.new-property', at).style.opacity = fix(s[19], 3);
      if (!held) place();
    },
  });
  let held = false;
  const place = () => stars.forEach((el, i) => {
    // The star field is 255 by 137; the picture around it is 400 by 244.
    el.style.left = (32 + flow.derives_star_x(i) * 336 / 255) / 4 + '%';
    el.style.top = (212.02 - flow.derives_star_y(i) * 336 / 255) / 2.44 + '%';
  });
  tabs($('.bs-chart-tabs', at), (i) => {
    flow.derives_tab(i);
    scene($('.derive-explanation', at), i);
    scene($('.derive-readouts', at), i);
    scene($('.home-source .ink-pages', at), i);
    levels.forEach((el, k) => el.toggleAttribute('inert', [0, 2, 3][k] !== i));
    me.wake();
  });

  let present = true, crater = 0;
  const target = $('.moon-input button', at);
  const told = () => {
    craters.forEach((c, i) => c.setAttribute('aria-pressed', String(present && i === crater)));
    scene(target.firstElementChild, present ? 0 : 1);
    scene($('.source-wordset .source-wordset', target), crater);
    scene($('.new-property .source-wordset', at), crater);
    me.wake();
  };
  const choose = (i) => {
    if (i === crater || !present) { present = flow.derives_crater_flip() !== 0; } 
    crater = i;
    flow.derives_crater_pick(i);
    told();
  };
  craters.forEach((c, i) => {
    c.addEventListener('click', () => choose(i));
    c.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); choose(i); } });
  });
  target.addEventListener('click', () => { present = flow.derives_crater_flip() !== 0; told(); });

  let rings = true;
  const orbit = reads[1], command = $$('.orbit-command > span', orbit);
  const count = () => {
    const n = flow.derives_moons(0);
    $$('.bn-copy', orbit).forEach((el) => { el.textContent = n; });
    command[0].style.opacity = n > 1 ? 1 : 0;
    command[1].style.opacity = rings ? 1 : 0;
    command[1].style.transform = `translate3d(${n > 1 ? 5 : 0}ch,0,0)`;
    command.forEach((c) => { c.style.transition = 'opacity .16s, transform .2s'; });
    me.wake();
  };
  $$('.derive-step button', orbit).forEach((b, i) => b.addEventListener('click', () => { flow.derives_moons(i ? 1 : -1); count(); }));
  const flag = $('.toggle-flag', orbit);
  flag.addEventListener('click', () => {
    rings = !rings;
    flow.derives_rings(rings);
    flag.setAttribute('aria-pressed', String(rings));
    scene(words(flag), rings ? 1 : 0);
    count();
  });

  const record = $$('.star-record strong .source-wordset', at), cells = $$('.star-values button', at);
  let chosen = 2;
  const pick = (i) => {
    chosen = i;
    flow.derives_star(i);
    stars.forEach((s, k) => s.setAttribute('aria-pressed', String(k === i)));
    cells.forEach((s, k) => s.setAttribute('aria-pressed', String(k === i)));
    record.forEach((r) => scene(r, i));
    values();
  };
  const values = () => {
    const x = Math.round(flow.derives_star_x(chosen)), y = Math.round(flow.derives_star_y(chosen));
    record[0].children[chosen].textContent = x;
    record[1].children[chosen].textContent = y;
    $$('span', cells[chosen]).forEach((s, k) => { s.textContent = s.dataset.value = k ? y : x; });
    const X = 32 + flow.derives_star_x(chosen) * 336 / 255, Y = 212.02 - flow.derives_star_y(chosen) * 336 / 255;
    $('path', guides).setAttribute('d', `M${fix(X)} 231V${fix(Y + 27)}M13 ${fix(Y)}H${fix(X - 27)}`);
    me.wake();
  };
  cells.forEach((c, i) => c.addEventListener('click', () => pick(i)));
  stars.forEach((el, i) => {
    let from = null;
    el.addEventListener('pointerdown', (e) => {
      el.setPointerCapture(e.pointerId);
      from = [e.clientX, e.clientY, flow.derives_star_x(i), flow.derives_star_y(i), 255 / (box(sky).width * 336 / 400)];
      guides.setAttribute('opacity', 1);
      pick(i);
    });
    el.addEventListener('pointermove', (e) => {
      if (!from) return;
      flow.derives_star_to(from[2] + (e.clientX - from[0]) * from[4], from[3] - (e.clientY - from[1]) * from[4]);
      place();
      values();
    });
    const drop = () => { from = null; guides.setAttribute('opacity', 0); };
    el.addEventListener('pointerup', drop);
    el.addEventListener('pointercancel', drop);
    el.addEventListener('keydown', (e) => {
      const by = { ArrowRight: [1, 0], ArrowLeft: [-1, 0], ArrowUp: [0, 1], ArrowDown: [0, -1] }[e.key];
      if (!by) return;
      e.preventDefault();
      const k = e.shiftKey ? 10 : 1;
      pick(i);
      flow.derives_star_to(flow.derives_star_x(i) + by[0] * k, flow.derives_star_y(i) + by[1] * k);
      place();
      values();
    });
  });

  const names = $$('.chart-names button', at), chart_words = [$('.chart-call .source-wordset', at), $('.chart-url .source-wordset', at)];
  const chart = (i, turn = true) => {
    if (turn) flow.derives_chart(i);
    names.forEach((n, k) => n.setAttribute('aria-pressed', String(k === i)));
    chart_words.forEach((w) => scene(w, i));
    globe.setAttribute('aria-valuenow', i);
    globe.setAttribute('aria-valuetext', names[i].textContent);
    me.wake();
  };
  names.forEach((n, i) => n.addEventListener('click', () => chart(i)));
  let grip = null;
  globe.addEventListener('pointerdown', (e) => { globe.setPointerCapture(e.pointerId); grip = [e.clientX, 0, performance.now(), 0]; flow.derives_grab(); me.wake(); });
  globe.addEventListener('pointermove', (e) => {
    if (!grip) return;
    const by = (grip[0] - e.clientX) / (box(sky).width * 0.42), now = performance.now(), dt = Math.max(1, now - grip[2]) / 1000;
    grip[3] += ((by - grip[1]) / dt - grip[3]) * 0.5;
    grip[1] = by; grip[2] = now;
    flow.derives_turn(by, grip[3]);
    me.wake();
  });
  const let_go = () => { if (grip) { grip = null; chart(flow.derives_drop(), false); } };
  globe.addEventListener('pointerup', let_go);
  globe.addEventListener('pointercancel', let_go);
  globe.addEventListener('keydown', (e) => {
    const by = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: 2, ArrowDown: 2 }[e.key];
    if (!by) return;
    e.preventDefault();
    chart((Number(globe.getAttribute('aria-valuenow')) + by) % 3);
  });
  pick(2);
  place();
}

// ---- Airlock --------------------------------------------------------------------

{
  const at = $('#verify'), canvas = $('#cv-verify'), row = $('.air-steps', at), stops = $$('button', row), play = $('.sim-replay', at);
  const TEXT = [['start', 'both doors start closed.'], ['ask inner', 'the outer door is closed, so the inner door can open.'], ['ask outer', 'the controller has cleared both doors to open.'], ['open inner', 'the inner door opens. the outer door still has clearance.']];
  const END = [['both open', 'both checks ran before either door opened. both doors open in 4 steps.'], ['blocked', 'the interlock keeps the outer door closed. none of the 8 states has both doors open.']];
  const doors = $$('.lock-door > span', at);
  let mode = 0, step = 4, playing = false, timer = 0;
  flow.lock_start(slim.matches);
  const me = part(canvas, {
    rest: forever,
    size: () => {
      flow.lock_narrow(slim.matches);
      canvas.style.aspectRatio = slim.matches ? '400/268' : '760/268';
      flow.lock_show(mode, step);
      flow.lock_size(box(canvas).width, ratio());
    },
    tick: (ms) => { flow.lock_tick(ms); $('.air-progress', at).style.transform = `scaleX(${fix(said()[0] / 4, 4)})`; },
  });
  function go(i) {
    step = i;
    flow.lock_show(mode, i);
    const [stamp, text] = i < 4 ? TEXT[i] : END[mode];
    const note = $('.air-caption', at);
    note.innerHTML = `<span class="bs-stamp">${stamp}</span> ${text}`;
    stops.forEach((b, k) => {
      b.toggleAttribute('data-past', k < i);
      if (k === i) b.setAttribute('aria-current', 'step'); else b.removeAttribute('aria-current');
      b.tabIndex = k === i ? 0 : -1;
    });
    const inner = i === 0 ? 'shut' : i < 3 ? 'ready' : 'open';
    const outer = i < 2 ? 'shut' : mode ? 'blocked' : i < 4 ? 'ready' : 'open';
    [inner, outer].forEach((word, k) => { doors[k].textContent = word; doors[k].toggleAttribute('data-lit', word === 'open' || word === 'blocked'); });
    clearTimeout(timer);
    if (i === 4) playing = false;
    if (playing) timer = setTimeout(() => go(step + 1), [850, 1250, 1550, 1250][i]);
    play.textContent = i === 4 ? 'replay' : playing ? 'pause' : 'play';
    if (still.matches) me.jump();
  }
  tabs($('.bs-chart-tabs', at), (i) => {
    mode = i;
    playing = false;
    go(step);
    $$('.verify-word', at).forEach((w) => scene(w, i));
  });
  play.addEventListener('click', () => { if (step === 4) { playing = true; go(0); } else { playing = !playing; go(step); } });
  const where = (e) => { const b = box(row); return Math.min(4, Math.max(0, (e.clientX - b.left - 14) / (b.width - 28) * 4)); };
  let from = null;
  row.addEventListener('pointerdown', (e) => { row.setPointerCapture(e.pointerId); from = e.clientX; playing = false; go(Math.round(where(e))); });
  row.addEventListener('pointermove', (e) => {
    if (from === null || Math.abs(e.clientX - from) < 4) return;
    flow.lock_scrub(1, where(e));
    go(Math.round(where(e)));
  });
  const drop = () => { if (from !== null) { from = null; flow.lock_scrub(0, 0); go(step); } };
  row.addEventListener('pointerup', drop);
  row.addEventListener('pointercancel', drop);
  row.addEventListener('keydown', (e) => {
    const to = { ArrowLeft: Math.max(0, step - 1), ArrowRight: Math.min(4, step + 1), Home: 0, End: 4 }[e.key];
    if (to === undefined) return;
    e.preventDefault();
    playing = false;
    go(to);
    stops[to].focus();
  });
}

// ---- Drum machine ------------------------------------------------------------------

{
  const at = $('#ui'), screen = $('.ui-window', at), surface = $('.ui-surface', at), pads = $$('.ui-controls button', at);
  const NAMES = ['kick', 'snare', 'hat', 'bass'];
  let sound = null;
  flow.drum_start();
  const me = part(surface, {
    rest: forever,
    size: () => {
      const b = box(surface), wide = b.width >= 440 ? 500 : 360;
      flow.drum_size(b.width, b.height, ratio());
      screen.style.setProperty('--w', wide);
      screen.style.setProperty('--scale', b.width / wide);
      places();
    },
    tick: (ms) => {
      if (flow.drum_tick(ms) && touched) hit(flow.drum_step());
      if (playing) me.until = performance.now() + 1200;
    },
  });
  // It plays without sound until somebody uses it.
  let playing = !still.matches && flow.drum_play() !== 0, touched = false;
  if (playing) pads.find((b) => b.id.endsWith('-32'))?.setAttribute('aria-label', 'pause');
  function places() {
    pads.forEach((b) => {
      flow.drum_place(Number(b.id.slice(7)));
      const [x, y, w, h] = said();
      Object.assign(b.style, { left: x + 'px', top: y + 'px', width: w + 'px', height: h + 'px', display: w ? '' : 'none' });
    });
  }
  // Four voices, made here: a falling sine, noise, short noise, a square.
  function voice(row) {
    sound ??= new AudioContext();
    const t = sound.currentTime, gain = sound.createGain(), long = [0.28, 0.16, 0.05, 0.22][row];
    gain.connect(sound.destination);
    gain.gain.setValueAtTime([0.5, 0.22, 0.12, 0.16][row], t);
    gain.gain.exponentialRampToValueAtTime(0.001, t + long);
    let from;
    if (row === 0 || row === 3) {
      from = sound.createOscillator();
      from.type = row ? 'triangle' : 'sine';
      from.frequency.setValueAtTime(row ? 82 : 150, t);
      from.frequency.exponentialRampToValueAtTime(row ? 78 : 44, t + 0.12);
      from.connect(gain);
    } else {
      const n = Math.floor(sound.sampleRate * long), b = sound.createBuffer(1, n, sound.sampleRate), d = b.getChannelData(0), f = sound.createBiquadFilter();
      for (let i = 0; i < n; i++) d[i] = Math.random() * 2 - 1;
      f.type = 'highpass';
      f.frequency.value = row === 1 ? 900 : 6500;
      from = sound.createBufferSource();
      from.buffer = b;
      from.connect(f).connect(gain);
    }
    from.start(t);
    from.stop(t + long);
  }
  const hit = (step) => { for (let r = 0; r < 4; r++) if (flow.drum_row(r) >> step & 1) voice(r); };
  const marks = () => pads.slice(0, 32).forEach((b, i) => b.setAttribute('aria-pressed', String((flow.drum_row(i >> 3) >> (i & 7) & 1) === 1)));
  pads.forEach((b) => {
    const id = Number(b.id.slice(7));
    b.addEventListener('pointerenter', () => { flow.drum_hover(id); me.wake(); });
    b.addEventListener('pointerleave', () => { flow.drum_hover(255); me.wake(); });
    b.addEventListener('focus', () => { if (b.matches(':focus-visible')) { flow.drum_focus(id); me.wake(); } });
    b.addEventListener('blur', () => { flow.drum_focus(255); me.wake(); });
    b.addEventListener('keydown', (e) => {
      const by = { ArrowLeft: (id & 24) + (id + 7) % 8, ArrowRight: (id & 24) + (id + 1) % 8, ArrowUp: (id + 24) % 32, ArrowDown: (id + 8) % 32 }[e.key];
      if (id > 31 || by === undefined) return;
      e.preventDefault();
      pads[by].focus();
    });
    b.addEventListener('click', () => {
      touched = true;
      if (id < 32) { if (flow.drum_tap(id)) voice(id >> 3); }
      else if (id === 32) { playing = flow.drum_play() !== 0; b.setAttribute('aria-label', playing ? 'pause' : 'play'); }
      else if (id < 35) flow.drum_tempo(id === 33 ? -4 : 4);
      else flow.drum_beat(id - 35);
      marks();
      me.wake();
    });
  });
  tabs($('.bs-chart-tabs', at), (i) => {
    screen.dataset.os = ['browser', 'macOS', 'Linux'][i];
    flow.drum_look(i);
    places();
    me.wake();
  });
}

// ---- Vault --------------------------------------------------------------------------

{
  const at = $('#shrinking'), vault = $('.vault', at), svg = $('svg', vault), play = $('.sim-replay', at), note = $$('.source-note', at)[1];
  const VERBS = ['deposit', 'withdraw', 'lock'];
  let shown = '', small = 0;
  flow.vault_start(slim.matches);
  const xy = (x, y) => `transform:translate3d(${fix(x)}px,${fix(y)}px,0)`, ink = (a) => (a > 0.003 ? `;opacity:${fix(a, 3)}` : ';opacity:0;visibility:hidden');
  const word = (cls, more, style, text) => `<text class="${cls}" ${more} style="${style}">${text}</text>`;
  const smooth = (x) => { const t = Math.min(1, Math.max(0, x)); return t * t * (3 - 2 * t); };
  const light = tabs($('.bs-chart-tabs', at), (i) => { small = i; flow.vault_small(i); me.wake(); });
  const me = part(vault, {
    rest: forever,
    size: () => {
      const b = box(vault);
      vault.toggleAttribute('data-narrow', slim.matches);
      svg.setAttribute('viewBox', slim.matches ? '0 0 360 220' : '0 0 880 260');
      flow.vault_size(b.width, b.height, ratio(), slim.matches);
    },
    tick: (ms) => {
      flow.vault_tick(ms);
      const [mode, index, target, opac, zx, zy, base, lx, ly, lock, ax, ay, cx, cy, ex, ey, old, now, drop, rev, rev0, rev2, end, bad, front, ...xb] = said().slice(0, 34);
      const n = flow.vault_step(0), first = said()[6], last = index === 5, thin = slim.matches;
      let html = word('vault-val vault-zero', 'text-anchor=end', xy(zx, zy) + ink(base * 0.92), '0')
        + word('vault-locked', '', xy(lx, ly) + ink(lock), 'locked')
        + word('vault-val', 'text-anchor=middle', xy(ax, ay) + ink(first ? old * rev0 : 0), first)
        + word('vault-val', 'text-anchor=middle', xy(ax, ay) + ink(now * rev0), '1')
        + word('vault-val', 'text-anchor=middle', xy(cx, cy) + ink(last ? drop * rev2 : 0), '104')
        + word('vault-val vault-bad', '', xy(ex, ey) + ink(old * end), '81')
        + word('vault-val vault-bad', '', xy(ex, ey) + ink(now * end), '0');
      if (!n) html += word('vault-val', `x=${thin ? 180 : 440} y=${thin ? 155.5 : 183} text-anchor=middle`, '', '0 actions');
      for (let i = 0; i < n; i++) {
        flow.vault_step(i);
        const [verb, a, b, kept, wrong, changed] = said(), w = xb[i + 1] - xb[i];
        const seen = rev >= 0.9995 ? 1 : i === 0 ? rev0 : wrong ? bad : smooth((front - xb[i] + w * 0.15) / Math.max(24, w * 0.65));
        const y = thin ? [188, 204] : [222, 240], swaps = kept && a !== b, act = (v, style, t) => word('vault-act', `y=${v} text-anchor=middle`, style, t);
        let inside;
        if (!thin) {
          inside = act(y[0], '', VERBS[verb]) + (swaps ? act(y[1], ink(old).slice(1), a) + act(y[1], ink(now).slice(1), b) : verb !== 2 ? act(y[1], '', a) : '');
        } else {
          const brief = verb === 2 ? 'lock' : (verb ? '-' : '+') + a;
          inside = act(190, swaps ? ink(old).slice(1) : '', brief) + (swaps ? act(y[0], ink(now).slice(1), VERBS[verb]) + act(y[1], ink(now).slice(1), b) : '');
        }
        html += `<g class="vault-step" data-tone="${wrong ? 'bad' : changed ? 'act' : 'idle'}" style="${xy((xb[i] + xb[i + 1]) / 2, 0)}${ink(kept ? seen : drop * seen)}">${inside}</g>`;
      }
      if (html !== shown) svg.innerHTML = shown = html;
      vault.style.opacity = opac;
      const fails = last && rev > 0.935;
      $('.vault-case', at).textContent = `case ${index + 1}${last ? (fails ? ' failed' : '') : ' passed'}`;
      note.textContent = target > 0.5 ? 'assertion_failed: 0 < 1' : 'assertion_failed: 81 < 104';
      note.style.visibility = fails ? 'visible' : 'hidden';
      play.textContent = mode === 1 ? 'pause' : 'play';
      if ((target > 0.5 ? 1 : 0) !== small) { small = target > 0.5 ? 1 : 0; light(small); }
    },
  });
  play.addEventListener('click', () => { flow.vault_play(); me.wake(); });
}

// ---- A note, a clock and a disk ---------------------------------------------------------

{
  const at = $('#effects'), stage = $('.eff-stage', at), groups = $$('.eff-wires > g', at);
  flow.desk_start();
  const clock = () => { const d = new Date(); flow.desk_clock((d.getHours() % 12) * 3600 + d.getMinutes() * 60 + d.getSeconds() + d.getMilliseconds() / 1000); };
  clock();
  const calls = $$('.eff-code .eff-anchor', at);
  const places = () => {
    [stage, ...calls, $('#cv-effects-clock'), $('#cv-effects-disk')].forEach((el, i) => { const b = box(el); flow.desk_places(i, b.left, b.top, b.width, b.height, Math.max(2, ratio())); });
  };
  const me = part(stage, {
    rest: forever,
    size: places,
    tick: (ms) => {
      places();
      flow.desk_tick(ms);
      const s = said();
      let i = 0;
      for (const g of groups) {
        const [op, dash, dx, dy, sx, sy, px, py, n] = s.slice(i, i + 9);
        const line = (k) => {
          let d = `M ${fix(s[k], 1)} ${fix(s[k + 1], 1)}`;
          for (let j = k + 2; j < k + n - 2; j += 2) d += ` Q ${fix(s[j], 1)} ${fix(s[j + 1], 1)} ${fix((s[j] + s[j + 2]) / 2, 1)} ${fix((s[j + 1] + s[j + 3]) / 2, 1)}`;
          return d + ` L ${fix(s[k + n - 2], 1)} ${fix(s[k + n - 1], 1)}`;
        };
        const [ghost, pen, spark, dot, socket, plug] = g.children, d = line(i + 9);
        ghost.setAttribute('d', line(i + 9 + n));
        pen.setAttribute('d', d);
        spark.setAttribute('d', d);
        spark.setAttribute('opacity', fix(op, 3));
        spark.setAttribute('stroke-dashoffset', fix(dash, 3));
        [[dot, dx, dy], [socket, sx, sy], [plug, px, py]].forEach(([c, x, y]) => { c.setAttribute('cx', fix(x, 1)); c.setAttribute('cy', fix(y, 1)); });
        i += 9 + 2 * n;
      }
    },
  });
  tabs($('.bs-chart-tabs', at), (i) => {
    if (i === 0) clock();
    flow.desk_pick(i);
    scene($('.effect-outcome', at), i);
    scene($('.vs-blood .eff-lower .ink-pages', at), i);
    scene($('.eff-clock .eff-cap', at), i ? 1 : 0);
    scene($('.eff-disk .eff-cap', at), i);
    me.wake();
  });
}

// ---- Call graph -----------------------------------------------------------------------------

{
  const at = $('#store'), stage = $('.ic-stage', at), nodes = Array.from({ length: 9 }, (_, i) => $('#ic-node-' + i));
  const STATE = ['idle', 'edited', 'cached', 'may', 'recheck', 'rerun'];
  const wide = $('.ic-svg', at), stats = $$('.ic-stat', at);
  let sel = 1, mode = 0;
  flow.graph_start(slim.matches);
  const me = part(stage, {
    rest: 4000,
    size: () => { const b = box($('#cv-incr')); layout(); flow.graph_size(b.width, b.height, ratio(), slim.matches); },
    tick: (ms) => {
      flow.graph_tick(ms);
      const s = said();
      nodes.forEach((g, i) => {
        const [state, x, y] = s.slice(i * 3, i * 3 + 3);
        g.dataset.state = STATE[state] ?? 'idle';
        g.setAttribute('transform', `translate(${fix(x)} ${fix(y)})`);
      });
    },
  });
  // On a phone the graph is drawn 360 wide, and the names move with it.
  function layout() {
    const on = slim.matches;
    if (wide.hasAttribute('data-narrow') === on) return;
    wide.toggleAttribute('data-narrow', on);
    wide.setAttribute('viewBox', on ? '0 0 360 308' : '0 0 880 232');
    nodes.forEach((g, i) => {
      flow.graph_place(i, on);
      const [x, y] = said(), name = $('.ic-name', g), dx = x - Number(name.getAttribute('x')), dy = y - Number(name.getAttribute('y'));
      [...g.children].forEach((c) => { c.setAttribute('x', Number(c.getAttribute('x')) + dx); c.setAttribute('y', Number(c.getAttribute('y')) + dy); });
    });
  }
  function told() {
    flow.graph_pick(sel, mode);
    stats[0].textContent = stats[1 + sel * 2 + mode - (sel * 2 + mode > 2 ? 0 : 0)].textContent;
    $$('.ic-diff .ink-pages', at).forEach((el) => scene(el, sel * 2 + mode)); // Flow's edit, and Blood's on the slip
    scene($('.bs-rail .ink-pages', at), mode);
    me.wake();
  }
  tabs($('.bs-chart-tabs', at), (i) => { mode = i; told(); });
  nodes.slice(0, 6).forEach((g, i) => {
    g.setAttribute('tabindex', 0);
    g.addEventListener('click', () => { sel = i; told(); });
    g.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); sel = i; told(); } });
  });
}

// ---- Months --------------------------------------------------------------------------------------

{
  const at = $('#refinements'), row = $('.month-row', at), mark = $('.month-mark', at), result = $('.month-result', at), canvas = $('#cv-refine');
  let value = 13;
  flow.months_start();
  const me = part(row, {
    rest: 1500,
    size: () => { const b = box(canvas); flow.months_size(b.width, b.height, ratio()); },
    tick: (ms) => {
      flow.months_tick(ms);
      const x = said()[0];
      mark.style.clipPath = `inset(0 ${fix(Math.max(0, (13 - x) / 14 * 100 + 0.6786), 4)}% 0 ${fix(Math.max(0, x / 14 * 100 + 0.6786), 4)}%)`;
    },
  });
  function tell(v) {
    if (v === value) return;
    value = v;
    const good = v >= 1 && v <= 12;
    row.setAttribute('aria-valuenow', v);
    row.setAttribute('aria-valuetext', good ? String(v) : v + ', not a Month');
    result.innerHTML = good ? `<code>quarter(${v})</code><span>returns "Q${Math.ceil(v / 3)}"</span>` : `<code>quarter(${v})</code><span class="bs-stamp">does not compile</span>`;
  }
  const where = (e) => { const b = box(row); return (e.clientX - b.left) / b.width * 14 - 0.5; };
  let from = null, moved = false;
  row.addEventListener('pointerdown', (e) => { row.setPointerCapture(e.pointerId); from = e.clientX; moved = false; const v = Math.min(13, Math.max(0, Math.round(where(e)))); flow.months_go(v); tell(v); me.wake(); });
  row.addEventListener('pointermove', (e) => { if (from === null || (!moved && Math.abs(e.clientX - from) < 3)) return; moved = true; row.setAttribute('data-dragging', ''); tell(flow.months_drag(where(e))); me.wake(); });
  const drop = () => { if (from === null) return; from = null; row.removeAttribute('data-dragging'); flow.months_go(value); me.wake(); };
  row.addEventListener('pointerup', drop);
  row.addEventListener('pointercancel', drop);
  row.addEventListener('keydown', (e) => {
    const to = { ArrowLeft: value - 1, ArrowDown: value - 1, ArrowRight: value + 1, ArrowUp: value + 1, Home: 0, End: 13 }[e.key];
    if (to === undefined) return;
    e.preventDefault();
    const v = Math.min(13, Math.max(0, to));
    flow.months_go(v);
    tell(v);
    me.wake();
  });
}

// ---- Water -----------------------------------------------------------------------------------------

{
  const canvas = $('#cv-finale');
  flow.water_start();
  part(canvas, {
    rest: forever,
    size: () => { const b = box(canvas); flow.water_size(b.width, b.height, ratio()); $('.liquid-stats').textContent = (slim.matches ? '1,024' : '2,048') + ' particles'; },
    tick: (ms) => flow.water_tick(ms),
  });
  const hand = (e) => { const b = box(canvas); flow.water_hand((e.clientX - b.left) / b.width * 896, (e.clientY - b.top) / b.height * 416); };
  canvas.addEventListener('pointermove', hand);
  canvas.addEventListener('pointerdown', (e) => { canvas.setPointerCapture(e.pointerId); hand(e); flow.water_hold(1); });
  for (const name of ['pointerup', 'pointercancel', 'lostpointercapture']) canvas.addEventListener(name, () => flow.water_hold(0));
  canvas.tabIndex = 0;
  canvas.addEventListener('keydown', (e) => { if ((e.key === ' ' || e.key === 'Enter') && !e.repeat) { e.preventDefault(); flow.water_hand(448, 208); flow.water_hold(1); } });
  canvas.addEventListener('keyup', () => flow.water_hold(0));
}

// ---- Two names ---------------------------------------------------------------------------------------

{
  const at = $('#borrowing'), map = $('.loan-map', at), art = $('.loan-art', at), names = $$('.loan-string', at), infos = $$('.loan-info', at);
  const letters = $$('span', names[1]), arg = $('b', infos[0]), pages = [$('.loan-compare', at), $('.loan-caller', at)];
  let tab = 0;
  flow.loan_start();
  const me = part(art, {
    rest: 1800,
    size: () => { const b = box($('#cv-borrow')); flow.loan_size(b.width, b.height); },
    tick: (ms) => {
      flow.loan_tick(ms);
      const [p, sun, sun_ink, orbit, before, after, name_ink, ...left] = said();
      names[0].style.top = fix(sun) + '%';
      names[0].style.opacity = fix(sun_ink, 3);
      names[1].style.top = fix(orbit) + '%';
      letters.forEach((l, i) => { l.style.opacity = fix(left[i], 3); });
      infos[0].style.opacity = fix(before, 3);
      infos[1].style.opacity = fix(after, 3);
      arg.style.opacity = fix(name_ink, 3);
      arg.textContent = p < 0.5 ? 'x' : 'y';
      pages.forEach((el, i) => { const ink = i ? after : before; Object.assign(el.style, { opacity: fix(ink, 3), visibility: ink > 0 ? 'visible' : 'hidden', transform: `translateX(${fix((i ? 14 : -14) * (1 - ink))}px)` }); });
    },
  });
  tabs($('.bs-chart-tabs', at), (i) => { tab = i; flow.loan_aim(i, 0); pages.forEach((el, k) => show(el, k === i)); me.wake(); });
  map.addEventListener('pointerdown', () => { flow.loan_aim(tab, 1); me.wake(); });
  map.addEventListener('pointerleave', () => { flow.loan_aim(tab, 0); me.wake(); });
  const swap = () => { flow.loan_aim(tab, 0); flow.loan_swap(); me.wake(); };
  map.addEventListener('click', swap);
  $('.loan-swap', at).addEventListener('click', swap);
}

// ---- Four requests --------------------------------------------------------------------------------------

{
  const at = $('#concurrency'), svg = $('.race > svg', at), labels = $$('.race-rule-label', svg), rows = $$('g', svg), notes = $$('.race-cap-item', at);
  const CAPTIONS = [[0, 1, 2, 3], [0, 4, 5], [0, 6, 7, 8], [9, 10, 11, 12]], FIRST = [[], ['14', '', '', ''], ['', '28', '', ''], []];
  const WHEN = [[0, 16, 20, 25.9], [0, 14, 19.9], [0, 10, 28, 33.9], [0, 14, 32, 55.9]];
  let mode = 2;
  flow.tasks_start(slim.matches);
  const me = part($('.race', at), {
    rest: 6000,
    size: () => { flow.tasks_size(ratio(), slim.matches); narrow(); },
    tick: (ms, now) => {
      flow.tasks_tick(now);
      const s = said();
      labels.forEach((l, i) => { l.setAttribute('x', fix(s[i * 3], 1)); l.setAttribute('y', fix(s[i * 3 + 1], 1)); l.setAttribute('opacity', fix(s[i * 3 + 2], 3)); });
      rows.forEach((g, i) => $$('.race-status', g).forEach((t, k) => { t.toggleAttribute('data-on', k === s[6 + i]); t.setAttribute('aria-hidden', String(k !== s[6 + i])); }));
      const t = s[10], i = WHEN[mode].findLastIndex((x) => t >= x);
      notes.forEach((n, k) => n.toggleAttribute('data-on', k === CAPTIONS[mode][Math.max(0, i)]));
    },
  });
  // A phone gets a taller, narrower picture: the names go above the lines.
  const wide = rows.map((g) => $$('text', g).map((t) => [t.getAttribute('x'), t.getAttribute('y')]));
  function narrow() {
    const on = slim.matches;
    svg.setAttribute('viewBox', on ? '0 0 360 300' : '0 0 880 236');
    labels.forEach((l) => { l.style.display = on ? 'none' : ''; });
    rows.forEach((g, i) => $$('text', g).forEach((t, k) => {
      if (on) flow.tasks_place(i);
      const y = on ? said()[0] : wide[i][k][1];
      t.setAttribute('x', on ? (k ? 356 : 2) : wide[i][k][0]);
      t.setAttribute('y', y);
    }));
  }
  narrow();
  const pages = $('.race-code-pages', at);
  tabs($('.bs-chart-tabs', at), (i) => {
    mode = i;
    rows.forEach((g, k) => { $$('.race-status', g)[7].textContent = FIRST[i][k] ? `first, ${FIRST[i][k]} ms` : 'ok'; });
    scene($('.race-note .race-swap', at), i);
    scene(pages, i === 3 ? 1 : 0);
    if (i < 3) $$('.race-swap-inline', pages).forEach((w) => scene(w, i));
    flow.tasks_pick(i);
    me.wake();
  });
}

// ---- Tape ---------------------------------------------------------------------------------------------------

{
  const at = $('.byte-search'), stage = $('.search-stage', at), hit = $('.search-hit', at), strip = $('.search-bytes', at), result = $('.search-result', at);
  const TEXTS = { wide: strip.dataset.wide, slim: strip.dataset.slim };
  let text = '', cells = [], needle = 'b'.charCodeAt(0), first = true;
  flow.tape_start(slim.matches);
  function letters() {
    const next = slim.matches ? TEXTS.slim : TEXTS.wide;
    if (next === text) return;
    text = next;
    strip.innerHTML = [...text].map((c) => `<span class="search-byte"${c === ' ' ? ' data-space="true"' : ''}>${c === ' ' ? '·' : c}</span>`).join('');
    cells = [...strip.children];
    marks();
  }
  const marks = () => cells.forEach((c, i) => c.toggleAttribute('data-match', text.charCodeAt(i) === needle));
  const me = part(stage, {
    rest: 4200,
    size: () => { letters(); const b = box($('#cv-safety')); flow.tape_size(b.width, b.height, slim.matches); },
    tick: (ms) => {
      flow.tape_tick(ms);
      const [cell, head, limit, window_x, probe_x, probe_ink, over, trap, phase, ...seen] = said();
      stage.style.setProperty('--cell', fix(cell, 3) + 'px');
      stage.toggleAttribute('data-trap', trap > 0);
      result.toggleAttribute('data-trap', trap > 0);
      $('.search-window', at).style.transform = `translate3d(${fix(window_x)}px,0,0)`;
      const probe = $('.search-probe', at);
      probe.style.transform = `translate3d(${fix(probe_x)}px,0,0)`;
      probe.style.opacity = fix(probe_ink, 3);
      $('.search-alarm', at).style.opacity = fix(Math.min(1, over * 2), 3);
      let found = 0, all = true;
      cells.forEach((c, i) => {
        if (c.hasAttribute('data-match')) { c.style.setProperty('--read', fix(seen[i])); if (seen[i] > 0.5) found++; }
        if (seen[i] < 0.5) all = false;
      });
      const v = Math.floor(head + 0.5), c = String.fromCharCode(needle);
      hit.setAttribute('aria-valuenow', v);
      hit.setAttribute('aria-valuemax', limit);
      hit.setAttribute('aria-valuetext', `bytes ${v + 1} to ${v + 32} of ${text.length}`);
      result.textContent = trap ? 'that load would run past the end. the length test stops the loop first.' : all && !found ? (c === ' ' ? 'no space found.' : `no "${c}" found.`) : `found ${found}.${all ? ' all reads stayed in bounds.' : ''}`;
    },
  });
  let timer = 0;
  const freed = () => { clearTimeout(timer); timer = setTimeout(() => { flow.tape_free(); me.wake(); }, 1600); };
  const seek = (code) => { needle = code; $('.search-needle', at).textContent = code === 32 ? 'space' : String.fromCharCode(code); marks(); flow.tape_seek(code); me.wake(); };
  $('.search-replay', at).addEventListener('click', () => seek(needle));
  let from = null, moved = false;
  hit.addEventListener('pointerdown', (e) => { hit.setPointerCapture(e.pointerId); hit.setAttribute('data-pointer', '1'); from = e.clientX; moved = false; flow.tape_grab(); });
  hit.addEventListener('pointermove', (e) => {
    if (from === null || (!moved && Math.abs(e.clientX - from) < 2)) return;
    moved = true;
    hit.setAttribute('data-dragging', '1');
    flow.tape_drag(e.clientX - from);
    me.wake();
  });
  const drop = (e) => {
    if (from === null) return;
    from = null;
    hit.removeAttribute('data-dragging');
    if (moved) { flow.tape_let_go(); freed(); } else {
      flow.tape_still();
      const i = Math.floor((e.clientX - box(strip).left) / (box(strip).width / cells.length));
      if (i >= 0 && i < cells.length) seek(text.charCodeAt(i));
    }
    me.wake();
  };
  hit.addEventListener('pointerup', drop);
  hit.addEventListener('pointercancel', drop);
  hit.addEventListener('keydown', (e) => {
    if (e.metaKey || e.ctrlKey) return;
    const at = Math.floor(flow.tape_at() + 0.5), by = e.shiftKey ? 32 : 4, limit = text.length - 32;
    const to = { ArrowRight: at + by, ArrowUp: at + by, ArrowLeft: at - by, ArrowDown: at - by, Home: 0, End: limit }[e.key];
    if (to !== undefined) { flow.tape_go(to); freed(); me.wake(); } else if (e.key === 'Enter') seek(needle); else if (e.key.length === 1) seek(e.key.charCodeAt(0)); else return;
    e.preventDefault();
  });
  letters();
  tabs($('#proof .bs-chart-tabs'), (i) => scene($('.scan-versions'), i));
}

slips(still);
pictures({ flow, said, part, ratio, still });
requestAnimationFrame((now) => { last = now; frame(now); });
document.documentElement.dataset.ready = '';
