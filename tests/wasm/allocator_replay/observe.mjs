// WebAssembly and byte I/O for the Flow model. All trace rows carry the
// entire captured memory as losslessly compressed bytes.
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {readFileSync, realpathSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {fileURLToPath, pathToFileURL} from 'node:url';
import {deflateRawSync, inflateRawSync} from 'node:zlib';

const [mode, work, modelBin] = process.argv.slice(2);
const fixture = name => fileURLToPath(new URL(name, import.meta.url));
const at = name => join(work, name);
const pageBytes = 65536;
const maxFrameBytes = 6 * pageBytes;
const source = 'tests/fixtures/wasm/alloc_sum.flow';
const runtimeFile = 'runtime/wasm/flow_runtime.mjs';
const runtimeNames = ['original', 'missing-cursor'];
const mallocImport = [{module: 'env', name: 'malloc', kind: 'function'}];
const sha = bytes => createHash('sha256').update(bytes).digest('hex');
const hashFiles = files => Object.fromEntries(
    Object.entries(files).map(([key, path]) => [key, sha(readFileSync(path))]),
);
const writeJson = (name, data) => writeFileSync(at(name), JSON.stringify(data) + '\n');
const readJson = name => JSON.parse(readFileSync(at(name), 'utf8'));

function snapshots() {
    const live = readFileSync(runtimeFile);
    const text = live.toString('utf8');
    assert(live.equals(Buffer.from(text)), 'runtime must be lossless UTF-8');
    const site = '        heapOffset = end;\n';
    const index = text.indexOf(site);
    assert(index >= 0 && text.indexOf(site, index + 1) === -1, 'exactly one cursor update');
    const mutant = text.slice(0, index) + text.slice(index + site.length);
    writeFileSync(at('original.mjs'), live);
    writeFileSync(at('missing-cursor.mjs'), mutant);
}

async function loadRuntimes() {
    return Object.fromEntries(await Promise.all(runtimeNames.map(async name => {
        const {createFlowWasmRuntime} = await import(pathToFileURL(at(name + '.mjs')).href);
        assert.equal(typeof createFlowWasmRuntime, 'function');
        return [name, createFlowWasmRuntime];
    })));
}

function proxyBytes(pages) {
    // (module (import "env" "malloc" (func (param i32) (result i32)))
    //   (memory (export "memory") pages) (export "alloc" (func 0)))
    return Buffer.from(
        '0061736d01000000' +                 // magic and version
        '01060160017f017f' +                 // type
        '020e0103656e76066d616c6c6f630000' + // import
        '05030100' + pages.toString(16).padStart(2, '0') +
        '07120205616c6c6f630000066d656d6f72790200', // exports
        'hex',
    );
}

function attach(module, makeRuntime) {
    const runtime = makeRuntime();
    return runtime.attach(new WebAssembly.Instance(module, runtime.imports)).exports;
}

function* words(alphabet, length) {
    if (length === 0) {
        yield [];
    } else {
        for (const size of alphabet) {
            for (const tail of words(alphabet, length - 1)) yield [size, ...tail];
        }
    }
}

function casesFrom({initialPages, requests, maxLength}) {
    const cases = [];
    for (const pages of initialPages) {
        for (let length = 0; length <= maxLength; length++) {
            for (const sizes of words(requests, length)) cases.push({id: cases.length, pages, sizes});
        }
    }
    return cases;
}

function rowBytes(rows) {
    return Buffer.from(rows.map(row => JSON.stringify(row) + '\n').join(''));
}

function snapshot(memory, id, pages, step, request, ptr) {
    // Reacquire the view after malloc, since memory.grow detaches old views.
    const bytes = Buffer.from(memory.buffer);
    return [id, pages, step, request, ptr, bytes.length, deflateRawSync(bytes, {level: 1}).toString('base64')];
}

function observe(cases, modules, makeRuntime, corrupt = false) {
    const rows = [];
    for (const {id, pages, sizes} of cases) {
        const {alloc, memory} = attach(modules.get(pages), makeRuntime);
        assert.equal(memory.buffer.byteLength, pages * pageBytes);
        const initial = new Uint8Array(memory.buffer);
        let pattern = 29;
        for (let offset = 0; offset < initial.length; offset++) {
            initial[offset] = pattern + 1;
            pattern = (pattern + 17) % 251;
        }
        rows.push(snapshot(memory, id, pages, 0, 0, 0));

        for (const [i, request] of sizes.entries()) {
            const ptr = alloc(request);
            if (corrupt) new Uint8Array(memory.buffer)[0] ^= 1;
            rows.push(snapshot(memory, id, pages, i + 1, request, ptr));
            const payload = new Uint8Array(memory.buffer, ptr, request);
            payload.fill(0xc1 + i);
            assert(payload.every(byte => byte === 0xc1 + i), 'current payload round-trips');
        }
    }
    return rows;
}

function fromModel(path, cases) {
    const text = readFileSync(path, 'utf8');
    const lines = text.split('\n');
    assert.equal(lines.shift(), 'wasm-allocator-model-v1');
    assert.equal(lines.pop(), '');
    const [marker, ...pattern] = lines.shift().split('|');
    assert.equal(marker, 'pattern');
    assert.equal(pattern.length, 251);
    assert(pattern.every(value => /^\d+$/.test(value) && Number(value) >= 1 && Number(value) <= 251));
    const casesWithFrames = cases.map(entry => ({...entry, frames: []}));
    for (const line of lines) {
        const values = line.split('|');
        assert(values.every(value => /^(0|[1-9][0-9]*)$/.test(value)));
        const [id, pages, step, request, ptr, extent, ...writes] = values.map(Number);
        const entry = casesWithFrames[id];
        assert(entry);
        assert.equal(pages, entry.pages);
        assert.equal(step, entry.frames.length);
        assert.equal(request, step === 0 ? 0 : entry.sizes[step - 1]);
        assert.equal(writes.length, 3 * Math.max(0, step - 1));
        assert(extent >= pages * pageBytes && extent <= maxFrameBytes && extent % pageBytes === 0);
        assert(ptr + request <= extent);
        entry.frames.push({request, ptr, extent, writes});
    }
    for (const {sizes, frames} of casesWithFrames) assert.equal(frames.length, sizes.length + 1);
    const prefix = Buffer.alloc(2 * pageBytes);
    prefix.fill(Buffer.from(pattern.map(Number)));
    return {cases: casesWithFrames, prefix};
}

function expectedImage(prefix, pages, {extent, writes}) {
    const expected = Buffer.alloc(extent);
    prefix.copy(expected, 0, 0, pages * pageBytes);
    for (let i = 0; i < writes.length; i += 3) {
        const [ptr, size, value] = writes.slice(i, i + 3);
        expected.fill(value, ptr, ptr + size);
    }
    return expected;
}

function sourceBindings(modelPath, modules) {
    return {
        ...hashFiles({
            source, runtime: runtimeFile, original: at('original.mjs'), missingCursor: at('missing-cursor.mjs'),
            workflow: '.github/workflows/wasm32.yml', driver: 'tests/scripts/wasm_allocator_replay.flow',
            model: fixture('model.flow'), modelExecutable: modelPath, modelFrames: at('model.frames'),
            observer: fixture('observe.mjs'), corpus: fixture('corpus.json'), nodeExecutable: process.execPath,
            bootstrapSource: 'compiler/bootstrap/flowc_stage_a.c', flow: './flow',
        }),
        proxyOne: sha(modules.get(1).bytes), proxyTwo: sha(modules.get(2).bytes),
        node: {versions: process.versions, platform: process.platform, arch: process.arch},
    };
}

function seal(ids, trace) {
    return JSON.stringify({version: 'wasm-allocator-trace-v1', ids, trace: sha(trace)});
}

function requireIdentity(ids, trace, binding) {
    if (binding !== seal(ids, trace)) throw new Error('identity mismatch');
}

function replay(model, ids, trace, binding) {
    requireIdentity(ids, trace, binding);
    const lines = trace.toString('utf8').split('\n');
    const count = model.cases.reduce((total, entry) => total + entry.frames.length, 0);
    if (lines.pop() !== '' || lines.length !== count) throw new Error('trace framing');

    const result = {sequences: model.cases.length, calls: 0, growthTransitions: 0, frames: 0, rejected: 0, first: null};
    for (const {id, pages, sizes, frames} of model.cases) {
        let failed = false;
        let previousExtent = pages * pageBytes;
        for (const [step, expected] of frames.entries()) {
            const line = lines[result.frames++];
            const row = JSON.parse(line);
            if (!Array.isArray(row) || row.length !== 7 || JSON.stringify(row) !== line) throw new Error('trace framing');
            const [actualId, start, actualStep, size, ptr, extent, encoded] = row;
            if (actualId !== id || start !== pages || actualStep !== step || size !== expected.request) {
                throw new Error('trace order');
            }
            if (!Number.isInteger(ptr) || ptr < 0 || !Number.isInteger(extent) ||
                extent < pages * pageBytes || extent > maxFrameBytes || extent % pageBytes !== 0 ||
                ptr + size > extent || typeof encoded !== 'string') {
                throw new Error('trace framing');
            }
            const packed = Buffer.from(encoded, 'base64');
            if (packed.toString('base64') !== encoded) throw new Error('trace framing');
            const {buffer: observed, engine} = inflateRawSync(packed, {maxOutputLength: extent, info: true});
            if (observed.length !== extent || engine.bytesWritten !== packed.length) throw new Error('trace framing');

            const image = expectedImage(model.prefix, pages, expected);
            const same = observed.equals(image);
            let difference = null;
            if (ptr !== expected.ptr) {
                difference = {field: 'pointer', expected: expected.ptr, observed: ptr};
            } else if (extent !== expected.extent) {
                difference = {field: 'extent', expected: expected.extent, observed: extent};
            } else if (!same) {
                const offset = image.findIndex((value, index) => value !== observed[index]);
                difference = {field: 'byte', offset, expected: image[offset], observed: observed[offset]};
            }
            if (difference) {
                failed = true;
                result.first ??= {pages, sizes, step, ...difference};
            }
            if (step > 0) result.calls++;
            if (extent > previousExtent) result.growthTransitions++;
            previousExtent = extent;
        }
        if (failed) result.rejected++;
    }
    return result;
}

function saveTrace(name, ids, rows) {
    const trace = rowBytes(rows);
    writeFileSync(at(name + '.trace'), trace);
    writeFileSync(at(name + '.binding'), seal(ids, trace));
    return {trace: readFileSync(at(name + '.trace')), binding: readFileSync(at(name + '.binding'), 'utf8')};
}

function checkFraming(model, ids, rows) {
    const valid = rowBytes(rows);
    const read = bytes => replay(model, ids, bytes, seal(ids, bytes));
    assert.equal(read(valid).rejected, 0);
    assert.throws(() => read(rowBytes(rows.slice(1))), /trace framing/);
    assert.throws(() => read(rowBytes([...rows, rows[0]])), /trace framing/);
    assert.throws(() => read(rowBytes([rows[1], rows[0], ...rows.slice(2)])), /trace order/);
    assert.throws(() => read(rowBytes([rows[0], rows[0], ...rows.slice(2)])), /trace order/);
    assert.throws(() => read(valid.subarray(0, -1)), /trace framing/);
    assert.throws(() => read(Buffer.concat([valid, Buffer.from([0])])), /trace framing/);
    const wrongExtent = rows[0].with(5, rows[0][5] + pageBytes);
    assert.throws(() => read(rowBytes([wrongExtent, ...rows.slice(1)])), /trace framing/);
}

function checkSmoke(call, memory) {
    const initial = memory.buffer.byteLength;
    const results = [];
    for (let i = 0; i < 32; i++) {
        const value = call();
        assert.equal(value, 3.75, 'allocation smoke result at iteration ' + i);
        results.push(value);
    }
    assert(memory.buffer.byteLength > initial, 'allocation smoke grew memory');
    return {initial, final: memory.buffer.byteLength, results};
}

function proxySmoke(module, makeRuntime) {
    const {alloc, memory} = attach(module, makeRuntime);
    const pointers = [];
    const smoke = checkSmoke(() => {
        const ptr = alloc(8);
        pointers.push(ptr);
        const pair = new Float32Array(memory.buffer, ptr, 2);
        pair.set([1.5, 2.25]);
        return pair[0] + pair[1];
    }, memory);
    return {...smoke, pointers};
}

async function runProxy() {
    snapshots();
    const runtimes = await loadRuntimes();
    const corpus = JSON.parse(readFileSync(fixture('corpus.json'), 'utf8'));
    const cases = casesFrom(corpus);
    const proxies = new Map(corpus.initialPages.map(pages => {
        const bytes = proxyBytes(pages);
        assert.equal(bytes.length, 57);
        const module = new WebAssembly.Module(bytes);
        assert.deepEqual(WebAssembly.Module.imports(module), mallocImport);
        assert.deepEqual(WebAssembly.Module.exports(module), [
            {name: 'alloc', kind: 'function'}, {name: 'memory', kind: 'memory'},
        ]);
        return [pages, {bytes, module}];
    }));
    const modules = new Map([...proxies].map(([pages, {module}]) => [pages, module]));
    const model = fromModel(at('model.frames'), cases);
    const ids = sourceBindings(modelBin, proxies);
    assert.equal(ids.runtime, ids.original);
    assert.equal(ids.source, '75db3d32063e3e6cb418fbc474d7df7fc8dce37464e236d5026ea3710a8b4d9a');
    const originalIds = {...ids, lane: 'original'};
    const mutantIds = {...ids, lane: 'missing-cursor'};
    const originalRows = observe(cases, modules, runtimes.original);
    const original = saveTrace('original', originalIds, originalRows);
    const mutant = saveTrace('missing-cursor', mutantIds, observe(cases, modules, runtimes['missing-cursor']));
    const clean = replay(model, originalIds, original.trace, original.binding);
    assert.deepEqual(clean, {sequences: 1170, calls: 3344, growthTransitions: 2414, frames: 4514, rejected: 0, first: null});
    const omitted = replay(model, mutantIds, mutant.trace, mutant.binding);
    assert.equal(omitted.rejected, 1152);
    assert.deepEqual(omitted.first, {pages: 1, sizes: [1, 1], step: 2, field: 'pointer', expected: 65552, observed: 65536});

    checkFraming({...model, cases: model.cases.slice(0, 2)}, originalIds, originalRows.slice(0, 3));
    for (const key of Object.keys(originalIds)) {
        const stale = seal({...originalIds, [key]: 'stale'}, original.trace);
        assert.throws(() => requireIdentity(originalIds, original.trace, stale), /identity mismatch/);
    }
    assert.throws(() => requireIdentity(originalIds, mutant.trace, original.binding), /identity mismatch/);
    assert.throws(() => requireIdentity(originalIds, mutant.trace, mutant.binding), /identity mismatch/);
    assert.deepEqual(replay(model, originalIds, mutant.trace, seal(originalIds, mutant.trace)), omitted);

    const corruptIds = {...ids, lane: 'unwritten-prefix-byte'};
    const corrupt = saveTrace('corrupt', corruptIds, observe(cases.slice(1, 2), modules, runtimes.original, true));
    const corruption = replay({...model, cases: model.cases.slice(1, 2)}, corruptIds, corrupt.trace, corrupt.binding);
    assert.equal(corruption.rejected, 1);
    assert.deepEqual(corruption.first, {pages: 1, sizes: [1], step: 1, field: 'byte', offset: 0, expected: 30, observed: 31});

    const smoke = Object.fromEntries(runtimeNames.map(lane => [lane, proxySmoke(modules.get(1), runtimes[lane])]));
    assert.equal(new Set(smoke.original.pointers).size, 32);
    assert.equal(new Set(smoke['missing-cursor'].pointers).size, 1);
    assert.deepEqual(sourceBindings(modelBin, proxies), ids);
    writeJson('shared.json', {modelBin, ids});
    console.log(JSON.stringify({
        proxy: {clean, omitted, corruption, smoke},
        controls: ['missing', 'extra', 'reordered', 'duplicate', 'truncated', 'trailing-byte', 'wrong-extent',
            'stale-identities', 'stale-trace', 'cross-runtime', 'rebound-mutant'],
        ids,
        traces: {original: sha(original.trace), missingCursor: sha(mutant.trace), corruption: sha(corrupt.trace)},
    }));
}

function runTool(command, args) {
    const result = spawnSync(command, args, {encoding: 'utf8'});
    assert.equal(result.status, 0, result.error?.message ?? result.stderr);
    return result;
}

function toolPath(command) {
    return realpathSync(command.includes('/') ? command : runTool('which', [command]).stdout.trim());
}

function compiledTools() {
    const tools = {};
    for (const line of readFileSync(at('tools.txt'), 'utf8').trim().split('\n')) {
        const separator = line.indexOf('=');
        assert(separator > 0);
        tools[line.slice(0, separator)] = line.slice(separator + 1);
    }
    // Use the path from Clang's dry-run for this target. Some distributions
    // select a versioned linker even when an unversioned alias is present.
    const dryRun = runTool(tools.clang, ['--target=wasm32-unknown-unknown', '-###', '-x', 'ir', '-nostdlib', '-']);
    const linkers = dryRun.stderr.split('\n')
        .map(line => line.match(/^\s*("(?:[^"\\]|\\.)*")/))
        .filter(match => match && /(?:\/|")wasm-ld(?:-\d+)?"$/.test(match[1]));
    assert.equal(linkers.length, 1, 'Clang identifies its Wasm linker');
    tools['wasm-ld'] = JSON.parse(linkers[0][1]);
    const versions = {};
    for (const name of ['mlir-opt', 'mlir-translate', 'clang', 'wasm-ld']) {
        versions[name] = runTool(tools[name], ['--version']).stdout.trim();
        assert(versions[name], name + ' must identify itself');
    }
    return {
        versions,
        ...hashFiles(Object.fromEntries(Object.entries(tools).map(([name, command]) => [name, toolPath(command)]))),
        command: ['./flow', 'wasm32', source, '-o', 'alloc_sum.wasm', '--export', 'alloc_sum', '-O', 'O2'],
    };
}

function compiledSmoke(module, makeRuntime) {
    const runtime = makeRuntime();
    const transcript = [];
    let memory;
    let iteration = 0;
    const {malloc} = runtime.imports.env;
    const imports = {env: {malloc(size) {
        assert(size === 8 || size === 8n, 'two f32 elements');
        const before = memory.buffer.byteLength;
        const ptr = malloc(size);
        transcript.push({iteration, requestBytes: Number(size), requestType: typeof size,
            ptr, before, after: memory.buffer.byteLength});
        return ptr;
    }}};
    const exports = runtime.attach(new WebAssembly.Instance(module, imports)).exports;
    memory = exports.memory;
    assert(memory instanceof WebAssembly.Memory);
    assert.equal(typeof exports.alloc_sum, 'function');
    const smoke = checkSmoke(() => {
        const value = exports.alloc_sum();
        iteration++;
        return value;
    }, memory);
    assert.equal(transcript.length, 32);
    for (const [i, row] of transcript.entries()) {
        assert.equal(row.iteration, i, 'one malloc per alloc_sum call');
    }
    return {...smoke, transcript};
}

function compiledInputs() {
    const shared = readJson('shared.json');
    const proxies = new Map([1, 2].map(pages => [pages, {bytes: proxyBytes(pages)}]));
    const current = sourceBindings(shared.modelBin, proxies);
    assert.deepEqual(current, shared.ids);
    const tools = compiledTools();
    return {current, tools};
}

async function runCompiled() {
    const before = readJson('before-build.json');
    const {current, tools} = compiledInputs();
    assert.deepEqual({current, tools}, before);
    const bytes = readFileSync(at('alloc_sum.wasm'));
    const module = new WebAssembly.Module(bytes);
    assert.deepEqual(WebAssembly.Module.imports(module), mallocImport);
    const runtimes = await loadRuntimes();
    const smoke = Object.fromEntries(runtimeNames.map(lane => [lane, compiledSmoke(module, runtimes[lane])]));
    assert.equal(new Set(smoke.original.transcript.map(row => row.ptr)).size, 32);
    assert.equal(new Set(smoke['missing-cursor'].transcript.map(row => row.ptr)).size, 1);
    const ids = {...current, toolchain: tools, compiledModule: sha(bytes)};
    const bound = saveTrace('alloc_sum', ids, runtimeNames.map(lane => [lane, smoke[lane]]));
    requireIdentity(ids, bound.trace, bound.binding);
    assert(readFileSync(at('alloc_sum.wasm')).equals(bytes));
    assert.deepEqual(compiledInputs(), before);
    console.log(JSON.stringify({allocSum: smoke, moduleBytes: bytes.length, module: ids.compiledModule,
        trace: sha(bound.trace), binding: sha(bound.binding), toolchain: tools}));
}

if (mode === 'proxy') await runProxy();
else if (mode === 'before-compile') writeJson('before-build.json', compiledInputs());
else if (mode === 'compiled') await runCompiled();
else throw new Error('unknown allocator replay mode');
