/* Embeds interactive Flow compile/run widgets in tutorial pages */

const TUTORIAL_PROGRESS_KEY = 'flow-tutorial-progress';

// The C and MLIR panes and imports need flowc (site/flowc-wasm.js), and a
// program with a window needs site/flow-gfx.js. Both sit beside this script,
// and loading them here means no page has to list them.
(function () {
    if (typeof document === 'undefined') return;
    const here = (document.currentScript && document.currentScript.src) || '';
    const beside = (name) => {
        const tag = document.createElement('script');
        tag.src = here.replace(/[^/]*$/, '') + name;
        document.head.appendChild(tag);
    };
    if (!window.FlowcWasm) beside('flowc-wasm.js');
    if (!window.FlowGfx) beside('flow-gfx.js');
})();

// The program running in a window, if any. One at a time on a page.
let liveFlowProgram = null;

function stopLiveFlowProgram() {
    const live = liveFlowProgram;
    liveFlowProgram = null;
    if (live) live.stop();
}

function createFlowRunner(source, options = {}) {
    const wrap = document.createElement('div');
    wrap.className = 'flow-runner';
    wrap.innerHTML = `
        <div class="flow-runner-header">
            <span class="flow-runner-title">${options.title || 'Try it: runs in your browser'}</span>
            <div class="flow-runner-actions">
                <span class="flow-runner-status">
                    <span class="flow-runner-dot" data-dot></span>
                    <span data-status>Ready</span>
                </span>
                <button type="button" class="flow-runner-btn" data-reset>Reset</button>
                <button type="button" class="flow-runner-btn flow-runner-btn-primary" data-run>Run</button>
            </div>
        </div>
        <div class="flow-runner-body">
            <div class="flow-runner-editor" data-editor-slot></div>
            <div class="flow-runner-output">
                <div class="flow-runner-tabs" role="tablist">
                    <button type="button" class="flow-runner-tab active" data-tab="output" role="tab">Output</button>
                    <button type="button" class="flow-runner-tab" data-tab="ast" role="tab">AST</button>
                    <button type="button" class="flow-runner-tab" data-tab="c" role="tab">Generated C</button>
                    <button type="button" class="flow-runner-tab" data-tab="mlir" role="tab">MLIR</button>
                </div>
                <div class="flow-runner-window" data-window hidden>
                    <canvas data-canvas tabindex="0"></canvas>
                    <p>Click the picture to give it the keyboard. Esc ends the program.</p>
                </div>
                <pre class="flow-runner-pane idle" data-pane="output">Click Run to compile and execute.</pre>
                <pre class="flow-runner-pane" data-pane="ast" hidden></pre>
                <pre class="flow-runner-pane" data-pane="c" hidden></pre>
                <pre class="flow-runner-pane" data-pane="mlir" hidden></pre>
            </div>
        </div>
        <div class="flow-runner-hint"><kbd>⌘</kbd>+<kbd>Enter</kbd> to run · Output is the browser interpreter · C and MLIR are flowc, compiled to WebAssembly</div>
    `;

    const original = source.trim();
    const editor = createFlowEditor(original, { label: 'Flow source code' });
    wrap.querySelector('[data-editor-slot]').appendChild(editor.el);
    const textarea = editor.input;

    const dot = wrap.querySelector('[data-dot]');
    const status = wrap.querySelector('[data-status]');
    const panes = {
        output: wrap.querySelector('[data-pane="output"]'),
        ast: wrap.querySelector('[data-pane="ast"]'),
        c: wrap.querySelector('[data-pane="c"]'),
        mlir: wrap.querySelector('[data-pane="mlir"]'),
    };

    let activeTab = 'output';

    const windowBox = wrap.querySelector('[data-window]');
    const runButton = wrap.querySelector('[data-run]');
    let hasWindow = false;

    function showWindow(on) {
        hasWindow = on;
        windowBox.hidden = !on || activeTab !== 'output';
    }

    // The C and MLIR panes hold what flowc emits for the source in the
    // editor. The compiler loads on the first visit to either pane.
    const emitted = { c: null, mlir: null };

    function showEmitted(name) {
        if (name !== 'c' && name !== 'mlir') return;
        const code = textarea.value;
        if (emitted[name] === code) return;
        emitted[name] = code;
        if (!window.FlowcWasm) {
            panes[name].textContent = 'The compiler is not published beside this page.';
            return;
        }
        window.FlowcWasm.fill(panes[name], code, name).catch(() => { emitted[name] = null; });
    }

    function setTab(name) {
        showEmitted(name);
        activeTab = name;
        wrap.querySelectorAll('.flow-runner-tab').forEach((t) => {
            t.classList.toggle('active', t.dataset.tab === name);
        });
        Object.entries(panes).forEach(([key, el]) => {
            el.hidden = key !== name;
        });
        windowBox.hidden = !hasWindow || name !== 'output';
    }

    wrap.querySelectorAll('.flow-runner-tab').forEach((btn) => {
        btn.addEventListener('click', () => setTab(btn.dataset.tab));
    });

    function setState(state, message) {
        dot.className = 'flow-runner-dot' + (state ? ` ${state}` : '');
        status.textContent = message;
    }

    function run() {
        if (!window.FlowCompile) {
            panes.output.textContent = 'Compile engine not loaded.';
            panes.output.className = 'flow-runner-pane error';
            setState('err', 'Missing engine');
            return;
        }

        stopLiveFlowProgram();
        showWindow(false);
        setState('running', 'Running…');
        const code = textarea.value;
        if (/^\s*import\b/m.test(code)) {
            runWithImports(code);
            return;
        }
        window.requestAnimationFrame(() => showResult(FlowCompile.run(code), code));
    }

    // A program with imports: the standard library comes from the compiler's
    // own files, and a program that opens a window runs a frame at a time.
    function runWithImports(code) {
        const live = { stop() { this.stopped = true; } };
        liveFlowProgram = live;
        if (!window.FlowcWasm || !window.FlowGfx) {
            showResult(FlowCompile.run(code), code);
            return;
        }
        setState('running', 'Loading the library…');
        window.FlowcWasm.library().then((resolve) => {
            if (live.stopped) return;
            const gfx = window.FlowGfx.create(wrap.querySelector('[data-canvas]'), {
                onOpen() {
                    setTab('output');
                    showWindow(true);
                    runButton.textContent = 'Stop';
                    panes.output.textContent = '';
                },
            });
            let shown = '';
            const program = FlowCompile.start(code, {
                resolve,
                gfx,
                nextFrame(fn) {
                    // The page moved on, and the runner is no longer in it.
                    if (!wrap.isConnected) { live.stop(); return; }
                    window.requestAnimationFrame(fn);
                },
                onFrame(output) {
                    if (output === shown) return;
                    shown = output;
                    panes.output.textContent = output;
                    panes.output.className = 'flow-runner-pane success';
                },
                onDone(result) {
                    gfx.close();
                    runButton.textContent = 'Run';
                    if (liveFlowProgram === live) liveFlowProgram = null;
                    if (!result.ok) showWindow(false);
                    showResult(result, code);
                },
            });
            live.stop = () => {
                live.stopped = true;
                program.stop();
                gfx.close();
                runButton.textContent = 'Run';
            };
            // The close button: the program sees it and ends itself. One that
            // does not look is ended for it.
            live.close = () => {
                gfx.requestClose();
                setTimeout(() => {
                    if (liveFlowProgram !== live) return;
                    stopLiveFlowProgram();
                    setState('', 'Stopped');
                }, 500);
            };
            if (!live.stopped && runButton.textContent === 'Run') setState('running', 'Running…');
        }).catch((err) => {
            if (live.stopped) return;
            liveFlowProgram = null;
            panes.output.textContent = `The library could not be loaded: ${err.message}`;
            panes.output.className = 'flow-runner-pane error';
            setState('err', 'Error');
        });
    }

    function showResult(result, code) {
            if (result.unsupported) {
                panes.output.textContent = result.error;
                panes.output.className = 'flow-runner-pane idle';
                panes.ast.textContent = result.ast || '';
                showEmitted(activeTab);
                setState('', 'Native only');
                setTab('output');
                if (typeof options.onResult === 'function') options.onResult(result, code);
                return;
            }
            if (!result.ok) {
                panes.output.textContent = `Error: ${result.error}`;
                panes.output.className = 'flow-runner-pane error';
                panes.ast.textContent = result.ast || '';
                showEmitted(activeTab);
                setState('err', 'Error');
                setTab('output');
                if (typeof options.onResult === 'function') options.onResult(result, code);
                return;
            }

            panes.output.textContent = result.output;
            panes.output.className = 'flow-runner-pane success';
            panes.ast.textContent = result.ast;
            showEmitted(activeTab);
            setState('ok', result.exitCode === 0
                ? 'Exited 0'
                : `Exited ${result.exitCode}`);
            if (activeTab === 'ast' && !panes.ast.textContent) {
                setTab('output');
            }
            if (typeof options.onResult === 'function') options.onResult(result, code);
    }

    runButton.addEventListener('click', () => {
        if (runButton.textContent === 'Stop' && liveFlowProgram && liveFlowProgram.close) {
            liveFlowProgram.close();
            return;
        }
        run();
    });
    wrap.querySelector('[data-reset]').addEventListener('click', () => {
        if (runButton.textContent === 'Stop' || status.textContent.startsWith('Loading')) {
            stopLiveFlowProgram();
        }
        showWindow(false);
        editor.value = original;
        panes.output.textContent = 'Click Run to compile and execute.';
        panes.output.className = 'flow-runner-pane idle';
        panes.ast.textContent = '';
        panes.c.textContent = '';
        panes.mlir.textContent = '';
        emitted.c = null;
        emitted.mlir = null;
        setState('', 'Ready');
        setTab('output');
    });

    // Tab handling lives in the editor; this only adds the run shortcut.
    textarea.addEventListener('keydown', (e) => {
        if ((e.metaKey || e.ctrlKey) && e.key === 'Enter') {
            e.preventDefault();
            run();
        }
    });

    if (options.autorun) {
        setTimeout(run, 80);
    }

    wrap.flowEditor = editor;
    return wrap;
}

function shouldMakeInteractive(codeEl, options) {
    if (codeEl.classList.contains('run') || codeEl.classList.contains('interactive')) {
        return true;
    }
    if (options.autoMain && /function\s+main\s*\(/.test(codeEl.textContent)) {
        return true;
    }
    return false;
}

function initTutorialRunners(container, options = {}) {
    if (!container || !window.FlowCompile) return;

    const blocks = container.querySelectorAll('pre > code.language-flow');
    blocks.forEach((codeEl) => {
        if (!shouldMakeInteractive(codeEl, options)) return;

        const pre = codeEl.parentElement;
        if (!pre || pre.dataset.flowRunner) return;
        pre.dataset.flowRunner = '1';

        const source = codeEl.textContent;
        const runner = createFlowRunner(source, {
            title: options.title,
            autorun: options.autorun && codeEl.classList.contains('run'),
        });
        pre.replaceWith(runner);
    });
}

function loadTutorialProgress() {
    try {
        return JSON.parse(localStorage.getItem(TUTORIAL_PROGRESS_KEY) || '{}');
    } catch {
        return {};
    }
}

function saveTutorialProgress(map) {
    localStorage.setItem(TUTORIAL_PROGRESS_KEY, JSON.stringify(map));
}

function normalizeOutput(text) {
    return String(text || '').replace(/\r\n/g, '\n').trim();
}

function escapeText(value) {
    return String(value).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

/**
 * Renders the program's structure as explained, clickable steps. Hovering or
 * focusing a step lights up the lines it describes in the editor.
 */
function renderWalkthrough(container, code, runner) {
    const steps = analyzeFlowProgram(code);
    if (!steps.length) {
        container.hidden = true;
        return;
    }
    container.hidden = false;

    const lineWord = (s, e) => (s === e ? `line ${s}` : `lines ${s} to ${e}`);

    container.innerHTML = `
        <div class="walk-head">
            <h2>How this program is built</h2>
            <p>Hover a step to light up the lines it describes.</p>
        </div>
        <ol class="walk-steps">
            ${steps.map((step, i) => `
                <li class="walk-step" data-start="${step.start}" data-end="${step.end}" tabindex="0">
                    <span class="walk-index">${i + 1}</span>
                    <div class="walk-body">
                        <p class="walk-title">
                            <span class="walk-kind walk-kind-${step.kind}">${step.label}</span>
                            <code>${escapeText(step.title)}</code>
                            <span class="walk-lines">${lineWord(step.start, step.end)}</span>
                        </p>
                        <p class="walk-detail">${escapeText(step.detail)}</p>
                        ${step.sub.length ? `
                            <ul class="walk-sub">
                                ${step.sub.map((s) => `
                                    <li class="walk-step" data-start="${s.start}" data-end="${s.end}" tabindex="0">
                                        <code>${escapeText(s.title)}</code>
                                        <span class="walk-detail">${escapeText(s.detail)}</span>
                                        <span class="walk-lines">${lineWord(s.start, s.end)}</span>
                                    </li>
                                `).join('')}
                            </ul>
                        ` : ''}
                    </div>
                </li>
            `).join('')}
        </ol>
    `;

    const editor = runner?.flowEditor;
    if (!editor) return;

    container.querySelectorAll('.walk-step').forEach((el) => {
        const start = Number(el.dataset.start);
        const end = Number(el.dataset.end);
        const on = (e) => {
            e.stopPropagation();
            container.querySelectorAll('.walk-step.lit').forEach((n) => n.classList.remove('lit'));
            el.classList.add('lit');
            editor.highlightLines(start, end);
        };
        const off = () => {
            el.classList.remove('lit');
            editor.clearHighlight();
        };
        el.addEventListener('mouseenter', on);
        el.addEventListener('mouseleave', off);
        el.addEventListener('focus', on);
        el.addEventListener('blur', off);
    });
}

function initTutorialsApp(root) {
    const sidebar = root.querySelector('[data-lessons]');
    const main = root.querySelector('[data-lesson-main]');
    const trackBar = root.querySelector('[data-tracks]');
    const progressEl = root.querySelector('[data-progress]');
    if (!sidebar || !main) return;

    const TRACKS = [
        { id: 'all', label: 'All' },
        { id: 'beginner', label: 'Beginner' },
        { id: 'control', label: 'Control' },
        { id: 'functions', label: 'Functions' },
        { id: 'pipelines', label: 'Pipelines' },
        { id: 'structs', label: 'Structs' },
        { id: 'arrays', label: 'Arrays' },
        { id: 'spans', label: 'Spans' },
        { id: 'strings', label: 'Strings' },
        { id: 'pointers', label: 'Pointers' },
        { id: 'memory', label: 'Memory' },
        { id: 'errors', label: 'Errors' },
        { id: 'intermediate', label: 'Intermediate' },
        { id: 'concurrency', label: 'Concurrency' },
        { id: 'algorithms', label: 'Algorithms' },
        { id: 'systems', label: 'Systems' },
        { id: 'effects-basics', label: 'Effects' },
        { id: 'autodiff-basics', label: 'Autodiff' },
        { id: 'ml-on-macbook', label: 'ML on MacBook' },
        { id: 'audio-basics', label: 'Audio' },
        { id: 'rt-audio', label: 'RT Audio' },
        { id: 'advanced', label: 'Advanced' },
        { id: 'wasm', label: 'WASM' },
        { id: 'evolution', label: 'Evolution' },
        { id: 'dynamics', label: 'Dynamics' },
        { id: 'gfx-basics', label: 'Graphics' },
        { id: 'shaders', label: 'Shaders' },
        { id: 'game-ai', label: 'Game AI' },
        { id: 'domains', label: 'Domains' },
        { id: 'projects', label: 'Projects' },
    ];

    fetch('exercises.json')
        .then((r) => {
            if (!r.ok) throw new Error(`exercises.json ${r.status}`);
            return r.json();
        })
        .then((data) => {
            const lessons = data.lessons || [];
            let activeTrack = 'beginner';
            let activeId = null;
            let progress = loadTutorialProgress();

            function filteredLessons() {
                if (activeTrack === 'all') return lessons;
                return lessons.filter((l) => l.track === activeTrack);
            }

            function updateProgressUi() {
                if (!progressEl) return;
                const done = lessons.filter((l) => progress[l.id]).length;
                const pct = lessons.length ? Math.round((done / lessons.length) * 100) : 0;
                progressEl.innerHTML = `
                    <div class="tutorials-progress-bar"><span style="width:${pct}%"></span></div>
                    <span class="tutorials-progress-label">${done} / ${lessons.length} completed</span>
                `;
            }

            function markComplete(id) {
                progress[id] = true;
                saveTutorialProgress(progress);
                updateProgressUi();
                renderSidebar();
            }

            function renderTracks() {
                if (!trackBar) return;
                trackBar.innerHTML = '';
                for (const track of TRACKS) {
                    const count = track.id === 'all'
                        ? lessons.length
                        : lessons.filter((l) => l.track === track.id).length;
                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'tutorials-track' + (track.id === activeTrack ? ' active' : '');
                    btn.textContent = `${track.label} (${count})`;
                    btn.addEventListener('click', () => {
                        activeTrack = track.id;
                        const list = filteredLessons();
                        if (!list.some((l) => l.id === activeId)) {
                            activeId = list[0]?.id || null;
                        }
                        renderTracks();
                        renderSidebar();
                        if (activeId) renderLesson(activeId);
                    });
                    trackBar.appendChild(btn);
                }
            }

            function renderSidebar() {
                sidebar.innerHTML = '';
                const list = filteredLessons();
                let currentSection = '';

                for (const lesson of list) {
                    if (lesson.section && lesson.section !== currentSection) {
                        currentSection = lesson.section;
                        const h = document.createElement('h3');
                        h.className = 'tutorials-section';
                        h.textContent = currentSection;
                        sidebar.appendChild(h);
                    }

                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'tutorials-lesson'
                        + (lesson.id === activeId ? ' active' : '')
                        + (progress[lesson.id] ? ' done' : '');
                    btn.dataset.id = lesson.id;
                    btn.innerHTML = `
                        <span class="tutorials-lesson-mark">${progress[lesson.id] ? '✓' : '○'}</span>
                        <span class="tutorials-lesson-title">${lesson.title}</span>
                    `;
                    btn.addEventListener('click', () => renderLesson(lesson.id));
                    sidebar.appendChild(btn);
                }

                if (!list.length) {
                    sidebar.innerHTML = '<p class="tutorials-empty">No lessons in this track.</p>';
                }
            }

            function renderLesson(id) {
                const list = filteredLessons();
                const lesson = lessons.find((l) => l.id === id);
                if (!lesson) return;
                activeId = id;
                const idx = list.findIndex((l) => l.id === id);
                const prev = idx > 0 ? list[idx - 1] : null;
                const next = idx >= 0 && idx < list.length - 1 ? list[idx + 1] : null;

                renderSidebar();

                const expected = window.FlowCompile
                    ? normalizeOutput(FlowCompile.run(lesson.code).output)
                    : '';

                main.innerHTML = `
                    <div class="tutorials-meta">
                        <span class="tutorials-track-badge">${lesson.track}</span>
                        <span class="tutorials-meta-sep">·</span>
                        <span>${lesson.section || ''}</span>
                        ${progress[lesson.id] ? '<span class="tutorials-done-pill">Completed</span>' : ''}
                    </div>
                    <h1>${lesson.title}</h1>
                    <p class="tutorials-lead">${lesson.description || 'Edit the code and click Run.'}</p>
                    <div class="tutorials-walkthrough" data-walkthrough hidden></div>
                    <div data-runner-slot></div>
                    <div class="tutorials-check" data-check hidden></div>
                    <div class="tutorials-nav">
                        <button type="button" class="flow-runner-btn" data-prev ${prev ? '' : 'disabled'}>← ${prev ? prev.title : 'Previous'}</button>
                        <button type="button" class="flow-runner-btn flow-runner-btn-primary" data-next ${next ? '' : 'disabled'}>${next ? next.title : 'Next'} →</button>
                    </div>
                `;

                const slot = main.querySelector('[data-runner-slot]');
                const check = main.querySelector('[data-check]');
                const runner = createFlowRunner(lesson.code, {
                    title: `${lesson.track} · live`,
                    onResult(result) {
                        if (result.unsupported) {
                            check.hidden = false;
                            check.className = 'tutorials-check hint';
                            check.textContent = result.error;
                            return;
                        }
                        if (!result.ok) {
                            check.hidden = false;
                            check.className = 'tutorials-check fail';
                            check.textContent = 'Compile or run failed. Fix the error and try again.';
                            return;
                        }
                        const got = normalizeOutput(result.output);
                        const matched = !expected || got === expected || got.includes(expected.slice(0, Math.min(40, expected.length)));
                        check.hidden = false;
                        if (matched) {
                            check.className = 'tutorials-check pass';
                            check.textContent = 'Output looks good. Lesson marked complete.';
                            markComplete(lesson.id);
                        } else {
                            check.className = 'tutorials-check hint';
                            check.innerHTML = `Ran successfully. Starter output was:<pre>${expected.replace(/</g, '&lt;')}</pre>`;
                            markComplete(lesson.id);
                        }
                    },
                });
                slot.appendChild(runner);
                renderWalkthrough(main.querySelector('[data-walkthrough]'), lesson.code, runner);

                main.querySelector('[data-prev]')?.addEventListener('click', () => {
                    if (prev) renderLesson(prev.id);
                });
                main.querySelector('[data-next]')?.addEventListener('click', () => {
                    if (next) renderLesson(next.id);
                });

                const url = new URL(window.location.href);
                url.hash = id;
                history.replaceState(null, '', url.pathname + url.search + url.hash);
            }

            const fromHash = decodeURIComponent(window.location.hash.slice(1) || '');
            if (fromHash && lessons.some((l) => l.id === fromHash)) {
                activeId = fromHash;
                activeTrack = lessons.find((l) => l.id === fromHash)?.track || 'beginner';
            } else {
                activeId = filteredLessons()[0]?.id || lessons[0]?.id;
            }

            renderTracks();
            updateProgressUi();
            renderSidebar();
            if (activeId) renderLesson(activeId);
        })
        .catch((err) => {
            main.innerHTML = `<p class="error-msg">Could not load tutorials: ${err.message}</p>`;
        });
}
