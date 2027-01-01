# Your first Flow window

From nothing to a window with a moving square. It takes about five minutes.

You need Flow installed. If `flow version` prints a version, you are ready.
If it does not, follow [Quick Start](../getting-started.md) first.

## 1. Make a program

Make a folder and one file in it:

```bash
mkdir hello-flow
cd hello-flow
```

Save this as `main.flow`:

```flow
function main() -> i32 {
    println("Hello from Flow")
    return 0
}
```

Run it:

```bash
flow run main.flow
```

It prints `Hello from Flow`. `flow run` compiles the file to a native binary
and runs it. The number `main` returns is the exit code.

## 2. Open a window

Save this as `window.flow` in the same folder:

```flow from=examples/graphics/first_window.flow
import "stdlib/gfx.flow"

function main() -> i32 {
    let g: Gfx = gfx_open(640, 400, "My first Flow window")
    let mut x: i32 = 40
    let mut dx: i32 = 4
    while gfx_frame_pump(g) {
        if gfx_key_down(g, KEY_LEFT) {
            dx = -4
        }
        if gfx_key_down(g, KEY_RIGHT) {
            dx = 4
        }
        x = x + dx
        if x < 0 or x > 640 - 80 {
            dx = -dx
        }
        gfx_clear(g, 12, 14, 22)
        gfx_fill_rect(g, x, 160, 80, 80, 34, 211, 238)
        gfx_present(g)
        gfx_wait_frame(g, 60)
    }
    gfx_close(g)
    return 0
}
```

On this page, press Run: the window opens beside the code. Click it to give it
the keyboard.

On your machine, run it with `gfx` in place of `run`:

```bash
flow gfx window.flow
```

A 640 by 400 window opens with a cyan square moving across it. Left and Right
steer the square. Esc or the close button quits.

`flow gfx` links the window backend: Cocoa on macOS, SDL2 on Linux and
Windows. `flow run` does not link it, so a program that imports
`stdlib/gfx.flow` needs `flow gfx`.

## 3. What the program does

| Line | What it does |
|---|---|
| `import "stdlib/gfx.flow"` | Brings in the window API |
| `gfx_open(640, 400, "...")` | Opens the window and returns its handle |
| `gfx_frame_pump(g)` | Reads input once per frame. Returns `false` on Esc or close, which ends the loop |
| `gfx_key_down(g, KEY_LEFT)` | True while that key is held |
| `gfx_clear(g, 12, 14, 22)` | Fills the frame with one colour (red, green, blue, each 0 to 255) |
| `gfx_fill_rect(g, x, 160, 80, 80, ...)` | Draws a rectangle: position, size, then colour |
| `gfx_present(g)` | Shows the finished frame |
| `gfx_wait_frame(g, 60)` | Sleeps so the loop runs at 60 frames a second |
| `gfx_close(g)` | Closes the window |

Every Flow game and live simulation is this loop with more drawing in the
middle.

## 4. Record it without a window

The same file runs headless and writes a GIF:

```bash
flow record window.flow --frames 120 --gif window.gif
```

That is how the recordings in the [demo showcase](../demos/overview.md) are
made. It also works on a machine with no display.

## 5. Where next

- [Graphics Basics](gfx-basics.md): mouse input, text, and a full game loop.
- [Evolution](evolution.md): describe a system with `flow` blocks and draw it.
- [Games](../demos/games.md): 25 games written with this API, with source.
- [Shaders](shaders.md): fill the window from a shader.
