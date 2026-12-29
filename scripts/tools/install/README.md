# Flow install

```bash
./flow install --path
```

Symlinks the repo's `flow` and `flow-lsp` into `~/.local/bin` so you can run
`flow` from anywhere. When that directory is missing from your PATH, the
command prints the line to add. It edits no shell profile.

Override the bin dir:

```bash
FLOW_INSTALL_BIN=/usr/local/bin ./flow install --path   # may need write permission
```

Other install commands:

```bash
flow setup     # LLVM and compiler tooling (scripts/tools/install/setup.flow)
flow sync      # the packages of the flow.toml in the current directory
```
