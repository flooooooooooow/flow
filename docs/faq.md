# Frequently asked questions

## Using Flow

### What is Flow?

Flow is a statically typed, compiled language for systems that evolve through
time. You write typed state and the equations that change it, and the compiler
turns them into a native program. It is also a general systems language with
functions, structs, generics and C interop.

### Is this Facebook's Flow type checker?

No. Facebook's Flow checks types in JavaScript. This Flow is a separate
language with its own compiler. Both use the `.flow` file extension, so an
editor may pick the wrong one. The [editor integrations](https://github.com/flooooooooooow/flow/tree/main/third_party/integrations)
assign `.flow` to this language.

### Which platforms work?

Linux x86-64 and macOS arm64 are the main platforms. Windows support is partial and has no installer. The
[maturity page](project/maturity.md) lists the state of each target.

### What do I need to install?

Git and a C compiler such as Clang or GCC. The first `flow` command in a
source checkout builds the compiler, so it takes longer than later ones. MLIR
commands also need LLVM. Python is needed only to build Python wheels.

See [Install and run Flow](getting-started.md).

### How do I get the `flow` command?

Homebrew puts `flow` on your PATH. In a source checkout, run
`./flow install --path` once. It links `flow` into a directory on your PATH,
and every command after that is `flow`. See
[Put `flow` on your PATH](getting-started.md#put-flow-on-your-path).

### Why does it say my file has no `main()`?

`flow run` starts at `main()`. A `flow` block describes a model, and `main()`
creates it and steps it. The [README](../README.md#why-flow) has a short
example with both.

### Which solver does a `flow` block use?

Explicit Euler by default. Add `solver { dt 1 ms  method rk4 }` to the block to
use fourth-order Runge-Kutta. See `examples/evolution/pendulum_rk4.flow`.

### Which parts are stable?

The core language is Stable. Algebraic effects, the dynamics and control
syntax, verification, MLIR and GPU targets, and many domain libraries are
Experimental. Experimental features can change in a minor release.
[STABILITY.md](../STABILITY.md) defines both terms.

### Is the compiler written in Python?

No. The compiler is written in Flow and builds from C files kept in the
repository. The earlier Python compiler has been deleted.

## Licence

### Is Flow open source?

No. Flow 2.0.0 and later are source-available under the
[PolyForm Perimeter License 1.0.0](../LICENSE). The source is public, and you
may use, change and share Flow for any purpose except providing a product that
competes with it.

### May I use Flow for my own programs?

Yes, at no charge. You may install Flow and use it to write, compile and run
your own programs, including at work.

### Who owns the programs I write?

You do. You may distribute or sell the compiled program, including the parts of
the Flow runtime and standard library that the compiler puts into it.

### What may I not do?

You may not provide a product that competes with Flow. A modified Flow offered
as a substitute language, compiler or toolchain competes with it, even when it
is free. If you pass on a copy of Flow, pass on the licence with it. For other
terms, use the contact address in the [LICENSE](../LICENSE).

### Do I have to ship the licence with my compiled program?

No. The [LICENSE](../LICENSE) has an added permission for compiled programs.
You may distribute them under your own terms.

### Can the licence change?

Future versions may use different terms. A release you already have stays under
the licence it came with.

### Which versions are under the MIT License?

Version 1.0.2 and earlier. The last of these with a published release is
[v1.0.1](https://github.com/flooooooooooow/flow/releases/tag/v1.0.1). Those
rights are permanent, and the 1.x versions no longer receive security fixes.

The VS Code extension has its own MIT licence file in its folder.

## Contributing

### Can I contribute?

Yes. The [LICENSE](../LICENSE) lets you fork, build and change Flow, and the
[contributor terms](../CONTRIBUTOR_TERMS.md) cover what you send back.

### What do I get for contributing?

Your issues get priority for 12 months after a merged pull request. Security
problems, data loss and broken builds still come first. Priority decides which
issue is looked at first. It does not promise a fix or a date. There is no
payment.

### Who decides what goes in?

Abhishek Shivakumar, who owns Flow, has the final say on every change. See
[Governance](../GOVERNANCE.md).

### Do I keep the copyright in my contribution?

Yes. You also give the owner permanent permission to use, sell and relicense
it. Read section 2 of the [contributor terms](../CONTRIBUTOR_TERMS.md) before
you submit work.

### Can my AI agent contribute?

Yes. You must agree to the contributor terms before it opens a pull request,
and you are responsible for reviewing its work.

### Where do I start?

Follow [Your first pull request](../CONTRIBUTING.md#your-first-pull-request).
For questions, use [Discord](https://discord.gg/YK7VaHy24T) or open an issue.
Report security problems [privately](../SECURITY.md).
