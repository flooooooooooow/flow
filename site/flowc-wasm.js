/*
 * flowc in the page.
 *
 * site/flowc/ holds flowc itself compiled to WebAssembly by
 * `./flow tool flowc_wasm`, from the bootstrap C that every native flowc is
 * built from. FlowcWasm.emit(source, 'c' | 'mlir') runs it on the source in
 * the editor and resolves to what the compiler wrote.
 *
 * Nothing loads until the first call: the compiler and its standard library
 * are a few megabytes.
 */
(function (global) {
  'use strict';

  var here = (document.currentScript && document.currentScript.src) || '';
  var base = here.replace(/[^/]*$/, '') + 'flowc/';
  var ready = null;

  function loadScript(src) {
    return new Promise(function (resolve, reject) {
      var s = document.createElement('script');
      s.src = src;
      s.onload = resolve;
      s.onerror = function () { reject(new Error('Could not load ' + src)); };
      document.head.appendChild(s);
    });
  }

  // The glue script, the compiled module and the stdlib image, fetched once.
  function load() {
    if (!ready) {
      ready = Promise.all([
        loadScript(base + 'flowc.js'),
        fetch(base + 'flowc.wasm').then(function (r) {
          if (!r.ok) throw new Error('flowc.wasm: HTTP ' + r.status);
          return r.arrayBuffer();
        }).then(function (bytes) { return WebAssembly.compile(bytes); }),
        fetch(base + 'flowc.data').then(function (r) {
          if (!r.ok) throw new Error('flowc.data: HTTP ' + r.status);
          return r.arrayBuffer();
        })
      ]).then(function (parts) {
        return { module: parts[1], data: parts[2] };
      }).catch(function (err) { ready = null; throw err; });
    }
    return ready;
  }

  // The source files that ship with the compiler, for programs that import
  // the standard library. Resolves to resolve(name, from), which answers
  // { path, text } or null and looks beside the importing module first.
  var shelf = null;
  function library() {
    if (!shelf) {
      shelf = load().then(function (kit) {
        return global.createFlowc(moduleOptions(kit, function () {}, []));
      }).then(function (m) {
        return function (name, from) {
          var file = /\.flow$/.test(name) ? name : name + '.flow';
          var places = ['/flow/lib/', '/flow/'];
          if (from) places.unshift(from.replace(/[^/]*$/, ''));
          for (var i = 0; i < places.length; i++) {
            var path = m.PATH ? m.PATH.normalize(places[i] + file) : places[i] + file;
            try {
              return { path: path, text: m.FS.readFile(path, { encoding: 'utf8' }) };
            } catch (_) { /* not there */ }
          }
          return null;
        };
      }).catch(function (err) { shelf = null; throw err; });
    }
    return shelf;
  }

  function moduleOptions(kit, say, preRun) {
    return {
      print: say,
      printErr: say,
      locateFile: function (f) { return base + f; },
      getPreloadedPackage: function () { return kit.data; },
      instantiateWasm: function (imports, done) {
        WebAssembly.instantiate(kit.module, imports).then(function (instance) {
          done(instance, kit.module);
        });
        return {};
      },
      preRun: preRun
    };
  }

  // One compiler run. flowc keeps global state, so each run is a new instance
  // of the cached module.
  function emit(source, kind) {
    var mlir = kind === 'mlir';
    var log = [];
    return load().then(function (kit) {
      return global.createFlowc(moduleOptions(kit, function (s) { log.push(s); }, [
        function (m) {
          m.FS.mkdirTree('/work');
          m.FS.writeFile('/work/main.flow', source);
          m.ENV.FLOWC_IN = '/work/main.flow';
          m.ENV.FLOWC_OUT = '/work/out';
          if (mlir) {
            m.ENV.FLOWC_EMIT = 'mlir';
            m.ENV.FLOWC_ROOT = '/flow';
          } else {
            m.ENV.FLOWC_BUNDLE = '1';
            m.ENV.FLOWC_DIR = '/flow';
            m.ENV.FLOWC_LENIENT = '1';
          }
        }
      ]));
    }).then(function (m) {
      var status;
      try { status = m.callMain([]); }
      catch (err) { status = -1; log.push(String((err && err.message) || err)); }
      var text = '';
      try { text = m.FS.readFile('/work/out', { encoding: 'utf8' }); } catch (_) {}
      return {
        ok: status === 0 && text.length > 0,
        text: text,
        log: log.join('\n').replace(/\/work\/main\.flow/g, 'main.flow'),
        status: status
      };
    });
  }

  // Fill a <pre> with the compiler's output for `source`, or with what the
  // compiler said when it refused the program.
  function fill(pre, source, kind) {
    var label = kind === 'mlir' ? 'MLIR' : 'C';
    var ticket = (pre.__flowcTicket || 0) + 1;
    pre.__flowcTicket = ticket;
    pre.textContent = 'Compiling to ' + label + ' with flowc...';
    return emit(source, kind).then(function (r) {
      if (pre.__flowcTicket !== ticket) return r;
      pre.textContent = r.ok ? r.text : ('flowc did not emit ' + label + '.\n\n' + (r.log || 'No diagnostics.'));
      return r;
    }, function (err) {
      if (pre.__flowcTicket === ticket) {
        pre.textContent = 'The compiler could not be loaded: ' + err.message;
      }
      throw err;
    });
  }

  global.FlowcWasm = { emit: emit, fill: fill, load: load, library: library };
})(typeof window !== 'undefined' ? window : globalThis);
