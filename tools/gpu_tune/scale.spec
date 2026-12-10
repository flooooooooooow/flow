# `flow gpu-tune tools/gpu_tune/scale.spec`: workgroup size, elements a
# thread, and whether a warp's accesses are contiguous.
template scale.flow.in
param WG 64 128 256
param ITEMS 1 4 16
param STRIDED 0 1
