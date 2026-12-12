# GPU lowering pipeline

`flow gpu-lower` takes the `@gpu` functions of a Flow program through the
MLIR gpu dialect to each GPU target: SPIR-V for Vulkan, Metal Shading
Language and a Metal library, an MLX kernel, NVIDIA PTX and a cubin, and an
AMDGPU code object. With `--run` it runs the kernels where this machine
can and compares every result buffer with the CPU build of the same
program.

The driver is `tools/flow_cli/gpu_lower.flow`. The passes are in
`tools/flow_cli/gpu_passes.flow`, which `flow mlir-spirv` also uses. The
host runners are `tools/gpu_lower/vk_run.c` (Vulkan) and
`tools/gpu_lower/metal_run.m` (Metal).

## Command

```text
./flow gpu-lower PROGRAM.flow [--target T] [-o OUT] [--run] [--ulp N]
                 [--chip SM] [--amd-chip GFX] [--sdk SDK]
```

| Target | Artefact | Checked with | Runs here |
|---|---|---|---|
| `spirv` (default) | `.spv` | `spirv-val --target-env vulkan1.0` | Vulkan through MoltenVK |
| `msl` | `.metal` | `xcrun metal` when run | Metal |
| `metal` | `.metallib` | `xcrun metal`, `xcrun metallib` | Metal |
| `mlx` | `_mlx.py` | MLX compiles the kernel when run | MLX |
| `ptx` | `.ptx` | a second PTX from `llc`, and the entry points | no |
| `cubin` | `.cubin` | `ptxas` | no |
| `hsaco` | `.hsaco` | the kernel descriptors in the ELF symbols | no |
| `all` | every one of the above | | |

The artefacts go to `build/gpu-lower/STEM/` unless `-o` names a file.
With `all`, a target whose tools are missing is skipped with a note.

Status 0. 1 when a step fails or a result is out of tolerance. 2 for
usage. 3 when a tool, or the hardware for `--run`, is missing.

## The kernel module

`flow flow-to-mlir --gpu` writes the host program with one `gpu.module
@flow_kernels` that holds a `gpu.func ... kernel` per `@gpu` function. The
pipeline first moves that gpu.module into a module of its own with
`gpu.container_module`, and replaces `gpu.block_dim` in each kernel with
that kernel's workgroup size, the `workgroup_size` of its
`spirv.entry_point_abi`: 64 x 1 x 1, or what `@workgroup_size` gives. The
SPIR-V lowering would fold `gpu.block_dim` to that size anyway. The AMDGPU
lowering otherwise calls `__ockl_get_local_size` from the ROCm device
library.

A launch is a count of workgroups in x, y and z. `--run` writes each
kernel's workgroup size to `local.txt` (`NAME X Y Z`) beside `launch.txt`,
and the Metal and MLX runners launch threadgroups of that size. Vulkan
takes it from the SPIR-V.

### Calls to another `@gpu` function

A kernel may call a function that also carries `@gpu`, and the emitter
inlines it. So a register-blocked kernel keeps one copy of its epilogue
instead of repeating the store code per tile:

```flow
@gpu
function store_at(dst: ptr<f32>, i: i32, v: f32) {
    if v > 100.0 {
        dst[i] = 100.0
    } else {
        dst[i] = v
    }
}

@gpu
@workgroup_size(64, 1)
function k(x: ptr<f32>, y: ptr<f32>, n: i32) {
    let t: i32 = gpu_thread_id()
    if t < n {
        store_at(y, t, x[t])
    }
}
```

The arguments are evaluated once, in the caller's scope, and bound to the
callee's parameters; the callee's statements then run in place. Nothing
becomes a device function, so the callee has no ABI of its own and takes
the caller's memrefs as they are.

A `return` under an `if` is an early return, which is how most helpers are
written:

```flow
@gpu
function clamp_pos(v: f32) -> f32 {
    if v > 0.0 {
        return v
    }
    return 0.0
}
```

The emitter drops a kernel's `return`, so an inlined return cannot end the
caller's block. The branch that returns yields its value out of a
value-carrying `scf.if` instead, and the rest of the callee runs in the else
region, so those statements still only run on the path that reaches them:

```mlir
%v1 = scf.if %v0 -> (f32) {
  scf.yield %v : f32
} else {
  ... the return at the callee's top level ...
  scf.yield %c0 : f32
}
```

An `else` that returns too is the same shape, and when both arms return, the
statements after the `if` are dead and are dropped. A helper that returns
nothing carries its early return the same way, in an `scf.if` with no
result. A return under a loop is still refused by name, since the emitter
has no way to carry a value out of a loop, as is a return before the last
statement of its block. Recursion is refused too, by depth, since inlining
does not terminate on it. A call is never assumed uniform: the callee may
read a thread id through its parameters, so a `gpu_barrier()` under a
condition built from an inlined call is refused.

A call is a context of its own for float literals (#1909). A literal
argument takes the width of the parameter it is bound to, and a literal in
the returned expression takes the width of the declared return type. The
width the calling statement wants does not reach into the callee.

## Workgroups and workgroup memory

Issue #1885 adds two attributes.

```flow
import std.gpu_cpu

@gpu
@workgroup_size(64)
function group_sums(x: ptr<f32>, sums: ptr<f32>, n: i32) {
    @shared let mut part: [f32; 64]
    let l = gpu_local_id_x()
    let g = gpu_thread_id()
    let mut v: f32 = 0.0
    if g < n {
        v = x[g]
    }
    part[l] = v
    gpu_barrier()
    if l < 32 { part[l] = part[l] + part[l + 32] }
    gpu_barrier()
    if l < 16 { part[l] = part[l] + part[l + 16] }
    gpu_barrier()
    if l < 8 { part[l] = part[l] + part[l + 8] }
    gpu_barrier()
    if l < 4 { part[l] = part[l] + part[l + 4] }
    gpu_barrier()
    if l < 2 { part[l] = part[l] + part[l + 2] }
    gpu_barrier()
    if l == 0 {
        sums[gpu_block_id_x()] = part[0] + part[1]
    }
}
```

The full test, with its CPU launch, is `tests/gpu_lower/kernels/shared_reduce.flow`.

`@workgroup_size(X[, Y[, Z]])` sets the kernel's workgroup size. Missing
dimensions are 1, and X * Y * Z must be at most 1024. Without it a kernel
keeps 64 x 1 x 1. The emitter writes the size into
`spirv.entry_point_abi` and, when the attribute is given, into
`known_block_size`, which NVVM and ROCDL read.

`@shared let mut NAME: [T; N]` at the top level of a kernel is one array
for each workgroup, which every thread of the group reads and writes. T is
f32, f64 or i32. It takes no initializer, its contents start unspecified,
and a kernel's @shared arrays together hold at most 16384 bytes, the
minimum WebGPU guarantees. The emitter makes each one a workgroup
attribution of the `gpu.func`:

```text
gpu.func @group_sums(...) workgroup(%3: memref<64xf32, #gpu.address_space<workgroup>>) kernel
```

NVVM lowers that to a `.shared` global and ROCDL to LDS. The SPIR-V
lowering does not handle attributions, so for SPIR-V the pipeline moves
each into a `memref.alloc() : memref<64xf32, 3>` at the top of its kernel
and runs `map-memref-spirv-storage-class{client-api=vulkan}` first, which
gives a `spirv.GlobalVariable` in Workgroup storage. MSL and MLX come from
that SPIR-V through SPIRV-Cross and get `threadgroup` arrays.

`gpu_barrier()` must be reached by every thread of a workgroup or by none.
The emitter refuses one inside an `if` or `for` whose condition or bounds
can differ between those threads. A condition is uniform when it is built
from literals, constants, scalar kernel parameters, `gpu_block_id*`,
`gpu_block_size*`, `gpu_grid_size*`, and immutable locals or loop
variables built from those. Thread ids and loads are not. WGSL makes the
same rule part of the language; CUDA and Metal leave it undefined.

### On the CPU

The CPU build of a kernel with barriers imports `std.gpu_cpu` and launches
it with `gpu_cpu_launch(body, env, gx, gy, gz, lx, ly, lz)`. That runs
workgroups one after another. The threads of one group are fibers on the
calling thread: each runs until `gpu_barrier()` or its end, in a fixed
order, and the next phase starts when every thread has reached the
barrier. Inside a launch the `gpu_*` builtins return the current thread's
ids. A `@shared` array is static storage on both CPU backends, so all the
threads of the running group share it.

The order is fixed, so a kernel without races gives the same bits every
run. `FLOW_GPU_CPU_ORDER=reverse` runs each phase's threads last to first,
which changes the result of a kernel that reads workgroup memory another
thread writes without a barrier in between. A launch stops with status 2
when some threads of a group wait at a barrier that others finish without
reaching.

KernelAbstractions.jl and pocl split a kernel into loops at each barrier
instead. That needs the compiler to carry every value live across a
barrier through per-thread storage; fibers keep each thread's stack as it
is, at the cost of one context switch per thread per barrier.

## Passes per target

All MLIR passes run in `mlir-opt` from LLVM 22.

### SPIR-V

```text
builtin.module(
  gpu.module(scf-for-to-while),
  spirv-attach-target{ver=v1.0 caps=Shader exts=SPV_KHR_storage_buffer_storage_class},
  convert-math-to-spirv,
  convert-gpu-to-spirv,
  spirv.module(spirv-lower-abi-attrs, spirv-update-vce))
```

The `spirv.module` alone then goes through `mlir-translate
--no-implicit-module --serialize-spirv`, and the binary through
`spirv-val --target-env vulkan1.0`.

Each kernel argument is a storage buffer in descriptor set 0, binding I for
argument I. A scalar argument is a one-element buffer.

`scf-for-to-while` works around a bug in `convert-gpu-to-spirv`. It lowers
an `scf.for` result through a Function variable that is stored only inside
the loop body, so a loop that runs zero times leaves its result undefined.
Without the pass, thread 0 of `tests/gpu_lower/kernels/zero_trip.flow`
returned 0.0 on MoltenVK where the CPU returns 3.5. The `scf.while`
lowering carries the values through the loop header.

### Metal Shading Language and Metal

```text
spirv-cross KERNELS.spv --msl --msl-decoration-binding --entry NAME --stage comp
xcrun -sdk macosx metal -fno-fast-math -c KERNELS.metal -o KERNELS.air
xcrun -sdk macosx metallib KERNELS.air -o KERNELS.metallib
```

SPIRV-Cross writes one entry point per run, so it runs once per kernel and
the files are joined with each struct and constant kept once. With
`--msl-decoration-binding`, argument I is `[[buffer(I)]]`.

### MLX

The `mlx` target writes a Python script. Each kernel's MSL becomes the
`header` of an `mx.fast.metal_kernel`, with the kernel function turned
into a plain function that the kernel body calls. An argument the kernel
stores to is an MLX output, which starts at zero. Every other argument is
an input. MLX places an input of fewer than 8 elements in the `constant`
address space, so the script picks the address space per argument. The
script refuses a kernel that writes a buffer whose starting contents are
not zero.

```text
build/mlx-venv/bin/python -I build/gpu-lower/STEM/STEM_mlx.py DATA_DIR OUT_DIR
```

`$FLOW_MLX_PYTHON` names the Python. The default is
`build/mlx-venv/bin/python`, made with:

```text
python3 -m venv build/mlx-venv
build/mlx-venv/bin/pip install mlx numpy
```

### PTX and cubin

```text
--convert-math-to-llvm
--gpu-lower-to-nvvm-pipeline=cubin-chip=sm_80 cubin-features=+ptx70 cubin-format=isa
```

`--convert-math-to-llvm` runs first so a kernel's `math.fma` becomes
`llvm.intr.fma` and then `fma.rn.f32`. Inside the pipeline,
`convert-gpu-to-nvvm` would turn it into a call to libdevice's
`__nv_fmaf`, and nothing here links libdevice.

`mlir-opt --dump-pass-pipeline` expands it to:

```text
builtin.module(
  convert-nvgpu-to-nvvm, gpu-kernel-outlining, convert-vector-to-scf,
  convert-scf-to-cf, convert-nvvm-to-llvm, convert-func-to-llvm,
  expand-strided-metadata,
  nvvm-attach-target{O=2 chip=sm_80 features=+ptx70 triple=nvptx64-nvidia-cuda},
  lower-affine, convert-arith-to-llvm, convert-index-to-llvm{index-bitwidth=64},
  canonicalize, cse,
  gpu.module(convert-gpu-to-nvvm{index-bitwidth=64}),
  gpu.module(canonicalize), gpu.module(cse),
  gpu.module(reconcile-unrealized-casts),
  gpu-to-llvm, gpu-module-to-binary{format=isa},
  convert-math-to-llvm, canonicalize, cse, reconcile-unrealized-casts)
```

The PTX is the `assembly` string of the `gpu.binary` it leaves. `--chip`
picks the SM.

The PTX is checked twice. Each kernel must be a `.visible .entry` with the
parameters of the MLIR memref calling convention: five per 1-D memref
(allocated and aligned pointer, offset, size, stride) and one per scalar.
The same pipeline with `cubin-format=llvm` gives the NVVM IR, which `llc
-mtriple=nvptx64-nvidia-cuda` turns into a second PTX. The two normally
match instruction for instruction. `llc` can schedule a block's
instructions in another order than the MLIR serializer: in
`complex_muladd.flow` it sets up two induction variables the other way
round. A difference of that kind passes with a note, when every basic block
holds the same instructions by opcode. Any other difference fails.
`tests/gpu_lower/ptx_block_ops.flow` tests the comparison. LLVM has no PTX assembler, so nothing here
assembles the PTX.

`--target cubin` uses `cubin-format=bin`, which runs `ptxas`. Without
`ptxas` on `PATH` it stops with status 3.

### AMDGPU code object

```text
builtin.module(
  gpu.module(convert-math-to-llvm),
  rocdl-attach-target{chip=gfx90a},
  convert-scf-to-cf,
  gpu.module(convert-gpu-to-rocdl{chipset=gfx90a}),
  reconcile-unrealized-casts)
```

`gpu-module-to-binary` would link the ROCm device libraries from
`/opt/rocm`. Instead, the gpu.module body becomes an LLVM module with its
data layout and the `amdgcn-amd-amdhsa` triple, then:

```text
mlir-translate --mlir-to-llvmir
llc -O3 -mtriple=amdgcn-amd-amdhsa -mcpu=gfx90a -filetype=obj
ld.lld -shared
```

The step fails if the LLVM IR calls anything other than an `llvm.*`
intrinsic. The check is that the ELF has a `NAME.kd` kernel descriptor for
every kernel. `--amd-chip` picks the target.

## Execution parity

`--run` builds the program for the CPU with flowc and runs it with
`$FLOW_GPU_LOWER_DATA` set to a directory. The program's `main()` runs
each kernel once per thread id, through its own `gpu_thread_id()`, and
writes:

| File | Contents |
|---|---|
| `launch.txt` | `buffer IDX f32\|i32 COUNT ROLE` lines, then `dispatch KERNEL GX GY GZ IDX...` lines |
| `in_IDX.bin` | each buffer before the first dispatch |
| `out_IDX.bin` | each result buffer after the CPU run |

The GPU run starts from the `in_IDX.bin` files and runs the dispatches in
order. Every `out_IDX.bin` is then compared with the GPU's buffer. An i32
buffer must match exactly. An f32 buffer must be within `--ulp` units in
the last place, 0 by default, which is bit for bit. The programs in
`tests/gpu_lower/kernels/` are written this way.

The CPU build is `clang -O2 -ffp-model=strict -ffp-contract=on`, or
`$FLOW_GPU_LOWER_CC` with `$FLOW_GPU_LOWER_CFLAGS`. The two options decide
whether bit for bit is possible:

- The Metal compiler fuses `a * b + c` into one fused multiply-add.
  `-ffp-contract=on` makes clang do the same within an expression. The
  kernel itself carries the same contraction: `mlg_gpu_muladd` emits
  `a * b + c`, `a * b - c` and `c - a * b` as `math.fma`, the left
  product first, as `mlg_try_fma` does for the host. Every target then
  fuses the same operations. Before it, the PTX rounded each product, and
  `complex_muladd.flow` differed from the CPU build in 2847 of 5766 floats,
  by up to 1152 ulp. `tests/gpu_lower/fma_contract.flow` checks the PTX. With
  `-ffp-contract=off`, saxpy differed in 198 of 1000 elements, by up to
  122 ulp where `a * x` and `y` nearly cancel.
- flowc marks a reduction loop `#pragma clang loop vectorize(enable)`, and
  under that pragma clang reorders the additions. `-ffp-model=strict`
  keeps them in source order, as the GPU adds them. At plain `-O2`, 49 of
  the 64 partial sums of `reduce.flow` differed, by up to 18 ulp, and the
  total by 1 ulp.

### Results

Apple M4 Max, macOS 26.2, Homebrew LLVM 22.1.7, MoltenVK 1.4.0 (Vulkan
1.4.323), SPIRV-Cross 1.4.363, MLX 0.32.4.

| Program | Kernel | Vulkan | Metal | MLX |
|---|---|---|---|---|
| `saxpy.flow` | `out = a * x + y`, 1000 elements | 1000/1000 bit-identical | 1000/1000 | 1000/1000 |
| `reduce.flow` | sum of 4096 values: 64 partial sums, then a total | 64/64 and 1/1 | 64/64 and 1/1 | 64/64 and 1/1 |
| `stencil2d.flow` | one heat-equation step on 96 x 40, 2D launch | 3840/3840 | 3840/3840 | 3840/3840 |
| `lj_forces.flow` | Lennard-Jones forces, 200 particles in 3D, all pairs | 600/600 | 600/600 | 600/600 |
| `zero_trip.flow` | prefix sums, thread 0's loop runs zero times | 64/64 | 64/64 | 64/64 |
| `modal_bank.flow` | 128 stateful resonators, two 64-sample blocks, SoA state + mix | 8/8 buffers bit-identical | 8/8 | pending (no MLX here) |
| `voice_filters.flow` | 128 one-pole + biquad voices, two 64-sample blocks, 1- and 2-float SoA state + mix | 12/12 buffers bit-identical | 12/12 | pending (no MLX here) |
| `voice_osc_varblocks.flow` | 64 phase oscillators, 48 then 80 frames, mid-stream freq/gain update | 6/6 buffers bit-identical | 6/6 | pending (no MLX here) |
| `ks_delay.flow` | 64 Karplus-Strong voices, 48-sample ring per voice, dynamic read index + write-index state, two 64-sample blocks | 6/6 buffers bit-identical | 6/6 | pending (no MLX here) |
| `voice_phase_wrap.flow` | 64 phase oscillators with wrap-around and a per-voice wrap count, 56 then 72 frames | 6/6 buffers bit-identical | 6/6 | pending (no MLX here) |
| `voice_topology.flow` | 40 voices, then 64 with 24 activating, then 24 with the rest freezing | 6/6 buffers bit-identical | 6/6 | pending (no MLX here) |
| `voice_edges.flow` | 64, then 16, then 0 voices, then a reset block, over the wrapped phase loop; sentinel out buffers | 8/8 buffers bit-identical | 8/8 | pending (no MLX here) |
| `remainder.flow` | integer `%`: a stride-3 ring wrap and negative dividends and divisor, 64 threads | pending device re-measure | pending | pending |
| `bit_ops.flow` | integer `& \| ^ << >>` over the whole i32 range, 1000 threads | 1/1 buffer bit-identical | 1/1 | pending (no MLX here) |
| `voice_invalid.flow` | -7 voices, then 100 voices against a 64-thread launch | 4/4 buffers bit-identical | 4/4 | pending (no MLX here) |
| `voice_independence.flow` | 64 one-pole voices, voice 17's gain halved between two dispatches; independent CPU AoS reference, sentinel guards | 4/4 buffers bit-identical | pending | pending (no MLX here) |

`modal_bank.flow` is registered in `tests/gpu_lower/cases.txt` at 0 ulp and
is covered by the CPU cross-block harness plus PTX/HSACO generation checks.
Its Vulkan and Metal cells were re-measured on the reference host above
(Apple M4 Max, macOS 26.2) at 0 ulp across all eight output buffers; MLX was
not measured because no MLX environment was present. Keep treating
lowering-only PASS or SKIP as no substitute for those cells: the numbers above
come from a run of `tests/gpu_lower/run.flow` on that host, so a later change
that only checks the lowering must not be read as preserving them.

`voice_filters.flow` adds the one-pole and biquad voice programs from the
GPU audio epic's correctness gate, with one-float and two-float per-voice
state respectively, carried across two 64-sample dispatches. Its Vulkan and
Metal cells were measured on the reference host above (Apple M4 Max, macOS
26.2) at 0 ulp; MLX was not measured because no MLX environment was present.
It is recorded at 0 ulp in `tests/gpu_lower/cases.txt`, and its CPU
cross-block checks run in CI without a GPU.

`voice_osc_varblocks.flow` extends the audio correctness gate beyond the
fixed-length modal bank: a different voice program (phase accumulator),
unequal block lengths (48 then 80), and new SoA frequency/gain buffers on
the second dispatch. Its CPU harness fails if phase is reset between
blocks, if block 1 is replayed at the old length or coefficients, or if
the first sample of block 1 matches a reset-from-init formula. Registered
at 0 ulp in `tests/gpu_lower/cases.txt`; its Vulkan and Metal cells were
re-measured alongside the modal bank on the same reference host at 0 ulp
across six output buffers, and MLX was not measured there.

`ks_delay.flow` is the Karplus-Strong voice program. Each voice keeps a
48-sample ring in device memory and its own write index, reads the ring at a
dynamic index, and wraps that index with compare-and-assign, so the kernel
needs a local assigned inside an `if` inside a `for`. Two 64-sample blocks
run back to back and the second dispatch reads the state the first one left,
while an independent unsplit replay of voice 0 checks every sample, the
mid-block ring contents and the continuation formula. Vulkan and Metal were
bit-identical on the reference host; MLX was not measured here. The construct
it relies on is why the kernel `if` emitter now carries assigned locals out
of the `scf.if` (#1765).

`voice_phase_wrap.flow` is the wrap-around half of the oscillator voice
program. Each voice adds its frequency and folds the phase back into [0, 1)
with compare-and-assign, counting wraps; frequencies up to 1.85 cycles per
sample make the second fold necessary, and both the phase and the counter
cross the block boundary, so block 1 continues block 0 instead of restarting
either. The second block runs at new frequencies. Its CPU harness replays
voice 0 with an independent unsplit accumulator and then rebuilds every
voice's wrap count from the rendered samples alone, which fails if a wrap is
dropped or the counter restarts. Registered at 0 ulp in
`tests/gpu_lower/cases.txt`.

`voice_topology.flow` is the case for notes arriving and leaving between
blocks, which is the one thing all the others hold fixed. The host goes from
40 voices to 64 and back to 24, seeding the newly audible voices from phase
zero and carrying the rest on from the state the previous dispatch left. The
CPU reference fails with a numbered exit code if a thread past block 0's
40-voice count stored anything, if a continuing or activated voice deviates
from its own replay of the recurrence, if a deactivated voice's state changed,
or if the last audible voice stopped advancing. The deactivated voices are
read back from the output buffer itself, so the check is that the values are
unchanged rather than unwritten. Two limits are worth knowing: a dispatch
launches 64 threads, so a 72-voice block cannot be expressed through this
harness, and every buffer in the launcher needs an `in_` file, including the
outputs. Registered at 0 ulp in `tests/gpu_lower/cases.txt`.
`voice_edges.flow` covers the boundaries a voice bank actually runs in, with
one kernel and four dispatches: 64 voices of which 8 are silent (gain 0, so
they render zeros while their phase keeps advancing), then 16 voices, then 0
voices, then a reset block that starts from a zeroed state. The state and
output buffers of the reduced and empty dispatches are sentinel-filled and
larger than the region those dispatches may write, so a thread outside the
voice count that stores anyway fails the case; the reset block must match a
replay from zero and differ from the continuation of the state it replaced.
It also shows why a kernel name has to avoid MSL builtins: a kernel named
`step` lowered to SPIR-V but never appeared in the Metal metallib, so the
kernel is `render_step`. Registered at 0 ulp in
`tests/gpu_lower/cases.txt`.

`bit_ops.flow` checks integer `&`, `|`, `^`, `<<` and `>>` in a kernel. The
inputs span the whole i32 range and over 400 of the 1000 are negative, so
`>>` must be the host's arithmetic shift: lowered as a logical shift, 489 of
the 5000 outputs differed on Metal. Shift counts stay below 32, where the
host and `arith` agree. It was bit-identical through Metal and MoltenVK on
Apple M4 Max.

`remainder.flow` checks integer `%` in a kernel (#1770): `(idx[t] + 3) % n`
for a ring index advanced by more than one, plus a negative dividend and a
negative divisor, where the result must keep the dividend's sign as the
host's truncating remainder does. Its CPU build checks every thread against
`l - (l / r) * r` and hand-computed values. It was 64/64 bit-identical on all
three buffers through Mesa lavapipe (Vulkan on the CPU, Linux x86-64);
the reference-host cells above stay pending until measured there.

`voice_invalid.flow` takes the counts a host passes when its own bookkeeping
is wrong. A negative count makes `voice < voices` false for every thread, so
the dispatch must leave both the state buffer and the output at their
sentinel; a count of 100 against a 64-thread launch advances the 64 voices
that exist and leaves voices 64..99 and their slice of the output untouched.
The case records this as observable behaviour: a host that miscounts loses
the block it meant to render, and cannot reach memory outside the buffer the
launch addresses. Which counts to accept is the host's decision, so the case
documents the kernel side only. Registered at 0 ulp in
`tests/gpu_lower/cases.txt`.

`voice_independence.flow` is the case for the claim the other voice cases
assume: one voice cannot disturb another voice's bytes. Two dispatches of one
64-voice one-pole bank differ in exactly one parameter, voice 17's gain, so
every other voice's samples and state must come out bit-identical between the
two dispatches while voice 17 must change; a kernel that mixed voices or shared
a recurrence fails even when both dispatches agree with the CPU build of the
kernel itself. It also carries the reference here that never sees the SoA
argument list: `main()` keeps one `Voice` struct per voice and replays each
voice on its own into the same output layout. `damping` is 0.5, so the
recurrence's multiply is exact and a build that fuses it with the add and one
that does not agree bit for bit. Four sentinel slots past the region a
64 x 32 dispatch may write cover bounds. Overlapping in and out buffers cannot
be expressed through gpu-lower, which gives every kernel argument its own
buffer, so aliasing stays untested here. The Vulkan cell was 4/4 buffers
bit-identical on the reference host; Metal and MLX were not measured here.

Every established case above is bit for bit, so `tests/gpu_lower/cases.txt`
sets a tolerance of 0 ulp for all of them. `msl` runs the same MSL as
`metal` and gives the same results. PTX, the cubin and the code object were
not run: there is no NVIDIA or AMD GPU here.

### Tests

```text
./flow tool tests/gpu_lower/run.flow [--require T,T,...] [--only PROGRAM]
```

The runner lowers every program in `tests/gpu_lower/cases.txt` to every
target, runs the runnable ones with `--run`, and reports PASS, SKIP (a
tool or the hardware is missing) or FAIL. A target named in `--require`
fails where it would skip. On this Mac, `--require spirv,metal,mlx,ptx,hsaco`
passes.

It then checks that a broken kernel fails. It runs the first program again
with `FLOW_GPU_LOWER_MUTATE=addf-subf`, which turns the kernel's first
`arith.addf` into `arith.subf` before lowering, and requires exit status 1
and a FAIL line. For saxpy that run reports 0/1000 bit-identical.

The CPU build and the GPU kernel come from the same source, so the check
finds faults in lowering, code generation and the runtimes. A kernel that
is wrong in its source is wrong on both sides and passes.

## INT8 tensor cores

`gpu_mma_m8n8k16_s8(a, b, c0, c1, j)` is one warp's
`mma.sync.aligned.m8n8k16.row.col.s32.s8.s8.s32`: D = A B + C, A 8 x 16 and
B 16 x 8 in signed bytes, i32 sums that wrap. Each lane passes its fragments
in PTX's layout (a and b pack four bytes, c0 and c1 are its two C elements),
and `j`, a literal 0 or 1, picks which of its two D elements the call returns.
The two calls that read d0 and d1 of the same operands become one
instruction. It lowers only through NVVM (`--target ptx`, `cubin`).

`std.gpu_cpu` runs it as the hardware does: each lane posts its fragments,
the workgroup meets at a barrier, each lane computes its element from the
warp's fragments, and a second barrier keeps the next call from overwriting
them. So every lane of the workgroup must reach the call, and the workgroup
must hold whole warps.

`tests/gpu_lower/nvvm/mma_s8.flow` multiplies four warps' random matrices,
with C near +-2^31 so some sums wrap, and checks every lane against D
computed directly. A wrong A layout, B layout or byte order each fail it. On
a Tesla T4 the kernel's output had the CPU build's sha256. It is not in
`cases.txt`, which runs every case on SPIR-V and Metal.

## FP16 tensor cores

`gpu_mma_m16n8k8_f16(a0, a1, b, c0, c1, c2, c3, j)` is one warp's
`mma.sync.aligned.m16n8k8.row.col.f32.f16.f16.f32`: D = A B + C, A 16 x 8
and B 8 x 8 in f16, C and D in f32. a0, a1 and b are f16 pairs packed in an
i32; c0 to c3 are the lane's four C elements; `j`, a literal 0 to 3, picks
the D element. Calls on the same operands become one instruction. It lowers
only through NVVM and needs sm_75 or later.

`gpu_f16x2(lo, hi)` rounds two f32 to f16 (to nearest, ties to even) and
packs them, lo in the low half. `gpu_f16(v, j)` widens half j of v back to
f32, exactly. Both are plain integer and float ops and lower on every target.

`std.gpu_cpu` sums the exact products and C in double and rounds once. A T4
rounds its partial sums, so its D can differ by 1 ulp.
`tests/gpu_lower/nvvm/mma_f16.flow` checks four warps against that sum and
the f16 round trip against its error bound. Swapping A's two registers makes
it fail. On a Tesla T4, 466 of 512 D values matched the CPU build bit for bit
and the rest were 1 ulp away; the round trips matched all 256.

## Known gaps

- The `@gpu` emitter in `compiler/src/mlirgen.flow` accepts thread and
  block ids, `+ - * /`, integer `%`, comparisons, `if`, counted `for`
  loops, `while` loops, loads, stores and `gpu_barrier()`. Integer `%` is the host's
  truncating remainder (the sign follows the dividend), lowered to
  `arith.remsi` on signed scalars (#1770); float and unsigned `%` are
  refused by name. Integer `& | ^ << >>` lower to `arith.andi`, `ori`,
  `xori`, `shli`, and `shrsi` (`shrui` on an unsigned operand), as the
  host computes them; on a float they are refused. A shift by the
  operand's width or more is undefined on the host and poison in `arith`.
  `and` and `or` short-circuit as on the host: the right side is
  evaluated inside an `scf.if` only when it decides the result, so
  `i < n and x[i] > 0.0` never loads `x[n]`. `break` and `continue` in a
  `while` loop leave or skip a round through a loop-carried code the body
  resets every round: the rest of a block after a statement that may reach
  one runs inside an `scf.if` on that code, so a barrier there is refused
  (#1960). In a `for` loop, whose `scf.for` has no early exit, both are
  refused by name. A cast between two scalar
  types is the arith conversion the host's C cast performs (`arith.sitofp`
  and `fptosi`, `extf` and `truncf`, `extsi` and `trunci`); a cast to or
  from a pointer, bool or unsigned type is refused by name. It inlines
  a call to another `@gpu` function (see "Calls to another `@gpu`
  function"), which does reach the callee's statements. A local
  assigned inside an `if` is not merged after it. The Lennard-Jones kernel
  splits its pair loop at `i` to skip the self pair without a branch.
- A kernel may call `exp`, `exp2`, `log`, `log2`, `sqrt`, `sin`, `cos`,
  `tanh`, `fabs`, `floor` and `ceil` on a float, each one `math` dialect op
  of the operand's type. `exp2(x)` is `math.powf` of 2 and x, because LLVM
  22 has no SPIR-V lowering for `math.exp2`. SPIR-V, Metal and MLX lower
  them. On Apple M4 Max, Metal's results are within 2 ulp of the CPU build's
  libm in `math_ops.flow` (8071 of 11000 bit for bit), which `cases.txt` limits to
  those three targets with `targets=spirv,metal,mlx`. NVVM and ROCDL lower
  these ops to libdevice and OCML calls, which nothing here links, so
  `--target ptx`, `cubin` and `hsaco` refuse such a kernel by name (exit 4).
- `@shared` arrays are one-dimensional, of f32, f64 or i32.
- The cubin path has not run, because `ptxas` is not installed here.
- PTX and the AMDGPU code object are generated and checked but have not
  run. A host that launches the PTX must pass each memref as the five
  descriptor fields and use blocks of the kernel's workgroup size.
- An MLX output starts at zero, so the MLX target cannot run a kernel that
  updates a buffer in place.
- Three differences between flowc's C backend and the gpu dialect turned
  up while writing the tests. The test kernels write their types and put
  float constants in typed locals to avoid them:
  - an unannotated `let v = p[i]` with `p: ptr<f32>` is `int32_t` in C;
  - a float literal next to an f32 operand is a C `double`, where the gpu
    dialect keeps it f32 unless the `let` annotation or the assigned local
    is f64, which the literal takes (#1909);
  - the `vectorize(enable)` pragma on reductions lets clang reorder float
    additions.
