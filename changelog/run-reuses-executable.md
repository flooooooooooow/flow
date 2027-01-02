- `flow run`: a program that emits the same C as before runs the executable
  built last time, without the C compiler (#2593). `FLOW_RUN_CACHE=0` always
  builds. With MLIR, and for programs with local headers, native packages or
  graphics and GPU backends, every run still builds.
