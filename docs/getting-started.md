# Install and run Flow

<!-- Retained fragment URLs for earlier editions. -->
<a id="flow-quickstart"></a>
<a id="3-variables-control-flow-and-loops"></a>
<a id="4-functions-and-structs"></a>
<a id="5-the-flow-part-describe-evolution-directly"></a>
<a id="6-useful-commands"></a>
<a id="7-next-steps"></a>

Install Flow, run a first program, then choose a learning path.

## 1. Install Flow

### Homebrew (macOS / Linux)

```bash
brew tap flooooooooooow/flow
brew install flow
flow version
```

### Build tools

A source installation needs Git and a C compiler. On macOS, install the
Xcode Command Line Tools with `xcode-select --install`. On Debian or Ubuntu,
install `git` and `build-essential` with your package manager.

### Packaging development

The repository also carries packaging definitions under `packaging/`. These are
build-from-checkout specifications, not claims that Flow is published in those
external package repositories.

From a source checkout, the Nix package can be built with:

```bash
nix build ./packaging/nix#flow
./result/bin/flow version
```

A Debian package can be built from the same checkout with:

```bash
flow tool build_deb
```

Arch/AUR and Windows/Scoop publication are deferred until Flow has the matching
supported release artifacts. See [Packaging and distribution](../packaging/README.md)
for status.

### From source

```bash
git clone https://github.com/flooooooooooow/flow.git
cd flow
export PATH="$PWD:$PATH"
flow install --path
```

The requirement is Clang or GCC. `flow run` and `flow compile` use `flowc`, the self-hosted compiler, which the `flow` launcher builds from checked-in C on first use. Python is needed only for the wheel build step of `flow python`.

### Put `flow` on your PATH

The export selects the checkout for this terminal. `flow install --path`
links the checkout's `flow` and `flow-lsp` into `~/.local/bin`, and `flow`
then runs from any folder. Set `FLOW_INSTALL_BIN` to link into another
directory:

```bash
FLOW_INSTALL_BIN=/usr/local/bin flow install --path
```

The command edits no shell profile. If the directory is missing from your
PATH, it prints the line to add:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Add that line to `~/.zshrc` or `~/.bashrc` and open a new terminal. The link
points at this checkout, so `git pull` updates `flow` with no second install.

Verify the installation from a new terminal.

```bash
command -v flow
flow version
```

Flow projects declare dependencies in `flow.toml`. `flow run` synchronizes the
nearest project's dependencies automatically, including local `path`
dependencies. To synchronize explicitly, use:

```bash
flow sync
```

The installed packages and lockfile are local project state and are recreated
from `flow.toml`; they should not be committed.

## 2. Hello, Flow

Create `hello.flow`:

```flow
function main() -> i32 {
    println("Hello, Flow!")
    return 0
}
```

Run it:

```bash
flow run hello.flow
```

You now have a Flow source file compiled through the Flow frontend, emitted as C, compiled to a native executable, and run.

## Continue learning

| Goal | Read |
|---|---|
| Take a short language tour | [Flow in one hour](tutorials/flow-in-one-hour.md) |
| Learn step by step | [The Flow Book](book/README.md) |
| Build something specific | [Build with Flow](guides/README.md) |
| Look up a command | [Command reference](book/appendix-c-command-reference.md) |

## Commands and projects

Use the [command reference](book/appendix-c-command-reference.md) for compile,
run, test, and formatting options.
[Modules and interoperation](book/11-modules-packages-and-interop.md) covers
`flow.toml`, native dependencies, and project setup.

## Troubleshooting

If `flow` is not found after a source checkout, repeat the PATH export from the checkout root and follow [Put `flow` on your PATH](#put-flow-on-your-path). If Clang/GCC is missing, install Xcode Command Line Tools on macOS with `xcode-select --install`, or `build-essential` on Debian/Ubuntu.

`FLOW_HOST=python` is retired. If an old command or shell profile sets it, `flow` stops with an error. Remove the setting and run the command again.

For help opening a terminal or creating a source file, see
[Terminal help](start-here.md).
