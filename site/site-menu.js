// The docs main menu for pages that live outside the wiki shell: the
// playground, the interactive tutorials, the WASM gallery, the WASM crossings
// and the proof graph. It reads the same wiki-nav.json as wiki.js, so the tabs
// here always match the tabs there.
//
//   <script src="../site-menu.js" data-base="../" data-current="playground/index.html" defer></script>
//
// data-base is the path from the page to the site root. data-current is the
// page's own path as docs/nav.json lists it, and marks its tab as active.
(function () {
    'use strict';

    var script = document.currentScript;
    var base = (script && script.getAttribute('data-base')) || '';
    var current = (script && script.getAttribute('data-current')) || '';

    var CSS = [
        '.site-menu{display:flex;align-items:center;gap:2px;padding:0 14px;height:38px;overflow-x:auto;',
        'font:500 13px/1 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;',
        'background:#0b0d13;border-bottom:1px solid #262a36;scrollbar-width:none;position:relative;z-index:50}',
        '.site-menu::-webkit-scrollbar{display:none}',
        '.site-menu a{color:#9aa0b4;text-decoration:none;padding:0 11px;height:100%;display:flex;',
        'align-items:center;white-space:nowrap;border-bottom:2px solid transparent}',
        '.site-menu a:hover{color:#e6e8f0}',
        '.site-menu a.site-menu-home{color:#e6e8f0;font-weight:700;padding-left:0;margin-right:8px}',
        '.site-menu a[aria-current="true"]{color:#e6e8f0;border-bottom-color:#22d3ee}',
        ':root[data-theme="light"] .site-menu{background:#f7f8fa;border-bottom-color:#d9dce3}',
        ':root[data-theme="light"] .site-menu a{color:#5a6072}',
        ':root[data-theme="light"] .site-menu a:hover,',
        ':root[data-theme="light"] .site-menu a.site-menu-home,',
        ':root[data-theme="light"] .site-menu a[aria-current="true"]{color:#14161d}'
    ].join('');

    function link(label, href, className) {
        var a = document.createElement('a');
        a.textContent = label;
        a.href = href;
        if (className) a.className = className;
        return a;
    }

    // The first wiki page of a tab, which is where its menu entry leads.
    function landing(nav, tabId) {
        for (var s = 0; s < nav.sections.length; s++) {
            var section = nav.sections[s];
            if (section.tab !== tabId) continue;
            var items = section.items || [];
            for (var i = 0; i < items.length; i++) {
                if (!items[i].external) return items[i].path;
            }
        }
        return nav.default || 'wiki-home.md';
    }

    function tabOf(nav, path) {
        var hit = '';
        for (var s = 0; s < nav.sections.length; s++) {
            var items = nav.sections[s].items || [];
            for (var i = 0; i < items.length; i++) {
                if (items[i].path !== path) continue;
                // The Start tab repeats a few links as shortcuts. The topical
                // tab wins, as it does in wiki.js.
                if (nav.sections[s].tab !== 'start') return nav.sections[s].tab;
                hit = 'start';
            }
        }
        return hit;
    }

    function render(nav) {
        var bar = document.createElement('nav');
        bar.className = 'site-menu';
        bar.setAttribute('aria-label', 'Flow documentation');
        bar.appendChild(link('Flow docs', base + 'index.html', 'site-menu-home'));
        if (nav) {
            var active = tabOf(nav, current);
            nav.tabs.forEach(function (tab) {
                var a = link(tab.label, base + 'index.html#' + landing(nav, tab.id));
                if (tab.id === active) a.setAttribute('aria-current', 'true');
                bar.appendChild(a);
            });
        }
        var style = document.createElement('style');
        style.textContent = CSS;
        document.head.appendChild(style);
        document.body.insertBefore(bar, document.body.firstChild);
    }

    function start() {
        fetch(base + 'wiki-nav.json', { cache: 'no-cache' })
            .then(function (res) { return res.ok ? res.json() : null; })
            .catch(function () { return null; })
            .then(render);
    }

    if (document.body) start();
    else document.addEventListener('DOMContentLoaded', start);
})();
