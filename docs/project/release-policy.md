# When Flow gets a release

Status: proposed. The owner has not approved it yet.

This page says when to release and which number to use. How to release is in
[RELEASING.md](RELEASING.md). What each number promises is in
[STABILITY.md](../../STABILITY.md).

## Which number

Look at everything merged since the last tag. The first row that applies
decides.

| Number | Use it when |
|---|---|
| Major, `X.0.0` | A valid Stable program stops compiling or gives a different result, and the change is not a security or correctness exception in `STABILITY.md`. |
| Minor, `2.X.0` | A user can do something new, an Experimental part changes in an incompatible way, or something Stable is deprecated. |
| Patch, `2.1.X` | Only fixes that a user can notice: wrong results, crashes, error messages, packaging, security. |
| None | Tests, refactoring, CI, generated files, or documentation alone. |

## When a patch is due

One of these on `main` is enough:

- A fix for a security problem, a memory error or a loss of data. Release it
  as soon as the checks pass.
- A fix for a Stable program that compiled and gave a wrong result. Release
  within three days.
- A fix for a failed install, or for a Stable program that crashed the compiler
  or did not compile. Release within seven days.
- Any other fix that a user can notice, once the oldest has waited 14 days.

If `main` also holds features, either release a minor or put the fix alone on a
branch from the last tag.

## When a minor is due

All of these are true:

1. At least one new thing is finished. It has documentation, a test that can
   fail and a changelog entry. The entry names any backend that lacks it.
2. The last minor is at least 14 days old.
3. No open issue reports a wrong result or a crash that the new work causes.

Release one after 42 days even if the list of features is short, as long as
there is something in it for a user.

## When a major is due

The owner decides. A major needs a migration guide, a tool or a compiler message
for each break, and a warning in an earlier release where a warning is possible.
Group breaks together, so that people change their programs once.

## What every release needs

- CI is green on the exact commit that gets the tag.
- `flow tool qualify_release` passes on that commit.
- The bootstrap snapshot matches the compiler sources.
- The release notes begin with what is new, then what may need a change in a
  program, then the known problems.
- Each known wrong result or crash has an issue number in the notes.
- After the tag, install the published release on a clean machine and run a
  program.

A date does not override this list.

## Who does what

Anyone can say that a release is due, by opening an issue that names the row
above. An agent may prepare the release pull request. The owner approves the
tag.

## The compiler and the packages

`flowc` has its own number. It goes up in each Flow release that changes
`compiler/src`, by the same rows.

A package in the Flow organisation follows the same table. A change of spelling
alone is a patch.
