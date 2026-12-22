import { readFileSync, writeFileSync } from "node:fs";

const [modulePath, output, mode] = process.argv.slice(2);
if (!modulePath || !output || (mode !== undefined && mode !== "--nul-suffix")) {
  throw new Error("expected module and exclusive output paths");
}

const { instance } = await WebAssembly.instantiate(readFileSync(modulePath), {});
const { memory, sum_pair } = instance.exports;
if (!(memory instanceof WebAssembly.Memory) || typeof sum_pair !== "function") {
  throw new Error("sum_pair or exported memory missing");
}
if (memory.buffer.byteLength !== 65536 || memory.grow(1) !== 1 || memory.buffer.byteLength !== 131072) {
  throw new Error("expected one initial page and one explicit host-grown page");
}
const pages = 2;
const bytes = Buffer.from(memory.buffer);
const memoryView = new DataView(memory.buffer);

function pair(p, a, b) {
  memoryView.setFloat32(p, a, true);
  memoryView.setFloat32(p + 4, b, true);
}

function call(address) {
  const before = Buffer.from(bytes);
  try {
    const result = sum_pair(address);
    if (!Number.isInteger(result * 2)) throw new Error("result outside dyadic corpus");
    return String(result * 2);
  } catch (error) {
    if (error instanceof WebAssembly.RuntimeError) return "trap";
    throw error;
  } finally {
    if (memory.buffer !== memoryView.buffer || !before.equals(bytes)) {
      throw new Error("call changed linear memory");
    }
  }
}

pair(4096, 1.25, 2.5);
const legacyBefore = Buffer.from(bytes);
if (sum_pair(4096) !== 3.75 || !legacyBefore.equals(bytes)) {
  throw new Error("legacy 4096 example changed");
}

const rows = [`pages=${pages} legacy=3.75`];
for (const p of [4096, 69632, 65532, 65536]) {
  for (const a of [-4, 0, 1, 4]) {
    for (const b of [-4, 0, 1, 4]) {
      bytes.fill(0);
      pair(4096, 8, 16);
      pair(p, a / 2, b / 2);
      rows.push(`${p} ${a} ${b} ${call(p)}`);
    }
  }
}
bytes.fill(0);
for (const p of [bytes.length - 4, bytes.length, -4]) {
  rows.push(`${p} probe ${call(p)}`);
}

const trace = rows.join("\n") + "\n";
writeFileSync(output, mode === "--nul-suffix" ? trace + "\0suffix" : trace, { flag: "wx" });
