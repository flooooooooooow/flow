# GPU compute

Start with the [GPU lowering pipeline](../gpu/lowering-pipeline.md).
It explains the compilation paths and records which target cases have been
measured. Check that page before choosing a backend.

## Reading order

1. Read [GPU memory](../library/gpu-memory.md) and
   [GPU resource types](../library/gpu-resource-types.md) for buffer ownership.
2. Use [GPU graph](../library/gpu-graph.md) to describe dependencies, or
   [GPU tensors](../library/gpu-tensor.md) for tensor operations.
3. Follow the host guide for your path:
   [Resident Metal GPU host](../gpu-host.md) or
   [WebGPU persistent compute](../gpu/persistent-compute.md).
4. Diagnose failures with [GPU descriptor errors](../gpu/descriptor-errors.md)
   and check the [vgpu conformance guide](../gpu/vgpu-conformance.md).

## Related tasks

| Task | Read |
|---|---|
| Submit render work | [GPU render jobs](../library/gpu-render.md) |
| Write graphics shaders | [Graphics and games](graphics.md) |
| Use GPU work in a numerical application | [Numerics and machine learning](ml.md) |
| Evaluate experimental audio batching | [GPU audio voice batching](../gpu/audio-voice-batching.md) |
| Inspect MLIR command options | [MLIR optimisation flags](../language/mlir-opt-flags.md) |

Examples live under [examples/gpu](../../examples/gpu/).
