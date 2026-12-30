// Draws the command lists that the Flow module writes, on 2D and WebGL2 canvases.
const CAPS = ['butt', 'round', 'square'], JOINS = ['miter', 'round', 'bevel'];
const ALIGN = ['left', 'center', 'right'], BASE = ['alphabetic', 'top', 'middle', 'bottom'];
const UV = `#version 300 es
out vec2 v_uv;
void main() { vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2); v_uv = p; gl_Position = vec4(p * 2. - 1., 0., 1.); }`;

export function inkFor(memory, shaders) {
  const text = new TextDecoder(), sheets = new Map();
  let u32 = new Uint32Array(memory.buffer), f32 = new Float32Array(memory.buffer);
  const word = (at, n) => text.decode(new Uint8Array(memory.buffer, at, n));

  // The canvas a list is for. Its name is a constant, so its address is too.
  function sheet(id) {
    if (!sheets.has(id)) {
      const bytes = new Uint8Array(memory.buffer);
      const canvas = document.querySelector(word(id, bytes.indexOf(0, id) - id));
      sheets.set(id, { canvas, slots: new Map(), programs: new Map(), textures: new Map(), buffers: new Map() });
    }
    return sheets.get(id);
  }

  const css = (c) => `rgba(${c[0]},${c[1]},${c[2]},${c[3]})`;
  function gradient(g, at, n) {
    for (let i = 0; i + 4 < n; i += 5) {
      g.addColorStop(Math.min(1, Math.max(0, f32[at + i])), css([f32[at + i + 1], f32[at + i + 2], f32[at + i + 3], f32[at + i + 4]].map((x, k) => (k < 3 ? Math.round(x) : x))));
    }
    return g;
  }

  function program(s, gl, slot, vertex, fragment) {
    const make = (kind, source) => {
      const shader = gl.createShader(kind);
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) console.error(gl.getShaderInfoLog(shader));
      return shader;
    };
    const p = gl.createProgram();
    gl.attachShader(p, make(gl.VERTEX_SHADER, vertex));
    gl.attachShader(p, make(gl.FRAGMENT_SHADER, fragment));
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) console.error(gl.getProgramInfoLog(p));
    s.programs.set(slot, { p, at: new Map() });
  }

  return function draw(id, at, count) {
    if (u32.buffer !== memory.buffer) { u32 = new Uint32Array(memory.buffer); f32 = new Float32Array(memory.buffer); }
    const s = sheet(id);
    if (!s.canvas) return;
    let i = at >> 2;
    const end = i + count;
    let c = s.ctx, gl = s.gl, target = s.canvas, now = s.now;
    if (!c && !gl) {
      if (u32[i] >= 50) gl = s.gl = s.canvas.getContext('webgl2', { alpha: true, antialias: false, premultipliedAlpha: true });
      else c = s.ctx = s.canvas.getContext('2d');
      if (!c && !gl) return;
      if (gl) s.none = gl.createVertexArray(), s.vao = gl.createVertexArray();
    }
    const F = () => f32[i++], U = () => u32[i++], S = () => { const p = U(), n = U(); return word(p, n); };
    const place = (name) => { if (!now.at.has(name)) now.at.set(name, gl.getUniformLocation(now.p, name)); return now.at.get(name); };
    while (i < end) {
      const op = U();
      switch (op) {
        case 1: { const w = F(), h = F(), k = F(), W = Math.max(1, Math.round(w * k)), H = Math.max(1, Math.round(h * k)); if (target.width !== W || target.height !== H) { target.width = W; target.height = H; } else c.reset(); c.setTransform(k, 0, 0, k, 0, 0); break; }
        case 2: c.clearRect(F(), F(), F(), F()); break;
        case 3: c.fillRect(F(), F(), F(), F()); break;
        case 4: c.strokeRect(F(), F(), F(), F()); break;
        case 5: c.beginPath(); break;
        case 6: c.closePath(); break;
        case 7: c.moveTo(F(), F()); break;
        case 8: c.lineTo(F(), F()); break;
        case 9: c.quadraticCurveTo(F(), F(), F(), F()); break;
        case 10: c.bezierCurveTo(F(), F(), F(), F(), F(), F()); break;
        case 11: c.arc(F(), F(), Math.max(0, F()), F(), F(), U() !== 0); break;
        case 12: c.ellipse(F(), F(), Math.max(0, F()), Math.max(0, F()), F(), F(), F(), U() !== 0); break;
        case 13: c.rect(F(), F(), F(), F()); break;
        case 14: c.roundRect(F(), F(), F(), F(), Math.max(0, F())); break;
        case 15: c.fill(); break;
        case 16: c.stroke(); break;
        case 17: c.clip(); break;
        case 18: c.save(); break;
        case 19: c.restore(); break;
        case 20: c.translate(F(), F()); break;
        case 21: c.rotate(F()); break;
        case 22: c.scale(F(), F()); break;
        case 23: c.setTransform(F(), F(), F(), F(), F(), F()); break;
        case 24: c.fillStyle = css([U(), U(), U(), F()]); break;
        case 25: c.strokeStyle = css([U(), U(), U(), F()]); break;
        case 26: c.fillStyle = S(); break;
        case 27: c.strokeStyle = S(); break;
        case 28: c.lineWidth = F(); break;
        case 29: c.lineCap = CAPS[U()]; break;
        case 30: c.lineJoin = JOINS[U()]; break;
        case 31: { const a = F(), b = F(); c.setLineDash(a > 0 || b > 0 ? [a, b] : []); break; }
        case 32: c.globalAlpha = Math.min(1, Math.max(0, F())); break;
        case 33: c.globalCompositeOperation = S(); break;
        case 34: c.font = S(); break;
        case 35: c.textAlign = ALIGN[U()]; break;
        case 36: c.textBaseline = BASE[U()]; break;
        case 37: { const t = S(); c.fillText(t, F(), F()); break; }
        case 38: { const t = S(); c.strokeText(t, F(), F()); break; }
        case 39: c.shadowBlur = F(); c.shadowOffsetX = F(); c.shadowOffsetY = F(); c.shadowColor = S(); break;
        case 40: { const g = c.createLinearGradient(F(), F(), F(), F()); g.addColorStop(0, S()); g.addColorStop(1, S()); c.fillStyle = g; break; }
        case 41: { const g = c.createRadialGradient(F(), F(), F(), F(), F(), F()); g.addColorStop(0, S()); g.addColorStop(1, S()); c.fillStyle = g; break; }
        case 42: {
          const slot = U(), w = U(), h = U();
          let paper = s.slots.get(slot);
          if (!paper || paper.width !== w || paper.height !== h) { // an old sheet keeps its drawing
            paper = document.createElement('canvas');
            paper.width = w; paper.height = h;
            s.slots.set(slot, paper);
          }
          s.back = [target, c];
          target = paper; c = paper.getContext('2d');
          c.setTransform(1, 0, 0, 1, 0, 0);
          break;
        }
        case 43: [target, c] = s.back; break;
        case 44: { const p = s.slots.get(U()), x = F(), y = F(), w = F(), h = F(); if (p) c.drawImage(p, x, y, w, h); break; }
        case 45: { const p = s.slots.get(U()), a = [F(), F(), F(), F(), F(), F(), F(), F()]; if (p && a[2] > 0 && a[3] > 0) c.drawImage(p, ...a); break; }
        case 46: { let p = U() >> 2; const n = U(); const dots = new Path2D(); for (let k = 0; k + 3 < n; k += 4) dots.rect(f32[p++], f32[p++], f32[p++], f32[p++]); c.fill(dots); break; }
        case 47: { const g = c.createLinearGradient(F(), F(), F(), F()), p = U() >> 2; c.fillStyle = gradient(g, p, U()); break; }
        case 48: { const g = c.createRadialGradient(F(), F(), F(), F(), F(), F()), p = U() >> 2; c.fillStyle = gradient(g, p, U()); break; }
        case 49: c.filter = S(); break;
        case 50: { const w = F(), h = F(), k = F(), W = Math.max(1, Math.round(w * k)), H = Math.max(1, Math.round(h * k)); if (target.width !== W || target.height !== H) { target.width = W; target.height = H; } gl.viewport(0, 0, W, H); gl.bindVertexArray(s.none); break; }
        case 51: { const slot = U(); program(s, gl, slot, UV, shaders[S()]); break; }
        case 52: { const slot = U(), v = S(), f = S(); program(s, gl, slot, shaders[v], shaders[f]); break; }
        case 53: {
          const slot = U(), w = U(), h = U(), p = U(), n = U(), smooth = U(), wrap = U(), t = gl.createTexture();
          s.textures.set(slot, t);
          gl.bindTexture(gl.TEXTURE_2D, t);
          gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array(memory.buffer, p, n));
          gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, smooth ? gl.LINEAR : gl.NEAREST);
          gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, smooth ? gl.LINEAR : gl.NEAREST);
          gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, wrap ? gl.REPEAT : gl.CLAMP_TO_EDGE);
          gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, wrap ? gl.REPEAT : gl.CLAMP_TO_EDGE);
          break;
        }
        case 54: { const slot = U(), w = U(), h = U(), p = U(), n = U(); gl.bindTexture(gl.TEXTURE_2D, s.textures.get(slot)); gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array(memory.buffer, p, n)); break; }
        case 55: { const slot = U(), p = U(), n = U(), live = U(), b = gl.createBuffer(); s.buffers.set(slot, b); gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(memory.buffer, p, n), live ? gl.DYNAMIC_DRAW : gl.STATIC_DRAW); break; }
        case 56: { const slot = U(), skip = U(), p = U(), n = U(); gl.bindBuffer(gl.ARRAY_BUFFER, s.buffers.get(slot)); gl.bufferSubData(gl.ARRAY_BUFFER, skip, new Float32Array(memory.buffer, p, n)); break; }
        case 57: { const slot = U(), where = U(), size = U(), stride = U(), skip = U(); gl.bindVertexArray(s.vao); gl.bindBuffer(gl.ARRAY_BUFFER, s.buffers.get(slot)); gl.enableVertexAttribArray(where); gl.vertexAttribPointer(where, size, gl.FLOAT, false, stride, skip); gl.bindVertexArray(s.none); break; }
        case 58: now = s.now = s.programs.get(U()); gl.useProgram(now.p); break;
        case 59: { const unit = U(), slot = U(), name = S(); gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, s.textures.get(slot)); gl.uniform1i(place(name), unit); gl.activeTexture(gl.TEXTURE0 + unit); break; }
        case 60: gl.uniform1f(place(S()), F()); break;
        case 61: gl.uniform2f(place(S()), F(), F()); break;
        case 62: gl.uniform3f(place(S()), F(), F(), F()); break;
        case 63: gl.uniform4f(place(S()), F(), F(), F(), F()); break;
        case 64: gl.uniform1i(place(S()), U() | 0); break;
        case 65: { const n = place(S()), p = U() >> 2; gl.uniform1fv(n, f32.subarray(p, p + U())); break; }
        case 66: { const n = place(S()), p = U() >> 2; gl.uniform4fv(n, f32.subarray(p, p + U())); break; }
        case 67: gl.clearColor(F(), F(), F(), F()); gl.clear(gl.COLOR_BUFFER_BIT); break;
        case 68: { const how = U(); if (how) { gl.enable(gl.BLEND); gl.blendFunc(how === 1 ? gl.SRC_ALPHA : gl.ONE, gl.ONE_MINUS_SRC_ALPHA); } else gl.disable(gl.BLEND); break; }
        case 69: gl.bindVertexArray(s.none); gl.drawArrays(gl.TRIANGLES, 0, 3); break;
        case 70: { U(); const first = U(), n = U(); gl.bindVertexArray(s.vao); gl.drawArrays(gl.POINTS, first, n); break; }
        default: throw Error('unknown command ' + op);
      }
    }
  };
}
