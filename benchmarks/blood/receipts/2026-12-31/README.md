# Paired CLI runs, 31 December 2026

These exploratory measurements include process startup and file reads.
The M4 Max was busy throughout. The one-minute load average started at
58.42 and ended at 56.64. Treat the intervals as descriptive. Contention
can correlate successive pairs and violate the independence assumption.

| File | Flow median ms | Blood median ms | Median Flow / Blood | 95% interval |
| --- | ---: | ---: | ---: | ---: |
| [regex](regex.csv) | 37.0 | 28.0 | 1.316 | 1.286 to 1.391 |
| [count](count.csv) | 17.0 | 20.0 | 0.894 | 0.731 to 1.000 |
| [ndjson](ndjson.csv) | 23.0 | 28.0 | 0.818 | 0.750 to 0.885 |
| [array](array.csv) | 22.0 | 27.0 | 0.864 | 0.800 to 0.957 |
| [floats](floats.csv) | 44.0 | 42.5 | 1.067 | 1.038 to 1.103 |
| [JSON walk](json-walk.csv) | 9.0 | 10.0 | 0.900 | 0.818 to 1.000 |

The interval uses the sixth and fifteenth sorted ratios. Under independent
sampling this sign-test interval covers the median with probability 95.86%.
A ratio above one means Flow took longer. Each CSV lists pairs in run order.
The first pair starts with Flow. The order reverses after each pair.

## Reproduction

- Start 2026-12-31 12:04:10 UTC, Apple M4 Max, macOS 26.2 arm64.
- Flow checkout b5ba57b6d195fbc6f74f35d82fe7782fdd7ce8b9. Stage A bootstrap
  from 1a3891718918dfc84b0a27b7bf5b8e5021465c0c. Build each Flow driver
  with `./flow compile benchmarks/blood/NAME.flow` using default settings.
- Pair harness 8bea5fc33937407cbaf6242c0cc1e352024659f2.
- Blood 0.0.28 macOS arm64 release, compiler build 43475fb3, store b6a0044a.
  Build apps/bgrep and apps/bjq from anomalyco/blood
  c3b7430d145ebedb7248e0b92a86780d14c8c211 with `blood build --release`.
  Use the CLI suite v3 corpus from `blood-dev bench-cli-suite --tool bgrep`.
- Build benches/float-url/float/blood with the same flags from
  anomalyco/blood-benchmarks 17d6787d6efe403fbbbd707da2915a4df7327fe7.
  Generate floats.txt using benches/float-url/data/gen.py.

Run from the repository root with the binaries on PATH and the input
files in the working directory. The harness compares stdout first,
discards four warmup pairs, then times each driver with stdout redirected
to the null device. It adds `--no-config -j1` to bgrep.

```
./flow tool tools/blood_compare/pair.flow build/grep_log_dfa bgrep log50m.txt 'svc-(0[0-9]|1[0-5]).*ms=[89][0-9]{2}'
./flow tool tools/blood_compare/pair.flow build/grep_log_dfa bgrep log50m.txt -c ERROR
./flow tool tools/blood_compare/pair.flow build/jq_filter bjq events.ndjson -c 'select(.status >= 400) | {id, level, ms}'
./flow tool tools/blood_compare/pair.flow build/jq_filter bjq array15m.json -r '.[] | select(.status >= 500) | .id'
./flow tool tools/blood_compare/pair.flow build/float_parse float_bench floats.txt
```

The NDJSON input here is about 14 MB. The older page used 60 MB.
The decimal drivers compared count, XOR and sum of the parsed bit patterns.
Those aggregates also matched on the separate `--hard --hard-count 10000`
corpus. Matching aggregates can hide individual errors.

## Input SHA-256

```
b5c7dcf6571ba47a91649d90f670a20d9b1465f9ef98c7b1f4e77acf17d54e6d  floats.txt
52933912a90a52294cd19f598b62c8506dab534e8f6f8b1fa745dcff3c515bd4  floats_hard.txt
5cd8bb327d8124c941add4ff761722957628528ea7ac02b142b62b2ff62663a4  cli/log50m.txt
ca25d73500cfdbb3433aba9c949a497a42019a85e24788ba2d73484ad4b5a446  cli/events.ndjson
5953804a64bacc258fb5e09f4c6d46663cb25acbdb90eca970b05aaf0f0a4edc  cli/array15m.json
```

## JSON walk follow-up

The JSON walk ran separately at 12:09:49 UTC on the same Mac with a
one-minute load average of 65.37. Flow checkout
120d10b3111062ae4b01129092f161eb810b114a used the same Stage A binary.
The pair harness was 2fe4f94e70938e9a5ab406a9319cc933cdb912f3.
Use the Blood versions above and the release driver from the workspace
setup in benches/json/run.sh. Use its pinned gsoc-2018.json file
(SHA-256 72f1ef4898d88049da856c2ab8f4ec3e2c968ce209b2bbfd16cef842eb2e185f).

```
./flow tool tools/blood_compare/pair.flow build/json_walk blood-json-rel gsoc-2018.json --json-walk
```

Each invocation walks the file once. Blood sums across iterations and
Flow prints the last iteration. The harness removes Blood's iteration
prefix and normalizes the field name num_bits_sum before checking the
counts and hashes. These times include copying and checksum work.

The Flow program has changed since this run. It now hashes with the same byte
loop as Blood and decodes escaped strings into a buffer first. The JSON walk
figures here predate that change and need a new run.
