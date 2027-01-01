// Loaded by the wiki only on Reference pages. Index the same rendered Markdown
// the reader sees so a new export or command needs no second manifest.
const indexPath = 'language/README.md';
const apiPath = 'library/stdlib-api.md';
const specPath = 'LANGUAGE_SPEC.md';
const cliPath = 'book/appendix-c-command-reference.md';
const catalogs = new Map();

function element(tag, className, text) {
    const el = document.createElement(tag);
    if (className) el.className = className;
    if (text != null) el.textContent = text;
    return el;
}

function link(path, label, className) {
    const a = element('a', className, label);
    a.href = docHash(path);
    return a;
}

function copyButton(text, label) {
    const button = element('button', 'ref-copy', 'Copy');
    button.type = 'button';
    button.setAttribute('aria-label', label);
    button.onclick = () => copyToClipboard(button, text);
    return button;
}

function catalog(path) {
    if (!catalogs.has(path)) {
        const promise = fetchPageText(path).then(text => {
            const fragment = document.createElement('template');
            fragment.innerHTML = marked.parse(text);
            const root = fragment.content;
            assignHeadingIds(root);
            if (path === apiPath) return readModules(root);
            if (path === cliPath) return commandEntries(root);
            return ruleEntries(root);
        });
        catalogs.set(path, promise);
        promise.catch(() => catalogs.delete(path));
    }
    return catalogs.get(path);
}

function ruleEntries(root) {
    const entries = [];
    const termColumns = new Map([
        ['11-keywords', 0], ['12-operators', 0], ['21-primitive-types', 0],
        ['22-composite-types', 1], ['43-built-in-functions', 0]
    ]);
    let section;
    for (const node of root.querySelectorAll('h2,h3,table')) {
        if (node.tagName !== 'TABLE') {
            section = node;
            entries.push({name: node.textContent, kind: 'Rule', detail: 'Language specification',
                url: specPath + '#' + node.id});
            continue;
        }
        if (!section || !termColumns.has(section.id)) continue;
        for (const row of node.tBodies[0].rows) {
            for (const term of row.cells[termColumns.get(section.id)].querySelectorAll('code')) {
                entries.push({name: term.textContent, kind: 'Rule', detail: section.textContent,
                    url: specPath + '#' + section.id});
            }
        }
    }
    return entries;
}

function readModules(root) {
    const modules = [];
    let mod;
    const used = new Set();
    for (const node of root.children) {
        if (node.tagName === 'H3') {
            const file = node.textContent;
            const name = 'std.' + file.replace(/\.flow$/, '').replaceAll('/', '.');
            mod = {name, file, kind: 'Module', id: node.id, url: apiPath + '#' + node.id,
                detail: '', notes: [], members: [], symbols: []};
            modules.push(mod);
        } else if (mod && node.tagName === 'TABLE') {
            for (const row of node.tBodies[0].rows) {
                const [name, signature, docs] = [...row.cells].map(c => c.textContent.trim());
                const base = mod.id + '--' + name;
                let id = base;
                if (used.has(id)) {
                    const overload = base + '--' + headingSlug(signature);
                    id = overload;
                    for (let n = 2; used.has(id); n++) id = overload + '-' + n;
                }
                used.add(id);
                mod.members.push({name, signature, docs: docs === '-' ? '' : docs,
                    kind: 'Function', id, detail: mod.name, url: apiPath + '#' + id});
            }
        } else if (mod && node.textContent !== 'Functions:') {
            mod.notes.push(node);
            if (node.matches('p') && !node.querySelector('strong') && !mod.detail) mod.detail = node.textContent;
            if (node.matches('ul, p:has(strong)')) {
                for (const token of node.querySelectorAll('code')) {
                    const name = token.textContent.split(':')[0];
                    mod.symbols.push({name, kind: 'Symbol', detail: mod.name, url: mod.url});
                }
            }
        }
    }
    return modules;
}

function commandEntries(root) {
    const entries = [];
    let section = '';
    const used = new Set();
    let headingId = '';
    for (const node of root.querySelectorAll('h2, tbody tr, p, pre')) {
        if (node.matches('p, pre')) {
            if (headingId) {
                for (const name of new Set(node.textContent.match(/--[a-z][a-z0-9-]*/g))) {
                    entries.push({name, kind: 'CLI', detail: section, url: cliPath + '#' + headingId});
                }
            }
            continue;
        }
        if (node.tagName === 'H2') { section = node.textContent; headingId = node.id; continue; }
        const name = node.cells[0].textContent.trim();
        const base = 'cmd-' + headingSlug(name);
        let id = base;
        for (let n = 2; used.has(id); n++) id = base + '-' + n;
        used.add(id);
        node.id = id;
        entries.push({name, id, kind: 'CLI', detail: node.cells[1]?.textContent || section, url: cliPath + '#' + id});
    }
    return entries;
}

function apiView(root, modules, anchor) {
    const mod = modules.find(item => item.id === anchor.split('--')[0]);
    const title = element('h1', '', mod?.name || 'Standard library API');
    root.replaceChildren(title);
    if (!mod) {
        root.append(element('p', '', 'Browse modules generated from lib/stdlib. Select a module to see its exports and source file.'));
        const letters = new Map();
        for (const item of modules) {
            const initial = item.file[0].toUpperCase();
            if (!letters.has(initial)) {
                const heading = element('h2', 'ref-letter', initial);
                const directory = element('div', 'ref-modules');
                root.append(heading, directory);
                letters.set(initial, directory);
            }
            letters.get(initial).append(link(item.url, item.name));
        }
        return;
    }
    const tools = element('div', 'ref-module-tools');
    title.id = mod.id;
    tools.append(link(mod.url, mod.name, 'ref-module-name'));
    const source = element('a', '', 'View source');
    source.href = REPO_BLOB_BASE + 'lib/stdlib/' + mod.file;
    tools.append(link(apiPath, 'All modules'), source);
    root.append(tools);
    const code = element('pre');
    code.append(element('code', 'language-flow', 'import ' + mod.name));
    root.append(code);
    const guide = {
        'std.process': 'library/process.md',
        'std.regex': 'library/regex.md',
        'std.bytebuf': 'library/bytebuf.md',
        'std.memory': 'library/memory.md',
        'std.json_path': 'library/json-path.md',
        'std.dynamics': 'library/dynamics.md',
        'std.autodiff': 'library/autodiff.md',
        'std.audio': 'library/audio.md',
    }[mod.name];
    const covered = ['math','string','collections','option','result','posix','net','concurrent','async','gif'];
    if (guide || covered.includes(mod.file.slice(0, -5))) {
        const group = element('div', 'ref-guide');
        group.append(link(guide || 'library/stdlib-reference.md#' + mod.id, 'Read the module guide'));
        root.append(group);
    }
    for (const note of mod.notes) root.append(note.cloneNode(true));
    if (!mod.members.length) return;
    root.append(element('h2', '', 'Functions'));
    for (const fn of mod.members) {
        const item = element('section', 'ref-function');
        item.id = fn.id;
        item.dataset.tocLabel = mod.members.some(other => other !== fn && other.name === fn.name)
            ? fn.name + fn.signature : fn.name;
        if (fn.id === anchor) item.classList.add('ref-target');
        const head = element('div', 'ref-signature');
        const sig = element('code');
        sig.append(link(fn.url, fn.name), fn.signature);
        head.append(sig, copyButton(fn.name + fn.signature, 'Copy signature for ' + fn.name));
        item.append(head);
        if (fn.docs) item.append(element('div', 'ref-description', fn.docs));
        root.append(item);
    }
}

function guideEntries() {
    const topics = [...document.querySelectorAll('#markdownContent table a[href^="#"]')].map(a => ({
        name: a.textContent, kind: 'Guide', detail: a.closest('tr').cells[0].textContent,
        url: decodeURIComponent(a.hash.slice(1))
    }));
    const pages = navData.sections.filter(s => s.tab === 'reference').flatMap(s =>
        s.items.map(i => ({name: i.label, kind: 'Guide', detail: s.title, url: i.path})));
    const paths = new Set(pages.map(page => page.url));
    return [...pages, ...topics.filter(topic => !paths.has(topic.url))];
}

async function searchEntries(scope) {
    if (scope === cliPath) return catalog(cliPath);
    if (scope === specPath) return catalog(specPath);
    const modules = await catalog(apiPath);
    const entries = modules.flatMap(m => [m, ...m.members, ...m.symbols]);
    if (scope === apiPath) return entries;
    const [rules, commands] = await Promise.all([catalog(specPath), catalog(cliPath)]);
    return [...guideEntries(), ...rules, ...commands, ...entries];
}

function lookup(path) {
    const panel = element('div', 'ref-lookup');
    const form = element('form', 'ref-query');
    form.setAttribute('role', 'search');
    const input = element('input');
    input.type = 'search';
    input.autocomplete = 'off';
    input.placeholder = ({
        [apiPath]: 'Find a module or symbol, e.g. str_parse_f64',
        [cliPath]: 'Find a command, flag or environment variable',
        [specPath]: 'Find a rule, e.g. operator precedence'
    })[path] || 'Find a rule, command or library symbol';
    input.setAttribute('aria-label', input.placeholder);
    const results = element('div', 'ref-matches');
    const status = element('div', 'ref-status');
    status.setAttribute('role', 'status');
    const scope = element('select');
    scope.setAttribute('aria-label', 'Search within');
    scope.add(new Option('All reference', ''));
    for (const [label, value] of [['Language', 'Guide Rule'], ['Library', 'Module Function Symbol'], ['Commands', 'CLI']]) {
        scope.add(new Option(label, value));
    }
    form.append(input);
    if (path === indexPath) form.append(scope);
    panel.append(form, status, results);
    let generation = 0;
    async function update() {
        const serial = ++generation;
        const query = input.value.trim().toLowerCase();
        results.replaceChildren();
        status.textContent = '';
        if (!query && !scope.value) return;
        let entries;
        try {
            entries = await searchEntries(path);
        } catch {
            if (serial === generation) status.textContent = 'Search could not load. Try again or browse below.';
            return;
        }
        if (serial !== generation) return;
        const words = query.split(/\s+/);
        const matches = [];
        for (const entry of entries) {
            if (scope.value && !scope.value.split(' ').includes(entry.kind)) continue;
            const name = entry.name.toLowerCase();
            const qualified = entry.kind === 'Function' ? entry.detail + '.' + name : '';
            const haystack = [name, qualified, entry.detail, entry.docs, entry.signature, entry.file].join(' ').toLowerCase();
            if (!words.every(w => haystack.includes(w))) continue;
            const score = name === query || qualified.toLowerCase() === query || name === 'std.' + query ? 0 :
                name.startsWith(query) ? 1 : name.includes(query) ? 2 : 3;
            matches.push({entry, score});
        }
        matches.sort((a, b) => a.score - b.score);
        status.textContent = matches.length ? matches.length + (matches.length === 1 ? ' match' : ' matches') :
            'No matches. Try a shorter name or a different category.';
        let shown = 0;
        const more = element('button', 'ref-more', 'Show more');
        more.type = 'button';
        function showPage() {
            more.remove();
            for (const {entry} of matches.slice(shown, shown + 12)) {
                const a = link(entry.url, '', 'ref-result');
                const text = element('span');
                text.append(element('strong', '', entry.name), element('small', '',
                    entry.signature ? entry.detail + '  ' + entry.signature : entry.detail));
                a.append(text, element('span', 'ref-kind', entry.kind));
                results.appendChild(a);
                shown++;
            }
            if (shown < matches.length) results.append(more);
        }
        more.onclick = showPage;
        showPage();
    }
    input.oninput = scope.onchange = update;
    form.onsubmit = async e => {
        e.preventDefault();
        if (!results.childElementCount) await update();
        if (panel.isConnected) results.querySelector('a')?.click();
    };
    panel.onkeydown = e => {
        if (e.key === 'Escape') {
            input.value = scope.value = '';
            update();
            input.focus();
        } else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
            if (e.target === scope) return;
            const links = [input, ...results.querySelectorAll('a')];
            const i = links.indexOf(e.target);
            if (i < 0) return;
            e.preventDefault();
            links[i + (e.key === 'ArrowDown' ? 1 : -1)]?.focus();
        }
    };
    return panel;
}

export async function renderReference(root, path, anchor) {
    if (path === apiPath) apiView(root, await catalog(apiPath), anchor);
    if (path === cliPath) {
        assignHeadingIds(root);
        for (const entry of commandEntries(root)) {
            if (!entry.id) continue;
            const row = root.querySelector('#' + CSS.escape(entry.id));
            const permalink = link(entry.url, '#', 'ref-permalink');
            permalink.setAttribute('aria-label', 'Link to ' + entry.name);
            row.cells[0].append(permalink);
            row.closest('table').classList.add('ref-commands');
            row.cells[1]?.append(copyButton(entry.name, 'Copy ' + entry.name));
            if (anchor === entry.id) row.classList.add('ref-target');
        }
    }
    if ([indexPath, apiPath, cliPath, specPath].includes(path)) {
        root.querySelector('h1').after(lookup(path));
    }
}

export function libraryModules() {
    return catalog(apiPath);
}
