/*
 * The window of a Flow program that runs in the page.
 *
 * site/flow-compile.js runs lib/stdlib/gfx.flow as it is and calls this for
 * the extern functions under it. Pixels, key codes and mouse fields mean what
 * they mean in runtime/gfx_macos.m, so a program needs no change.
 *
 * FlowGfx.create(canvas) gives the host for FlowCompile.start({ gfx }).
 */
(function (global) {
  'use strict';

  // KeyboardEvent.code to the macOS key codes the KEY_ constants hold.
  var KEYS = {
    KeyA: 0, KeyS: 1, KeyD: 2, KeyF: 3, KeyH: 4, KeyG: 5, KeyZ: 6, KeyX: 7,
    KeyC: 8, KeyV: 9, KeyB: 11, KeyQ: 12, KeyW: 13, KeyE: 14, KeyR: 15,
    KeyY: 16, KeyT: 17, Digit1: 18, Digit2: 19, Digit3: 20, Digit4: 21,
    Digit6: 22, Digit5: 23, Equal: 24, Digit9: 25, Digit7: 26, Minus: 27,
    Digit8: 28, Digit0: 29, BracketRight: 30, KeyO: 31, KeyU: 32,
    BracketLeft: 33, KeyI: 34, KeyP: 35, Enter: 36, KeyL: 37, KeyJ: 38,
    Quote: 39, KeyK: 40, Semicolon: 41, Backslash: 42, Comma: 43,
    Slash: 44, KeyN: 45, KeyM: 46, Period: 47, Space: 49,
    Backquote: 50, Backspace: 51, Escape: 53,
    ArrowLeft: 123, ArrowRight: 124, ArrowDown: 125, ArrowUp: 126
  };
  var CURSORS = ['default', 'pointer', 'crosshair', 'ew-resize', 'ns-resize', 'grab', 'grabbing', 'text'];
  var WEIGHTS = [400, 500, 600, 700];
  var BUTTONS = ['left', 'middle', 'right'];

  function create(canvas, options) {
    var onOpen = (options && options.onOpen) || function () {};
    var screen = canvas.getContext('2d');
    // The program draws here. The canvas in the page changes at present().
    var back = document.createElement('canvas');
    var pen = back.getContext('2d');
    var patch = document.createElement('canvas');
    var held = Object.create(null);
    // A key pressed and let go between two frames still counts for one.
    var tapped = Object.create(null);
    var pointer = { x: 0, y: 0, left: 0, right: 0, middle: 0, wheel: 0, inside: 0 };
    var text = '';
    var closed = false;
    var opened = 0;
    var listeners = [];

    function on(type, fn, opts) {
      canvas.addEventListener(type, fn, opts);
      listeners.push([type, fn, opts]);
    }

    function place(ev) {
      var box = canvas.getBoundingClientRect();
      if (!box.width || !box.height) return;
      pointer.x = Math.floor((ev.clientX - box.left) * canvas.width / box.width);
      pointer.y = Math.floor((ev.clientY - box.top) * canvas.height / box.height);
      pointer.inside = pointer.x >= 0 && pointer.y >= 0 &&
        pointer.x < canvas.width && pointer.y < canvas.height ? 1 : 0;
    }

    function colour(r, g, b) { return 'rgb(' + (r & 255) + ',' + (g & 255) + ',' + (b & 255) + ')'; }

    function listen() {
      on('keydown', function (ev) {
        if (ev.metaKey || ev.ctrlKey || ev.altKey) return;
        var code = KEYS[ev.code];
        if (code !== undefined) {
          if (!ev.repeat) tapped[code] = 1;
          held[code] = 1;
          ev.preventDefault();
        }
        if (ev.key === 'Backspace') text += '\b';
        else if (ev.key && Array.from(ev.key).length === 1) text += ev.key;
      });
      on('keyup', function (ev) { delete held[KEYS[ev.code]]; });
      on('paste', function (ev) {
        text += (ev.clipboardData && ev.clipboardData.getData('text')) || '';
      });
      on('blur', function () { held = Object.create(null); });
      on('pointermove', place);
      on('pointerdown', function (ev) {
        place(ev);
        canvas.focus({ preventScroll: true });
        if (BUTTONS[ev.button]) pointer[BUTTONS[ev.button]] = 1;
        try { canvas.setPointerCapture(ev.pointerId); } catch (_) {}
      });
      on('pointerup', function (ev) {
        place(ev);
        if (BUTTONS[ev.button]) pointer[BUTTONS[ev.button]] = 0;
      });
      on('pointercancel', function () { pointer.left = pointer.right = pointer.middle = 0; });
      on('pointerleave', function () { pointer.inside = 0; });
      // The wheel scrolls the page until the window has been clicked.
      on('wheel', function (ev) {
        if (document.activeElement !== canvas) return;
        pointer.wheel += Math.sign(ev.deltaY);
        ev.preventDefault();
      }, { passive: false });
      on('contextmenu', function (ev) { ev.preventDefault(); });
    }

    function release() {
      listeners.forEach(function (l) { canvas.removeEventListener(l[0], l[1], l[2]); });
      listeners = [];
      canvas.style.cursor = '';
    }

    return {
      open: function (w, h, title) {
        release();
        canvas.width = back.width = w;
        canvas.height = back.height = h;
        canvas.setAttribute('aria-label', title);
        pen.fillStyle = '#000';
        pen.fillRect(0, 0, w, h);
        opened = performance.now();
        closed = false;
        listen();
        onOpen(title, w, h);
        canvas.focus({ preventScroll: true });
      },
      close: release,
      // The close button of the window: the program sees it and ends itself.
      requestClose: function () { closed = true; },
      closed: function () { return closed; },
      width: function () { return back.width; },
      height: function () { return back.height; },
      time: function () { return performance.now() - opened; },
      key: function (code) {
        return !!(held[code] || tapped[code]);
      },
      mouse: function () {
        return [pointer.x, pointer.y, pointer.left, pointer.right, pointer.middle,
          pointer.wheel, pointer.inside];
      },
      // Whole characters of what was typed, up to `cap` bytes of UTF-8.
      typed: function (cap) {
        var encoder = new TextEncoder();
        var out = [];
        var taken = 0;
        for (var ch of text) {
          var bytes = encoder.encode(ch);
          if (out.length + bytes.length > cap) break;
          out.push.apply(out, bytes);
          taken += ch.length;
        }
        text = text.slice(taken);
        return out;
      },
      clear: function (r, g, b) {
        pen.fillStyle = colour(r, g, b);
        pen.fillRect(0, 0, back.width, back.height);
      },
      rect: function (x, y, w, h, r, g, b) {
        if (w <= 0 || h <= 0) return;
        pen.fillStyle = colour(r, g, b);
        pen.fillRect(x, y, w, h);
      },
      // The w by h part at (sx, sy) of packed RGB rows `stride` pixels wide.
      image: function (rgb, stride, sx, sy, x, y, w, h) {
        if (patch.width !== w || patch.height !== h) { patch.width = w; patch.height = h; }
        var ink = patch.getContext('2d');
        var image = ink.createImageData(w, h);
        var to = 0;
        for (var row = 0; row < h; row++) {
          var from = ((sy + row) * stride + sx) * 3;
          for (var col = 0; col < w; col++) {
            image.data[to] = rgb[from];
            image.data[to + 1] = rgb[from + 1];
            image.data[to + 2] = rgb[from + 2];
            image.data[to + 3] = 255;
            to += 4;
            from += 3;
          }
        }
        ink.putImageData(image, 0, 0);
        pen.drawImage(patch, x, y);
      },
      // y is the baseline. style is a weight 0 to 3, plus 8 for the
      // monospaced face. Returns the width, and draws when `draw` is set.
      text: function (x, y, string, size, rgb, style, draw) {
        if (size <= 0) return 0;
        pen.font = WEIGHTS[style & 3] + ' ' + size + 'px ' +
          (style & 8 ? 'ui-monospace, Menlo, Consolas, monospace' : 'system-ui, sans-serif');
        if (draw) {
          pen.fillStyle = colour(rgb[0], rgb[1], rgb[2]);
          pen.fillText(string, x, y);
        }
        return Math.ceil(pen.measureText(string).width);
      },
      cursor: function (kind) { canvas.style.cursor = CURSORS[kind] || 'default'; },
      present: function () {
        screen.drawImage(back, 0, 0);
        tapped = Object.create(null);
      }
    };
  }

  global.FlowGfx = { create: create };
})(typeof window !== 'undefined' ? window : globalThis);
