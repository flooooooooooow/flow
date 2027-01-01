# Standing decisions

These are answers the owner has already given. An agent that meets one of
these situations acts on the answer here and carries on. It does not stop to
ask again.

The loop itself is in [the agentic loop](agentic-loop.md). The trust model is
in [agent trust boundaries](agent-trust-boundaries.md). This page changes
neither.

## Merging

- `main` takes pull requests through the merge queue. The required checks
  are the gate. No approving review is required (#1854).
- When your pull request is ready, mark it ready for review and enable
  auto-merge: `gh pr merge <number> --auto --squash`. It enters the queue
  when its required checks pass. Do not ask the owner to merge it.
- Keep a pull request as a draft while it is unfinished. A draft cannot
  enter the queue.
- A pull request that changes `.github/`, `tools/hooks/`, `tools/agent_sandbox/`
  or release tooling waits for the owner. Label it `needs-owner`, say in one
  line what it changes, and move on.
- When the queue removes your pull request, read the failed job, fix the
  cause on the branch, and enable auto-merge again. Merge `main` first if the
  removal was a conflict.
- A pull request whose base is another feature branch cannot enter the queue.
  Open it against `main`.

## Reserved work

Before you start on an issue, claim it: `./flow tool issue_access claim N
--agent NAME`. When the answer is no, take another issue. Only the owner sets
or removes `reserved:owner`, `owner-ok`, `reserved:agents`, `discuss-first` and
`agent:` labels, unless the owner asks for it in the same session. See
[reserved work](reserved-work.md).

## Your own branches

- Push to the branch of a pull request you opened. Merge `main` into it when
  it falls behind.
- Never force-push a pull request branch and never commit or push with
  `--no-verify`. When a hook rejects a commit, fix what it names.

## The Stage-A snapshot

- A compiler-source pull request does not commit
  `compiler/bootstrap/flowc_stage_a.c` or its stamp
  `compiler/bootstrap/flowc_stage_a.srchash`. CI fails a pull request that
  changes either.
- After a compiler-source merge, a workflow opens the snapshot pull request
  and queues it. The snapshot on `main` may lag by a few merges, and no
  pull request waits for it.
- Do not open a snapshot by hand unless that workflow has failed. Then say so
  in the pull request body and ask the owner for the `changes-snapshot`
  label. See [bootstrap regeneration](bootstrap-regeneration.md).

## When you need a decision

- A choice that is yours to make under the existing policy: make it, and
  record what you chose and why in the pull request body.
- A choice that belongs to the owner (new syntax or semantics, a public API,
  a compatibility break, release or security policy): write the question in
  `docs/project/questions/` or on the issue, with the options and the one
  you recommend. Label the issue `needs-owner`. Then take the next eligible
  item. One blocked item does not block the session.

## Settings that stay with the owner

- Rulesets, branch protection, repository variables and secrets.
- Admin merges and any bypass of a required check.
- Repository visibility.

An agent changes one of these only when the owner asks for that change in the
same session.

## CI

- GitHub Actions runs no macOS jobs for pull requests or the merge queue
  (#1883). `macos-qualification.yml` runs the Tier 1 steps on macOS once a day
  on `main`, and by hand on a branch before its release tag.
- Where each job runs is in [CI runners](ci-runners.md).
