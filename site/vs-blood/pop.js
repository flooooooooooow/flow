// The slips with Blood's code, and the pictures that stand up from the page.
const plain = (n) => (n === 0 ? '0' : n < 0.1 ? n.toFixed(3) : n < 100 ? n.toFixed(2).replace(/\.?0+$/, '') : n.toFixed(1));
const clamp = (x, a, b) => Math.min(b, Math.max(a, x));

// ---- Slips -------------------------------------------------------------------

// A slip is tucked in at the right of Flow's code with its tab showing. Drag
// the tab or press it. Nothing under it moves.
export function slips(still) {
  const cards = [...document.querySelectorAll('.vs')];
  for (const card of cards) {
    const tab = card.querySelector('.vs-tab'), sheet = card.querySelector('.vs-blood'), slip = card.querySelector('.vs-slip');
    let p = 0, from = null, start = 0, moved = false;

    const put = (to) => { p = to; slip.style.setProperty('--p', p.toFixed(4)); };
    const settle = (open) => {
      card.classList.remove('vs-held');
      card.toggleAttribute('data-open', open);
      tab.setAttribute('aria-expanded', String(open));
      sheet.inert = !open;
      put(open ? 1 : 0);
    };
    tab.addEventListener('pointerdown', (e) => {
      if (e.button) return;
      tab.setPointerCapture(e.pointerId);
      from = e.clientX;
      start = p;
      moved = false;
    });
    tab.addEventListener('pointermove', (e) => {
      if (from === null) return;
      const by = from - e.clientX;
      if (!moved && Math.abs(by) < 4) return;
      moved = true;
      card.classList.add('vs-held');
      put(clamp(start + by / (slip.offsetWidth - tab.offsetWidth), 0, 1));
    });
    const drop = () => {
      if (from === null) return;
      from = null;
      if (moved) settle(start > 0.5 ? p > 0.75 : p > 0.25);
    };
    tab.addEventListener('pointerup', drop);
    tab.addEventListener('pointercancel', drop);
    // A press, Enter and Space all arrive as a click. A drag ends in one too.
    tab.addEventListener('click', () => { if (moved) moved = false; else settle(p < 0.5); });
    card.addEventListener('keydown', (e) => { if (e.key === 'Escape' && p > 0.5) { settle(false); tab.focus(); } });
    titles(card);
    follow(card);
  }

  // The first slip on screen shows itself once, so the tabs explain themselves.
  if (still.matches || !cards.length) return;
  new IntersectionObserver(([e], me) => {
    if (!e.isIntersecting) return;
    me.disconnect();
    cards[0].classList.add('vs-peek');
    cards[0].addEventListener('animationend', () => cards[0].classList.remove('vs-peek'), { once: true });
  }, { threshold: 0.6 }).observe(cards[0]);
}

// The listing that belongs to the chosen tab of the section.
function follow(card) {
  const pages = [...card.querySelectorAll('.vs-flow > [data-tab]')];
  const row = card.closest('section').querySelector('.bs-chart-tabs');
  if (!pages.length || !row) return;
  const all = [...row.querySelectorAll('[role=tab]')];
  const turn = () => {
    const at = all.findIndex((t) => t.getAttribute('aria-selected') === 'true');
    pages.forEach((el) => { el.hidden = Number(el.dataset.tab) !== at; });
  };
  new MutationObserver(turn).observe(row, { subtree: true, attributeFilter: ['aria-selected'] });
  turn();
}

function titles(card) {
  const head = document.createElement('p');
  head.className = 'vs-name';
  head.textContent = 'blood';
  card.querySelector('.vs-blood').prepend(head);
}

// ---- Pictures ------------------------------------------------------------------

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
  { means: (k) => `the dial is at ${Math.floor(k * 240)} degrees`,
    says: (s) => `the heart gets ${s[0]} beats a minute.` },
];

export function pictures({ flow, said, part, ratio, still }) {
  document.querySelectorAll('.pop-stage').forEach((stage) => picture(stage));
  stand([...document.querySelectorAll('.next')], still);

  // Each picture is drawn by pop_draw in ../art/pop.flow.
  function picture(stage) {
    const which = Number(stage.dataset.show), show = SHOWS[which];
    const canvas = stage.querySelector('canvas'), knob = stage.querySelector('input'), out = stage.querySelector('output');
    let told = 0;
    const means = () => { stage.querySelector('.pop-means').textContent = show.means(Number(knob.value)); };
    const me = part(canvas, {
      rest: Infinity,
      tick: (ms, now) => {
        if (!canvas.clientWidth) return;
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

// A demo lies flat in the page and stands up as it is scrolled to.
function stand(all, still) {
  if (still.matches) return;
  let asked = false;
  const look = () => {
    asked = false;
    for (const el of all) {
      const top = el.offsetParent.getBoundingClientRect().top + el.offsetTop;
      el.style.setProperty('--q', clamp((innerHeight * 0.98 - top) / (innerHeight * 0.34), 0, 1).toFixed(3));
    }
  };
  const ask = () => { if (!asked) { asked = true; requestAnimationFrame(look); } };
  addEventListener('scroll', ask, { passive: true });
  addEventListener('resize', ask);
  look();
}
