- `flow` keeps the C of each module of a program and reads it back while the module, the signatures
  it sees and the compiler are unchanged. `FLOWC_EMIT_REUSE=0` turns it off, and
  `FLOWC_EMIT_REUSE=verify` emits every module and compares it with the stored C. A direct `flowc`
  run without a build id is unchanged. See #2377.
