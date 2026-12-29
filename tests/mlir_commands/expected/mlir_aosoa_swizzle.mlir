module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
llvm.mlir.global internal constant @str_0("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_1("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_2("invalid shift (amount out of range or left-shift of negative)\00") {addr_space = 0 : i32} : !llvm.array<62 x i8>
func.func private @__flow_fault(%arg0: !llvm.ptr) {
%fd = arith.constant 2 : i32
%pre = llvm.mlir.addressof @str_0 : !llvm.ptr
%n6 = arith.constant 6 : i64
%w0 = func.call @write(%fd, %pre, %n6) : (i32, !llvm.ptr, i64) -> i64
%n = func.call @strlen(%arg0) : (!llvm.ptr) -> i64
%w1 = func.call @write(%fd, %arg0, %n) : (i32, !llvm.ptr, i64) -> i64
%nl = llvm.mlir.addressof @str_1 : !llvm.ptr
%n1 = arith.constant 1 : i64
%w2 = func.call @write(%fd, %nl, %n1) : (i32, !llvm.ptr, i64) -> i64
func.call @abort() : () -> ()
func.return
}
// Struct: Particle_SoA_4
// Fields:
//   x: memref<4xf32>
//   y: memref<4xf32>
// Struct: Particle
// Fields:
//   x: f32
//   y: f32
func.func @update() -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x i32 : (i64) -> !llvm.ptr
%v5 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>
llvm.store %v5, %v2 : !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>, !llvm.ptr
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
%v11 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>
%v12 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>
%v13 = llvm.load %v4 : !llvm.ptr -> i32
%v14 = llvm.load %v4 : !llvm.ptr -> i32
%v15 = arith.constant 2 : i32
%v16 = arith.constant 32 : i32
%v17 = arith.cmpi uge, %v15, %v16 : i32
scf.if %v17 {
%v18 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v18) : (!llvm.ptr) -> ()
}
%v19 = arith.shrsi %v14, %v15 : i32
%v20 = arith.xori %v13, %v19 : i32
%v21 = arith.truncf %v10 : f64 to f32
%v22 = arith.extsi %v20 : i32 to i64
%v23 = llvm.getelementptr %v12[0, %v22] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f32>
llvm.store %v21, %v23 : f32, !llvm.ptr
%v24 = arith.constant 2.0 : f64
%v25 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>
%v26 = llvm.getelementptr %v2[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x f32>, !llvm.array<4 x f32>)>
%v27 = llvm.load %v4 : !llvm.ptr -> i32
%v28 = llvm.load %v4 : !llvm.ptr -> i32
%v29 = arith.constant 2 : i32
%v30 = arith.constant 32 : i32
%v31 = arith.cmpi uge, %v29, %v30 : i32
scf.if %v31 {
%v32 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v32) : (!llvm.ptr) -> ()
}
%v33 = arith.shrsi %v28, %v29 : i32
%v34 = arith.xori %v27, %v33 : i32
%v35 = arith.truncf %v24 : f64 to f32
%v36 = arith.extsi %v34 : i32 to i64
%v37 = llvm.getelementptr %v26[0, %v36] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f32>
llvm.store %v35, %v37 : f32, !llvm.ptr
%v38 = llvm.load %v4 : !llvm.ptr -> i32
%v39 = arith.constant 1 : i32
%v40 = arith.addi %v38, %v39 : i32
llvm.store %v40, %v4 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v41 = llvm.load %v4 : !llvm.ptr -> i32
func.return %v41 : i32
}
}
