# Direct pushes to main

A few documentation files may land on `main` without a pull request:

```bash
git commit -m "docs: fix a typo in the README" README.md
./flow tool direct_push send
```

`send` checks the last commit, pushes it to a `direct/` branch and starts the
workflow `direct-push.yml`. The change is on `main` when that run passes. Use
`./flow tool direct_push check` to ask without sending.

## What is accepted

The list is [`tools/direct_push/allow.txt`](../../tools/direct_push/allow.txt).
A commit is accepted when its parent is on `main` and it only edits or adds
files on that list. Deletions, renames, symbolic links, executable files and
messages that skip CI are refused. Everything refused goes through a pull
request.

The check reads the list from `main`. A commit cannot add a file to the list
and use it.

## What runs

1. The check above.
2. `sync_version --check`, `doc_links`, `wiki_nav` and
   `doc_examples --check-ledger`, with the commit applied to `main`.
3. The commit is applied to the newest `main`, checked again and pushed.

A direct push moves `main`, so the merge queue tests its current batch again.

## Settings

These belong to the owner. The workflow cannot push until all of them exist.

- An environment `direct-push` that only the branch `main` may use. It holds
  the secret `DIRECT_PUSH_KEY`, the private half of a deploy key with write
  access.
- Rulesets on `main` with deploy keys as the only bypass. Classic branch
  protection has no bypass for a deploy key, so its rules move into a ruleset.
- No other deploy key with write access. A ruleset bypass covers every one.

To stop direct pushes, delete the deploy key.
