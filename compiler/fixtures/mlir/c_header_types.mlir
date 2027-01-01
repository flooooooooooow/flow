module {
func.func private @memset(!llvm.ptr, i32, i64) -> !llvm.ptr
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @memcmp(!llvm.ptr, !llvm.ptr, i64) -> i32
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("before %d after %d stamp %d\0A\00") {addr_space = 0 : i32} : !llvm.array<29 x i8>
llvm.mlir.global internal constant @str_1("copied\0A\00") {addr_space = 0 : i32} : !llvm.array<8 x i8>
// Struct: Holder
// Fields:
//   before: i32
//   q: !llvm.array<2 x i64>
//   stamp: i64
//   after: i32
func.func @fill(%arg0: !llvm.ptr) -> () {
%v1 = llvm.getelementptr %arg0[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v2 = arith.constant 255 : i32
%v3 = arith.constant 16 : i32
%v4 = arith.extsi %v3 : i32 to i64
%v5 = func.call @memset(%v1, %v2, %v4) : (!llvm.ptr, i32, i64) -> !llvm.ptr
%v6 = arith.constant 42 : i32
%v7 = arith.extsi %v6 : i32 to i64
%v8 = llvm.getelementptr %arg0[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
llvm.store %v7, %v8 : i64, !llvm.ptr
func.return
}
func.func @main() -> i32 {
%v9 = llvm.mlir.constant(1 : i64) : i64
%v10 = llvm.alloca %v9 x !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)> : (i64) -> !llvm.ptr
%v11 = llvm.mlir.constant(1 : i64) : i64
%v12 = llvm.alloca %v11 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
%v13 = llvm.mlir.undef : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v14 = arith.constant 1 : i32
%v15 = llvm.insertvalue %v14, %v13[0] : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v16 = llvm.mlir.zero : !llvm.array<2 x i64>
%v17 = llvm.insertvalue %v16, %v15[1] : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v18 = arith.constant 0 : i64
%v19 = llvm.insertvalue %v18, %v17[2] : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v20 = arith.constant 2 : i32
%v21 = llvm.insertvalue %v20, %v19[3] : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
llvm.store %v21, %v10 : !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>, !llvm.ptr
func.call @fill(%v10) : (!llvm.ptr) -> ()
%v22 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v23 = llvm.load %v10 : !llvm.ptr -> !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v24 = llvm.getelementptr %v10[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v25 = llvm.load %v24 : !llvm.ptr -> i32
%v26 = llvm.load %v10 : !llvm.ptr -> !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v27 = llvm.getelementptr %v10[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v28 = llvm.load %v27 : !llvm.ptr -> i32
%v29 = llvm.load %v10 : !llvm.ptr -> !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v30 = llvm.getelementptr %v10[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v31 = llvm.load %v30 : !llvm.ptr -> i64
%v32 = arith.trunci %v31 : i64 to i32
%v33 = llvm.call @printf(%v22, %v25, %v28, %v32) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32, i32, i32) -> i32
%v34 = llvm.mlir.undef : !llvm.array<2 x i64>
llvm.store %v34, %v12 : !llvm.array<2 x i64>, !llvm.ptr
%v35 = llvm.getelementptr %v10[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v36 = arith.constant 16 : i32
%v37 = arith.extsi %v36 : i32 to i64
%v38 = func.call @memcpy(%v12, %v35, %v37) : (!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
%v39 = llvm.getelementptr %v10[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, !llvm.array<2 x i64>, i64, i32)>
%v40 = arith.constant 16 : i32
%v41 = arith.extsi %v40 : i32 to i64
%v42 = func.call @memcmp(%v12, %v39, %v41) : (!llvm.ptr, !llvm.ptr, i64) -> i32
%v43 = arith.constant 0 : i32
%v44 = arith.cmpi eq, %v42, %v43 : i32
cf.cond_br %v44, ^b1, ^b2
^b1:
%v45 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v46 = llvm.call @printf(%v45) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
cf.br ^b3
^b2:
cf.br ^b3
^b3:
%v47 = arith.constant 0 : i32
func.return %v47 : i32
}
}
