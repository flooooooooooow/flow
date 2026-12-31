module {
func.func private @abs(i32) -> i32
func.func private @puts(!llvm.ptr) -> i32
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_1("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_2("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
// Constant: LIMIT
llvm.mlir.global internal constant @LIMIT(12 : i32) : i32
// Constant: SCALE
llvm.mlir.global internal constant @SCALE(0.5 : f64) : f64
// Constant: WIDE
llvm.mlir.global internal constant @WIDE(-9000000000 : i64) : i64
// Constant: NAME
llvm.mlir.global internal constant @NAME("consts\00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
// Constant: MASK
llvm.mlir.global internal constant @MASK(240 : i32) : i32
func.func @limit() -> i32 {
%v1 = llvm.mlir.addressof @LIMIT : !llvm.ptr
%v2 = llvm.load %v1 : !llvm.ptr -> i32
func.return %v2 : i32
}
func.func @fib(%arg0: i32) -> i64 {
%v3 = arith.constant 2 : i32
%v4 = arith.cmpi slt, %arg0, %v3 : i32
cf.cond_br %v4, ^b1, ^b2
^b1:
%v5 = arith.extsi %arg0 : i32 to i64
func.return %v5 : i64
^b2:
cf.br ^b3
^b3:
%v6 = arith.constant 1 : i32
%v7 = arith.subi %arg0, %v6 : i32
%v8 = func.call @fib(%v7) : (i32) -> i64
%v9 = arith.constant 2 : i32
%v10 = arith.subi %arg0, %v9 : i32
%v11 = func.call @fib(%v10) : (i32) -> i64
%v12 = arith.addi %v8, %v11 : i64
func.return %v12 : i64
}
func.func @gcd(%arg0: i32, %arg1: i32) -> i32 {
%v13 = arith.constant 0 : i32
%v14 = arith.cmpi eq, %arg1, %v13 : i32
cf.cond_br %v14, ^b4, ^b5
^b4:
func.return %arg0 : i32
^b5:
cf.br ^b6
^b6:
%v15 = arith.remsi %arg0, %arg1 : i32
%v16 = func.call @gcd(%arg1, %v15) : (i32, i32) -> i32
func.return %v16 : i32
}
func.func @report(%arg0: i32) -> () {
%v17 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v18 = llvm.call @printf(%v17, %arg0) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v19 = arith.constant 0 : i32
func.return
}
func.func @main() -> i32 {
%v20 = llvm.mlir.constant(1 : i64) : i64
%v21 = llvm.alloca %v20 x i32 : (i64) -> !llvm.ptr
%v22 = llvm.mlir.addressof @LIMIT : !llvm.ptr
%v23 = llvm.load %v22 : !llvm.ptr -> i32
%v24 = func.call @fib(%v23) : (i32) -> i64
%v25 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v26 = llvm.call @printf(%v25, %v24) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v27 = arith.constant 0 : i32
%v28 = arith.constant 84 : i32
%v29 = arith.constant 36 : i32
%v30 = func.call @gcd(%v28, %v29) : (i32, i32) -> i32
%v31 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v32 = llvm.call @printf(%v31, %v30) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v33 = arith.constant 0 : i32
%v34 = arith.constant 0 : i32
%v35 = arith.constant 17 : i32
%v36 = arith.subi %v34, %v35 : i32
%v37 = func.call @abs(%v36) : (i32) -> i32
func.call @report(%v37) : (i32) -> ()
%v38 = llvm.mlir.addressof @NAME : !llvm.ptr
%v39 = func.call @puts(%v38) : (!llvm.ptr) -> i32
%v40 = llvm.mlir.addressof @WIDE : !llvm.ptr
%v41 = llvm.load %v40 : !llvm.ptr -> i64
%v42 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v43 = llvm.call @printf(%v42, %v41) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v44 = arith.constant 0 : i32
%v45 = llvm.mlir.addressof @SCALE : !llvm.ptr
%v46 = llvm.load %v45 : !llvm.ptr -> f64
%v47 = arith.constant 3.0 : f64
%v48 = arith.mulf %v46, %v47 : f64
%v49 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v50 = llvm.call @printf(%v49, %v48) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v51 = arith.constant 0 : i32
%v52 = llvm.mlir.addressof @MASK : !llvm.ptr
%v53 = llvm.load %v52 : !llvm.ptr -> i32
%v54 = arith.ori %v53, %v53 : i32
%v55 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v56 = llvm.call @printf(%v55, %v54) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v57 = arith.constant 0 : i32
%v58 = arith.constant 0 : i32
llvm.store %v58, %v21 : i32, !llvm.ptr
%v59 = arith.constant 0 : i32
%v60 = llvm.mlir.addressof @LIMIT : !llvm.ptr
%v61 = llvm.load %v60 : !llvm.ptr -> i32
%v62 = arith.index_cast %v59 : i32 to index
%v63 = arith.index_cast %v61 : i32 to index
%v64 = arith.constant 1 : index
%v65 = arith.constant -1 : index
%v66 = arith.cmpi sle, %v62, %v63 : index
%v67 = arith.select %v66, %v64, %v65 : index
cf.cond_br %v66, ^b7, ^b8
^b7:
%v68 = arith.constant 1 : index
cf.br ^b9(%v62 : index)
^b9(%v69: index):
%v70 = arith.cmpi slt, %v69, %v63 : index
cf.cond_br %v70, ^b10(%v69 : index), ^b11(%v69 : index)
^b10(%v71: index):
%v72 = llvm.load %v21 : !llvm.ptr -> i32
%v73 = arith.index_cast %v71 : index to i32
%v74 = arith.addi %v72, %v73 : i32
llvm.store %v74, %v21 : i32, !llvm.ptr
%v75 = arith.addi %v71, %v68 : index
cf.br ^b9(%v75 : index)
^b8:
%v76 = arith.constant -1 : index
cf.br ^b12(%v62 : index)
^b12(%v77: index):
%v78 = arith.cmpi sgt, %v77, %v63 : index
cf.cond_br %v78, ^b13(%v77 : index), ^b11(%v77 : index)
^b13(%v79: index):
%v80 = llvm.load %v21 : !llvm.ptr -> i32
%v81 = arith.index_cast %v79 : index to i32
%v82 = arith.addi %v80, %v81 : i32
llvm.store %v82, %v21 : i32, !llvm.ptr
%v83 = arith.addi %v79, %v76 : index
cf.br ^b12(%v83 : index)
^b11(%v84: index):
%v85 = llvm.load %v21 : !llvm.ptr -> i32
func.call @report(%v85) : (i32) -> ()
%v86 = arith.constant 0 : i32
func.return %v86 : i32
}
}
