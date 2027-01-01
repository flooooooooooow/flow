# CI runners

## What runs when

| Level | Jobs |
|-------|------|
| Merge queue | the checks job (Doc links), Language tests with Runtime tests, Smoke |
| Pull request | those, and Doc examples, tier-2, the goldens with the MLIR digests, and the parity gates. Native tools when `tools/` changed. |
| Push to `main` | every job |

The queue decides what lands. `main` runs everything afterwards. One run on
`main` works at a time and the newest push waits, so a run covers all merges
since the last green one.

`.github/workflows/main-trace.yml` reads each run on `main`. When a job
failed, `flow tool main_trace` finds the last run in which that job passed
and lists the merges since then in the issue `Main is failing: CI`. The issue
closes when a run passes. It does the same for the Windows and Tier 1
workflows, which run on `main` for compiler changes, and for
`macos-qualification.yml`, which runs the Tier 1 steps on macOS once a day.

To run every job on a branch before it merges:

```
gh workflow run ci.yml --ref BRANCH -R flooooooooooow/flow
```

## The two pools

- **ubuntu-24.04**, GitHub-hosted. Pull requests, `main`, and the larger
  jobs of a merge queue batch. The free plan allows 20 of these at a time for
  the whole repository.
- **flow-vps-1 and flow-vps-2**, self-hosted, labels `self-hosted`, `linux`,
  `x64` and `flow-vps`. Merge queue batches, so a batch never waits for the
  hosted pool.

The queue builds up to three batches at a time (`max_entries_to_build` in the
ruleset `main merge queue`). Each batch is tested on top of the ones before
it. This setting is for the hosted pool. One flowc self-compile takes about
2.5 GB, and the two VPS runners share 4.5 GB. Two at once slowed each other
until both timed out. Set `max_entries_to_build` back to 1 before turning
`FLOW_VPS_RUNNERS` on.

## Which events use the VPS

Every routed job takes its `runs-on` from the `&flow-runner` anchor on the
`changes` job. It picks the VPS when both of these hold:

- the repository variable `FLOW_VPS_RUNNERS` is not `off`;
- the event is a merge queue batch.

Every pull request runs on ubuntu-24.04, whether its head branch is in this
repository or in a fork. Code that has not passed the pull request checks
never runs on the VPS.

## When the VPS is down

A job waiting for a self-hosted runner stays queued; `timeout-minutes`
only counts once a job has started. To send every job back to the hosted
pool:

```
gh variable set FLOW_VPS_RUNNERS --body off -R flooooooooooow/flow
```

A run reads the variable when it starts and again when it is re-run, so
cancel the runs that are waiting and re-run them. To use the VPS again:

```
gh variable delete FLOW_VPS_RUNNERS -R flooooooooooow/flow
```

Check the runners with
`gh api repos/flooooooooooow/flow/actions/runners`.

## The host

The runners are registered at repository level and run on one Ubuntu 24.04
VPS, as systemd services `flow-runner@flow-vps-1` and
`flow-runner@flow-vps-2`.

- **User.** `ghrunner`, unprivileged: no sudo, no Docker group, home mode
  700. The services also set `NoNewPrivileges`, so setuid programs cannot
  raise privileges.
- **Isolation.** Each instance has its own `HOME` and its own `/tmp`
  (`PrivateTmp`), and sees no other user's home (`ProtectHome`) and no
  Docker state. A firewall rule for the `ghrunner` uid blocks loopback
  ports below 30000 (other services on the host) and the private and
  Docker networks; DNS and the public internet stay open, and a test can
  still reach a server it starts on an ephemeral loopback port.
- **Resources.** Both instances share the `flow-runners.slice` cgroup:
  `CPUQuota=150%` (1.5 of 2 cores), `MemoryMax=5G` (`MemoryHigh=4.5G`),
  `MemorySwapMax=512M`, and a lower CPU and IO weight than the host's own
  services. The kernel picks a runner job first when memory runs out
  (`OOMScoreAdjust=500`).
- **Clean runs.** A job hook runs before and after every job. It deletes
  the checkout under `_work`, the instance's `HOME` and its `/tmp` files,
  and keeps only the runner, its configuration and the action and tool
  caches. No state carries from one job to the next.
- **Toolchain.** Installed by root ahead of time, so jobs never need sudo:
  build-essential, clang 18, LLVM, clang, lld and MLIR 22 from apt.llvm.org
  (the versions `.github/actions/install-toolchain` pins), shellcheck,
  python3 with venv, jq and zstd.
- **Build cache.** The runners set `ImageOS=ubuntu24`. The VPS has the same
  Ubuntu release and the same `cc` as ubuntu-24.04, so
  `.github/actions/flow-bin-cache` computes the same key on both pools and
  either one can restore binaries the other built. Every hosted job in
  `ci.yml` names `ubuntu-24.04` for this reason. The key holds the image and
  the `cc` version, so a job on `ubuntu-latest` (Ubuntu 26 today)
  computes a second key and the binaries are built and stored twice.

## The build cache

`.github/actions/flow-bin-cache` keeps three entries, each keyed on the
content of everything it is built from:

| Entry | Holds | Built again when |
|-------|-------|------------------|
| `flow-seed` | the pinned seed, compiled | the seed rotates |
| `flow-compiler` | flowc and the C it emits for itself | `compiler/src`, the seed, the bootstrap script or a standard module that `compiler/src` imports changes |
| `flow-cli` | the `flow` command | the compiler, `tools/flow_cli` or `lib/` changes |

A build of the compiler does two things beside each other. One regenerates
the C from the seed to its fixed point and runs the self-test of the result.
The other proves that the checked-in snapshot still compiles the sources.
`flow tool ci_gating` fails when `compiler/src` imports a standard module
that the key does not name.

A cache saved by a pull request can be read only by that pull request, and
one saved by `main` can be read by every run. `.github/workflows/cache-prune.yml`
deletes the entries of closed pull requests and finished queue branches every
hour, which keeps the 10 GB for entries that can still be used.

To add or replace a runner, take a registration token from
`gh api -X POST repos/flooooooooooow/flow/actions/runners/registration-token`
and run the runner's `config.sh` as `ghrunner` with
`--labels self-hosted,linux,x64,flow-vps`. The token is single-use and
expires after an hour; it is not stored on the host.
