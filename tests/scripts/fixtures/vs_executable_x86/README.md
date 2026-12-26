# Private authored byte contract fixture

Supply a Flow program with one exported `increment(x: u8) -> u8` function
that returns `x + N` for a decimal byte literal `N`. Use only the declaration
and whitespace. Select the approved postcondition separately. The sidecar
must contain exactly one line of the form `ensures result == (x + N) % 256`,
followed by a newline.

Run from the repository root on Linux x86-64 with LLVM and MLIR 22 tools
(`clang`, `mlir-opt`, `mlir-translate`), GNU `ld`, `sha256sum`, and the
regular repository build prerequisites. Put the LLVM tools on `PATH` or
set `LLVM_PATH` to the directory containing the three executables.

```sh
fixtures=tests/scripts/fixtures/vs_executable_x86
compiler="$(./flow tool compiler/scripts/flowc_host.flow)"
checker="$(./flow tool --path "$fixtures/contract.flow")"
producer="$(./flow tool --path "$fixtures/contract_producer.flow")"
scratch="$(mktemp -d)"

"$producer" "$fixtures/increment.flow" "$fixtures/increment.contract" \
  "$compiler" "$checker" "$scratch/one"
"$checker" "$fixtures/increment.flow" "$fixtures/increment.contract" \
  "$compiler" "$scratch/one"
"$scratch/one/program"

"$producer" "$fixtures/add_two.flow" "$fixtures/add_two.contract" \
  "$compiler" "$checker" "$scratch/two"
"$checker" "$fixtures/add_two.flow" "$fixtures/add_two.contract" \
  "$compiler" "$scratch/two"
"$scratch/two/program"
```

The producer writes `program.mlir`, `program`, and `receipt` in a new
evidence directory. Its receipt is a candidate claim. The replay caller
chooses the source, approved sidecar, compiler and local toolchain
independently. Replay re-emits strict typed MLIR from the supplied source,
rebuilds the static ELF from that fresh MLIR with the sidecar-specific
driver, and requires both matches byte for byte. It evaluates all 256
source, typed and linked leaf results and checks the receipt's complete
ordered obligations. Exit 0 means the claim holds, exit 1 gives a
counterexample, and exit 2 reports unsupported or mismatched evidence.
The backend must emit the supported complete four-byte leaf.

Replay does not launch the ELF. Run the produced drivers separately for
the native smoke observation, as the integration test does after replay.
The proof applies to a direct System V byte call of the decoded leaf
under the recorded loader, code stability and return assumptions. It
trusts the local checker, selected compiler and backend tools, their stable
paths, libraries and host, the understood source and typed fragment, and the
caller's sidecar approval. Other functions, startup, process behavior
and other Flow constructs are outside this fixture.

```text
./flow tool tests/scripts/vs_executable_x86.flow --mlir
```
