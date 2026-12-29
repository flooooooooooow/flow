module {
// Struct: Particle_SoA_4
// Fields:
//   x: memref<5xf32>
//   y: memref<5xf32>
// Struct: Particle
// Fields:
//   x: f32
//   y: f32
func.func @update() -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x i32 : (i64) -> !llvm.ptr
%v5 = llvm.mlir.undef : !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>
llvm.store %v5, %v2 : !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>, !llvm.ptr
%v6 = arith.constant 0 : i32
llvm.store %v6, %v4 : i32, !llvm.ptr
cf.br ^b1
^b1:
%v7 = llvm.load %v4 : !llvm.ptr -> i32
%v8 = arith.constant 4 : i32
%v9 = arith.cmpi slt, %v7, %v8 : i32
cf.cond_br %v9, ^b2, ^b3
^b2:
%v10 = arith.constant 1.0 : f64
%v11 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>
%v12 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>
%v13 = llvm.load %v4 : !llvm.ptr -> i32
%v14 = arith.truncf %v10 : f64 to f32
%v15 = arith.extsi %v13 : i32 to i64
%v16 = llvm.getelementptr %v12[0, %v15] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x f32>
llvm.store %v14, %v16 : f32, !llvm.ptr
%v17 = arith.constant 2.0 : f64
%v18 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>
%v19 = llvm.getelementptr %v2[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<5 x f32>, !llvm.array<5 x f32>)>
%v20 = llvm.load %v4 : !llvm.ptr -> i32
%v21 = arith.truncf %v17 : f64 to f32
%v22 = arith.extsi %v20 : i32 to i64
%v23 = llvm.getelementptr %v19[0, %v22] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x f32>
llvm.store %v21, %v23 : f32, !llvm.ptr
%v24 = llvm.load %v4 : !llvm.ptr -> i32
%v25 = arith.constant 1 : i32
%v26 = arith.addi %v24, %v25 : i32
llvm.store %v26, %v4 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v27 = llvm.load %v4 : !llvm.ptr -> i32
func.return %v27 : i32
}
}
