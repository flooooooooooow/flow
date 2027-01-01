- `FLOWC_EMIT_REUSE=1` keeps the C of each module of a program and reads it back while the module,
  the signatures it sees and the compiler are unchanged. `FLOWC_EMIT_REUSE=verify` emits every
  module and compares it with the stored C. The default build does not change. See #2593.
