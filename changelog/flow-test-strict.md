- `flow test --strict` in a project type checks the tests in strict mode, so
  a type error fails the test. `flow compile --backend=mlir --strict` now
  stops at a type error too.
