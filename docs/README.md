# Flow documentation

<!-- Retained fragment URLs for earlier editions. -->
<a id="choose-your-path"></a>
<a id="live-examples-three-different-execution-environments"></a>
<a id="learn-reference-and-explore"></a>
<a id="learn"></a>
<a id="reference"></a>
<a id="explore-examples"></a>
<a id="documentation-status-and-authority"></a>
<a id="maintaining-the-documentation"></a>

| Goal | Start here |
|---|---|
| Install Flow and run a program | [Start](getting-started.md) |
| Learn the language | [The Flow Book](book/README.md) |
| Build an application | [Build with Flow](guides/README.md) |
| Look up syntax, functions, or commands | [Reference](language/README.md) |
| Find libraries and packages | [Ecosystem map](https://flooooooooooow.github.io/flow/#ecosystem.md) |
| Plan an upgrade | [Changelog](https://flooooooooooow.github.io/flow/#project/CHANGELOG.md) and [roadmap](project/release-outlook.md) |
| Work on Flow itself | [Contribute](project/README.md) |

For a shorter introduction, take [Flow in one hour](tutorials/flow-in-one-hour.md).
For practice, use the [exercises](tutorials/README.md).
Browse the [demo gallery](demos/overview.md) for examples and recorded output.

## Running examples

| Environment | What runs |
|---|---|
| Native CLI | The self-hosted compiler and the selected native toolchain |
| [Playground](playground/index.html) | A browser interpreter supporting a subset of Flow |
| [Interactive lessons](tutorials/index.html) | Browser exercises with lesson-specific limits |
| [WebAssembly gallery](wasm/index.html) | Precompiled Flow programs |

Reproduce language issues with the native CLI and record the target used.
Browser and native results can differ. The [WebAssembly guide](language/wasm.md)
describes the compiled browser target.

## Sources of truth

The [language specification](LANGUAGE_SPEC.md) defines syntax and semantics.
Focused reference pages explain individual features. The book teaches those
features through programs.

Use the [changelog](project/CHANGELOG.md) for shipped changes,
[ROADMAP.md](../ROADMAP.md) for plans, and [open questions](project/Questions.md)
for unresolved design decisions. Research and proposals are indexed under
[Contribute](project/README.md).

## Maintaining the docs

[nav.json](nav.json) defines the navigation. The gallery sections are generated
from the demo catalog. Follow [Documentation maintenance](wiki-strategy.md)
when adding, merging, or retiring a page.
