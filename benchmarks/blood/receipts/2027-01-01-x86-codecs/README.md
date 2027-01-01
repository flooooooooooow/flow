# x86-64 codec rows: deflate, inflate, JPEG and JSON walk

Hosted GitHub runners. A hosted runner is a shared machine, so the numbers
are exploratory.

## Against Blood (`pairs.txt`)

Actions run 53098757677 on Intel Xeon 6975P-C, 2027-01-01 06:15 to 06:19
UTC. Flow `f7c8b5eaa7769ab1e700ce991dfdca215e2b360b`. Blood 0.0.28 from
source `c3b7430d145ebedb7248e0b92a86780d14c8c211`, `BLOOD_CPU=x86-64-v3`.
Drivers from blood-benchmarks `063b003`, and the image driver from
`3834e197aa3d716287d1f4e27a5f9e0a0bc3dbf5`. Harness
`tools/blood_compare/pair.flow` of the Flow commit above. The `# harness`
line names the temporary commit that carried it to the runner.

Three Flow builds: `c` is the default (C backend, baseline x86-64), `m` is
MLIR, and `v3` is the C backend with `FLOW_CFLAGS=-march=x86-64-v3`, the
CPU level Blood is built for.

Inputs: the first 50,000,000 bytes of a tar of `lib`, `compiler`, `docs`,
`tests` and `examples` (SHA-256
`f796d55a1738966e035658222b182da48a4f0fcb3a5c488022fb44d8048e9476`), a
3840x2160 4:2:0 JPEG from ImageMagick `plasma:fractal` seed 7 (SHA-256
`c3489b7a20251ab497cde570e6e91a9a9f791483a51f0f0a24f620ef349cf2ee`), and
`gsoc-2018.json` from simdjson-data `4197c425`. The three Flow builds wrote
the same compressed bytes and the same pixels.

Flow time over Blood time, below 1 where Flow is faster:

| Row | c | m | v3 |
|---|---|---|---|
| deflate level 6 | 1.10 | 1.14 | 1.07 |
| inflate | 0.96 | 0.96 | 0.95 |
| JPEG decode | 1.72 | 1.92 | 1.30 |
| JSON walk | 1.09 | 1.09 | 1.07 |

Level 6 output was 11,342,584 bytes from Flow and 11,306,547 from Blood.

## Old against new (`old-against-new.txt`)

Actions run 53097690223 on AMD EPYC 7763. Old is Flow `4597eb47d`, new is
the deflate, JPEG and JSON sources of `9a63ce8c9`. Blood as above.

Level 6 over the twelve Silesia files and the repository tar: 79,617,388
bytes before, 78,355,660 after (1.6 percent smaller), 78,051,180 from Blood.
Time for the set, best of three per file: 2657 ms before, 2730 after, 2735
Blood. The key rule was chosen on these files. Every file round trips at
levels 1, 6 and 9 through zlib.

JPEG, ten decodes, median of seven: 647 ms before, 415 after, 235 Blood.
Level 1 deflate was 2 to 4 percent slower with the added span tests.
Inflate and the JSON walk did not move.
