module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
func.func private @abs(i32) -> i32
func.func private @puts(!llvm.ptr) -> i32
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_1("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_2("division by zero\00") {addr_space = 0 : i32} : !llvm.array<17 x i8>
llvm.mlir.global internal constant @str_3("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_4("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_5("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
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
%v15 = arith.constant 0 : i32
%v16 = arith.cmpi eq, %arg1, %v15 : i32
scf.if %v16 {
%v17 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v17) : (!llvm.ptr) -> ()
}
%v18 = arith.remsi %arg0, %arg1 : i32
%v19 = func.call @gcd(%arg1, %v18) : (i32, i32) -> i32
func.return %v19 : i32
}
func.func @report(%arg0: i32) -> () {
%v20 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v21 = llvm.call @printf(%v20, %arg0) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v22 = arith.constant 0 : i32
func.return
}
func.func @main() -> i32 {
%v23 = llvm.mlir.constant(1 : i64) : i64
%v24 = llvm.alloca %v23 x i32 : (i64) -> !llvm.ptr
%v25 = llvm.mlir.addressof @LIMIT : !llvm.ptr
%v26 = llvm.load %v25 : !llvm.ptr -> i32
%v27 = func.call @fib(%v26) : (i32) -> i64
%v28 = llvm.mlir.addressof @str_4 : !llvm.ptr
%v29 = llvm.call @printf(%v28, %v27) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v30 = arith.constant 0 : i32
%v31 = arith.constant 84 : i32
%v32 = arith.constant 36 : i32
%v33 = func.call @gcd(%v31, %v32) : (i32, i32) -> i32
%v34 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v35 = llvm.call @printf(%v34, %v33) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v36 = arith.constant 0 : i32
%v37 = arith.constant 0 : i32
%v38 = arith.constant 17 : i32
%v39 = arith.subi %v37, %v38 : i32
%v40 = func.call @abs(%v39) : (i32) -> i32
func.call @report(%v40) : (i32) -> ()
%v41 = llvm.mlir.addressof @NAME : !llvm.ptr
%v42 = func.call @puts(%v41) : (!llvm.ptr) -> i32
%v43 = llvm.mlir.addressof @WIDE : !llvm.ptr
%v44 = llvm.load %v43 : !llvm.ptr -> i64
%v45 = llvm.mlir.addressof @str_4 : !llvm.ptr
%v46 = llvm.call @printf(%v45, %v44) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v47 = arith.constant 0 : i32
%v48 = llvm.mlir.addressof @SCALE : !llvm.ptr
%v49 = llvm.load %v48 : !llvm.ptr -> f64
%v50 = arith.constant 3.0 : f64
%v51 = arith.mulf %v49, %v50 : f64
%v52 = llvm.mlir.addressof @str_5 : !llvm.ptr
%v53 = llvm.call @printf(%v52, %v51) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v54 = arith.constant 0 : i32
%v55 = llvm.mlir.addressof @MASK : !llvm.ptr
%v56 = llvm.load %v55 : !llvm.ptr -> i32
%v57 = arith.ori %v56, %v56 : i32
%v58 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v59 = llvm.call @printf(%v58, %v57) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v60 = arith.constant 0 : i32
%v61 = arith.constant 0 : i32
llvm.store %v61, %v24 : i32, !llvm.ptr
%v62 = arith.constant 0 : i32
%v63 = llvm.mlir.addressof @LIMIT : !llvm.ptr
%v64 = llvm.load %v63 : !llvm.ptr -> i32
%v65 = arith.index_cast %v62 : i32 to index
%v66 = arith.index_cast %v64 : i32 to index
%v67 = arith.constant 1 : index
%v68 = arith.constant -1 : index
%v69 = arith.cmpi sle, %v65, %v66 : index
%v70 = arith.select %v69, %v67, %v68 : index
cf.cond_br %v69, ^b7, ^b8
^b7:
%v71 = arith.constant 1 : index
cf.br ^b9(%v65 : index)
^b9(%v72: index):
%v73 = arith.cmpi slt, %v72, %v66 : index
cf.cond_br %v73, ^b10(%v72 : index), ^b11(%v72 : index)
^b10(%v74: index):
%v75 = llvm.load %v24 : !llvm.ptr -> i32
%v76 = arith.index_cast %v74 : index to i32
%v77 = arith.addi %v75, %v76 : i32
llvm.store %v77, %v24 : i32, !llvm.ptr
%v78 = arith.addi %v74, %v71 : index
cf.br ^b9(%v78 : index)
^b8:
%v79 = arith.constant -1 : index
cf.br ^b12(%v65 : index)
^b12(%v80: index):
%v81 = arith.cmpi sgt, %v80, %v66 : index
cf.cond_br %v81, ^b13(%v80 : index), ^b11(%v80 : index)
^b13(%v82: index):
%v83 = llvm.load %v24 : !llvm.ptr -> i32
%v84 = arith.index_cast %v82 : index to i32
%v85 = arith.addi %v83, %v84 : i32
llvm.store %v85, %v24 : i32, !llvm.ptr
%v86 = arith.addi %v82, %v79 : index
cf.br ^b12(%v86 : index)
^b11(%v87: index):
%v88 = llvm.load %v24 : !llvm.ptr -> i32
func.call @report(%v88) : (i32) -> ()
%v89 = arith.constant 0 : i32
func.return %v89 : i32
}
}
