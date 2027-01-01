| workload | impl | input MiB | iters | min ms | med ms | p25..p75 ms | MB/s (med) | MB/s (min) | 10x ratio | checksum |
|---|---|---:|---:|---:|---:|---|---:|---:|---:|---|
| csv_parse | blood | 0.84 | 100 | 46.874 | 47.252 | 47.115..47.512 | 1865 | 1880 | 10.02 | 13248063396657084256 |
| csv_parse | flow | 0.84 | 100 | 93.161 | 94.346 | 93.923..95.356 | 934 | 946 | 10.03 | 13248063396657084256 |
| csv_count | blood | 0.84 | 329 | 91.621 | 92.120 | 91.985..92.345 | 3147 | 3164 | 9.96 | 17577162451458092539 |
| csv_count | flow | 0.84 | 329 | 48.800 | 49.346 | 48.988..49.463 | 5875 | 5940 | 10.62 | 17577162451458092539 |
| regex_teddy | blood | 4.45 | 25 | 36.476 | 37.441 | 36.587..37.953 | 3118 | 3201 | 9.63 | 16875476589529824599 |
| regex_teddy | flow | 4.45 | 25 | 172.082 | 172.676 | 172.390..172.878 | 676 | 678 | 9.91 | 16875476589529824599 |
| json_ndjson | blood | 5.86 | 4 | 69.220 | 69.450 | 69.305..69.523 | 354 | 355 | 10.02 | 1914450096090144537 |
| json_ndjson | flow | 5.86 | 4 | 65.663 | 65.878 | 65.819..65.991 | 373 | 374 | 9.96 | 1914450096090144537 |
| blake3_4mb | blood | 4.00 | 22 | 46.541 | 46.791 | 46.558..46.880 | 1972 | 1983 | 9.90 | 10519852384278614064 |
| blake3_4mb | flow | 4.00 | 22 | 67.808 | 67.954 | 67.917..68.020 | 1358 | 1361 | 10.01 | 10519852384278614064 |
| sha256_4mb | blood | 4.00 | 5 | 51.248 | 51.373 | 51.336..51.434 | 408 | 409 | 9.97 | 4850105615561900680 |
| sha256_4mb | flow | 4.00 | 5 | 63.157 | 63.509 | 63.448..63.621 | 330 | 332 | 10.03 | 4850105615561900680 |

## speed ratio (median, blood vs rust)

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| csv_parse | 47.252 | 94.346 | 2.00x |
| csv_count | 92.120 | 49.346 | 0.54x |
| json_ndjson | 69.450 | 65.878 | 0.95x |
| blake3_4mb | 46.791 | 67.954 | 1.45x |
| sha256_4mb | 51.373 | 63.509 | 1.24x |

## asymmetric rows (known different algorithms; excluded from win counts)

- regex_teddy: Blood v128 Teddy prefilter vs Flow scalar two-byte test and trie: ecosystem row, not algorithm parity

| workload | blood ms | rust ms | rust / blood |
|---|---:|---:|---:|
| regex_teddy | 37.441 | 172.676 | 4.61x |

## size ledger (exact bytes that executed; zero wasm-opt on either side)

| module | impl | raw B | gzip -9 -n B | allocator ABI |
|---|---|---:|---:|---|
| blood.wasm | blood | 194919 | 67115 | blood_alloc(len, 16) |
| flow.wasm | flow | 88594 | 32692 | memory.grow |

