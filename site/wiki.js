/* Flow Wiki: client-side documentation shell */

let navData = null;
let searchIndex = [];
let versionsData = null;
let currentPath = null;
let documentRequest = 0;
let activeTab = 'start';
let flatNav = [];
const sectionState = new Map();
let selectedVersion = null;
let searchFilter = 'all';
let pagefindApi = null;
let searchRenderToken = 0;
let searchFocusIndex = -1;

const VERSION_STORAGE_KEY = 'flow-wiki-version';
const THEME_STORAGE_KEY = 'flow-wiki-theme';

const SEARCH_CATEGORIES = [
    { id: 'all', label: 'All' },
    { id: 'guide', label: 'Guides' },
    { id: 'reference', label: 'Reference' },
    { id: 'tutorial', label: 'Tutorials' },
    { id: 'proof', label: 'Proofs' },
    { id: 'tooling', label: 'Tooling' },
];

marked.setOptions({
    gfm: true,
    breaks: false,
    langPrefix: 'language-',
});

function getPreferredTheme() {
    try {
        const stored = localStorage.getItem(THEME_STORAGE_KEY);
        if (stored === 'light' || stored === 'dark') return stored;
    } catch (_) { /* ignore */ }
    return 'dark';
}

function applyTheme(theme) {
    const next = theme === 'light' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    try {
        localStorage.setItem(THEME_STORAGE_KEY, next);
    } catch (_) { /* ignore */ }
    const btn = document.getElementById('themeToggle');
    if (btn) {
        btn.setAttribute('aria-pressed', next === 'light' ? 'true' : 'false');
        btn.title = next === 'light' ? 'Switch to dark theme' : 'Switch to light theme';
    }
}

function toggleTheme() {
    applyTheme(getPreferredTheme() === 'light' ? 'dark' : 'light');
}

function initTheme() {
    applyTheme(getPreferredTheme());
    document.getElementById('themeToggle')?.addEventListener('click', toggleTheme);
}

async function tryInitPagefind() {
    try {
        const base = new URL('.', window.location.href);
        const mod = await import(new URL('pagefind/pagefind.js', base).href);
        await mod.options({ bundlePath: new URL('pagefind/', base).href });
        mod.init();
        pagefindApi = mod;
        return true;
    } catch (_) {
        pagefindApi = null;
        return false;
    }
}

async function init() {
    initTheme();
    // Only the menu blocks the first paint. The version list, the status
    // badges and both search indexes arrive afterwards: search-index.json is
    // about 5 MB and is fetched the first time search opens.
    const navRes = await fetch('wiki-nav.json', { cache: 'no-cache' });
    navData = await navRes.json();
    buildFlatNav();
    renderTabs();
    renderSidebar();
    bindEvents();
    routeFromHash();

    fetch('versions.json', { cache: 'no-cache' })
        .then((res) => res.json())
        .then((data) => { versionsData = data; renderVersionPicker(); })
        .catch(() => { /* the picker stays empty */ });
    fetch('page-status.json', { cache: 'no-cache' })
        .then((res) => (res.ok ? res.json() : {}))
        .then((data) => { pageStatus = data; refreshStatusBadges(); })
        .catch(() => { /* no badges */ });
    tryInitPagefind();
}

// Scripts and stylesheets a page may need, loaded once on first use.
const lazyAssets = new Map();

function loadScript(src) {
    if (!lazyAssets.has(src)) {
        lazyAssets.set(src, new Promise((resolve, reject) => {
            const el = document.createElement('script');
            el.src = src;
            el.onload = resolve;
            el.onerror = () => reject(new Error(`could not load ${src}`));
            document.head.appendChild(el);
        }));
    }
    return lazyAssets.get(src);
}

function loadStyle(href) {
    if (lazyAssets.has(href)) return;
    lazyAssets.set(href, true);
    const el = document.createElement('link');
    el.rel = 'stylesheet';
    el.href = href;
    document.head.appendChild(el);
}

async function ensureRunner() {
    await loadScript('flow-editor.js');
    await loadScript('flow-compile.js');
    await loadScript('tutorial-runner.js');
}

let searchIndexLoading = null;

function ensureSearchIndex() {
    if (!searchIndexLoading) {
        searchIndexLoading = fetch('search-index.json', { cache: 'no-cache' })
            .then((res) => res.json())
            .then((data) => { searchIndex = data; })
            .catch(() => { searchIndexLoading = null; });
    }
    return searchIndexLoading;
}

// Page text, kept for the session. The sidebar asks for a page when the
// pointer reaches its link, so the click usually finds the text waiting.
const pageTexts = new Map();

function fetchPageText(path) {
    if (!pageTexts.has(path)) {
        const pending = fetch(path, { cache: 'no-cache' }).then(async (response) => {
            if (!response.ok) throw new Error(`Not found (${response.status})`);
            return response.text();
        });
        pending.catch(() => pageTexts.delete(path));
        pageTexts.set(path, pending);
    }
    return pageTexts.get(path);
}

function versionSlug(id) {
    return id.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
}

function getSelectedVersion() {
    if (!versionsData) return null;
    return versionsData.versions.find((v) => v.id === selectedVersion)
        || versionsData.versions.find((v) => v.latest)
        || versionsData.versions[0];
}

function renderVersionPicker() {
    const button = document.getElementById('versionButton');
    const list = document.getElementById('versionList');
    if (!button || !list || !versionsData) return;

    const fromUrl = new URLSearchParams(window.location.search).get('v');
    const stored = localStorage.getItem(VERSION_STORAGE_KEY);
    selectedVersion = fromUrl || stored || versionsData.current;
    if (!versionsData.versions.some((v) => v.id === selectedVersion)) {
        selectedVersion = versionsData.current;
    }

    list.innerHTML = '';
    for (const v of versionsData.versions) {
        const li = document.createElement('li');
        li.setAttribute('role', 'option');
        li.tabIndex = -1;
        li.dataset.version = v.id;
        // Only the latest version has full docs here. The others open their
        // release notes, and the row says so.
        const note = v.latest ? 'current docs' : 'release notes';
        li.innerHTML = `<span class="version-row-label">${escapeHtml(v.label)}</span>`
            + `<span class="version-row-date">${escapeHtml(v.date || '')}</span>`
            + `<span class="version-row-note${v.latest ? ' is-latest' : ''}">${note}</span>`;
        li.addEventListener('click', () => { setVersion(v.id); closeVersionMenu(true); });
        list.appendChild(li);
    }
    button.hidden = false;
    syncVersionPicker();
    updateVersionBanner();
}

function syncVersionPicker() {
    const current = getSelectedVersion();
    if (!current) return;
    document.getElementById('versionCurrent').textContent = current.label;
    const chip = document.getElementById('versionChip');
    chip.hidden = !current.latest;
    chip.textContent = current.latest ? 'docs' : '';
    document.querySelectorAll('#versionList [role="option"]').forEach((li) => {
        li.setAttribute('aria-selected', li.dataset.version === current.id ? 'true' : 'false');
    });
}

function versionMenuOpen() {
    return !document.getElementById('versionMenu').hidden;
}

function openVersionMenu() {
    document.getElementById('versionMenu').hidden = false;
    document.getElementById('versionButton').setAttribute('aria-expanded', 'true');
    const selected = document.querySelector('#versionList [aria-selected="true"]')
        || document.querySelector('#versionList [role="option"]');
    selected?.focus();
}

function closeVersionMenu(returnFocus) {
    const menu = document.getElementById('versionMenu');
    if (menu.hidden) return;
    menu.hidden = true;
    const button = document.getElementById('versionButton');
    button.setAttribute('aria-expanded', 'false');
    if (returnFocus) button.focus();
}

function bindVersionPicker() {
    const button = document.getElementById('versionButton');
    const picker = document.getElementById('versionPicker');
    const list = document.getElementById('versionList');
    if (!button || !picker || !list) return;

    button.addEventListener('click', () => {
        if (versionMenuOpen()) closeVersionMenu(false);
        else openVersionMenu();
    });
    button.addEventListener('keydown', (e) => {
        if (e.key === 'ArrowDown' && !versionMenuOpen()) {
            e.preventDefault();
            openVersionMenu();
        }
    });
    list.addEventListener('keydown', (e) => {
        const options = [...list.querySelectorAll('[role="option"]')];
        const at = options.indexOf(document.activeElement);
        if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
            e.preventDefault();
            const step = e.key === 'ArrowDown' ? 1 : -1;
            options[(at + step + options.length) % options.length]?.focus();
        } else if (e.key === 'Home' || e.key === 'End') {
            e.preventDefault();
            options[e.key === 'Home' ? 0 : options.length - 1]?.focus();
        } else if ((e.key === 'Enter' || e.key === ' ') && at >= 0) {
            e.preventDefault();
            setVersion(options[at].dataset.version);
            closeVersionMenu(true);
        }
    });
    picker.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && versionMenuOpen()) {
            e.stopPropagation();
            closeVersionMenu(true);
        }
    });
    document.addEventListener('pointerdown', (e) => {
        if (!picker.contains(e.target)) closeVersionMenu(false);
    });
    picker.querySelectorAll('[data-version-link]').forEach((a) => {
        a.addEventListener('click', (e) => {
            if (!plainClick(e)) return;
            e.preventDefault();
            closeVersionMenu(false);
            loadDoc(a.dataset.versionLink);
        });
    });
}

function updateVersionBanner() {
    const banner = document.getElementById('versionBanner');
    if (!banner || !versionsData) return;

    const current = getSelectedVersion();
    const latest = versionsData.versions.find((v) => v.latest);

    if (!current || current.latest) {
        banner.hidden = true;
        banner.innerHTML = '';
        return;
    }

    banner.hidden = false;
    const slug = versionSlug(current.id);
    banner.innerHTML = `
        <span>Viewing <strong>${current.label}</strong> release notes context.
        Full docs archive not published yet. Content reflects <strong>${latest?.label || 'latest'}</strong>.</span>
        <button type="button" class="banner-action" data-goto-changelog="${slug}">Release notes →</button>
        <button type="button" class="banner-action" data-reset-version>Back to latest</button>
    `;

    banner.querySelector('[data-goto-changelog]')?.addEventListener('click', () => {
        loadDoc(`project/CHANGELOG.md#v-${slug}`);
    });
    banner.querySelector('[data-reset-version]')?.addEventListener('click', () => {
        setVersion(versionsData.current);
    });
}

function setVersion(versionId) {
    selectedVersion = versionId;
    localStorage.setItem(VERSION_STORAGE_KEY, versionId);
    syncVersionPicker();

    const url = new URL(window.location.href);
    if (versionId === versionsData.current) {
        url.searchParams.delete('v');
    } else {
        url.searchParams.set('v', versionId);
    }
    history.replaceState(null, '', url.pathname + url.search + url.hash);
    updateVersionBanner();
}

function buildFlatNav() {
    flatNav = [];
    const seen = new Set();
    for (const section of navData.sections) {
        for (const item of section.items) {
            if (item.external || seen.has(item.path) || section.tab !== tabForPath(item.path)) continue;
            seen.add(item.path);
            flatNav.push(item);
        }
    }
}

function renderTabs() {
    const bar = document.getElementById('tabBar');
    bar.innerHTML = '';
    for (const tab of navData.tabs) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'tab-btn' + (tab.id === activeTab ? ' active' : '');
        btn.textContent = tab.label;
        btn.dataset.tab = tab.id;
        if (tab.id === activeTab) btn.setAttribute('aria-current', 'page');
        btn.addEventListener('click', () => setTab(tab.id));
        bar.appendChild(btn);
    }
}

function setTab(tabId) {
    activeTab = tabId;
    renderTabs();
    const landing = navData.sections
        .filter((section) => section.tab === tabId)
        .flatMap((section) => section.items || [])
        .find((item) => !item.external);
    if (landing) {
        loadDoc(landing.path);
        closeMobileSidebar();
    } else {
        renderSidebar();
    }
}

function tabForPath(path) {
    if (!navData || !navData.sections) return 'start';
    let startHit = null;
    for (const section of navData.sections) {
        if (!section.items.some((item) => item.path === path)) continue;
        // Prefer the topical tab when a path is also listed under Start shortcuts.
        if (section.tab === 'start') {
            startHit = 'start';
            continue;
        }
        return section.tab;
    }
    return startHit || activeTab || 'start';
}

function syncTabToPath(path) {
    const next = tabForPath(path);
    if (next !== activeTab) {
        activeTab = next;
        renderTabs();
    }
}

function plainClick(event) {
    return !event.ctrlKey && !event.metaKey && !event.shiftKey && !event.altKey;
}

function docHash(path) {
    return '#' + encodeURIComponent(path);
}

function renderSidebar() {
    const nav = document.getElementById('sidebarNav');
    nav.innerHTML = '';
    const query = document.getElementById('pageFilter').value.trim().toLowerCase();

    for (const section of navData.sections) {
        if (!query && section.tab !== activeTab) continue;
        const items = query ? section.items.filter(item => {
            const text = [section.title, item.label, item.path].join(' ').toLowerCase();
            return query.split(/\s+/).every(word => text.includes(word));
        }) : section.items;
        if (!items.length) continue;

        const wrap = document.createElement('div');
        const active = items.some(item => item.path === currentPath);
        const collapsed = !query && !active && (sectionState.get(section) ?? section.collapsed);
        wrap.className = 'sidebar-section' + (collapsed ? ' collapsed' : '');

        const header = document.createElement('button');
        header.type = 'button';
        header.className = 'sidebar-section-header';
        header.innerHTML = `<span>${section.title}</span><span class="chevron">▼</span>`;
        header.setAttribute('aria-expanded', String(!collapsed));
        header.addEventListener('click', () => {
            const closed = wrap.classList.toggle('collapsed');
            header.setAttribute('aria-expanded', String(!closed));
            if (!query) sectionState.set(section, closed);
        });
        wrap.appendChild(header);

        const ul = document.createElement('ul');
        ul.className = 'sidebar-items';

        for (const item of items) {
            const li = document.createElement('li');
            const a = document.createElement('a');
            const label = document.createElement('span');
            label.textContent = item.label;
            a.appendChild(label);

            if (item.badge) {
                const badge = document.createElement('span');
                badge.className = 'item-badge';
                badge.textContent = item.badge;
                a.appendChild(badge);
            }

            if (item.external) {
                a.href = item.path;
            } else {
                a.href = docHash(item.path);
                if (item.path === currentPath) {
                    a.classList.add('active');
                    a.setAttribute('aria-current', 'page');
                }
                a.addEventListener('click', (e) => {
                    if (!plainClick(e)) return;
                    e.preventDefault();
                    loadDoc(item.path);
                    closeMobileSidebar();
                });
                if (!item.path.endsWith('.html')) {
                    a.addEventListener('pointerenter', () => { fetchPageText(item.path).catch(() => {}); }, { passive: true });
                }
            }
            li.appendChild(a);
            ul.appendChild(li);
        }

        wrap.appendChild(ul);
        nav.appendChild(wrap);
    }
    if (!nav.childElementCount) nav.textContent = 'No matching pages.';
    const selected = nav.querySelector('a.active');
    if (!query && selected) selected.scrollIntoView({ block: 'nearest' });
}

// Where a page sits in the menu: its tab, section and label. A page the Start
// tab repeats as a shortcut reports its topical home, as tabForPath does.
function navPlace(path) {
    if (!navData || !navData.sections) return null;
    let startHit = null;
    for (const section of navData.sections) {
        const item = section.items.find((it) => it.path === path);
        if (!item) continue;
        const tab = navData.tabs.find((t) => t.id === section.tab);
        const place = { tab, section, item };
        if (section.tab !== 'start') return place;
        startHit = startHit || place;
    }
    return startHit;
}

function setBreadcrumb(path) {
    const el = document.getElementById('breadcrumb');
    const crumbs = [`<a href="#" data-crumb="home">Docs</a>`];
    const place = navPlace(path);

    if (place && place.tab) {
        crumbs.push(`<span class="sep">/</span><a href="#" data-crumb="tab">${escapeHtml(place.tab.label)}</a>`);
        if (place.section.title !== place.tab.label) {
            crumbs.push(`<span class="sep">/</span><span>${escapeHtml(place.section.title)}</span>`);
        }
        crumbs.push(`<span class="sep">/</span><span>${escapeHtml(place.item.label)}</span>`);
    } else {
        // A page outside the menu (a proof, an unlisted page): show its path.
        const parts = path.split('/');
        for (let i = 0; i < parts.length - 1; i++) {
            crumbs.push(`<span class="sep">/</span><span>${escapeHtml(parts[i].replace(/-/g, ' '))}</span>`);
        }
        const file = parts[parts.length - 1].replace(/\.(md|ebnf)$/, '');
        crumbs.push(`<span class="sep">/</span><span>${escapeHtml(file)}</span>`);
    }

    el.innerHTML = crumbs.join(' ');
    el.querySelector('[data-crumb="home"]')?.addEventListener('click', (e) => {
        e.preventDefault();
        loadDoc(navData.default || 'wiki-home.md');
    });
    el.querySelector('[data-crumb="tab"]')?.addEventListener('click', (e) => {
        e.preventDefault();
        const first = navData.sections
            .filter((section) => section.tab === place.tab.id)
            .flatMap((section) => section.items)
            .find((item) => !item.external);
        if (first) loadDoc(first.path);
    });
}

function renderPager(path) {
    const pager = document.getElementById('docPager');
    const idx = flatNav.findIndex((n) => n.path === path);
    if (idx < 0) {
        pager.hidden = true;
        return;
    }

    pager.hidden = false;
    pager.innerHTML = '';

    if (idx > 0) {
        const prev = flatNav[idx - 1];
        pager.appendChild(makePagerLink(prev, 'prev'));
    }
    if (idx < flatNav.length - 1) {
        const next = flatNav[idx + 1];
        pager.appendChild(makePagerLink(next, 'next'));
    }
}

function makePagerLink(item, dir) {
    const a = document.createElement('a');
    a.className = `pager-link ${dir}`;
    a.href = docHash(item.path);
    a.innerHTML = `<span class="pager-label">${dir === 'prev' ? 'Previous' : 'Next'}</span><span class="pager-title">${item.label}</span>`;
    a.addEventListener('click', (e) => {
        if (!plainClick(e)) return;
        e.preventDefault();
        loadDoc(item.path);
    });
    return a;
}

/** GitHub/GFM-style heading id (matches LANGUAGE_SPEC.md TOC anchors).
 *
 * GitHub does not collapse runs of dashes, so neither can this. A heading like
 * `10. Domain / DSL Surfaces` loses the slash and keeps the two spaces around
 * it, giving `10-domain--dsl-surfaces`. Collapsing to a single dash here made
 * 11 anchors that resolve on GitHub dead on the published wiki, including
 * every link into the spec's Domain / DSL Surfaces section. */
function headingSlug(text) {
    return String(text || '')
        .trim()
        .toLowerCase()
        .replace(/[^\w\s-]/g, '')
        .replace(/\s/g, '-')
        .replace(/^-|-$/g, '');
}

function assignHeadingIds(container) {
    const used = new Set(
        [...container.querySelectorAll('[id]')].map((el) => el.id).filter(Boolean)
    );
    container.querySelectorAll('h2, h3').forEach((h, i) => {
        if (h.id) {
            used.add(h.id);
            return;
        }
        let id = headingSlug(h.textContent) || `heading-${i}`;
        if (used.has(id)) {
            let n = 1;
            while (used.has(`${id}-${n}`)) n += 1;
            id = `${id}-${n}`;
        }
        used.add(id);
        h.id = id;
    });
}

let tocObserver = null;

function buildPageToc(container) {
    const tocCol = document.getElementById('tocColumn');
    const tocNav = document.getElementById('pageToc');
    assignHeadingIds(container);
    const headings = [...container.querySelectorAll('h2, h3, [data-toc-label]')].filter(h => !h.closest('[hidden]'));

    tocObserver?.disconnect();
    tocObserver = null;

    if (headings.length < 2) {
        tocCol.hidden = true;
        return;
    }

    tocCol.hidden = false;
    const outline = document.getElementById('pageOutline');
    outline.hidden = false;
    outline.open = false;
    const mobileLinks = outline.querySelector('nav');
    mobileLinks.replaceChildren();
    tocNav.innerHTML = '';

    const links = new Map();
    headings.forEach((h) => {
        const li = document.createElement('li');
        if (h.tagName === 'H3' || h.dataset.tocLabel) li.className = 'toc-h3';
        const a = document.createElement('a');
        a.href = docHash(currentPath + "#" + h.id);
        a.textContent = h.dataset.tocLabel || h.textContent;
        const mobile = a.cloneNode(true);
        mobile.className = li.className;
        mobileLinks.appendChild(mobile);
        for (const link of [a, mobile]) link.addEventListener('click', (e) => {
            if (!plainClick(e)) return;
            e.preventDefault();
            outline.open = false;
            if (location.hash !== a.hash) history.pushState(null, '', a.hash);
            h.scrollIntoView({ behavior: 'smooth', block: 'start' });
        });
        li.appendChild(a);
        tocNav.appendChild(li);
        links.set(h.id, a);
    });

    spyOnHeadings(headings, links, tocCol);
}

/** Highlights the TOC entry for the heading nearest the top of the viewport. */
function spyOnHeadings(headings, links, tocCol) {
    const visible = new Set();

    const setActive = () => {
        let id = null;
        if (visible.size) {
            id = headings.find((h) => visible.has(h.id))?.id || null;
        } else {
            // Nothing intersecting (long section): fall back to the last heading passed.
            const top = window.scrollY + parseFloat(getComputedStyle(document.documentElement).scrollPaddingTop || '0') + 4;
            for (const h of headings) {
                if (h.getBoundingClientRect().top + window.scrollY <= top) id = h.id;
            }
        }
        for (const [key, a] of links) a.classList.toggle('active', key === id);

        const active = id && links.get(id);
        if (active && tocCol.scrollHeight > tocCol.clientHeight) {
            const box = active.getBoundingClientRect();
            const col = tocCol.getBoundingClientRect();
            if (box.top < col.top || box.bottom > col.bottom) {
                active.scrollIntoView({ block: 'nearest' });
            }
        }
    };

    tocObserver = new IntersectionObserver((entries) => {
        for (const entry of entries) {
            if (entry.isIntersecting) visible.add(entry.target.id);
            else visible.delete(entry.target.id);
        }
        setActive();
    }, { rootMargin: '-15% 0px -70% 0px', threshold: 0 });

    headings.forEach((h) => tocObserver.observe(h));
    setActive();
}

function updateReadProgress() {
    const bar = document.getElementById('readProgress');
    if (!bar) return;
    const max = document.documentElement.scrollHeight - window.innerHeight;
    const ratio = max > 20 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0;
    bar.style.transform = `scaleX(${ratio})`;
}

// KaTeX is 300 KB and most pages have no math, so it loads when a page
// contains a dollar sign. The math appears a moment after the text.
function renderMath(el) {
    if (!el.textContent.includes('$')) return;
    loadStyle('vendor/katex.min.css');
    loadScript('vendor/katex.min.js')
        .then(() => loadScript('vendor/auto-render.min.js'))
        .then(() => {
            if (!el.isConnected) return;
            renderMathInElement(el, {
                delimiters: [
                    { left: '$$', right: '$$', display: true },
                    { left: '$', right: '$', display: false },
                ],
                throwOnError: false,
            });
        })
        .catch(() => { /* the page stays readable with raw TeX */ });
}

function highlightCode(el) {
    el.querySelectorAll('pre code').forEach((block) => {
        if (block.className.includes('language-')) {
            hljs.highlightElement(block);
        } else {
            block.classList.add('language-flow');
            hljs.highlightElement(block);
        }
    });
}

// Directories that exist in the repository but not on the docs site. A link
// into one of these is a link to source code, so send it to GitHub rather
// than to a site path that will 404.
const REPO_SOURCE_DIRS = [
    'examples/', 'lib/', 'src/', 'runtime/', 'compiler/', 'tests/',
    'benchmarks/', 'scripts/', 'apps/', 'registry/', 'packaging/',
    'third_party/',
];
// Deliberately absent: demos/ and wasm/, which exist BOTH in the repository
// and as directories on this site (docs/demos, site/wasm). Sending those to
// GitHub would break the galleries.
const REPO_BLOB_BASE = 'https://github.com/flooooooooooow/flow/blob/main/';

function repoSourceUrl(path) {
    const clean = String(path || '').replace(/^\.\//, '').split('#')[0];
    if (!REPO_SOURCE_DIRS.some((d) => clean.startsWith(d))) return null;
    // A .md under one of these is still documentation the site may carry, but
    // everything else (.flow, .c, .py, .sh, .h, directories) is source.
    if (/\.md$/.test(clean)) return null;
    const frag = String(path).includes('#') ? `#${String(path).split('#').slice(1).join('#')}` : '';
    return `${REPO_BLOB_BASE}${clean}${frag}`;
}

// Pages whose Flow blocks become Run buttons. A block only becomes one if it
// has a `main`, so a fragment stays a plain listing either way.
const RUNNABLE_PAGE_PREFIXES = ['tutorials/', 'examples/'];

function isRunnablePage(path) {
    return RUNNABLE_PAGE_PREFIXES.some((p) => String(path || '').startsWith(p));
}

function wireInternalLinks(container, basePath) {
    container.querySelectorAll('a[href]').forEach((a) => {
        const href = a.getAttribute('href');
        if (!href || href.startsWith('http') || href.startsWith('mailto:')) return;
        if (href.startsWith('#')) {
            const id = href.slice(1);
            if (id && container.querySelector('#' + CSS.escape(id))) {
                a.href = docHash(basePath + href);
            }
            return;
        }
        const resolved = comparisonRoute(resolveRelative(basePath, href));
        const sourceUrl = repoSourceUrl(resolved);
        if (sourceUrl) {
            a.setAttribute('href', sourceUrl);
            a.setAttribute('target', '_blank');
            a.setAttribute('rel', 'noopener');
            a.classList.add('repo-source-link');
            return;
        }
        a.setAttribute('href', `#${encodeURIComponent(resolved)}`);
        const docPath = resolved.split('#')[0];
        if (/\.(md|proof\.md|ebnf)$/.test(docPath)) {
            a.addEventListener('click', (e) => {
                if (!plainClick(e)) return;
                e.preventDefault();
                loadDoc(resolved);
            });
        }
    });
}

function rewriteMediaUrls(container, basePath) {
    container.querySelectorAll('img[src]').forEach((img) => {
        const src = img.getAttribute('src');
        if (!src || /^(https?:|data:|\/\/)/i.test(src)) return;
        img.setAttribute('src', resolveMediaUrl(basePath, src));
    });
}

// An image path is relative to the page that names it, as in any Markdown
// file: demos/overview.md writes games/tetris.gif for demos/games/tetris.gif.
// resolveRelative reads a nested path as a wiki-root path, which suits
// catalog links and broke every such image.
function resolveMediaUrl(basePath, src) {
    if (src.startsWith('/')) return src.replace(/^\//, '');
    const parts = String(basePath || '').split('/');
    parts.pop();
    for (const part of src.split('/')) {
        if (part === '..') parts.pop();
        else if (part && part !== '.') parts.push(part);
    }
    return parts.join('/');
}

function looksLikeHtmlDocument(text) {
    const head = String(text || '').slice(0, 240).trim().toLowerCase();
    return head.startsWith('<!doctype html') || head.startsWith('<html');
}

// Keep the published study URLs usable alongside the comparison index.
function comparisonRoute(path) {
    return path.replace(/^comparisons\/(blood|mojo)\.md(?:#(.+))?$/, (_, study, section) =>
        'comparison.md#' + study + (section ? '-' + section : ''));
}

function comparisonView(content, anchor) {
    assignHeadingIds(content);
    const menu = content.querySelector('.comparison-menu');
    const links = [...menu.querySelectorAll('a')];
    const ids = links.map(a => decodeURIComponent(a.hash.slice(1)).split('#')[1] || '');
    const groups = new Map();
    let group;
    for (const node of [...content.children]) {
        if (!(menu.compareDocumentPosition(node) & Node.DOCUMENT_POSITION_FOLLOWING)) continue;
        const boundary = node.tagName === 'H2' && ids.includes(node.id);
        if (!group || boundary) {
            group = document.createElement('section');
            groups.set(boundary ? node.id : '', group);
            node.before(group);
        }
        group.appendChild(node);
    }
    const target = document.getElementById(anchor);
    const selected = [...groups].find(([id, block]) =>
        (target && block.contains(target)) || (id && anchor.startsWith(id + '-')))?.[0] || '';
    for (const [id, block] of groups) block.hidden = id !== selected;
    groups.get('')?.querySelector('table')?.classList.add('language-guide');
    const active = links[ids.indexOf(selected)];
    active.setAttribute('aria-current', 'page');
    menu.scrollLeft = active.offsetLeft - (menu.clientWidth - active.offsetWidth) / 2;
    return selected;
}

function insertStudy(content, study, source) {
    const article = document.createElement('section');
    const file = 'comparisons/' + study + '.md';
    article.innerHTML = marked.parse(source);
    article.querySelector('h1')?.remove();
    rewriteMediaUrls(article, file);
    wireInternalLinks(article, file);
    assignHeadingIds(article);
    for (const h of article.querySelectorAll('h2,h3')) h.id = study + '-' + h.id;
    const index = document.createElement('nav');
    index.className = 'study-index';
    index.setAttribute('aria-label', 'Study sections');
    const headings = [...article.querySelectorAll('h2')];
    const shortcuts = study === 'blood' ? {
        'paired-runs-on-x86-64': 'Paired results',
        'where-the-lines-went': 'Feature comparison',
        'metaprogramming': 'Code examples',
        'when-blood-is-the-better-choice': 'When to use Blood',
    } : {
        'cpu-results': 'CPU results',
        'one-equation-two-programs': 'Code examples',
        'choosing-a-language': 'Choosing a language',
        'measurement-record': 'Method',
    };
    const jump = document.createElement('select');
    jump.setAttribute('aria-label', 'Jump to a study section');
    jump.add(new Option('All sections', ''));
    for (const h of headings) jump.add(new Option(h.textContent, h.id));
    function visit(id) {
        if (!id) return;
        const hash = docHash('comparison.md#' + id);
        if (location.hash !== hash) history.pushState(null, '', hash);
        document.getElementById(id).scrollIntoView({behavior: 'instant'});
    }
    jump.addEventListener('change', () => { visit(jump.value); jump.selectedIndex = 0; });
    if (headings.length > 5) index.appendChild(jump);
    for (const [slug, label] of Object.entries(shortcuts)) {
        const id = study + '-' + slug;
        if (!article.querySelector('#' + id)) continue;
        const link = document.createElement('a');
        link.href = docHash('comparison.md#' + id);
        link.textContent = label;
        link.addEventListener('click', event => {
            if (!plainClick(event)) return;
            event.preventDefault();
            visit(id);
        });
        index.appendChild(link);
    }
    article.prepend(index);
    const heading = content.querySelector('#' + study);
    heading.textContent = 'Flow vs ' + heading.textContent;
    if (study === 'blood') heading.nextElementSibling?.remove();
    heading.after(article);
}

// Draw one workload at a time. The table remains the source of values and units.
function workloadChart(table, unit) {
    const original = table.previousElementSibling;
    const image = original?.querySelector('img[src*="assets/comparisons/"]');
    if (image) {
        const details = document.createElement('details');
        const summary = document.createElement('summary');
        summary.textContent = 'Original chart for all workloads';
        details.appendChild(summary);
        details.appendChild(original);
        table.after(details);
    }
    const labels = [...table.tHead.rows[0].cells].slice(1).map(c => c.textContent.replace(/,? seconds$/, ''));
    const rows = [...table.tBodies[0].rows];
    const panel = document.createElement('div');
    panel.className = 'workload-chart';
    const select = document.createElement('select');
    select.setAttribute('aria-label', labels[0].includes('clang') ? 'Build workload' : 'Runtime workload');
    rows.forEach((row, i) => select.add(new Option(row.cells[0].textContent, i)));
    const bars = document.createElement('div');
    bars.setAttribute('aria-live', 'polite');
    const python = document.createElement('input');
    python.type = 'checkbox';
    python.checked = true;
    function draw() {
        const cells = [...rows[select.selectedIndex].cells].slice(1);
        if (!python.checked) cells.pop();
        const values = cells.map(cell => Number(cell.textContent.replaceAll(',', '')));
        const max = Math.max(...values);
        bars.replaceChildren();
        cells.forEach((cell, i) => {
            const line = document.createElement('div');
            line.className = 'workload-line';
            const name = document.createElement('span');
            name.textContent = labels[i];
            const bar = document.createElement('span');
            bar.className = 'workload-bar';
            if (labels[i].startsWith('Flow')) bar.classList.add('flow-series');
            bar.style.width = (100 * values[i] / max) + '%';
            const value = document.createElement('span');
            value.textContent = cell.textContent + ' ' + unit;
            line.append(name, bar, value);
            bars.appendChild(line);
        });
    }
    select.addEventListener('change', draw);
    panel.append(select, ' Lower is faster.');
    if (labels.at(-1) === 'CPython') {
        const toggle = document.createElement('label');
        toggle.append(python, 'Include CPython');
        python.addEventListener('change', draw);
        panel.append(toggle);
    }
    panel.append(bars);
    table.before(panel);
    draw();
}

function showMeasurements(content) {
    for (const table of content.querySelectorAll('table')) {
        if (table.closest('[hidden]') || !table.tHead) continue;
        const column = table.tHead.rows[0].cells[1]?.textContent;
        if (column === 'Flow seconds' || column === 'Flow transpile + clang, seconds') workloadChart(table, 's');
        if (table.tHead.rows[0].cells[0].textContent === 'Float64 workload') workloadChart(table, 'µs');
        if (column?.startsWith('Through C (')) {
            for (const cell of table.querySelectorAll('td:not(:first-child)')) {
                if (/faster$/.test(cell.textContent)) cell.classList.add('result-faster');
                if (/slower$/.test(cell.textContent)) cell.classList.add('result-slower');
            }
        }
    }
}

async function loadDoc(path, fromRoute = false) {
    const request = ++documentRequest;
    path = comparisonRoute(path);
    closeMobileSidebar();
    const filter = document.getElementById('pageFilter');
    filter.blur();
    filter.value = '';
    document.getElementById('pageOutline').hidden = true;
    let anchor = '';
    const hashIdx = path.indexOf('#');
    if (hashIdx >= 0) {
        anchor = path.slice(hashIdx + 1);
        path = path.slice(0, hashIdx);
    }

    currentPath = path;
    syncTabToPath(path);
    const content = document.getElementById('markdownContent');
    const titleEl = document.getElementById('docTitle');
    const leadEl = document.getElementById('docLead');

    content.innerHTML = '<p class="loading">Loading…</p>';
    titleEl.textContent = '';
    leadEl.hidden = true;
    updateEditLink(null);
    document.getElementById('tocColumn').hidden = true;

    setBreadcrumb(path);
    renderSidebar();
    renderPager(path);

    if (path.endsWith('.html')) {
        window.location.href = path + (anchor ? '#' + anchor : '');
        return;
    }

    try {
        // Revalidate against the server (304 when unchanged) so a fresh deploy
        // is visible immediately instead of after the Pages max-age window.
        const text = await fetchPageText(path);
        // A slower earlier request must not overwrite the page asked for since.
        if (request !== documentRequest) return;
        // nginx try_files falls back to index.html with HTTP 200. Never render that as a doc.
        if (looksLikeHtmlDocument(text)) {
            throw new Error('Not found (got site shell HTML instead of the document)');
        }

        if (path.endsWith('.ebnf')) {
            const page = renderEbnfPage(text);
            content.innerHTML = '';
            content.appendChild(page);
            bindGrammarPage(content);
            document.getElementById('tocColumn').hidden = true;
        } else if (path.endsWith('.yaml')) {
            content.innerHTML = `<pre class="code-panel"><code class="language-yaml">${escapeHtml(text)}</code></pre>`;
            highlightCode(content);
        } else {
            if (['language/README.md', 'library/stdlib-api.md', 'LANGUAGE_SPEC.md',
                'book/appendix-c-command-reference.md'].includes(path)) {
                const { renderReference } = await import('./assets/reference.js');
                if (request !== documentRequest) return;
                const draft = document.createElement('div');
                if (path !== 'library/stdlib-api.md') draft.innerHTML = marked.parse(text);
                await renderReference(draft, path, anchor);
                if (request !== documentRequest) return;
                content.replaceChildren(...draft.childNodes);
            } else {
                content.innerHTML = marked.parse(text);
            }
            assignHeadingIds(content);
            transformAdmonitions(content);
            if (path === 'project/CHANGELOG.md' || path === 'ecosystem.md') {
                const draft = document.createElement('div');
                draft.append(...content.childNodes);
                if (path === 'project/CHANGELOG.md') {
                    annotateChangelogHeadings(draft);
                    const {showRelease} = await import('./assets/releases.js');
                    await showRelease(draft, anchor);
                } else {
                    const {showMap} = await import('./assets/ecosystem.js');
                    await showMap(draft, anchor);
                }
                if (request !== documentRequest) return;
                content.replaceChildren(...draft.childNodes);
            }
            rewriteMediaUrls(content, path);
            wireInternalLinks(content, path);
            if (path === 'comparison.md') {
                const selected = comparisonView(content, anchor);
                if (selected === 'blood' || selected === 'mojo') {
                    const source = await fetchPageText('comparisons/' + selected + '.md');
                    if (request !== documentRequest) return;
                    insertStudy(content, selected, source);
                }
                showMeasurements(content);
                document.getElementById('docPager').hidden = true;
            }
            renderMath(content);
            highlightCode(content);
            if (isRunnablePage(path)) {
                await ensureRunner();
                if (request !== documentRequest) return;
                initTutorialRunners(content, { autoMain: true });
            }
            // After the runners claim their blocks, so interactive embeds keep
            // their own chrome instead of getting a second header.
            enhanceCodeBlocks(content);
            markExampleStatus(content, path);
            wrapTables(content);
            buildPageToc(content);
            addHeadingAnchors(content);
            if (anchor) {
                const target = document.getElementById(anchor);
                if (target?.matches('h1')) window.scrollTo({ top: 0, behavior: 'instant' });
                else if (target) requestAnimationFrame(() => {
                    if (request === documentRequest) target.scrollIntoView({
                        behavior: path === 'comparison.md' || activeTab === 'reference' ? 'instant' : 'smooth', block: 'start'
                    });
                });
            }
        }

        let displayTitle;
        if (path.endsWith('.ebnf')) {
            displayTitle = 'Formal Grammar (EBNF)';
        } else {
            const h1 = content.querySelector('h1');
            displayTitle = h1 ? h1.textContent : path.split('/').pop().replace(/\.[^.]+$/, '');
        }
        titleEl.textContent = displayTitle;
        updateEditLink(path);

        if (path.endsWith('.proof.md')) addBadge(titleEl, 'PROOF', 'proof-badge');
        else if (path.endsWith('.ebnf')) addBadge(titleEl, 'EBNF', 'grammar-badge');
        else if (path.endsWith('language/grammar.md')) addBadge(titleEl, 'GRAMMAR', 'grammar-badge');
        else if (path.endsWith('LANGUAGE_SPEC.md')) addBadge(titleEl, 'SPEC', 'spec-badge');
        else if (/^language\/(verification|epistemology|claim-coordinates|math-proof-book|mathlib-equivalence-toc)\.md$/.test(path)) {
            addBadge(titleEl, 'LIBRARY', 'proof-badge');
        }
        addStatusBadges(titleEl, path);

        if (!path.endsWith('.ebnf')) {
            const lead = [...content.children].find(el => !el.matches('h1, a[id]:empty, .ref-lookup'));
            if (lead?.matches('p, blockquote') && lead.textContent.length < 220) {
                leadEl.replaceChildren(...lead.childNodes);
                leadEl.hidden = false;
                lead.remove();
            }
        }

        document.body.classList.toggle('page-home', path === 'wiki-home.md');
        document.body.classList.toggle('page-wide', path.endsWith('.ebnf') || path === 'ecosystem.md');
        if (path === 'wiki-home.md') {
            // The home page's only H1 is the hero headline: keep it. Any
            // stray H1 outside the hero would duplicate .doc-title, so drop it.
            const hero = content.querySelector('.wiki-hero');
            const h1 = content.querySelector('h1');
            if (hero && h1 && !hero.contains(h1)) h1.remove();
        }

        const loc = anchor ? `${path}#${anchor}` : path;
        const hash = docHash(loc);
        if (location.hash !== hash) {
            if (fromRoute) history.replaceState(null, '', hash);
            else history.pushState(null, '', hash);
        }
        document.title = `${displayTitle} · Flow Docs`;
        if (!anchor) window.scrollTo({ top: 0, behavior: 'instant' });
        updateReadProgress();
    } catch (err) {
        if (request !== documentRequest) return;
        document.body.classList.remove('page-home', 'page-wide');
        content.innerHTML = renderNotFound(path, err.message);
    }
}

function transformAdmonitions(container) {
    container.querySelectorAll('blockquote').forEach((bq) => {
        const first = bq.querySelector('p');
        if (!first) return;

        // The marker sits in the paragraph's leading text node. Strip it there
        // rather than dropping the whole paragraph, because the rest of that
        // first paragraph usually carries the callout's prose and links.
        const lead = first.firstChild;
        if (!lead || lead.nodeType !== Node.TEXT_NODE) return;
        const m = lead.nodeValue.match(/^\s*\[!(note|tip|warning|important|caution)\]([^\n]*)(?:\n|$)/i);
        if (!m) return;

        const kind = m[1].toLowerCase();
        const title = m[2].trim() || kind;
        lead.nodeValue = lead.nodeValue.slice(m[0].length);
        if (!first.textContent.trim() && !first.firstElementChild) first.remove();

        const body = document.createElement('div');
        body.className = 'admonition-body';
        while (bq.firstChild) body.appendChild(bq.firstChild);
        const wrap = document.createElement('div');
        wrap.className = `admonition admonition-${kind}`;
        wrap.innerHTML = `<div class="admonition-title">${escapeHtml(title)}</div>`;
        wrap.appendChild(body);
        bq.replaceWith(wrap);
    });
}

/* ── Content enhancement ── */

const LANG_LABELS = {
    sh: 'shell', bash: 'shell', zsh: 'shell', console: 'shell',
    js: 'javascript', ts: 'typescript', py: 'python',
    md: 'markdown', yml: 'yaml', 'c++': 'cpp',
};

/* ── Example verification status ──────────────────────────────────────────
   Every ```flow block in the docs is compiled in CI. The result per block
   lives in generated/example-status.json, keyed by the page path and a hash
   of the block's own text, which is the same key the ratchet uses. Showing it
   next to the code means a reader can tell at a glance whether the thing in
   front of them is known to build. */

let exampleStatus = null;
let exampleStatusPromise = null;

function loadExampleStatus() {
    if (exampleStatusPromise) return exampleStatusPromise;
    exampleStatusPromise = fetch('generated/example-status.json')
        .then((r) => (r.ok ? r.json() : null))
        .then((data) => {
            exampleStatus = new Map();
            (data?.blocks || []).forEach((b) => exampleStatus.set(b.key, b));
            return exampleStatus;
        })
        .catch(() => {
            exampleStatus = new Map();
            return exampleStatus;
        });
    return exampleStatusPromise;
}

async function blockKey(path, text) {
    const body = text.replace(/^\n+|\n+$/g, '');
    const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(body));
    const hex = [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
    return `${path}#${hex.slice(0, 12)}`;
}

const STATUS_LABEL = {
    verified: ['Compiles', 'This example is compiled in CI.'],
    'expected-error': ['Rejected on purpose', 'This example is expected not to compile, and does not.'],
    ignored: ['Not compiled', 'Excluded from the build check.'],
    unverified: ['Not compiling yet', 'This example does not build today and is tracked as known debt.'],
};

/** Mark each Flow block with whether CI compiles it. */
async function markExampleStatus(container, path) {
    if (!window.crypto?.subtle) return;      // needs a secure context
    const status = await loadExampleStatus();
    if (!status.size) return;
    const blocks = [...container.querySelectorAll('.code-block[data-lang="flow"]')];
    await Promise.all(blocks.map(async (wrap) => {
        const code = wrap.querySelector('code');
        const head = wrap.querySelector('.code-block-head');
        if (!code || !head || head.querySelector('.code-status')) return;
        const row = status.get(await blockKey(`docs/${path}`, code.textContent));
        if (!row) return;
        const [label, title] = STATUS_LABEL[row.status] || [];
        if (!label) return;
        const tag = document.createElement('span');
        tag.className = `code-status code-status-${row.status}`;
        tag.textContent = label;
        tag.title = row.reason ? `${title} ${row.reason}` : title;
        head.insertBefore(tag, head.querySelector('.code-copy'));
    }));
}

function enhanceCodeBlocks(container) {
    container.querySelectorAll('pre').forEach((pre) => {
        if (pre.closest('.code-block, .flow-runner')) return;
        if (pre.classList.contains('wiki-hero-code') || pre.classList.contains('ebnf-block')) return;
        const code = pre.querySelector('code');
        if (!code) return;

        const cls = [...code.classList].find((c) => c.startsWith('language-'));
        const raw = cls ? cls.slice('language-'.length) : '';
        const lang = LANG_LABELS[raw] || raw;

        const wrap = document.createElement('div');
        wrap.className = 'code-block';
        if (raw) wrap.dataset.lang = raw;

        const head = document.createElement('div');
        head.className = 'code-block-head';
        const label = document.createElement('span');
        label.className = 'code-lang';
        label.textContent = lang || 'code';
        head.appendChild(label);

        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'code-copy';
        btn.textContent = 'Copy';
        btn.setAttribute('aria-label', 'Copy code to clipboard');
        btn.addEventListener('click', () => copyToClipboard(btn, code.textContent));
        head.appendChild(btn);

        pre.replaceWith(wrap);
        wrap.appendChild(head);
        wrap.appendChild(pre);
    });
}

async function copyToClipboard(btn, text) {
    try {
        await navigator.clipboard.writeText(text);
    } catch (_) {
        const ta = document.createElement('textarea');
        ta.value = text;
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.select();
        try { document.execCommand('copy'); } catch (__) { /* give up quietly */ }
        ta.remove();
    }
    btn.textContent = 'Copied';
    btn.classList.add('copied');
    clearTimeout(btn._resetTimer);
    btn._resetTimer = setTimeout(() => {
        btn.textContent = 'Copy';
        btn.classList.remove('copied');
    }, 1600);
}

/** Wide tables need their own scroll container so they never blow out the column. */
function wrapTables(container) {
    container.querySelectorAll('table').forEach((table) => {
        if (table.closest('.table-wrap')) return;
        const wrap = document.createElement('div');
        wrap.className = 'table-wrap';
        table.replaceWith(wrap);
        wrap.appendChild(table);
    });
}

function addHeadingAnchors(container) {
    container.querySelectorAll('h2[id], h3[id], h4[id]').forEach((h) => {
        if (h.querySelector('.heading-anchor')) return;
        const a = document.createElement('a');
        a.className = 'heading-anchor';
        a.href = docHash(currentPath + "#" + h.id);
        a.textContent = '#';
        a.setAttribute('aria-label', `Link to "${h.textContent.trim()}"`);
        a.addEventListener('click', (e) => {
            if (!plainClick(e)) return;
            e.preventDefault();
            const loc = `#${encodeURIComponent(`${currentPath}#${h.id}`)}`;
            history.replaceState(null, '', loc);
            h.scrollIntoView({ behavior: 'smooth', block: 'start' });
            navigator.clipboard?.writeText(new URL(loc, window.location.href).href).catch(() => {});
        });
        h.prepend(a);
    });
}

function renderNotFound(path, message) {
    return `
        <div class="not-found-panel">
            <h2>Page not found</h2>
            <p>Could not load <code>${escapeHtml(path)}</code>${message ? `: ${escapeHtml(message)}` : ''}.</p>
            <div class="not-found-links">
                <a href="#" class="wiki-cta wiki-cta-primary" data-goto="wiki-home.md">Home</a>
                <a href="#" class="wiki-cta" data-goto="getting-started.md">Quick Start</a>
                <a href="#" class="wiki-cta" data-goto="demos/overview.md">Galleries</a>
                <a href="#" class="wiki-cta" data-goto="book/README.md">Book</a>
                <a href="#" class="wiki-cta" data-goto="tutorials/beginner.md">Tutorials</a>
            </div>
        </div>
    `;
}

function resolveRelative(base, href) {
    if (!href) return href;
    if (/^(https?:|mailto:|#)/i.test(href)) return href;
    if (href.startsWith('/')) return href.replace(/^\//, '');

    // Bare filenames / ./foo → resolve against the current document directory
    // (proof diagrams: prop-04….proof.svg next to the .proof.md)
    if (href.startsWith('./') || !href.includes('/')) {
        const baseParts = base.split('/');
        baseParts.pop();
        for (const part of href.replace(/^\.\//, '').split('/')) {
            if (part === '..') baseParts.pop();
            else if (part && part !== '.') baseParts.push(part);
        }
        return baseParts.join('/');
    }

    // Catalog / index links are written as wiki-root paths (third-party/…).
    // Only ../… walks from the current document.
    if (!href.startsWith('../')) {
        return href;
    }

    const baseParts = base.split('/');
    baseParts.pop();
    for (const part of href.split('/')) {
        if (part === '..') baseParts.pop();
        else if (part && part !== '.') baseParts.push(part);
    }
    return baseParts.join('/');
}

function escapeHtml(s) {
    return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function addBadge(parent, label, className) {
    const badge = document.createElement('span');
    badge.className = className;
    badge.textContent = label;
    parent.appendChild(badge);
}

// Status badges come from docs/page-meta.json through page-status.json. Only
// statuses that change how a reader should take the page get a badge:
// "unreviewed" is the default and "shipping" needs no warning.
const STATUS_BADGES = {
    proposed: 'PROPOSED',
    experimental: 'EXPERIMENTAL',
    archived: 'ARCHIVED',
};

let pageStatus = null;

function pageMeta(path) {
    return (pageStatus && pageStatus[path]) || null;
}

// page-status.json can arrive after the first page has rendered.
function refreshStatusBadges() {
    const titleEl = document.getElementById('docTitle');
    if (!titleEl || !currentPath || titleEl.querySelector('.status-badge')) return;
    if (titleEl.textContent) addStatusBadges(titleEl, currentPath);
}

function addStatusBadges(titleEl, path) {
    const meta = pageMeta(path);
    if (!meta) return;
    const label = STATUS_BADGES[meta.status];
    if (label) addBadge(titleEl, label, `status-badge status-${meta.status}`);
    if (meta.targets) {
        meta.targets.split(',').forEach((target) => addBadge(titleEl, target.toUpperCase(), 'status-badge status-target'));
    }
}

function annotateChangelogHeadings(container) {
    container.querySelectorAll('h2').forEach((h2) => {
        const m = h2.textContent.match(/\[([^\]]+)\]/);
        if (m) {
            const id = `v-${versionSlug(m[1])}`;
            if (!container.querySelector('#' + id)) h2.id = id;
        }
    });
}

function routeFromHash() {
    const raw = window.location.hash.slice(1);
    const hash = raw ? decodeURIComponent(raw) : '';
    // Legacy /flow/#viewer bookmark from the old Umbra docs shell
    if (!hash || hash === 'viewer') {
        loadDoc(navData.default || 'wiki-home.md', true);
        return;
    }
    loadDoc(hash, true);
}

/* ── Search ── */
function openSearch() {
    const overlay = document.getElementById('searchOverlay');
    overlay.hidden = false;
    const input = document.getElementById('searchInput');
    input.value = '';
    input.focus();
    searchFocusIndex = -1;
    if (pagefindApi && typeof pagefindApi.init === 'function') {
        try { pagefindApi.init(); } catch (_) { /* already inited */ }
    }
    ensureSearchIndex();
    renderSearchFilters();
    renderSearchResults('');
}

function renderSearchFilters() {
    const el = document.getElementById('searchFilters');
    if (!el) return;
    el.innerHTML = '';
    for (const cat of SEARCH_CATEGORIES) {
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'search-filter' + (searchFilter === cat.id ? ' active' : '');
        btn.textContent = cat.label;
        btn.addEventListener('click', () => {
            searchFilter = cat.id;
            renderSearchFilters();
            renderSearchResults(document.getElementById('searchInput').value);
        });
        el.appendChild(btn);
    }
}

function closeSearch() {
    document.getElementById('searchOverlay').hidden = true;
}

function pagefindUrlToWikiPath(url) {
    if (!url) return '';
    let path = url.replace(/^\//, '');
    try {
        if (url.startsWith('http://') || url.startsWith('https://') || url.startsWith('file:')) {
            path = new URL(url).pathname.replace(/^\//, '');
        }
    } catch (_) { /* keep path */ }
    // Stubs are written as "<wiki-path>.html" under _pagefind_src/
    if (path.endsWith('.html')) path = path.slice(0, -5);
    // Drop accidental site prefixes if the index was built with absolute paths
    for (const prefix of ['flow/', 'transpile/', 'build/wiki/', '_pagefind_src/']) {
        if (path.startsWith(prefix)) path = path.slice(prefix.length);
    }
    return path;
}

function searchButtons() {
    return [...document.querySelectorAll('#searchResults li button:not([disabled])')];
}

function setSearchFocus(index) {
    const buttons = searchButtons();
    if (!buttons.length) {
        searchFocusIndex = -1;
        return;
    }
    searchFocusIndex = (index + buttons.length) % buttons.length;
    buttons.forEach((b, i) => b.classList.toggle('focused', i === searchFocusIndex));
    buttons[searchFocusIndex].scrollIntoView({ block: 'nearest' });
}

function moveSearchFocus(delta) {
    setSearchFocus(searchFocusIndex < 0 ? (delta > 0 ? 0 : -1) : searchFocusIndex + delta);
}

function activateSearchFocus() {
    const buttons = searchButtons();
    (buttons[searchFocusIndex] || buttons[0])?.click();
}

function renderSearchHitList(hits) {
    const ul = document.getElementById('searchResults');
    ul.innerHTML = '';
    for (const hit of hits) {
        const li = document.createElement('li');
        const btn = document.createElement('button');
        const cat = hit.category ? `<span class="result-cat">${escapeHtml(hit.category)}</span>` : '';
        const excerpt = hit.excerpt
            ? `<span class="result-excerpt">${hit.excerpt}</span>`
            : '';
        btn.innerHTML = `${cat}<span class="result-title">${escapeHtml(hit.title)}</span>`
            + `<span class="result-path">${escapeHtml(hit.path)}</span>${excerpt}`;
        btn.addEventListener('click', () => {
            closeSearch();
            if (hit.path.endsWith('.html') && !hit.path.endsWith('.proof.md.html')) {
                window.location.href = hit.path;
                return;
            }
            loadDoc(hit.path);
        });
        li.appendChild(btn);
        ul.appendChild(li);
    }
    if (!hits.length) {
        ul.innerHTML = '<li class="search-empty">No matching pages. Try a different term or category.</li>';
        searchFocusIndex = -1;
        return;
    }
    setSearchFocus(0);
}

function scoreLocalSearchEntry(entry, q, terms) {
    const title = (entry.title || '').toLowerCase();
    const path = (entry.path || '').toLowerCase();
    const text = (entry.text || '').toLowerCase();
    const hay = `${title} ${text} ${path}`;
    let score = 0;
    if (title === q) score += 100;
    if (title.startsWith(q)) score += 40;
    if (title.includes(q)) score += 30;
    if (path.includes(q)) score += 12;
    if (hay.includes(q)) score += 8;
    for (const term of terms) {
        if (!term) continue;
        if (title.includes(term)) score += 10;
        else if (path.includes(term)) score += 4;
        else if (text.includes(term)) score += 2;
    }
    // Prefer shorter, more specific docs slightly over huge proof dumps when tied
    if (entry.category === 'tutorial') score += 3;
    if (entry.category === 'reference' || entry.category === 'guide') score += 2;
    return score;
}

function localSearchHits(query) {
    const q = query.toLowerCase().trim();
    const terms = q.split(/\s+/).filter(Boolean);
    return searchIndex
        .map((entry) => ({ entry, score: scoreLocalSearchEntry(entry, q, terms) }))
        .filter((h) => h.score > 0)
        .filter((h) => searchFilter === 'all' || h.entry.category === searchFilter)
        .sort((a, b) => b.score - a.score || a.entry.title.localeCompare(b.entry.title))
        .slice(0, 12)
        .map(({ entry }) => ({
            path: entry.path,
            title: entry.title,
            category: entry.category,
            excerpt: '',
        }));
}

async function pagefindSearchHits(query) {
    if (!pagefindApi) return null;
    const opts = {};
    if (searchFilter !== 'all') {
        opts.filters = { category: searchFilter };
    }
    const search = await pagefindApi.debouncedSearch(query, opts, 120);
    if (search === null) return null; // superseded by a newer query
    const raw = await Promise.all(search.results.slice(0, 12).map((r) => r.data()));
    return raw.map((data) => ({
        path: pagefindUrlToWikiPath(data.url),
        title: (data.meta && data.meta.title) || pagefindUrlToWikiPath(data.url),
        category: (data.meta && data.meta.category)
            || (data.filters && data.filters.category && data.filters.category[0])
            || '',
        // Pagefind excerpts encode entities and may include <mark>; safe for innerHTML
        excerpt: data.excerpt || '',
    })).filter((h) => h.path);
}

async function renderSearchResults(query) {
    const ul = document.getElementById('searchResults');
    const q = query.trim();
    ul.innerHTML = '';
    if (!q) return;

    const token = ++searchRenderToken;
    if (pagefindApi) {
        try {
            const hits = await pagefindSearchHits(q);
            if (token !== searchRenderToken) return;
            if (hits === null) return;
            if (hits.length) {
                renderSearchHitList(hits);
                return;
            }
            // Empty Pagefind result: fall through to local index
        } catch (_) {
            // fall through to local
        }
    }
    if (token !== searchRenderToken) return;
    await ensureSearchIndex();
    if (token !== searchRenderToken) return;
    renderSearchHitList(localSearchHits(q));
}

function setMobileSidebar(open) {
    const sidebar = document.getElementById('sidebar');
    const backdrop = document.getElementById('sidebarBackdrop');
    const toggle = document.getElementById('sidebarToggle');
    if (!open && sidebar.contains(document.activeElement)) {
        toggle.focus({ preventScroll: true });
    }
    sidebar.classList.toggle('open', open);
    document.body.classList.toggle('sidebar-open', open);
    if (backdrop) backdrop.hidden = !open;
    if (toggle) toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
}

function closeMobileSidebar() {
    setMobileSidebar(false);
}

function githubEditUrl(path) {
    const base = 'https://github.com/flooooooooooow/flow/edit/main/';
    if (path === 'project/language-roadmap.md') return `${base}ROADMAP.md`;
    if (path === 'project/benchmark-results.md') return `${base}benchmarks/suite/RESULTS.md`;
    if (path.startsWith('third-party/flow-verify/proofs/lib/')) {
        const rel = path.replace('third-party/flow-verify/proofs/lib/', '');
        return `${base}lib/verify/${rel}`;
    }
    if (path.startsWith('third-party/flow-verify/proofs/examples/')) {
        const rel = path.replace('third-party/flow-verify/proofs/examples/', '');
        return `${base}examples/verify/${rel}`;
    }
    if (path.startsWith('project/')) {
        return `${base}docs/${path}`;
    }
    return `${base}docs/${path}`;
}

function updateEditLink(path) {
    const el = document.getElementById('docEditLink');
    if (!el) return;
    if (!path || path.endsWith('.ebnf') || path.endsWith('.html')) {
        el.hidden = true;
        return;
    }
    el.href = githubEditUrl(path);
    el.hidden = false;
}

function bindEvents() {
    bindVersionPicker();

    document.getElementById('searchTrigger').addEventListener('click', openSearch);
    document.getElementById('searchOverlay').addEventListener('click', (e) => {
        if (e.target.id === 'searchOverlay') closeSearch();
    });
    const searchInput = document.getElementById('searchInput');
    searchInput.addEventListener('input', (e) => {
        const value = e.target.value;
        if (pagefindApi && typeof pagefindApi.preload === 'function' && value.trim()) {
            pagefindApi.preload(value.trim());
        }
        renderSearchResults(value);
    });

    searchInput.addEventListener('keydown', (e) => {
        if (e.key === 'ArrowDown') { e.preventDefault(); moveSearchFocus(1); }
        else if (e.key === 'ArrowUp') { e.preventDefault(); moveSearchFocus(-1); }
        else if (e.key === 'Enter') { e.preventDefault(); activateSearchFocus(); }
    });
    const filter = document.getElementById('pageFilter');
    filter.addEventListener('input', renderSidebar);
    filter.addEventListener('keydown', (event) => {
        if (event.key === 'Enter' && !event.isComposing && filter.value.trim()) {
            event.preventDefault();
            document.querySelector('#sidebarNav .sidebar-section:not(.collapsed) a')?.click();
        }
        if (event.key === 'Escape' && filter.value) {
            event.preventDefault();
            event.stopPropagation();
            filter.value = '';
            renderSidebar();
        }
    });
    document.getElementById('sidebarToggle').addEventListener('click', () => {
        const open = !document.getElementById('sidebar').classList.contains('open');
        setMobileSidebar(open);
    });
    document.querySelector('.resources')?.addEventListener('click', (event) => {
        if (event.target.closest('a')) closeMobileSidebar();
    });
    document.getElementById('sidebarBackdrop')?.addEventListener('click', closeMobileSidebar);

    document.querySelectorAll('[data-path]').forEach((a) => {
        if (a.closest('.markdown-body')) return;
        a.addEventListener('click', (e) => {
            if (!plainClick(e)) return;
            e.preventDefault();
            loadDoc(a.dataset.path);
        });
    });

    document.addEventListener('keydown', (e) => {
        if ((e.metaKey || e.ctrlKey) && e.key === 'k') {
            e.preventDefault();
            openSearch();
        }
        if (e.key === 'Escape') {
            closeSearch();
            closeMobileSidebar();
        }
    });

    document.getElementById('markdownContent').addEventListener('click', (e) => {
        const link = e.target.closest('[data-goto]');
        if (!link) return;
        e.preventDefault();
        loadDoc(link.dataset.goto);
    });

    window.addEventListener('hashchange', routeFromHash);

    let progressQueued = false;
    window.addEventListener('scroll', () => {
        if (progressQueued) return;
        progressQueued = true;
        requestAnimationFrame(() => {
            progressQueued = false;
            updateReadProgress();
        });
    }, { passive: true });
    window.addEventListener('resize', updateReadProgress, { passive: true });
    updateReadProgress();
}

document.addEventListener('DOMContentLoaded', init);
