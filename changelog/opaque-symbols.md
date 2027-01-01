- CLI: `flow compile --symbol-key FILE` gives private functions opaque names
  in the C and CPU MLIR output, and `--strip` strips the executable. Off by
  default. This hides names and does not stop reverse engineering. See
  `docs/design/symbol-obfuscation.md`.
