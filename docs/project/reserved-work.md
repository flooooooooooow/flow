# Reserved work

Labels on an issue or a pull request say who may take it and whether it needs
a discussion first. CI reads them before a merge, and the merge queue reads
them again.

| Label | What it means | What CI does |
|---|---|---|
| `discuss-first` | Talk before any code. New language proposals start with it. | Nothing for it merges until the owner removes the label. |
| `reserved:owner` | The owner decides when this starts and when it merges. | Blocks until the owner puts `owner-ok` on the pull request. |
| `reserved:agents` | Kept for the owner and the owner's agents. | Blocks a pull request from any other account. |
| `agent:NAME` | For one agent: `compiler`, `runtime`, `performance`, `ci` or `docs`. | The pull request needs the same label. |
| `claimed` | A session is working on it. | Nothing. It stops a second claim. |

An issue with none of these is open to anyone.

A label on an issue covers every pull request that closes the issue or says
`Part of #N`. A label on a pull request covers that pull request. Two existing
labels keep their meaning: with `hold` the queue keeper leaves a pull request
alone, and with `needs-owner` the owner merges it by hand.

## Taking an issue

```bash
./flow tool issue_access list
./flow tool issue_access claim 2517 --agent compiler
gh pr create --label agent:compiler
./flow tool issue_access release 2517
```

`list` shows who may take each open issue. `claim` refuses an issue that is
reserved for someone else, waits for a discussion, is claimed, or has an open
pull request. Otherwise it adds `claimed` and a comment. A claim holds for 24
hours. `--hours N` changes that and `--renew` extends it. After that another
session may take the issue.

From outside the project, comment on the issue that you are taking it.
GitHub lets only maintainers set labels.

## Discussing first

Say what is wrong today, the options, and the one you prefer, in the issue or
in [Discussions](https://github.com/flooooooooooow/flow/discussions). When it is
settled, the owner writes the decision in the issue and removes
`discuss-first`.

## When CI says no

The job is called "Reserved work" and its last line gives the reason. Change
the label or the pull request, then run the failed jobs again:

```bash
gh run rerun RUN --failed
```

To see the answer without a run: `./flow tool issue_access check --pr N`.

## What this does not stop

The owner and the owner's agents use one GitHub account. GitHub cannot tell
them apart, so an agent that set `owner-ok` itself would get past the check.
The [standing decisions](standing-decisions.md) forbid that. Accounts outside
the project cannot set labels.

The check knows only the issues a pull request names. A change for reserved
work that names no issue gets through, so a reviewer still looks for that.
