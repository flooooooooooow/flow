// The slips with Blood's code, and the pictures that stand up from the page.
const plain = (n) => (n === 0 ? '0' : n < 0.1 ? n.toFixed(3) : n < 100 ? n.toFixed(2).replace(/\.?0+$/, '') : n.toFixed(1));
const clamp = (x, a, b) => Math.min(b, Math.max(a, x));

// ---- Slips -------------------------------------------------------------------

// A slip is tucked in at the right of Flow's code with its tab showing. Drag
// the tab or press it. Nothing under it moves.
export function slips(still) {
  ways();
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

// ---- Ways to run the heart -----------------------------------------------------

function ways() {
  const tabs = [...document.querySelectorAll('.ways-tabs [role=tab]')], panels = [...document.querySelectorAll('.way')];
  const pick = (i, focus) => {
    tabs.forEach((t, k) => { t.setAttribute('aria-selected', String(k === i)); t.tabIndex = k === i ? 0 : -1; });
    panels.forEach((el, k) => { el.hidden = k !== i; if (k !== i) el.querySelector('audio')?.pause(); });
    if (focus) tabs[i].focus();
    if (panels[i].querySelector('#way-light')) light();
  };
  tabs.forEach((t, i) => {
    t.addEventListener('click', () => pick(i));
    t.addEventListener('keydown', (e) => {
      const by = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      if (!by) return;
      e.preventDefault();
      pick((i + by + tabs.length) % tabs.length, true);
    });
  });
}

// Runs heart.wgsl, which `flow shader --emit-only --wgsl` wrote from pulse.flow.
let lit = false;
async function light() {
  if (lit) return;
  lit = true;
  const canvas = document.getElementById('way-light');
  const none = (why) => { canvas.replaceWith(Object.assign(document.createElement('p'), { textContent: why })); };
  try {
    const gpu = await (await navigator.gpu?.requestAdapter())?.requestDevice();
    if (!gpu) return none('this browser has no WebGPU, so the shader cannot run here.');
    const format = navigator.gpu.getPreferredCanvasFormat(), at = canvas.getContext('webgpu');
    at.configure({ device: gpu, format });
    const module = gpu.createShaderModule({ code: await (await fetch('heart.wgsl')).text() });
    const pipe = await gpu.createRenderPipelineAsync({ layout: 'auto', vertex: { module, entryPoint: 'flow_shader_vertex' }, fragment: { module, entryPoint: 'pulse_frag', targets: [{ format }] } });
    const numbers = gpu.createBuffer({ size: 16, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
    const group = gpu.createBindGroup({ layout: pipe.getBindGroupLayout(0), entries: [{ binding: 0, resource: { buffer: numbers } }] });
    const still = matchMedia('(prefers-reduced-motion: reduce)');
    const frame = (now) => {
      requestAnimationFrame(frame);
      if (!canvas.clientWidth) return;
      const w = Math.round(canvas.clientWidth * devicePixelRatio), h = Math.round(canvas.clientHeight * devicePixelRatio);
      if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
      gpu.queue.writeBuffer(numbers, 0, new Float32Array([still.matches ? 0 : now / 1000, w, h, 0]));
      const list = gpu.createCommandEncoder();
      const pass = list.beginRenderPass({ colorAttachments: [{ view: at.getCurrentTexture().createView(), loadOp: 'clear', storeOp: 'store' }] });
      pass.setPipeline(pipe);
      pass.setBindGroup(0, group);
      pass.draw(3);
      pass.end();
      gpu.queue.submit([list.finish()]);
    };
    requestAnimationFrame(frame);
  } catch (e) { none('the shader did not start here: ' + e.message); }
}
