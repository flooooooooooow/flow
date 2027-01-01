- `flow run`, `flow compile`, `flow build` and project tests stop at a type
  error. They used to warn and build the program. `--lenient`,
  `FLOWC_LENIENT=1` or a `# flow:lenient - reason` line in the first five
  lines of the file brings the warning back.
