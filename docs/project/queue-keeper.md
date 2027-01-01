# Queue keeper

`flow tool queue_keeper` reads every open pull request and decides what the
merge queue should do with it. A green pull request is enqueued. A pull
request that needs work is labelled for an agent or for the owner. The rest
are left alone until the next run.

The program is deterministic. It calls no language model, and the same
facts always give the same decision. The rules are in
`tools/queue_keeper/decide.flow`. `tools/queue_keeper/main.flow` fetches the
facts with `gh` and carries the decisions out.

## Running it

```bash
flow tool queue_keeper --dry-run          # print the decisions, change nothing
flow tool queue_keeper                    # decide and act
flow tool queue_keeper --from-file rows.tsv --snapshot-stale true
```

| Flag | Effect |
|------|--------|
| `--repo OWNER/NAME` | The repository. Defaults to `$GITHUB_REPOSITORY`, then `flooooooooooow/flow`. |
| `--dry-run` | Fetch and decide. Change nothing on GitHub. |
| `--from-file PATH` | Read the rows from a file and call no `gh`. Changes nothing on GitHub. |
| `--snapshot-stale true\|false` | With `--from-file`: whether main's Stage-A snapshot is stale. |

It needs an authenticated `gh`. Exit codes: 0 done, 1 an action failed, 2 a
usage error, `gh` missing, or facts that could not be read.

### The token

GitHub starts no workflow for what the built-in `GITHUB_TOKEN` does. A pull
request that token enqueues gets no merge queue checks. It waits until the
queue times out and holds every entry behind it. This happened to #2714 on
2027-01-01, for 38 minutes.

So the workflow's own token has read access to the repository, and GitHub
refuses its enqueue with `Resource not accessible by integration` (#2420).

Enabling auto-merge with the built-in token is no way round this. GitHub
[lists the events that token can start](https://docs.github.com/en/actions/concepts/security/github_token):
`workflow_dispatch`, `repository_dispatch`, and `pull_request` when a pull
request is opened, updated or reopened. `merge_group` is absent from the
list. Auto-merge would also need write access to contents.

One step is left to the owner. Create a fine-grained token for this
repository with read and write access to contents, pull requests and issues,
and store it as the Actions secret `QUEUE_KEEPER_TOKEN`:

```sh
gh secret set QUEUE_KEEPER_TOKEN -R flooooooooooow/flow
```

Until then a person queues each pull request, with `gh pr merge --auto` under
their own login. When the keeper is refused, its output and job summary say
that the secret is missing.

The output is a table of pull request number, decision, reason, branch and
the steps taken, then one line of counts. When `GITHUB_STEP_SUMMARY` is set,
the same table is appended to that file as Markdown.

## Decisions

The first rule that matches wins.

| # | When | Decision | Step |
|---|------|----------|------|
| 1 | The base branch is not `main` | `STACKED` | add label `stacked` |
| 2 | Draft | `SKIP` | |
| 3 | Opened from a fork | `SKIP` | |
| 4 | Label `hold` | `SKIP` | |
| 5 | Already in the merge queue | `QUEUED` | |
| 6 | Conflicts with `main` | `NEEDS_AGENT` | add label `needs-agent` |
| 7 | Stage-A snapshot from the workflow | `ENQUEUE_JUMP` when checks pass, else `WAIT` | enqueue at the front |
| 8 | Touches a guarded path, or has more than 100 files | `NEEDS_OWNER` | add label `needs-owner` |
| 9 | Checks failed (`FAILURE` or `ERROR`) | `NEEDS_AGENT` | add label `needs-agent` |
| 10 | Checks not finished (`PENDING`, `EXPECTED`, none) | `WAIT` | |
| 11 | Ejected for failed checks twice since the last commit | `NEEDS_AGENT` | add label `needs-agent` |
| 12 | Otherwise | `ENQUEUE` | enqueue |

Enqueueing names the head commit the decision was made on, so GitHub
refuses it when the branch has moved since. When GitHub refuses to put a
snapshot at the front, the keeper enqueues it at the back. A failed enqueue
is shown in the table and makes the run exit 1 after the remaining pull
requests are handled.

### Labels

The keeper owns three labels: `needs-agent`, `needs-owner` and `stacked`.
Each run adds the one that matches the decision and removes any of the three
that no longer applies, so the labels show the current state.

`hold` belongs to people. The keeper reads it and never adds or removes it.

### Guarded paths

A pull request that touches one of these is never enqueued by the keeper.
The owner merges it by hand. This stops an author from merging a change to
the gate that judges the author's own work.

- `.github/`
- `tools/queue_keeper/`
- `tools/agent_sandbox/`
- `tools/hooks/`
- `scripts/tools/prepare_release/`
- `scripts/tools/qualify_release/`
- `tests/scripts/queue_keeper.flow`

The list is the `GUARDED` constant in `tools/queue_keeper/decide.flow`. The
query returns at most 100 paths per pull request. A pull request with more
files, or with a file list the keeper could not read in full, is treated as
guarded.

### The Stage-A snapshot

A change to `compiler/src/` is followed by a pull request that regenerates
`compiler/bootstrap/flowc_stage_a.c` and its source stamp (see
[bootstrap regeneration](bootstrap-regeneration.md)). Until that lands,
main's snapshot is stale. The keeper reports that in its summary line and
holds nothing back for it.

The snapshot is stale when the newest commit on `main` under `compiler/src`
is newer than the newest commit to `compiler/bootstrap/flowc_stage_a.c`. It
is also stale while a pull request is open from a branch that starts with
`integration/bootstrap-snapshot-` or `fix/regen-bootstrap`. When the keeper
cannot read the history, it assumes stale.

Rule 7 applies only when all three hold: the branch starts with
`integration/bootstrap-snapshot-`, the author is the GitHub Actions account,
and the files are the generated C, with or without its source hash stamp
`compiler/bootstrap/flowc_stage_a.srchash`. Once checks pass, the keeper asks GitHub
to place the matching pull request at the front of the queue. One that has
the branch name alone falls through to the ordinary rules, including the
guarded paths.

### Manual snapshot recovery

While `QUEUE_KEEPER_TOKEN` is unset,
a maintainer with merge access can queue the latest snapshot from a local
checkout. First check the author, branch and files against rule 7 above.
Check that the branch names the latest compiler-source merge. If a newer
regeneration is running, wait for its pull request.

Replace `NUMBER` with the snapshot pull request number.

```sh
gh pr view NUMBER --json author,headRefName,headRefOid,files,state,url
gh pr checks NUMBER
```

Check the pull request URL for a queue entry. If the pull request is
open, all checks pass and it has no queue entry, use the
`headRefOid` from that inspection in place of `SHA`. If the head changes,
review the replacement before trying again.

```sh
gh pr merge NUMBER --match-head-commit SHA
gh pr view NUMBER --json state,mergedAt,url
```

A queue entry on the pull request confirms admission. Check for `MERGED` and a merge time
after the merge group finishes.

## In CI

`.github/workflows/queue-keeper.yml` runs the keeper when a CI run finishes
and four times an hour. It always runs the keeper from `main` and never
checks out pull request code.

The workflow only prints decisions until the repository variable
`QUEUE_KEEPER` is `on`. With the variable set it acts. In both modes the table
is in the job summary of the latest run:
[queue keeper runs](https://github.com/flooooooooooow/flow/actions/workflows/queue-keeper.yml).

```
gh variable set QUEUE_KEEPER --body on -R flooooooooooow/flow
gh variable delete QUEUE_KEEPER -R flooooooooooow/flow
```

## Tests

`tests/scripts/queue_keeper.flow` has one check per rule. It runs the tool
with `--from-file` on the rows in `tests/scripts/fixtures/queue_keeper/`.
The checks for enqueueing, labels, `--dry-run` and the job summary put a
fake `gh` first on `PATH` and read the calls it logged.

```bash
flow test-scripts queue_keeper
```
