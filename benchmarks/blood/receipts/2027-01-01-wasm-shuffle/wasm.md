
- runtime: node (v8) v22.23.5
- platform: linux/x64
- gzip: gzip 1.12 (`-9 -n`)
- fixtures: pinned SHA-256 in `bench/wasm/fixtures/SHA256SUMS`
- samples: 5 warmups + 21 ABBA samples, >= 25 ms each

| workload | impl | input MiB | iters | min ms | med ms | p25..p75 ms | MB/s (med) | MB/s (min) | 10x ratio | checksum |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|
| csv_parse | blood | 0.84 | 94 | 36.680 | 38.174 | 37.337..38.813 | 2170 | 2258 | 10.05 | 13248063396657084256 |
| csv_parse | flow | 0.84 | 94 | 58.389 | 61.034 | 59.556..63.592 | 1357 | 1419 | 9.93 | 13248063396657084256 |
| csv_count | blood | 0.84 | 345 | 72.209 | 76.508 | 74.674..77.117 | 3973 | 4210 | 10.06 | 17577162451458092539 |
| csv_count | flow | 0.84 | 345 | 45.749 | 47.759 | 47.208..48.534 | 6365 | 6645 | 9.70 | 17577162451458092539 |
| regex_teddy | blood | 4.45 | 56 | 68.248 | 71.776 | 68.900..72.377 | 3644 | 3832 | 10.03 | 16875476589529824599 |
| regex_teddy | flow | 4.45 | 56 | 46.735 | 49.720 | 47.652..50.204 | 5260 | 5596 | 9.74 | 16875476589529824599 |
| json_ndjson | blood | 5.86 | 4 | 59.543 | 62.490 | 60.191..62.817 | 393 | 413 | 9.95 | 1914450096090144537 |
| json_ndjson | flow | 5.86 | 4 | 52.112 | 54.639 | 53.507..55.038 | 450 | 472 | 10.05 | 1914450096090144537 |
| blake3_4mb | blood | 4.00 | 23 | 50.475 | 51.417 | 51.143..51.628 | 1876 | 1911 | 10.02 | 10519852384278614064 |
| blake3_4mb | flow | 4.00 | 23 | 61.781 | 62.775 | 62.271..62.894 | 1537 | 1561 | 9.97 | 10519852384278614064 |
| sha256_4mb | blood | 4.00 | 7 | 53.616 | 56.046 | 55.524..56.477 | 524 | 548 | 9.96 | 4850105615561900680 |
| sha256_4mb | flow | 4.00 | 7 | 59.931 | 61.106 | 60.823..61.241 | 480 | 490 | 10.17 | 4850105615561900680 |

## speed ratio (median). The harness labels the Flow column "rust"

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| csv_parse | 38.174 | 61.034 | 1.60x |
| csv_count | 76.508 | 47.759 | 0.62x |
| json_ndjson | 62.490 | 54.639 | 0.87x |
| blake3_4mb | 51.417 | 62.775 | 1.22x |
| sha256_4mb | 56.046 | 61.106 | 1.09x |

## asymmetric rows (known different algorithms; excluded from win counts)

- regex_teddy: Blood v128 Teddy prefilter vs Flow v128 shuffle prefilter and trie: ecosystem row, not algorithm parity

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| regex_teddy | 71.776 | 49.720 | 0.69x |

## size ledger (exact bytes that executed; zero wasm-opt on either side)

| module | impl | raw B | gzip -9 -n B | allocator ABI |
|---|---|---:|---:|---|
| blood.wasm | blood | 194919 | 67115 | blood_alloc(len, 16) |
| flow.wasm | flow | 95988 | 35000 | memory.grow |

workflow exit 0
== REPORT
flow 57dc32de37983db1d070d67af057ae679a6abcb8
blood 0.0.28, source c3b7430d145ebedb7248e0b92a86780d14c8c211
2027-01-01 08:20:50 UTC
CPU(s):                                  4
Model name:                              AMD EPYC 9V45 96-Core Processor
Ubuntu clang version 22.1.8 (++20260714014902+ca7933e47d3a-1~exp1~20260714135019.80)
v22.23.5

- runtime: node (v8) v22.23.5
- platform: linux/x64
- gzip: gzip 1.12 (`-9 -n`)
- fixtures: pinned SHA-256 in `bench/wasm/fixtures/SHA256SUMS`
- samples: 5 warmups + 21 ABBA samples, >= 25 ms each

| workload | impl | input MiB | iters | min ms | med ms | p25..p75 ms | MB/s (med) | MB/s (min) | 10x ratio | checksum |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|
| csv_parse | blood | 0.84 | 94 | 36.680 | 38.174 | 37.337..38.813 | 2170 | 2258 | 10.05 | 13248063396657084256 |
| csv_parse | flow | 0.84 | 94 | 58.389 | 61.034 | 59.556..63.592 | 1357 | 1419 | 9.93 | 13248063396657084256 |
| csv_count | blood | 0.84 | 345 | 72.209 | 76.508 | 74.674..77.117 | 3973 | 4210 | 10.06 | 17577162451458092539 |
| csv_count | flow | 0.84 | 345 | 45.749 | 47.759 | 47.208..48.534 | 6365 | 6645 | 9.70 | 17577162451458092539 |
| regex_teddy | blood | 4.45 | 56 | 68.248 | 71.776 | 68.900..72.377 | 3644 | 3832 | 10.03 | 16875476589529824599 |
| regex_teddy | flow | 4.45 | 56 | 46.735 | 49.720 | 47.652..50.204 | 5260 | 5596 | 9.74 | 16875476589529824599 |
| json_ndjson | blood | 5.86 | 4 | 59.543 | 62.490 | 60.191..62.817 | 393 | 413 | 9.95 | 1914450096090144537 |
| json_ndjson | flow | 5.86 | 4 | 52.112 | 54.639 | 53.507..55.038 | 450 | 472 | 10.05 | 1914450096090144537 |
| blake3_4mb | blood | 4.00 | 23 | 50.475 | 51.417 | 51.143..51.628 | 1876 | 1911 | 10.02 | 10519852384278614064 |
| blake3_4mb | flow | 4.00 | 23 | 61.781 | 62.775 | 62.271..62.894 | 1537 | 1561 | 9.97 | 10519852384278614064 |
| sha256_4mb | blood | 4.00 | 7 | 53.616 | 56.046 | 55.524..56.477 | 524 | 548 | 9.96 | 4850105615561900680 |
| sha256_4mb | flow | 4.00 | 7 | 59.931 | 61.106 | 60.823..61.241 | 480 | 490 | 10.17 | 4850105615561900680 |

## speed ratio (median). The harness labels the Flow column "rust"

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| csv_parse | 38.174 | 61.034 | 1.60x |
| csv_count | 76.508 | 47.759 | 0.62x |
| json_ndjson | 62.490 | 54.639 | 0.87x |
| blake3_4mb | 51.417 | 62.775 | 1.22x |
| sha256_4mb | 56.046 | 61.106 | 1.09x |

## asymmetric rows (known different algorithms; excluded from win counts)

- regex_teddy: Blood v128 Teddy prefilter vs Flow v128 shuffle prefilter and trie: ecosystem row, not algorithm parity

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| regex_teddy | 71.776 | 49.720 | 0.69x |

## size ledger (exact bytes that executed; zero wasm-opt on either side)

| module | impl | raw B | gzip -9 -n B | allocator ABI |
|---|---|---:|---:|---|
| blood.wasm | blood | 194919 | 67115 | blood_alloc(len, 16) |
| flow.wasm | flow | 95988 | 35000 | memory.grow |

