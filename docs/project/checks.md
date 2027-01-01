# Checks by change

Start with the smallest test that exercises the change. From the repository root, run `export PATH="$PWD:$PATH"` so `flow` uses the checkout under test. When a patch crosses directories, run each relevant group.

## Documentation and demos

```sh
flow tool doc_links
flow tool doc_examples
flow tool wiki_nav
flow tool demo_overview --check --check-previews
flow tool demo_nav --check
flow tool build_wiki
flow tool wiki_links
```

For a missing page, check its path in `docs/nav.json`. For gallery drift, edit `docs/demos/catalog.json`, run `flow tool demo_overview` and `flow tool demo_nav`, then inspect the generated diff. See [documentation maintenance](../wiki-strategy.md).

## Language and compiler

```sh
flow test-lang tests/lang/test_parse_float.flow
flow test-lang
flow tool tests/cgen/run.flow
```

Replace the first path with your regression test. For changes under `compiler/src/`, follow [bootstrap regeneration](bootstrap-regeneration.md) and the [compiler checks](../DEVELOPMENT.md) for the self-test, fixed point and roundtrip. For MLIR changes also run the following checks.

```sh
flow tool compiler/scripts/parity_mlir.flow
flow tool tests/mlir_commands/run.flow
```

Inspect changed output for each failing corpus case before recording a new golden. Explain why the new output is correct in the pull request.

## Standard library

For a new module, add its entry to `docs/coverage.json`. Run its own tests, then check coverage and generated signatures. Inspect completion changes alongside the [API reference](../library/stdlib-api.md).

```sh
flow tool doc_coverage
flow tool gen_stdlib_docs
flow tool gen_stdlib_docs --check
flow tool tests/tools/lsp/run.flow --update
flow tool tests/tools/lsp/run.flow
```

## CLI and repository tools

```sh
flow test-scripts
flow tool script_refs
flow tool tests/cli/run.flow
```

For a tool port, compare exit status and both output streams on successful and failing input. Compare written files too. See [tests in Flow](tests-in-flow.md).

## Platform changes

```sh
flow test --tier2 --strict
./compiler/scripts/bootstrap_from_c.sh
```

Record the host, target and compiler revision. Check the [release qualification guide](release-qualification.md) for coverage required on other platforms.
