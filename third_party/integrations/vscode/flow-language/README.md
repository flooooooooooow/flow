# FLOW Language for VS Code & Cursor

Syntax, snippets, formatter, debug, test explorer, tasks, and LSP for
[FLOW](https://github.com/flooooooooooow/flow).

## Features (0.4)

| Area | What you get |
|------|----------------|
| Language | `.flow` grammar, icons, folding, bracket colorization |
| Syntax | derive templates and functions, enum payloads, `let ... else`, `?`, test blocks, refinement types, task blocks, `defer`, capability state |
| LSP | hover, go-to-def, refs, rename, completions, **format**, highlights, diagnostics, idiom quick fixes (native server: `flow lsp`) |
| Edit | rich snippets; format on save (default) |
| Run | **Run** / **Compile** title buttons; `Cmd+Shift+R` / `B` |
| Debug | **Debug Current File** → build `-g` binary → CodeLLDB / cppdbg / terminal `lldb` |
| Test | Testing view: `tests/**/*.flow`, `tests/unit`, CLI suites |
| Themes | install **Flow Pack** for Flow Dark / Dim + CodeLLDB |

## Install

### From the marketplace (once published)

Search **"FLOW Language"** by `quilio`, or:

```bash
cursor --install-extension quilio.flow-language
code --install-extension quilio.flow-language
```

### From this repo

```bash
cd third_party/integrations/vscode
./install-local.sh
```

Reload the window. Optional: install CodeLLDB when prompted, or:

```bash
cursor --install-extension vadimcn.vscode-lldb
```

### Publishing

See `PUBLISH.md` (Open VSX under the `quilio` namespace).

## Commands

| Command | Shortcut |
|---------|----------|
| FLOW: Run Current File | `Cmd+Shift+R` |
| FLOW: Compile Current File | `Cmd+Shift+B` |
| FLOW: Debug Current File | `Cmd+Shift+D` |
| FLOW: Format Current File | Format Document |
| FLOW: Restart Language Server | - |
| FLOW: Refresh Test Explorer | - |

## Settings

| Setting | Purpose |
|---------|---------|
| `flow.repoPath` | Flow checkout (auto-detected here) |
| `flow.pythonPath` | Python for the debug transpile step |
| `flow.lspPath` | Optional language server executable (default: `flow lsp`, the native server) |

## Related

- `flow-themes`: Flow Dark / Flow Dim
- `flow-pack`: language + themes + CodeLLDB
