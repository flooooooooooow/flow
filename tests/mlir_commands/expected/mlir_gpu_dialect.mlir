module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func @main() -> i32 {
%v1 = arith.constant 3 : i32
%v2 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v3 = llvm.call @printf(%v2, %v1) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4 = arith.constant 0 : i32
%v5 = arith.constant 0 : i32
func.return %v5 : i32
}
gpu.module @flow_kernels {
gpu.func @saxpy(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: f32, %arg3: i32) kernel attributes {spirv.entry_point_abi = #spirv.entry_point_abi<workgroup_size = [64, 1, 1]>} {
%v6 = gpu.block_id x
%v7 = arith.index_cast %v6 : index to i32
%v8 = gpu.block_dim x
%v9 = arith.index_cast %v8 : index to i32
%v10 = gpu.thread_id x
%v11 = arith.index_cast %v10 : index to i32
%v12 = arith.muli %v7, %v9 : i32
%v13 = arith.addi %v12, %v11 : i32
%v14 = arith.cmpi slt, %v13, %arg3 : i32
scf.if %v14 {
%v15 = arith.index_cast %v13 : i32 to index
%v16 = memref.load %arg0[%v15] : memref<?xf32>
%v17 = arith.index_cast %v13 : i32 to index
%v18 = memref.load %arg1[%v17] : memref<?xf32>
%v19 = math.fma %arg2, %v16, %v18 : f32
%v20 = arith.index_cast %v13 : i32 to index
memref.store %v19, %arg1[%v20] : memref<?xf32>
} else {
// return ignored in gpu kernel
}
gpu.return
}
gpu.func @row_sum(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32) kernel attributes {spirv.entry_point_abi = #spirv.entry_point_abi<workgroup_size = [64, 1, 1]>} {
%v21 = gpu.block_id x
%v22 = arith.index_cast %v21 : index to i32
%v23 = arith.constant 0.0 : f32
%v24 = arith.constant 0 : i32
%v25 = arith.index_cast %v24 : i32 to index
%v26 = arith.index_cast %arg2 : i32 to index
%v27 = arith.constant 1 : index
%v28 = scf.for %v29 = %v25 to %v26 step %v27 iter_args(%v30 = %v23) -> (f32) {
%v31 = arith.index_cast %v29 : index to i32
%v32 = arith.muli %v22, %arg2 : i32
%v33 = arith.addi %v32, %v31 : i32
%v34 = arith.index_cast %v33 : i32 to index
%v35 = memref.load %arg0[%v34] : memref<?xf32>
%v36 = arith.addf %v30, %v35 : f32
scf.yield %v36 : f32
}
gpu.barrier
%v37 = arith.index_cast %v22 : i32 to index
memref.store %v28, %arg1[%v37] : memref<?xf32>
gpu.return
}
gpu.func @tiles(%arg0: memref<?xi32>) kernel attributes {spirv.entry_point_abi = #spirv.entry_point_abi<workgroup_size = [64, 1, 1]>} {
%v38 = gpu.thread_id x
%v39 = arith.index_cast %v38 : index to i32
%v40 = gpu.block_dim x
%v41 = arith.index_cast %v40 : index to i32
%v42 = arith.constant 1 : i32
%v43 = arith.subi %v41, %v42 : i32
%v44 = arith.index_cast %v39 : i32 to index
memref.store %v43, %arg0[%v44] : memref<?xi32>
gpu.return
}
}
}
