// The pop-up cards. A tab in the rail of a section turns Blood's page back
// and raises the Flow version behind it. page.js hands over its helpers.
const plain = (n) => (n === 0 ? '0' : n < 0.1 ? n.toFixed(3) : n < 100 ? n.toFixed(2).replace(/\.?0+$/, '') : n.toFixed(1));

// What each picture says about its knob and its numbers.
const SHOWS = [
  { means: (k) => { const n = 1 + Math.round(k * 7); return n + (n === 1 ? ' moon' : ' moons'); },
    says: (s) => (s[1] ? `moon ${s[1]}: period² / axis³ = ${s[2].toFixed(2)}. Kepler's law says 4π² = 39.48.` : 'measuring the first period.') },
  { means: (k) => (k > 0.93 ? 'the outer door waits for the pressure' : `the outer door opens after ${(1 + k * 7).toFixed(1)} s`),
    says: (s) => (s[1] ? `opened at ${s[1].toFixed(1)} s onto ${plain(s[2])} kPa. ${s[2] > 0.5 ? 'the air takes the crew with it.' : 'safe.'}` : `${plain(s[0])} kPa in the lock.`), again: 'air_reset' },
  { means: (k) => (k < 0.02 ? 'nobody listens' : `each hears the others at ${Math.round(k * 100)}%`),
    says: (s) => (s[0] < 0.35 ? 'in step. nobody is leading.' : 'four tempos, drifting past each other.') },
  { means: (k) => (k > 0.5 ? 'take checks the seal' : 'take forgets the seal'),
    says: (s) => `${s[0]} states, ${s[1]} moves. ${s[2] ? `a sealed safe loses a coin in ${s[2]} moves.` : 'no path robs a sealed safe.'}` },
  { means: (k) => `operation ${Math.round(k * 5) + 1} fails`,
    says: (s) => `${s[0]} of 12 runs leave a torn note. all of them saved in place.` },
  { means: (k) => `starting within ${(0.002 + k * k * 2).toFixed(3)} of each other`,
    says: (s) => (s[0] < 2 ? 'still together.' : `now ${s[0].toFixed(0)} apart. the forecast is gone.`),
    turn: (flow, k) => flow.storm_reset(0.002 + k * k * 2) },
];

export function cards({ flow, said, part, still, ratio }) {
  for (const holder of document.querySelectorAll('template[data-card]')) {
    const band = document.getElementById(holder.dataset.card);
    if (band) card(band, holder.content);
  }

  function card(band, content) {
    const rail = band.querySelector('.bs-rail'), front = band.querySelector('.bs-body');
    const name = band.querySelector('h2').textContent.trim();
    const spread = document.createElement('div');
    spread.className = 'pop-spread';
    spread.id = 'pop-' + band.id;
    spread.inert = true;
    spread.append(content.cloneNode(true));

    // Blood's sheet is the code on the front, as it stands when the page turns.
    const flows = [...spread.querySelectorAll('.pop-flow')];
    let blood = null;
    if (flows.length) {
      blood = document.createElement('div');
      blood.className = 'pop-sheet pop-blood';
      spread.prepend(blood);
    }
    flows.forEach((sheet) => title(sheet, 'flow', count([...sheet.querySelectorAll('.l')].map((l) => l.textContent).join('\n'))));

    const pull = document.createElement('div');
    pull.className = 'pop-pull';
    pull.innerHTML = '<div class="pop-pull-words" aria-hidden="true"><span>blood</span><b>flow</b></div><input type="range" min="0" max="1000" value="0">';
    const slide = pull.querySelector('input');
    slide.setAttribute('aria-label', `Turn the page of ${name} from Blood to Flow`);
    slide.setAttribute('aria-controls', spread.id);
    rail.append(pull);
    band.append(spread);

    let p = 0, v = 0, goal = 0, held = false, running = false, last = 0, closed = 0, from = 0, moved = false;

    function copy() {
      if (!blood) return;
      const rows = [...front.querySelectorAll('.source-row')].filter((r) => r.checkVisibility({ visibilityProperty: true }));
      const text = rows.map(seen).join('\n');
      blood.innerHTML = '<pre tabindex="0"><code></code></pre>';
      blood.querySelector('code').append(...text.split('\n').map((line) => Object.assign(document.createElement('span'), { className: 'l', textContent: line })));
      title(blood, 'blood', count(text));
      const tab = [...front.querySelectorAll('.bs-chart-tabs [role=tab]')].findIndex((t) => t.getAttribute('aria-selected') === 'true');
      flows.forEach((sheet) => { sheet.hidden = sheet.dataset.tab !== undefined && Number(sheet.dataset.tab) !== tab; });
    }
    function place() {
      spread.style.left = front.offsetLeft + 'px';
      spread.style.top = front.offsetTop + 'px';
      spread.style.width = front.offsetWidth + 'px';
    }
    function paint() {
      const on = p > 0.002 || goal > 0 || held;
      if (on && !band.classList.contains('pop-moving')) {
        closed = band.offsetHeight;
        copy();
        place();
        band.classList.add('pop-moving');
      }
      if (!on && band.classList.contains('pop-moving')) {
        band.classList.remove('pop-moving', 'pop-open');
        band.style.minHeight = '';
      }
      band.style.setProperty('--p', p.toFixed(4));
      const open = p > 0.52;
      band.classList.toggle('pop-open', on && open);
      front.inert = open;
      spread.inert = !open;
      if (on) {
        const need = front.offsetTop + spread.offsetHeight + 56;
        band.style.minHeight = closed + Math.max(0, need - closed) * Math.min(1, Math.max(0, p)) + 'px';
      }
      if (!held) slide.value = Math.round(p * 1000);
      slide.setAttribute('aria-valuetext', open ? 'Flow' : 'Blood');
    }
    function step(now) {
      const dt = Math.min(0.032, (now - last) / 1000 || 0.016);
      last = now;
      if (held) { running = false; return; }
      v += ((goal - p) * 120 - v * 17) * dt;
      p += v * dt;
      if (Math.abs(goal - p) < 0.001 && Math.abs(v) < 0.01) { p = goal; v = 0; running = false; paint(); return; }
      paint();
      requestAnimationFrame(step);
    }
    function turn(to) {
      goal = to;
      if (still.matches) { p = to; v = 0; paint(); return; }
      paint();
      if (!running) { running = true; last = performance.now(); requestAnimationFrame(step); }
    }

    slide.addEventListener('pointerdown', () => { held = true; moved = false; from = p; });
    slide.addEventListener('input', () => {
      if (!held) { turn(slide.value > 500 ? 1 : 0); return; }
      const to = slide.value / 1000;
      if (Math.abs(to - from) > 0.03) moved = true;
      p = still.matches ? Math.round(to) : to;
      v = 0;
      paint();
    });
    const drop = () => {
      if (!held) return;
      held = false;
      const far = from > 0.5 ? 0.7 : 0.3;
      turn(moved ? (p > far ? 1 : 0) : from > 0.5 ? 0 : 1);
    };
    addEventListener('pointerup', drop);
    addEventListener('pointercancel', drop);
    slide.addEventListener('keydown', (e) => {
      const to = { ArrowRight: 1, ArrowUp: 1, End: 1, PageUp: 1, ArrowLeft: 0, ArrowDown: 0, Home: 0, PageDown: 0, Enter: 1 - goal, ' ': 1 - goal }[e.key];
      if (to === undefined) return;
      e.preventDefault();
      turn(to);
    });
    new ResizeObserver(() => { if (band.classList.contains('pop-moving')) { place(); paint(); } }).observe(front);
    new ResizeObserver(() => { if (p === 1) paint(); }).observe(spread);

    const stage = spread.querySelector('.pop-stage');
    if (stage) picture(stage, () => p > 0.35);
  }

  // The words of a row that show, past the margin notes and the words that
  // wait their turn in the same place.
  function seen(row) {
    const walk = document.createTreeWalker(row.querySelector('.source-text') ?? row, NodeFilter.SHOW_TEXT);
    let line = '';
    while (walk.nextNode()) {
      const by = walk.currentNode.parentElement;
      if (!by.closest('.source-note, .race-note, [aria-hidden=true]') && by.checkVisibility({ visibilityProperty: true })) line += walk.currentNode.data;
    }
    return line.replace(/\n/g, '');
  }
  function title(sheet, who, lines) {
    const head = document.createElement('h3');
    head.innerHTML = `<b>${who}</b><span>${lines} lines</span>`;
    sheet.prepend(head);
  }
  function count(text) { return text.split('\n').filter((l) => l.trim()).length; }

  // Each picture is drawn by pop_draw in ../art/pop.flow.
  function picture(stage, visible) {
    const which = Number(stage.dataset.show), show = SHOWS[which];
    const canvas = stage.querySelector('canvas'), knob = stage.querySelector('input'), out = stage.querySelector('output');
    let told = 0;
    const means = () => { stage.querySelector('.pop-means').textContent = show.means(Number(knob.value)); };
    const me = part(canvas, {
      rest: Infinity,
      tick: (ms, now) => {
        if (!visible() || !canvas.clientWidth) return;
        flow.pop_draw(which, canvas.clientWidth, canvas.clientHeight, ratio(), ms, Number(knob.value));
        if (now - told > 160 || now < told) { told = now; out.textContent = show.says(said()); }
      },
    });
    knob.addEventListener('input', () => {
      means();
      show.turn?.(flow, Number(knob.value));
      if (show.again) flow[show.again]();
      me.wake();
    });
    means();
    show.turn?.(flow, Number(knob.value));
  }
}
