- `flow run`, `flow record` and `flow jit`: two builds at the same time no longer share a half written
  `gfx_record.c`. It is written beside the old file and renamed.
- `flow test-scripts --jobs N` runs N test files at once.
