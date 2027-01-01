// Runs a Flow program through site/flow-compile.js with a window that only
// counts, and prints what happened. Usage: drive.mjs ROOT PROGRAM HERTZ FRAMES
import fs from 'node:fs';
import path from 'node:path';

const [root, program, hertz, frames] = process.argv.slice(2);
globalThis.window = {};
(0, eval)(fs.readFileSync(path.join(root, 'site/flow-compile.js'), 'utf8'));

const seen = { shown: 0, repaints: 0, rects: [], title: '', closed: false };
const gfx = {
  open(w, h, title) { seen.title = `${title} ${w}x${h}`; },
  close() { seen.closed = true; },
  closed: () => seen.shown >= Number(frames),
  width: () => 640, height: () => 400, time: () => 0,
  key: (code) => code === 123 && seen.shown >= 5,
  mouse: () => [0, 0, 0, 0, 0, 0, 0], typed: () => [],
  clear() {}, image() {}, text: () => 0, cursor() {},
  rect(x) { seen.rects.push(x); },
  present() { seen.shown++; },
};
let now = 1000;
window.FlowCompile.start(fs.readFileSync(program, 'utf8'), {
  gfx,
  resolve(name) {
    const file = path.join(root, 'lib', name);
    return fs.existsSync(file) ? { path: file, text: fs.readFileSync(file, 'utf8') } : null;
  },
  nextFrame(fn) {
    setImmediate(() => { now += 1000 / Number(hertz); seen.repaints++; fn(now); });
  },
  onDone(r) {
    console.log(`ok=${r.ok} exit=${r.exitCode} error=${r.error || ''}`);
    console.log(`title=${seen.title} shown=${seen.shown} closed=${seen.closed}`);
    console.log(`x=${seen.rects.slice(0, 8).join(',')}`);
    console.log(`repaints per frame=${(seen.repaints / Math.max(1, seen.shown)).toFixed(1)}`);
    process.stdout.write(r.output);
  },
});
