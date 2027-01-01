# Compiler development

<!-- Retained fragment URLs for earlier editions. -->
<a id="development-guide"></a>
<a id="compiler-pipeline"></a>
<a id="core-components"></a>
<a id="parser-compilersrclexerflow-parserflow"></a>
<a id="c-backend-compilersrccgenflow"></a>
<a id="mlir-backend-compilersrcmlirgenflow"></a>
<a id="webassembly-target-flow-wasm32-scriptstoolsllvm_target"></a>
<a id="language-implementation"></a>
<a id="adding-new-language-features"></a>
<a id="1-token-types"></a>
<a id="2-tokenizer-rules"></a>
<a id="3-parser-methods"></a>
<a id="4-ast-nodes"></a>
<a id="5-backend-support"></a>
<a id="type-system"></a>
<a id="flow-types"></a>
<a id="type-inference"></a>
<a id="error-handling"></a>
<a id="parse-errors"></a>
<a id="generation-errors"></a>
<a id="testing-strategy"></a>
<a id="test-categories"></a>
<a id="1-parsing-tests"></a>
<a id="2-generation-tests"></a>
<a id="3-runtime-tests"></a>
<a id="test-organization"></a>
<a id="file-organization"></a>
<a id="source-layout"></a>
<a id="the-flow-command"></a>
<a id="build-artifacts"></a>
<a id="development-workflow"></a>
<a id="making-changes"></a>
<a id="project-conventions-flow-check"></a>
<a id="debugging-tips"></a>
<a id="parser-issues"></a>
<a id="generation-issues"></a>
<a id="runtime-issues"></a>
<a id="performance-considerations"></a>
<a id="parser-performance"></a>
<a id="generation-performance"></a>
<a id="future-extensions"></a>
<a id="language-features"></a>
<a id="backend-improvements"></a>
<a id="tooling"></a>
<a id="compiler-torture-suite-c-grade"></a>
<a id="strict-vs-lenient-wired-2026-08-04"></a>
<a id="phase-3-notes"></a>
<a id="phase-4-notes"></a>
<a id="phase-5-notes"></a>
<a id="references"></a>

Flow's compiler is `flowc`, written in Flow under `compiler/src/`.
Start with [Contributing](project/CONTRIBUTING.md) and the
[repository structure](project/repository-structure.md).
Application commands are documented in the
[command reference](book/appendix-c-command-reference.md).

## Architecture overview

The frontend reads Flow source, expands domain syntax, and builds the AST.
Type checking precedes code generation. The C backend emits C for a native
compiler. The MLIR backend emits MLIR for the selected lowering path.

| Component | Source |
|---|---|
| Tokens and lexical analysis | [token.flow](../compiler/src/token.flow), [lexer.flow](../compiler/src/lexer.flow) |
| Parsing and AST | [parser.flow](../compiler/src/parser.flow), [ast.flow](../compiler/src/ast.flow) |
| Module resolution and source expansion | [resolve.flow](../compiler/src/resolve.flow) |
| Type checking | [typecheck.flow](../compiler/src/typecheck.flow) |
| C generation | [cgen.flow](../compiler/src/cgen.flow) |
| MLIR generation | [mlirgen.flow](../compiler/src/mlirgen.flow), [mlir_bundle.flow](../compiler/src/mlir_bundle.flow) |
| Command line | [tools/flow_cli](../tools/flow_cli/main.flow) |

The [compiler guide](../compiler/README.md) describes the bootstrap.
[Self-hosting](project/self-hosting.md) covers the compiler-host boundary.
[GPU lowering](gpu/lowering-pipeline.md) documents GPU target paths.

## Making a compiler change

1. Check the issue and open pull requests for existing work. Read neighbouring
   code and tests before choosing the source files to change.
2. Reproduce the behaviour with the current compiler. Add a small regression
   case that fails for the old behaviour.
3. Make the change in Flow. New language semantics require a recorded design
   decision before implementation.
4. Run the affected test and the gates for that compiler surface.
5. Follow the bootstrap verification process. CI regenerates compiler snapshots;
   ordinary source pull requests leave the checked-in snapshot unchanged.
6. Update the specification and the focused guide when behaviour changes.

The [agentic loop](project/agentic-loop.md) defines claim, review, and merge
requirements. [Bootstrap regeneration](project/bootstrap-regeneration.md) contains the regeneration
procedure and required gates. Follow that procedure when `compiler/src/` changes.

## Tests

Run these commands from the repository root:

| Surface | Gate |
|---|---|
| Language programs | `flow test-lang` |
| C generation | `flow tool tests/cgen/run.flow` |
| MLIR fixtures | `flow tool compiler/scripts/parity_mlir.flow` |
| MLIR commands | `flow tool tests/mlir_commands/run.flow` |
| CLI behaviour | `flow tool tests/cli/run.flow` |
| Repository tools | `flow test-scripts` |
| Script references | `flow tool script_refs` |
| Bootstrap C fixed point | `./compiler/scripts/bootstrap_from_c.sh --verify` |
| Full self-hosting | `flow tool compiler/scripts/self_host_full.flow` |
| Compiler roundtrip | `flow tool compiler/scripts/roundtrip.flow` |

Language regression programs belong in `tests/lang/`. They return zero on
success and a nonzero check number on failure. Use the existing test harness
for the surface you change. Preserve the distinction between a baseline failure
and a regression introduced by your patch.

## CLI and repository tools

`flow` builds the CLI from checked-in bootstrap C on first use.
`flow` on your PATH runs the checkout it was linked from. In a second clone
or a git worktree, run `export PATH="$PWD:$PATH"` from its root to select it
for this terminal. Check the launcher with `command -v flow`.
The CLI implementation lives in [tools/flow_cli](../tools/flow_cli/main.flow).
Run a repository tool with `flow tool NAME` or `flow tool PATH.flow`.
Use `std.process` argument vectors when a Flow tool starts an external command.

New code and tests are written in Flow. The Python and shell ratchets enforce
the repository's migration rules. See
[Repository structure](project/repository-structure.md) for placement.

## Debugging and performance

Use [Debugging](language/debugging.md) for source-level debugging,
[Compile profile](project/compile-profile.md) for compiler timings, and
[Performance scorecards](project/performance-scorecards.md) for performance work.

Test the failing runtime path after a fix, including deferred callbacks.
A build or static check alone cannot establish runtime behaviour.

## Documentation

Follow [Documentation maintenance](wiki-strategy.md). The language
specification owns language rules, and the command reference owns CLI options.
Compiler implementation notes belong here or in a linked design document.

GPU tools: [GPU report](gpu/gpu-report.md) models kernel time and can measure Metal execution. [GPU tuner](gpu/gpu-tune.md) ranks kernel variants.
