# Roadmap and stability

Flow has no announced date for full stability across the language, libraries and backends. The next release decision depends on correctness fixes. Both [2.1](https://github.com/flooooooooooow/flow/milestone/3) and [2.2](https://github.com/flooooooooooow/flow/milestone/4) have open schedules.

## Which version can I use?

As of January 1, 2027, [v2.0.0](https://github.com/flooooooooooow/flow/releases/tag/v2.0.0) is the latest published Flow release. GitHub published it on October 13. The September 27 date in the [changelog](CHANGELOG.md) belongs to the notes. The December 31 entry describes the 2.1.0 source tree with compiler 0.12.0. Check [published releases](https://github.com/flooooooooooow/flow/releases) for a tag and downloads before upgrading.

The [compatibility policy](https://github.com/flooooooooooow/flow/blob/main/STABILITY.md) makes a specific promise for Stable surfaces in 1.x. Experimental features can change. Reserved features describe future work and internal interfaces belong to the implementation. The 1.x promise alone gives no guarantee for a 2.x dependency.

For a production build, pin the tag or commit and record the compiler revision separately. Check the [maturity checklist](maturity.md) for the features you rely on. Run your tests on the target and backend you ship, then compare the results with the candidate build. See [release qualification](release-qualification.md) for the platform checks.

## 2.1.0

The source notes cover HTTP clients and servers, TLS, JSON queries and compile-time file embedding. Tests can enumerate values of a type or explore reachable model states. The runner can split work across machines.

Check these changes before moving an application.

| Existing code | Upgrade check |
|---|---|
| Calls to `std.net.http_get` or `http_post` | Move requests to [std.http_client](../library/http.md). Test timeouts and error responses. |
| Paths such as `Color_Red` | Use `Color.Red`. The underscore form warns in this tree. Review the diff if you run `flow tool path_migrate --write --dir DIR`. |
| Fixed arrays under `--strict` | Check lengths at assignments and returns. Long literals now fail the check. |
| Span indexing | Handle negative indices before access. A negative index stops the program. |

The [stable milestone](https://github.com/flooooooooooow/flow/milestone/3) tracks wrong results, crashes and build failures. Cases to follow include [array lifetimes across indirect calls](https://github.com/flooooooooooow/flow/issues/2722), [empty spans](https://github.com/flooooooooooow/flow/issues/2707) and [pointer offsets in MLIR](https://github.com/flooooooooooow/flow/issues/2702). The issue threads record fixes after the notes were written.

## 2.2.0

The [next milestone](https://github.com/flooooooooooow/flow/milestone/4) collects candidates for work after 2.1. Scope can change.

- [Build pipeline](https://github.com/flooooooooooow/flow/issues/2593). Reuse lowering work between builds and run independent work in parallel.
- [Refinement types](https://github.com/flooooooooooow/flow/issues/2576). Carry constraints across file boundaries and into developer tools.
- [Read-only arrays](https://github.com/flooooooooooow/flow/issues/2729). Avoid copying constant arrays in MLIR where the callee only reads them.
- [Integer arithmetic](https://github.com/flooooooooooow/flow/issues/2541). Make unsigned 16-bit overflow agree across backends.

## 3.0 and later

The [3.0 plan](roadmap-3.0.md) builds on [std.orchestrate](../library/orchestrate.md), hardware validation and [safety profiles](../language/safety-profiles.md). The [deploy design](../design/deploy-partitions.md) groups work by target. The checker and MLIR can carry target information. Separate C output for each partition still needs work, including a way to select build profiles in `flow.toml`.

Equation systems live in [Flow Numerics](../packages/flow-numerics.md). The roadmap defers a dedicated `twin` construct until after deploy, with 3.1 as a possible follow-up. Track [feature requests](flow-3-0-feature-request-tracker.md) and [open decisions](Questions.md) before writing code against a proposal.
