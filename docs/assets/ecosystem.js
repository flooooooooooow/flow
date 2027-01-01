import {libraryModules} from './reference.js';

const domains = [
    [/^(audio|dsp|srir)/,'Audio and DSP'],
    [/^(gpu|vulkan|gfx|render|font|gif|ui|sdl|procgen)/,'Graphics and GPU'],
    [/^(http|tls|net|socket|crypto|wire)/,'Networking'],
    [/^(nn|ml_|ai\.|tensor|autodiff|stable_kl)/,'Machine learning'],
    [/^(dynamics|experiment|planet|units|circuit|spice|rf|fmm)/,'Simulation'],
    [/^(math|fixed|bigint|float|complex|blas|simd|psych|checked|sum)/,'Mathematics'],
    [/^(hardware|interrupt|mmio|rtos|bitfield)/,'Embedded systems'],
    [/^(json|string|regex|text|byte_dfa|deflate|dotenv)/,'Text and formats'],
    [/^(concurrent|tasks|async|orchestrate)/,'Concurrency'],
    [/^(modelcheck|proptest|automata|fsm)/,'Testing and models'],
    [/^(array|sorting|slice|rtree|collections|vec|bytebuf|option|result|bits)/,'Data structures']
];

function make(tag, text) {
    const node = document.createElement(tag);
    if (text) node.textContent = text;
    return node;
}

const acronyms = new Set('ai api cpu fft gpu dsp http io json ml nn os rf simd tls ui sdl svg tcp udp url utf8 wasm xml'.split(' '));
function displayName(name) {
    return name.replace(/^std\./,'').replace(/\.flow$/,'').split(/[._/-]+/).filter(Boolean)
        .map(word => acronyms.has(word) ? word.toUpperCase() : word[0].toUpperCase() + word.slice(1)).join(' ');
}

async function inventory() {
    const json = async path => JSON.parse(await fetchPageText(path));
    const [modules, files, registry, demos] = await Promise.all([
        libraryModules(), json('library-paths.json'), json('registry-index.json'), json('demos/catalog.json')
    ]);
    const rows = [];
    const add = (layer, domain, name, url, detail = '', members = []) =>
        rows.push({layer, domain, name, url, detail, members});
    for (const m of modules) {
        const domain = domains.find(([rx]) => rx.test(m.file))?.[1] || 'Core and OS';
        add('Standard library', domain, m.name, docHash(m.url), m.detail || m.file, m.members);
    }
    for (const file of files) {
        const [,folder,...parts] = file.split('/');
        const name = parts.pop();
        add('Implementation', folder === 'runtime' ? 'Runtime' : 'Verification',
            [...parts,name].join('/'), REPO_BLOB_BASE + file, file);
    }
    for (const [name,p] of Object.entries(registry.packages)) {
        add('Packages', 'Registry', name, p.homepage || REPO_BLOB_BASE + p.versions.at(-1).path, p.description);
    }
    add('Packages', 'Numerics', 'Flow Numerics', docHash('packages/flow-numerics.md'));
    for (const app of demos.external_projects) {
        add('Projects', app.section, app.title, app.page, app.description);
    }
    for (const [name,path] of [['Flow compiler','compiler/src'],['Command line','tools/flow_cli'],
        ['Debugger','tools/dap'],['Language server','tools/lsp'],['REPL','tools/repl']]) {
        add('Toolchain','Entry points',name,REPO_BLOB_BASE + path + '/main.flow',path);
    }
    for (const [name,path] of [['Compiler development','DEVELOPMENT.md'],['Bootstrap','project/bootstrap-regeneration.md'],
        ['MLIR','design/mlir-in-flow.md'],['CLI reference','book/appendix-c-command-reference.md']]) {
        add('Toolchain','Guides',name,docHash(path));
    }
    return rows;
}

export async function showMap(root, anchor) {
    const rows = await inventory();
    // Index the published library directory before the wiki wraps its table.
    const table = root.querySelector('#repositories-by-domain ~ table');
    const repos = [];
    for (const tr of table?.querySelectorAll('tbody tr') || []) {
        const [domain, library, scope] = tr.cells;
        const link = library?.querySelector('a');
        if (!link || !scope) continue;
        repos.push({layer:'Repositories', domain:domain.textContent, name:link.textContent,
            url:link.href, alias:link.href.split('/').filter(Boolean).pop(), detail:scope.textContent, members:[]});
    }
    rows.unshift(...repos);
    const map = root.querySelector('#flow-map');
    const input = make('input');
    input.type = 'search';
    input.placeholder = 'Search libraries, functions and projects';
    input.setAttribute('aria-label', input.placeholder);
    const tree = make('div');
    tree.className = 'eco-tree';
    const layers = make('div'), domains = make('div'), leaves = make('div');
    leaves.setAttribute('role','region');
    leaves.setAttribute('aria-label','Catalog entries');
    leaves.tabIndex = 0;
    tree.append(layers, domains, leaves);
    // Recompute both elbows when font metrics, search results or columns change.
    function connect() {
        for (const column of [layers, domains]) {
            const from = column.querySelector('[aria-pressed=true]');
            const to = column.nextElementSibling.querySelector('button[aria-pressed=true], a');
            if (!from || !to) continue;
            const y = from.offsetTop + from.offsetHeight / 2;
            const end = to.offsetTop + to.offsetHeight / 2;
            column.style.setProperty('--start', Math.min(y,end) + 'px');
            column.style.setProperty('--length', Math.abs(y-end) + 'px');
            column.style.setProperty('--end', end + 'px');
        }
    }
    const observer = new ResizeObserver(connect);
    observer.observe(tree);
    const crumb = make('output');
    map.append(input, crumb, tree);
    const slug = row => headingSlug(row.layer + '-' + row.domain);
    const previous = {
        'libraries-audio-and-dsp':'repositories-audio-and-dsp',
        'libraries-application-ui':'repositories-graphics-and-ui',
        'libraries-vehicle-simulation':'repositories-simulation',
        'libraries-rendering-and-telemetry':'repositories-graphics-and-ui'
    };
    let selected = rows.find(r => slug(r) === (previous[anchor] || anchor)) ||
        repos.find(r => r.domain === 'Language') || rows[0];

    function branches(col, label, subset, field) {
        col.replaceChildren(make('small',label));
        for (const value of new Set(subset.map(r => r[field]).sort())) {
            const button = make('button',value);
            button.type = 'button';
            button.setAttribute('aria-pressed',String(value === selected[field]));
            button.onclick = () => {
                selected = subset.find(r => r[field] === value);
                history.replaceState(null,'',docHash('ecosystem.md#' + slug(selected)));
                draw();
                col.querySelector('[aria-pressed=true]').focus({preventScroll:true});
                if (map.clientWidth <= 700) col.nextElementSibling.scrollIntoView({block:'nearest'});
            };
            col.append(button);
        }
    }

    function draw() {
        const q = input.value.trim().toLowerCase();
        const matches = [];
        for (const row of rows) {
            const fields = [row.name, displayName(row.name), row.alias || "", row.domain, row.layer];
            if (row.layer === 'Repositories') fields.push(row.detail);
            if (!q || fields.some(v => v.toLowerCase().includes(q))) {
                matches.push(row);
            } else {
                for (const fn of row.members) {
                    if ((row.name + '.' + fn.name).toLowerCase().includes(q)) matches.push({...row,name:fn.name,detail:row.name,url:docHash(fn.url)});
                }
            }
        }
        tree.hidden = !matches.length;
        if (!matches.length) {
            crumb.textContent = 'No results. Try a shorter name or clear the search.';
            return;
        }
        selected = matches.find(r => slug(r) === slug(selected)) || matches[0];
        const group = matches.filter(r => r.layer === selected.layer);
        const list = group.filter(r => r.domain === selected.domain);
        crumb.textContent = 'Flow  /  ' + selected.layer + '  /  ' + selected.domain;
        branches(layers,'Flow',matches,'layer');
        branches(domains,'Domain',group,'domain');
        leaves.replaceChildren(make('small',selected.domain));
        for (const row of list.sort((a,b) => a.name.localeCompare(b.name))) {
            const label = row.layer === 'Repositories' ? row.name : row.name.startsWith('std.') || /[_-]/.test(row.name) || row.layer === 'Implementation'
                ? displayName(row.name) : row.name;
            const a = make('a',label);
            if (label !== row.name) a.title = row.name;
            a.href = row.url;
            if (row.detail && row.layer !== 'Implementation') {
                const detail = row.detail.startsWith('std.') ? displayName(row.detail) : row.detail;
                if (!detail.endsWith('.flow')) a.append(make('span',detail));
            }
            leaves.append(a);
        }
        leaves.scrollTop = 0;
        connect();
    }
    input.oninput = draw;
    draw();
}
