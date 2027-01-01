- A function named like a C library or POSIX function, such as `send`,
  `connect` or `write`, builds on both backends and no longer replaces the
  library's function at link time. It is emitted as `__flowc_libc_<name>`.
  `@flow_api` functions and `--library` units keep plain names.
