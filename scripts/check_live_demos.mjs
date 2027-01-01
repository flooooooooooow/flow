#!/usr/bin/env node
// Qualify the published Flow WASM gallery and execute real examples in Chromium.
// The Flow-native recorder, catalog and wiki checks run in CI alongside this harness.
import { createServer } from 'node:http';
import { existsSync, readFileSync, statSync, createReadStream } from 'node:fs';
import { dirname, extname, isAbsolute, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const site = join(root, 'site');
const wasm = join(site, 'wasm');

function json(path) {
    return JSON.parse(readFileSync(path, 'utf8'));
}

function confined(base, relative) {
    if (isAbsolute(relative)) {
        throw new Error('Absolute path: ' + relative);
    }
    const path = resolve(base, relative);
    if (path !== base && !path.startsWith(base + sep)) {
        throw new Error('Path escapes root: ' + relative);
    }
    return path;
}

function staticCheck(wiki) {
    const manifest = json(join(wasm, 'manifest.json'));
    const gallery = readFileSync(join(wasm, 'index.html'), 'utf8');
    const runs = [...gallery.matchAll(/<button\b[^>]*\bdata-run="([^"]+)"/g)].map(match => match[1]);
    const errors = [];
    const names = new Set();
    const pages = new Set();
    const mlirPages = new Set();
    const categories = new Set(manifest.categories.map(item => item.id));
    let totalBytes = 0;

    for (const id of ['modal', 'demoSearch', 'matchCount', 'share']) {
        if (!gallery.includes('id="' + id + '"')) {
            errors.push('Gallery missing control #' + id);
        }
    }

    for (const entry of manifest.entries) {
        const name = entry.name;
        const page = entry.page || name + '/index.html';
        if (names.has(name)) errors.push('Duplicate name: ' + name);
        names.add(name);
        if (!categories.has(entry.category)) errors.push(name + ': unknown category ' + entry.category);
        if (entry.status !== 'ok') {
            errors.push(name + ': manifest reports status ' + entry.status);
            continue;
        }
        if (pages.has(page)) errors.push('Duplicate page: ' + page);
        pages.add(page);
        if (runs.filter(value => value === page).length !== 1) {
            errors.push(name + ': expected exactly one gallery button for ' + page);
        }
        if (!existsSync(join(root, entry.source))) {
            errors.push(name + ': source missing: ' + entry.source);
        }

        try {
            const htmlFile = confined(wasm, page);
            const dir = dirname(htmlFile);
            const jsFile = confined(dir, name + '.js');
            const wasmFile = confined(dir, name + '.wasm');
            if (![htmlFile, jsFile, wasmFile].every(existsSync)) {
                errors.push(name + ': HTML, JavaScript or WASM is missing');
                continue;
            }
            const html = readFileSync(htmlFile, 'utf8');
            const scriptSources = [...html.matchAll(/<script\b[^>]*\bsrc="([^"]+)"/g)].map(match => match[1]);
            if (!scriptSources.includes(name + '.js')) {
                errors.push(name + ': generated HTML does not load its JavaScript');
            }
            if (!(html.includes('createFlowModule(') || html.includes('createFlowThreaded(')) ||
                !html.includes('id="status"')) {
                errors.push(name + ': missing runtime startup/status controls');
            }
            if (!readFileSync(wasmFile).subarray(0, 4).equals(Buffer.from([0, 97, 115, 109]))) {
                errors.push(name + ': invalid WebAssembly header');
            }
            const jsBytes = statSync(jsFile).size;
            const wasmBytes = statSync(wasmFile).size;
            if (jsBytes !== entry.js_bytes) errors.push(name + ': stale JavaScript byte count');
            if (wasmBytes !== entry.wasm_bytes) errors.push(name + ': stale WASM byte count');
            totalBytes += jsBytes + wasmBytes;
            // The same program through the MLIR backend, when it builds.
            if (entry.mlir === 'ok') {
                mlirPages.add(entry.mlir_page);
                const mlirDir = dirname(confined(wasm, entry.mlir_page));
                const mlirJs = confined(mlirDir, name + '.js');
                const mlirWasm = confined(mlirDir, name + '.wasm');
                if (![confined(wasm, entry.mlir_page), mlirJs, mlirWasm].every(existsSync)) {
                    errors.push(name + ': MLIR HTML, JavaScript or WASM is missing');
                } else {
                    if (!readFileSync(mlirWasm).subarray(0, 4).equals(Buffer.from([0, 97, 115, 109]))) {
                        errors.push(name + ': invalid MLIR WebAssembly header');
                    }
                    if (statSync(mlirJs).size + statSync(mlirWasm).size !== entry.mlir_bytes) {
                        errors.push(name + ': stale MLIR byte count');
                    }
                }
            } else if (entry.mlir === 'failed' && !entry.mlir_error) {
                errors.push(name + ': MLIR build failed without a recorded reason');
            }
            if (wiki) {
                for (const relative of [page, name + '/' + name + '.js', name + '/' + name + '.wasm']) {
                    if (!existsSync(confined(join(wiki, 'wasm'), relative))) {
                        errors.push(name + ': missing in deployed wiki: ' + relative);
                    }
                }
            }
        } catch (error) {
            errors.push(name + ': ' + error.message);
        }
    }

    for (const run of runs) {
        if (!pages.has(run)) errors.push('Unindexed gallery button: ' + run);
    }
    const mlirRuns = [...gallery.matchAll(/<button\b[^>]*\bdata-run-mlir="([^"]+)"/g)].map(match => match[1]);
    for (const run of mlirRuns) {
        if (!mlirPages.has(run)) errors.push('Unindexed MLIR gallery button: ' + run);
    }
    if (mlirRuns.length !== mlirPages.size) {
        errors.push('Gallery offers ' + mlirRuns.length + ' MLIR builds, the manifest lists ' + mlirPages.size);
    }
    if (!mlirPages.size) errors.push('No example is published through the MLIR backend');
    if (!gallery.includes('data-backend="mlir"')) errors.push('Gallery has no MLIR backend switch');
    if (manifest.examples !== manifest.entries.length ||
        manifest.built !== pages.size || manifest.failed !== 0) {
        errors.push('Manifest summary does not match published entries');
    }
    if (manifest.total_bytes !== totalBytes) errors.push('Manifest total byte count is stale');

    const navigation = json(join(root, 'docs/nav.json'));
    const links = navigation.sections.flatMap(section => section.items || []);
    if (!links.some(item => item.path === 'wasm/index.html' && item.external)) {
        errors.push('Documentation sidebar does not link to the live gallery');
    }
    const catalog = json(join(root, 'docs/demos/catalog.json'));
    for (const collection of catalog.collections) {
        for (const key of ['page', 'preview']) {
            const path = join(root, 'docs/demos', collection[key]);
            if (!existsSync(path)) errors.push(collection.id + ': missing ' + key + ' ' + path);
        }
    }
    if (wiki && !existsSync(join(wiki, 'wasm/index.html'))) {
        errors.push('Deployed wiki does not contain the live gallery');
    }

    console.log('Static live gallery: ' + manifest.entries.length + ' entries, ' +
        runs.length + ' routes, ' + totalBytes + ' WASM/JS bytes');
    for (const error of errors) console.error('FAIL: ' + error);
    if (errors.length) throw new Error(errors.length + ' static live-demo qualification errors');
    return manifest.entries;
}

function serveSite(contentRoot = site) {
    const types = {
        '.html': 'text/html; charset=utf-8',
        '.js': 'application/javascript; charset=utf-8',
        '.wasm': 'application/wasm',
        '.json': 'application/json; charset=utf-8',
        '.css': 'text/css; charset=utf-8',
        '.png': 'image/png',
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg',
        '.svg': 'image/svg+xml',
        '.woff2': 'font/woff2',
        '.gif': 'image/gif',
    };
    const server = createServer((request, response) => {
        response.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
        response.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
        response.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
        try {
            const relative = decodeURIComponent(new URL(request.url, 'http://localhost').pathname).replace(/^\/+/, '');
            let path = confined(contentRoot, relative);
            if (existsSync(path) && statSync(path).isDirectory()) path = join(path, 'index.html');
            if (!existsSync(path) || !statSync(path).isFile()) {
                response.writeHead(404);
                response.end('Not found');
                return;
            }
            response.setHeader('Content-Type', types[extname(path)] || 'application/octet-stream');
            createReadStream(path).pipe(response);
        } catch (error) {
            response.writeHead(400);
            response.end(error.message);
        }
    });
    return server;
}

function observeDemoStatusHistory() {
    window.__flowStatusHistory = [];
    const observeStatus = () => {
        const element = document.getElementById('status');
        if (!element) return false;
        const record = () => {
            const status = (element.textContent || '').trim();
            const history = window.__flowStatusHistory;
            if (history.length && history[history.length - 1].status === status) return;
            if (history.length < 32) history.push({ ms: Math.round(performance.now()), status });
        };
        record();
        new MutationObserver(record).observe(element, { childList: true, characterData: true, subtree: true });
        return true;
    };
    if (!observeStatus()) {
        new MutationObserver((_mutations, observer) => {
            if (observeStatus()) observer.disconnect();
        }).observe(document, { childList: true, subtree: true });
    }
}

// Negative control: a running demo which never completes must time out and
// retain both its initial and subsequent status transitions for diagnosis.
// The positive control preserves Flow's legitimate nonzero return values.
async function verifyStatusHistoryDiagnostics(context, base) {
    const page = await context.newPage();
    try {
        await page.route('**/__flow_status_diagnostics__', route => route.fulfill({
            contentType: 'text/html',
            body: '<!doctype html><html><body><div id="status">starting</div>' +
                '<script>setTimeout(() => { document.getElementById("status").textContent = "running"; }, 10);</script>' +
                '</body></html>',
        }));
        await page.addInitScript(observeDemoStatusHistory);
        await page.goto(base + '/__flow_status_diagnostics__', { waitUntil: 'domcontentloaded' });
        await page.waitForFunction(() => document.getElementById('status')?.textContent === 'running',
            null, { timeout: 1500 });
        const start = Date.now();
        let timedOut = false;
        try {
            await page.waitForFunction(() => /^exit -?\d+$/.test(
                document.getElementById('status')?.textContent || ''), null, { timeout: 250 });
        } catch (error) {
            if (!/Timeout/i.test(error.message)) throw error;
            timedOut = true;
        }
        const history = await page.evaluate(() => window.__flowStatusHistory);
        if (!timedOut || Date.now() - start < 200 ||
            !Array.isArray(history) || history.length < 2 ||
            history[0].status !== 'starting' ||
            history[history.length - 1].status !== 'running' ||
            history.some(record => !Number.isFinite(record.ms))) {
            throw new Error('WASM status timeout diagnostic negative control failed: ' +
                JSON.stringify({ timedOut, history }));
        }
        await page.evaluate(() => { document.getElementById('status').textContent = 'exit 55'; });
        await page.waitForFunction(() => /^exit -?\d+$/.test(
            document.getElementById('status')?.textContent || ''), null, { timeout: 1500 });
        await page.waitForFunction(() => window.__flowStatusHistory?.at(-1)?.status === 'exit 55',
            null, { timeout: 1500 });
        const positive = await page.evaluate(() => window.__flowStatusHistory);
        if (positive[positive.length - 1]?.status !== 'exit 55') {
            throw new Error('WASM nonzero Flow return control failed: ' + JSON.stringify(positive));
        }
        console.log('PASS WASM diagnostic negative timeout and nonzero return controls');
    } finally {
        await page.close();
    }
}

// Run a genuinely nonterminating WebAssembly function in a worker. Unlike a
// synthetic status-only fixture, this exercises a live WASM execution that
// cannot return, while keeping Chromium's main thread responsive to the
// completion watchdog. The 127-byte WASM module exports hang(), an infinite
// volatile-increment loop compiled from C; it is not a Flow runtime fixture.
async function verifyNonterminatingWasmCompletion(context, base) {
    const page = await context.newPage();
    try {
        const wasm = 'AGFzbQEAAAABBAFgAAADAgEABAUBcAEBAQUDAQACBggBfwFBgIgECwcRAgZtZW1vcnkCAARoYW5nAAAKQgFAAQd/I4CAgIAAIQBBECEBIAAgAWshAkEAIQMgAiADNgIMA0AgAigCDCEEQQEhBSAEIAVqIQYgAiAGNgIMDAALCw==';
        const workerScript = `const bytes = Uint8Array.from(atob('${wasm}'), c => c.charCodeAt(0));
            WebAssembly.instantiate(bytes).then(({ instance }) => {
                postMessage('running');
                instance.exports.hang();
            }).catch(error => postMessage('error: ' + error.message));`;
        const html = `<!doctype html><html><body><div id="status">starting</div>
            <script>
                const script = ${JSON.stringify(workerScript)};
                const worker = new Worker(URL.createObjectURL(new Blob([script], { type: 'text/javascript' })));
                worker.onmessage = event => {
                    document.getElementById('status').textContent = event.data;
                };
                worker.onerror = event => {
                    document.getElementById('status').textContent = 'error: ' + event.message;
                };
            </script></body></html>`;
        await page.route('**/__flow_nonterminating_wasm__', route => route.fulfill({
            contentType: 'text/html',
            body: html,
        }));
        await page.addInitScript(observeDemoStatusHistory);
        await page.goto(base + '/__flow_nonterminating_wasm__', { waitUntil: 'domcontentloaded' });
        await page.waitForFunction(() => document.getElementById('status')?.textContent === 'running',
            null, { timeout: 2000 });
        let timedOut = false;
        try {
            await page.waitForFunction(() => {
                const status = (document.getElementById('status')?.textContent || '').trim();
                return /^(finished after|exit -?\d+|failed to load)/.test(status);
            }, null, { timeout: 350 });
        } catch (error) {
            if (!/Timeout/i.test(error.message)) throw error;
            timedOut = true;
        }
        const result = await page.evaluate(() => ({
            status: document.getElementById('status')?.textContent,
            history: window.__flowStatusHistory,
        }));
        if (!timedOut || result.status !== 'running' ||
            !Array.isArray(result.history) ||
            result.history[0]?.status !== 'starting' ||
            result.history.at(-1)?.status !== 'running') {
            throw new Error('Nonterminating WASM completion watchdog failed: ' +
                JSON.stringify({ timedOut, ...result }));
        }
        console.log('PASS nonterminating WASM worker completion timeout');
    } finally {
        await page.close();
    }
}

// flowlm_charlm took 33.7s to reach exit 0 on the 20 November 2026
// Chromium runner (issue #1725). Give only this model a bounded 60s
// startup/completion budget; other demos retain the 25s default.
function demoReadinessTimeout(entry, defaultTimeout) {
    return entry.name === 'flowlm_charlm' ? Math.max(defaultTimeout, 60000) : defaultTimeout;
}

async function browserCheck(entries, opts) {
    let chromium;
    try {
        ({ chromium } = await import('playwright'));
    } catch (_) {
        throw new Error('Playwright not installed; run npm install --no-save playwright@1.55.0');
    }
    const selected = entries.filter((entry, index) => index % opts.shardCount === opts.shardIndex &&
        (!opts.names.size || opts.names.has(entry.name)));
    for (const name of opts.requireCompletion) {
        if (!selected.some(entry => entry.name === name)) {
            throw new Error('Completion-required demo is not in this shard: ' + name);
        }
    }
    if (!selected.length) throw new Error('No demos matched this browser shard');
    const server = serveSite();
    await new Promise((resolveListen, reject) => {
        server.once('error', reject);
        server.listen(0, '127.0.0.1', resolveListen);
    });

    const base = 'http://127.0.0.1:' + server.address().port;
    const failures = [];
    let browser;
    try {
        browser = await chromium.launch({
            headless: true,
            args: ['--no-sandbox', '--disable-dev-shm-usage'],
        });
        const context = await browser.newContext();
        await verifyStatusHistoryDiagnostics(context, base);
        await verifyNonterminatingWasmCompletion(context, base);
        const gallery = await context.newPage();
        try {
            await gallery.goto(base + '/wasm/index.html#' + encodeURIComponent(selected[0].name), {
                waitUntil: 'domcontentloaded',
                timeout: opts.timeout,
            });
            await gallery.locator('#modal.open').waitFor({ state: 'visible', timeout: opts.timeout });
            const route = await gallery.locator('#frame').getAttribute('src');
            if (!route || !route.startsWith(selected[0].name + '/index.html?autostart=1')) {
                failures.push('Gallery deep link points to incorrect demo: ' + route);
            }
            await gallery.locator('#close').click({ timeout: opts.timeout });
            if (await gallery.locator('#modal').evaluate(element => element.classList.contains('open'))) {
                failures.push('Gallery close button does not close the modal');
            }
            await gallery.locator('#demoSearch').fill(selected[0].name, { timeout: opts.timeout });
            if (!(await gallery.locator('.card:visible').count())) {
                failures.push('Gallery search hides the exact-match demo');
            }
        } catch (error) {
            failures.push('Gallery routing/search: ' + error.message.split('\n')[0]);
        } finally {
            await gallery.close();
        }

        for (const entry of selected) {
            const page = await context.newPage();
            const missing = [];
            const browserErrors = [];
            const pageErrors = [];
            const consoleErrors = [];
            page.on('pageerror', error => {
                pageErrors.push(error.message);
                browserErrors.push(error.message);
            });
            page.on('console', message => {
                if (message.type() === 'error') consoleErrors.push(message.text());
            });
            page.on('requestfailed', request => {
                browserErrors.push('request failed: ' + request.url() + ' (' +
                    (request.failure()?.errorText || 'unknown') + ')');
            });
            page.on('response', response => {
                if (response.status() >= 400 && /\.(wasm|js)(\?|$)/.test(response.url())) {
                    missing.push(response.url());
                }
            });
            const startedAt = Date.now();
            const readinessTimeout = demoReadinessTimeout(entry, opts.timeout);
            const requireCompletion = opts.requireCompletion.has(entry.name) || entry.name === 'flowlm_charlm';
            await page.addInitScript(observeDemoStatusHistory);
            try {
                await page.goto(base + '/wasm/' + entry.page + '?autostart=1', {
                    waitUntil: 'domcontentloaded',
                    timeout: readinessTimeout,
                });
                await page.waitForFunction(() => {
                    const status = (document.getElementById('status')?.textContent || '').trim();
                    return /^(running|finished after|exit -?\d+|failed to load)/.test(status);
                }, null, { timeout: readinessTimeout });
                if (requireCompletion) {
                    await page.waitForFunction(() => {
                        const status = (document.getElementById('status')?.textContent || '').trim();
                        return /^(finished after|exit -?\d+|failed to load)/.test(status);
                    }, null, { timeout: readinessTimeout });
                }
                const status = (await page.locator('#status').innerText()).trim();
                if (status.startsWith('failed') || missing.length || pageErrors.length) {
                    throw new Error('status=' + status + ', missing=' + missing.join(','));
                }
                if (entry.gfx) {
                    const canvas = page.locator('canvas');
                    if (await canvas.count() !== 1) throw new Error('Graphics canvas missing');
                    const dims = await canvas.evaluate(el => [el.width, el.height]);
                    if (Math.min(...dims) <= 0) throw new Error('Invalid graphics canvas dimensions');
                }
                console.log('PASS ' + entry.name + ': ' + status);
            } catch (error) {
                const why = error.message.split('\n')[0];
                const diagnostics = await page.evaluate(() => ({
                    status: document.getElementById('status')?.textContent?.trim() || '',
                    readyState: document.readyState,
                    statusHistory: window.__flowStatusHistory || [],
                })).catch(e => ({ inspectionError: e.message }));
                const detail = entry.name + ': ' + why + '; diagnostics=' +
                    JSON.stringify({
                        ...diagnostics,
                        elapsedMs: Date.now() - startedAt,
                        pageErrors: browserErrors.slice(0, 10),
                        consoleErrors: consoleErrors.slice(0, 10),
                        missingAssets: missing.slice(0, 10),
                    });
                failures.push(detail);
                console.error('FAIL ' + detail);
            } finally {
                await page.close();
            }
        }
        await context.close();
    } finally {
        if (browser) await browser.close();
        await new Promise(resolveClose => server.close(resolveClose));
    }
    console.log('Browser shard ' + (opts.shardIndex + 1) + '/' + opts.shardCount +
        ': tested ' + selected.length + ', failed ' + failures.length);
    if (failures.length) throw new Error(failures.join('\n'));
}


// Exercise the actual deployed wiki layout, not only the source gallery directory.
// These pages are copied/assembled by build_wiki and can fail independently.
async function docsBrowserCheck(wikiRoot, opts) {
    if (!wikiRoot || !existsSync(join(wikiRoot, 'index.html'))) {
        throw new Error('Build the wiki before --docs-browser: ./flow tool build_wiki');
    }
    let chromium;
    try {
        ({ chromium } = await import('playwright'));
    } catch (_) {
        throw new Error('Playwright not installed; run npm install --no-save playwright@1.55.0');
    }
    const server = serveSite(wikiRoot);
    await new Promise((resolveListen, reject) => {
        server.once('error', reject);
        server.listen(0, '127.0.0.1', resolveListen);
    });
    const base = 'http://127.0.0.1:' + server.address().port;
    const failures = [];
    let browser;
    try {
        browser = await chromium.launch({
            headless: true,
            args: ['--no-sandbox', '--disable-dev-shm-usage'],
        });
        const context = await browser.newContext();

        async function check(name, fn) {
            const page = await context.newPage();
            const errors = [];
            page.on('pageerror', error => errors.push(error.message));
            page.on('response', response => {
                if (response.status() >= 400 && response.url().startsWith(base + '/') &&
                    /\.(js|wasm|json)(\?|$)/.test(response.url())) {
                    errors.push('HTTP ' + response.status() + ' ' + response.url());
                }
            });
            try {
                await fn(page);
                if (errors.length) throw new Error(errors.join('; '));
                console.log('PASS docs ' + name);
            } catch (error) {
                const why = error.message.split('\n')[0];
                failures.push(name + ': ' + why);
                console.error('FAIL docs ' + name + ': ' + why);
            } finally {
                await page.close();
            }
        }

        await check('wiki navigation', async page => {
            await page.goto(base + '/index.html#start-here.md', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.waitForFunction(() => {
                const title = document.getElementById('docTitle')?.textContent.trim();
                const content = document.getElementById('markdownContent')?.textContent.trim();
                return title && content && !content.includes('Loading documentation');
            }, null, { timeout: opts.timeout });
            if (await page.locator('#markdownContent .not-found-panel').count()) {
                throw new Error('Wiki could not render Start Here');
            }
            const landings = {
                start: 'wiki-home.md',
                learn: 'book/README.md',
                build: 'guides/README.md',
                reference: 'language/README.md',
                contribute: 'project/README.md',
            };
            for (const [tab, path] of Object.entries(landings)) {
                await page.locator('#tabBar [data-tab="' + tab + '"]').click();
                await page.waitForFunction(expected =>
                    decodeURIComponent(location.hash.slice(1)) === expected &&
                    document.getElementById('docTitle')?.textContent.trim() &&
                    !document.querySelector('#markdownContent .not-found-panel'),
                path, { timeout: opts.timeout });
            }
            await page.goto(base + '/index.html#book/04-functions.md', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.waitForFunction(() =>
                document.querySelector('#tabBar [data-tab="learn"].active') &&
                document.getElementById('docTitle')?.textContent.trim(),
            null, { timeout: opts.timeout });
            await page.locator('#tabBar [data-tab="learn"]').press('Enter');
            await page.waitForFunction(() =>
                decodeURIComponent(location.hash.slice(1)) === 'book/README.md',
            null, { timeout: opts.timeout });
            await page.evaluate(() => new Promise(resolve =>
                requestAnimationFrame(() => requestAnimationFrame(resolve))));
            await page.locator('#searchTrigger').click();
            await page.locator('#searchInput').fill('memory');
            await page.locator('#searchResults li').first().waitFor({ timeout: opts.timeout });
            await page.locator('#searchInput').press('Escape');
            await page.goto(base + '/index.html#getting-started.md', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.waitForFunction(() => document.getElementById('docTitle')?.textContent.trim(), null,
                { timeout: opts.timeout });
        });

        await check('language comparisons', async page => {
            await page.goto(base + '/index.html#comparison.md', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.locator('.comparison-menu').waitFor({ timeout: opts.timeout });
            for (const section of ['c', 'cpp', 'rust', 'zig', 'go', 'python', 'julia', 'mojo', 'blood', 'rattle']) {
                // By address, so that a new name for a link breaks nothing.
                await page.locator('.comparison-menu a[href$="#' + section + '"], ' +
                    '.comparison-menu a[href$="%23' + section + '"]').click({ timeout: opts.timeout });
                await page.waitForFunction(id =>
                    decodeURIComponent(location.hash.slice(1)) === 'comparison.md#' + id &&
                    document.getElementById(id)?.closest('section:not([hidden])'), section, { timeout: opts.timeout });
            }
            // Charts live in separate views. Exercise each visible group.
            for (const label of ['Benchmarks', 'Funding and outlook']) {
                await page.locator('.comparison-menu').getByRole('link', {name:label, exact:true}).click();
                const images = page.locator('#markdownContent section:not([hidden]) img');
                await images.first().waitFor({ state: 'attached', timeout: opts.timeout });
                for (const summary of await page.locator('#markdownContent section:not([hidden]) details:has(img) > summary').all()) {
                    await summary.click();
                }
                if (await images.count() !== 2) throw new Error('Expected two charts in ' + label);
                for (const img of await images.all()) {
                    await img.scrollIntoViewIfNeeded();
                    await page.waitForFunction(src => {
                        const image = [...document.images].find(node => node.src === src);
                        return image?.complete && image.naturalWidth > 0;
                    }, await img.evaluate(node => node.src), { timeout: opts.timeout });
                }
            }
            await page.setViewportSize({ width: 390, height: 844 });
            await page.locator('.comparison-menu').scrollIntoViewIfNeeded();
            const layout = await page.evaluate(() => {
                const menu = document.querySelector('.comparison-menu');
                return { viewport: innerWidth, width: document.documentElement.scrollWidth,
                    menuWidth: menu.clientWidth, menuContent: menu.scrollWidth };
            });
            if (layout.width > layout.viewport + 1 || layout.menuContent <= layout.menuWidth) {
                throw new Error('Comparison menu must scroll within the mobile page');
            }
            await page.locator('.comparison-menu a').filter({ hasText: /^Rattle$/ }).press('Enter');
            await page.waitForFunction(() =>
                decodeURIComponent(location.hash.slice(1)) === 'comparison.md#rattle', null,
            { timeout: opts.timeout });
            await page.evaluate(() => new Promise(resolve =>
                requestAnimationFrame(() => requestAnimationFrame(resolve))));
        });

        await check('showcase preview images', async page => {
            await page.goto(base + '/index.html#demos/overview.md', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.waitForFunction(() =>
                document.querySelectorAll('#markdownContent .demo-collection-card img').length > 0,
            null, { timeout: opts.timeout });
            // The cards load lazily. Ask for every image now, then wait.
            const broken = await page.evaluate(async () => {
                const imgs = Array.from(document.querySelectorAll('#markdownContent img'));
                await Promise.all(imgs.map(img => {
                    img.loading = 'eager';
                    if (img.complete) return null;
                    return new Promise(done => {
                        img.addEventListener('load', done, { once: true });
                        img.addEventListener('error', done, { once: true });
                    });
                }));
                return imgs.filter(img => !img.naturalWidth).map(img => img.getAttribute('src'));
            });
            if (broken.length) {
                throw new Error(broken.length + ' showcase images do not load: ' +
                    broken.slice(0, 5).join(', '));
            }
        });

        await check('playground interpreter, examples and sharing', async page => {
            await page.goto(base + '/playground/index.html', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.locator('#runBrowserBtn:visible').waitFor({ timeout: opts.timeout });
            const original = await page.locator('#editor').inputValue();
            await page.locator('#runBrowserBtn').click();
            await page.waitForFunction(() => /^Exited /.test(
                document.getElementById('editorStatusText')?.textContent || ''), null,
                { timeout: opts.timeout });
            if (!(await page.locator('#output').innerText()).includes('browser interpreter')) {
                throw new Error('Playground did not execute the browser interpreter');
            }
            await page.locator('#examples').selectOption('fibonacci');
            if (!(await page.locator('#editor').inputValue()).includes('function main')) {
                throw new Error('Example selector did not populate the editor');
            }
            await page.locator('#examples').selectOption('hello');
            await page.locator('button[onclick="shareCode()"]').click();
            const shareUrl = await page.locator('#shareUrl').inputValue();
            if (!shareUrl.includes('?code=')) throw new Error('Share action produced no code URL');
            const shared = await context.newPage();
            try {
                await shared.goto(shareUrl, { waitUntil: 'domcontentloaded', timeout: opts.timeout });
                if (await shared.locator('#editor').inputValue() !== original) {
                    throw new Error('Shared URL did not restore the code');
                }
            } finally {
                await shared.close();
            }
        });

        await check('playground keyboard and screen-reader accessibility', async page => {
            await page.addInitScript(() => {
                const originalFocus = HTMLElement.prototype.focus;
                HTMLElement.prototype.focus = function (...args) {
                    originalFocus.apply(this, args);
                    const calls = window.__flowFocusCalls || (window.__flowFocusCalls = []);
                    if (calls.length < 32) {
                        calls.push({
                            target: this.outerHTML.slice(0, 130),
                            after: document.activeElement?.outerHTML.slice(0, 130),
                        });
                    }
                };
            });
            await page.goto(base + '/playground/index.html', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.getByRole('textbox', { name: 'Flow source code editor' })
                .waitFor({ timeout: opts.timeout });
            if (await page.locator('#output').getAttribute('role') !== 'status' ||
                await page.locator('#output').getAttribute('aria-live') !== 'polite') {
                throw new Error('Playground output lacks accessible status announcements');
            }

            const share = page.locator('button[onclick="shareCode()"]');
            await share.focus();
            await page.keyboard.press('Enter');

            const dialog = page.getByRole('dialog', { name: 'Share Your Code' });
            await dialog.waitFor({ state: 'visible', timeout: opts.timeout });
            if (await dialog.getAttribute('aria-modal') !== 'true' ||
                await page.locator('#shareModal').getAttribute('aria-hidden') !== 'false') {
                throw new Error('Share dialog lacks modal accessibility semantics');
            }

            const url = dialog.getByRole('textbox', { name: 'Shareable playground URL' });
            const close = dialog.getByRole('button', { name: 'Close' });
            const copy = dialog.getByRole('button', { name: 'Copy URL' });
            async function expectFocus(target, action) {
                if (action) await page.keyboard.press(action);
                if (!(await target.evaluate(element => document.activeElement === element))) {
                    const element = await target.elementHandle();
                    if (element) {
                        try {
                            await page.waitForFunction(
                                candidate => document.activeElement === candidate,
                                element, { timeout: 500 });
                        } catch {
                            // The final assertion below still reports the
                            // focus failure with browser state and call trace.
                        }
                    }
                }
                if (!(await target.evaluate(element => document.activeElement === element))) {
                    const state = await page.evaluate(() => ({
                        active: document.activeElement?.outerHTML.slice(0, 220),
                        controls: Array.from(document.querySelectorAll('#shareModal input, #shareModal button'))
                            .map(element => ({
                                html: element.outerHTML.slice(0, 110),
                                rects: element.getClientRects().length,
                                hidden: getComputedStyle(element).visibility,
                                display: getComputedStyle(element).display,
                                tabIndex: element.tabIndex,
                            })),
                        focusCalls: window.__flowFocusCalls || [],
                        tabTrace: window.__flowTabTrace || [],
                    }));
                    throw new Error('Dialog keyboard focus lost at ' + (action || 'open') +
                        ': ' + JSON.stringify(state));
                }
            }

            await page.waitForFunction(() => document.activeElement?.id === 'shareUrl', null,
                { timeout: opts.timeout });
            await page.evaluate(() => {
                window.__flowTabTrace = [];
                document.addEventListener('keydown', event => {
                    if (event.key === 'Tab') {
                        window.__flowTabTrace.push({
                            phase: 'capture',
                            shift: event.shiftKey,
                            active: document.activeElement?.outerHTML.slice(0, 100),
                        });
                    }
                }, true);
                document.addEventListener('keydown', event => {
                    if (event.key === 'Tab') {
                        window.__flowTabTrace.push({
                            phase: 'bubble',
                            shift: event.shiftKey,
                            prevented: event.defaultPrevented,
                            active: document.activeElement?.outerHTML.slice(0, 100),
                        });
                    }
                });
            });
            await expectFocus(url);
            for (let cycle = 0; cycle < 32; cycle++) {
                await expectFocus(copy, 'Shift+Tab');
                await expectFocus(url, 'Tab');
            }
            await expectFocus(close, 'Tab');
            await expectFocus(copy, 'Tab');
            await expectFocus(url, 'Tab');

            const statusBefore = await page.locator('#editorStatusText').textContent();
            await page.keyboard.press('Control+Enter');
            if (await page.locator('#editorStatusText').textContent() !== statusBefore) {
                throw new Error('Editor shortcut executed through the open share dialog');
            }

            await page.keyboard.press('Escape');
            await dialog.waitFor({ state: 'hidden', timeout: opts.timeout });
            if (await page.locator('#shareModal').getAttribute('aria-hidden') !== 'true' ||
                !(await share.evaluate(element => document.activeElement === element))) {
                throw new Error('Escape did not dismiss share dialog and restore focus');
            }

            await page.keyboard.press('Enter');
            await dialog.waitFor({ state: 'visible', timeout: opts.timeout });
            await close.click();
            await dialog.waitFor({ state: 'hidden', timeout: opts.timeout });
            if (!(await share.evaluate(element => document.activeElement === element))) {
                throw new Error('Close button did not restore the original focus');
            }
        });

        await check('browser representation preview', async page => {
            await page.goto(base + '/playground/pyodide.html', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.locator('#run:enabled').waitFor({ timeout: opts.timeout });
            await page.locator('#run').click();
            await page.waitForFunction(() => /^Exited /.test(
                document.getElementById('status')?.textContent || ''), null,
                { timeout: opts.timeout });
            await page.locator('#view').selectOption('output');
            if (!(await page.locator('#out').innerText()).includes('hello from Flow')) {
                throw new Error('Browser preview did not run the supplied code');
            }
            // C and MLIR are flowc's own output, from the compiler running
            // in the page.
            await page.locator('#view').selectOption('c');
            await page.waitForFunction(() => {
                const text = document.getElementById('out')?.textContent || '';
                return text.includes('hello from Flow') && /\bmain\s*\(/.test(text);
            }, null, { timeout: opts.timeout });
            await page.locator('#view').selectOption('mlir');
            await page.waitForFunction(() =>
                (document.getElementById('out')?.textContent || '').includes('func.func @main'),
            null, { timeout: opts.timeout });
        });

        await check('interactive tutorials', async page => {
            await page.goto(base + '/tutorials/index.html', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.locator('.tutorials-lesson').first().waitFor({ timeout: opts.timeout });
            await page.locator('[data-runner-slot] button[data-run]').click();
            await page.waitForFunction(() => {
                const status = document.querySelector('[data-runner-slot] [data-status]')?.textContent || '';
                return /^(Exited |Native only|Error$)/.test(status);
            }, null, { timeout: opts.timeout });
            const status = await page.locator('[data-runner-slot] [data-status]').innerText();
            if (!status.startsWith('Exited ')) throw new Error('First interactive lesson: ' + status);
            const output = await page.locator('[data-runner-slot] [data-pane="output"]').innerText();
            if (!output.trim()) throw new Error('Interactive lesson output is empty');
            await page.locator('.tutorials-track').filter({ hasText: /^All \(/ }).click();
            if (!(await page.locator('.tutorials-lesson').count())) {
                throw new Error('Tutorial track filter returned no lessons');
            }
        });

        await check('deployed WASM sample', async page => {
            await page.goto(base + '/wasm/hello_world/index.html?autostart=1', {
                waitUntil: 'domcontentloaded', timeout: opts.timeout,
            });
            await page.waitForFunction(() => /^exit -?\d+$/.test(
                (document.getElementById('status')?.textContent || '').trim()), null,
                { timeout: opts.timeout });
            if (!(await page.locator('#out').innerText()).includes('main returned')) {
                throw new Error('WASM did not execute main');
            }
        });

        await context.close();
    } finally {
        if (browser) await browser.close();
        await new Promise(resolveClose => server.close(resolveClose));
    }
    console.log('Docs browser: ' + (6 - failures.length) + '/6 scenarios passed');
    if (failures.length) throw new Error(failures.join('\n'));
}

// site/flowc is flowc compiled to WebAssembly. Run it here, as the pages do,
// and require real C and real MLIR for a small program.
async function flowcCheck() {
    const dir = join(root, 'site/flowc');
    for (const name of ['flowc.js', 'flowc.wasm', 'flowc.data', 'flowc.json']) {
        if (!existsSync(join(dir, name))) throw new Error('site/flowc/' + name + ' is missing');
    }
    const shell = readFileSync(join(root, 'site/flow-compile.js'), 'utf8');
    if (/does not (generate C|lower to MLIR)/.test(shell)) {
        throw new Error('site/flow-compile.js still carries a placeholder for C or MLIR');
    }
    const { createRequire } = await import('node:module');
    const createFlowc = createRequire(import.meta.url)(join(dir, 'flowc.js'));
    const source = 'import "stdlib/math.flow"\n\nfunction main() -> i32 {\n' +
        '    printf("hello from Flow\\n")\n    return 0\n}\n';
    const wants = { c: /\bmain\s*\(/, mlir: /func\.func @main/ };
    for (const kind of ['c', 'mlir']) {
        const log = [];
        const flowc = await createFlowc({
            locateFile: name => join(dir, name),
            print: line => log.push(line),
            printErr: line => log.push(line),
            preRun: [m => {
                m.FS.mkdirTree('/work');
                m.FS.writeFile('/work/main.flow', source);
                m.ENV.FLOWC_IN = '/work/main.flow';
                m.ENV.FLOWC_OUT = '/work/out';
                if (kind === 'mlir') {
                    m.ENV.FLOWC_EMIT = 'mlir';
                    m.ENV.FLOWC_ROOT = '/flow';
                } else {
                    m.ENV.FLOWC_BUNDLE = '1';
                    m.ENV.FLOWC_DIR = '/flow';
                    m.ENV.FLOWC_LENIENT = '1';
                }
            }],
        });
        const status = flowc.callMain([]);
        let text = '';
        try { text = flowc.FS.readFile('/work/out', { encoding: 'utf8' }); } catch (_) {}
        if (status !== 0 || !wants[kind].test(text) || !text.includes('hello from Flow')) {
            throw new Error('flowc.wasm did not emit ' + kind + ' (status ' + status + '): ' +
                log.slice(-3).join(' | '));
        }
        console.log('flowc.wasm ' + kind + ': ' + text.length + ' bytes');
    }
}

async function main() {
    const opts = { browser: false, docsBrowser: false, wiki: null, shardIndex: 0, shardCount: 1, names: new Set(), requireCompletion: new Set(), timeout: 25000 };
    const args = process.argv.slice(2);
    for (let i = 0; i < args.length; i++) {
        const arg = args[i];
        if (arg === '--browser') opts.browser = true;
        else if (arg === '--docs-browser') opts.docsBrowser = true;
        else if (arg === '--wiki') opts.wiki = resolve(args[++i]);
        else if (arg === '--shard-index') opts.shardIndex = Number(args[++i]);
        else if (arg === '--shard-count') opts.shardCount = Number(args[++i]);
        else if (arg === '--name') opts.names.add(args[++i]);
        else if (arg === '--require-completion') opts.requireCompletion.add(args[++i]);
        else if (arg === '--timeout-ms') opts.timeout = Number(args[++i]);
        else throw new Error('Unknown argument ' + arg);
    }
    if (!Number.isInteger(opts.shardCount) || opts.shardCount < 1 ||
        !Number.isInteger(opts.shardIndex) || opts.shardIndex < 0 ||
        opts.shardIndex >= opts.shardCount) throw new Error('Invalid browser shard');
    const entries = staticCheck(opts.wiki);
    await flowcCheck();
    if (opts.browser) await browserCheck(entries, opts);
    if (opts.docsBrowser) await docsBrowserCheck(opts.wiki, opts);
}

main().catch(error => {
    console.error(error.stack || error.message);
    process.exitCode = 1;
});
