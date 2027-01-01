# Paired decimals on the Mac, after the new parser

Apple M4 Max, macOS arm64, 31 December 2026, 20:05 UTC. The machine was busy,
with a one-minute load average of 12.

| Backend | Passes | Flow median ms | Blood median ms | Median Flow / Blood | 95% interval | Ahead |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| C | 1 | 21.140 | 22.606 | 0.936 | 0.930 to 0.937 | flow |
| MLIR | 1 | 21.601 | 23.294 | 0.928 | 0.921 to 0.932 | flow |
| C | 20 | 371.150 | 370.125 | 1.002 | 0.999 to 1.005 | level |
| MLIR | 20 | 373.994 | 372.780 | 1.005 | 1.001 to 1.009 | blood |

Flow maps the file and Blood reads it into a buffer, which one pass includes.
Over 20 passes the loading is a small part.

- Flow 41243f883 (the page's branch on 7a71a0d15). C through Apple clang 17.0.0,
  MLIR through LLVM 23.1.6, default settings.
- Blood 0.0.28 macOS arm64, its own `float_bench`.
- `floats.txt` has SHA-256
  `b5c7dcf6571ba47a91649d90f670a20d9b1465f9ef98c7b1f4e77acf17d54e6d`.

```
./flow tool tools/blood_compare/pair.flow build/float_parse float_bench floats.txt
./flow tool tools/blood_compare/pair.flow build/float_parse float_bench floats.txt --iters 20
```
