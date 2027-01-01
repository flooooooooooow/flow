// The changelog records source dates. Only the GitHub release inventory
// supplies publication times, peeled tag commits and downloadable files.
const repo = 'https://github.com/flooooooooooow/flow';
const route = id => docHash('project/CHANGELOG.md#' + id);

function link(label, url) {
    const a = document.createElement('a');
    a.textContent = label;
    a.href = url;
    return a;
}

export async function showRelease(root, anchor) {
    const {asOf, releases} = JSON.parse(await fetchPageText('assets/published-releases.json'));
    const entries = [];
    for (const node of [...root.children]) {
        if (node.matches('h2')) {
            const [,version,date] = node.textContent.match(/^\[?([\d.]+|Unreleased)\]?(?: - (.*))?$/) || [];
            const label = date ? 'v' + version : node.textContent.replace(/[\[\]]/g, '');
            entries.push({label, date, id:node.id, nodes:[], index:releases.findIndex(r => r.tag === label)});
        }
        entries.at(-1)?.nodes.push(node);
    }
    // Early notes include a second, historical planning section.
    const archive = entries.find(e => e.id === 'v-unreleased');
    if (archive) archive.label = 'Archived plans';
    const current = entries.find(e => anchor && e.nodes.some(n => n.id === anchor || n.querySelector('#' + CSS.escape(anchor)))) ||
        entries.find(e => e.date) || entries[0];
    const bar = document.createElement('nav');
    bar.className = 'release-bar';
    bar.setAttribute('aria-label', 'Release history');
    const select = document.createElement('select');
    select.setAttribute('aria-label', 'Changelog version');
    const sorted = entries.filter(e => e.date).sort((a,b) =>
        b.label.localeCompare(a.label, 'en', {numeric:true}));
    for (const e of [entries[0], ...sorted, ...entries.slice(1).filter(e => !e.date)]) {
        const status = e.index >= 0 ? 'Published' : 'Source';
        select.add(new Option([e.label, e.date, status].filter(Boolean).join(' / '), e.id, false, current === e));
    }
    select.onchange = () => location.hash = route(select.value);
    bar.append(select, link('Published ' + releases[0].tag, route(entries.find(e => e.index === 0).id)),
        link('Unreleased', route(entries[0].id)), link('Roadmap and stability', 'release-outlook.md'));
    const meta = document.createElement('div');
    meta.className = 'release-meta';
    const release = releases[current.index];
    const [title,...body] = current.nodes;
    title.textContent = current.date ? 'Flow ' + current.label.slice(1) : current.label;
    const status = document.createElement('strong');
    status.textContent = release ? 'Published ' + release.published.slice(0,10) : 'Source notes';
    meta.append(status);
    if (current.date) meta.append('Notes dated ' + current.date);
    if (release) {
        const tag = release.tag;
        meta.append(link(release.commit.slice(0,10), repo + '/commit/' + release.commit),
            link('Release', repo + '/releases/tag/' + tag));
        const previous = releases[current.index + 1];
        if (previous) meta.append(link('Compare ' + previous.tag, repo + '/compare/' + previous.tag + '...' + tag));
        for (const asset of release.assets) {
            meta.append(link(asset.startsWith('SHA') ? 'SHA-256' : asset,
                repo + '/releases/download/' + tag + '/' + asset));
        }
    } else if (current === archive) {
        meta.append(link('See the current roadmap', 'release-outlook.md'));
    } else {
        meta.append(link('No published release listed as of ' + asOf, repo + '/releases'));
    }
    const intro = document.createElement('p');
    intro.append('Release inventory as of ' + asOf + '. ', link('Check GitHub for updates', repo + '/releases'));
    root.replaceChildren(root.querySelector('h1'), intro, bar, title, meta, ...body);
    const paths = new Set(navData.sections.flatMap(s => s.items.map(i => i.path)));
    for (const code of root.querySelectorAll('li code')) {
        if (code.closest('a, pre')) continue;
        const path = code.textContent.replace(/^docs\//, '');
        if (paths.has(path)) code.replaceWith(link(code.textContent, docHash(path)));
    }
    const changes = body.find(n => n.matches('h3') && n.textContent === 'Every change')?.nextElementSibling;
    if (!changes?.matches('ul')) return;
    const filter = document.createElement('input');
    filter.type = 'search';
    filter.placeholder = 'Filter changes by module, issue or keyword';
    filter.setAttribute('aria-label', filter.placeholder);
    const empty = document.createElement('p');
    empty.role = 'status';
    filter.oninput = () => {
        const q = filter.value.toLowerCase().trim();
        for (const row of changes.children) row.hidden = !row.textContent.toLowerCase().includes(q);
        empty.textContent = changes.querySelector(':scope > li:not([hidden])') ? '' : 'No matching changes.';
    };
    changes.before(filter, empty);
    changes.classList.add('change-log');
}
