# Your first pull request

Read the [contributor terms](https://github.com/flooooooooooow/flow/blob/main/CONTRIBUTOR_TERMS.md) and the [contributing guide](https://github.com/flooooooooooow/flow/blob/main/CONTRIBUTING.md). If an agent will do the work, its human owner must agree to the terms first.

## Choose an issue

Browse [good first issues](https://github.com/flooooooooooow/flow/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22). Read the latest comments and search [open pull requests](https://github.com/flooooooooooow/flow/pulls) for the issue number and affected files. Comment on one unclaimed issue with the files you expect to change and the test you plan to run.

For new syntax, public APIs or compatibility changes, check [open decisions](Questions.md) and discuss the design before writing an implementation. Changes to release tooling, CI workflows, hooks or the agent sandbox need owner review.

## Set up a checkout

Install Git and a C compiler. [Fork Flow](https://github.com/flooooooooooow/flow/fork), then replace YOUR_ACCOUNT in the command below with your GitHub account.

```sh
git clone https://github.com/YOUR_ACCOUNT/flow.git
cd flow
git remote add upstream https://github.com/flooooooooooow/flow.git
git fetch upstream main
git switch -c fix/issue-number upstream/main
export PATH="$PWD:$PATH"
flow test-lang tests/lang/test_parse_float.flow
```

The PATH setting selects this checkout for the current terminal session. The first invocation builds the compiler from checked-in C. The float parsing test should pass. If it fails, keep the complete output and check [compiler setup](../DEVELOPMENT.md) before changing any source.

## Reproduce the problem

Run the command from the issue on the unchanged branch. Record the revision with `git rev-parse HEAD`, the platform, expected result and observed output. Reduce a compiler failure to a program in `tests/lang/`. Return zero on success and a distinct nonzero value for each failed check.

Run the new test before editing the implementation. If it already passes, check the revision and backend in the report. Once it fails for the reported reason, make the change and rerun the same command. Write new tools and tests in Flow.

## Submit for review

Run the [checks for your files](checks.md). Inspect `git diff --check` and `git status --short`. Stage the intended files by name. Leave compiler bootstrap snapshots to the [regeneration workflow](bootstrap-regeneration.md).

```sh
git diff --cached
git commit -m "Describe the behaviour that changed"
git push -u origin HEAD
```

Open a pull request against upstream `main`. Use a draft while work remains. Include enough evidence for a reviewer to repeat the result.

| Field | What to include |
|---|---|
| Issue | Use `Closes #N` for a complete fix or `Part of #N` for one step. |
| Reproduction | Give the input, command and output before and after. |
| Verification | Name the tested commit and checks. Explain any skipped platform. |
| Review | Identify generated files, compatibility risks and remaining questions. |

After a review change, rerun affected checks on the new commit. If the branch falls behind, merge upstream main into your branch and repeat the proof. See [review and merge procedures](agentic-loop.md) for the queue rules.
