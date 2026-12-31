module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("statics\00") {addr_space = 0 : i32} : !llvm.array<8 x i8>
llvm.mlir.global internal constant @str_1("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_2("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_3("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_4("array index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<26 x i8>
llvm.mlir.global internal constant @str_5("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_6("%s\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func private @__flow_fault(%arg0: !llvm.ptr) {
%fd = arith.constant 2 : i32
%pre = llvm.mlir.addressof @str_2 : !llvm.ptr
%n6 = arith.constant 6 : i64
%w0 = func.call @write(%fd, %pre, %n6) : (i32, !llvm.ptr, i64) -> i64
%n = func.call @strlen(%arg0) : (!llvm.ptr) -> i64
%w1 = func.call @write(%fd, %arg0, %n) : (i32, !llvm.ptr, i64) -> i64
%nl = llvm.mlir.addressof @str_3 : !llvm.ptr
%n1 = arith.constant 1 : i64
%w2 = func.call @write(%fd, %nl, %n1) : (i32, !llvm.ptr, i64) -> i64
func.call @abort() : () -> ()
func.return
}
// Module static: dep_calls
llvm.mlir.global internal @dep_calls(0 : i32) : i32
func.func @dep_scale(%arg0: i32) -> i32 {
%v1 = llvm.mlir.addressof @dep_calls : !llvm.ptr
%v2 = llvm.load %v1 : !llvm.ptr -> i32
%v3 = arith.constant 1 : i32
%v4 = arith.addi %v2, %v3 : i32
%v5 = llvm.mlir.addressof @dep_calls : !llvm.ptr
llvm.store %v4, %v5 : i32, !llvm.ptr
%v6 = arith.constant 3 : i32
%v7 = arith.muli %arg0, %v6 : i32
func.return %v7 : i32
}
func.func @dep_total() -> i32 {
%v8 = llvm.mlir.addressof @dep_calls : !llvm.ptr
%v9 = llvm.load %v8 : !llvm.ptr -> i32
func.return %v9 : i32
}
// Module static: counter
llvm.mlir.global internal @counter(0 : i32) : i32
// Module static: table
llvm.mlir.global internal @table() : !llvm.array<4 x i32> {
%v10 = llvm.mlir.zero : !llvm.array<4 x i32>
%v11 = llvm.mlir.constant(3 : i32) : i32
%v12 = llvm.insertvalue %v11, %v10[0] : !llvm.array<4 x i32>
%v13 = llvm.mlir.constant(1 : i32) : i32
%v14 = llvm.insertvalue %v13, %v12[1] : !llvm.array<4 x i32>
%v15 = llvm.mlir.constant(4 : i32) : i32
%v16 = llvm.insertvalue %v15, %v14[2] : !llvm.array<4 x i32>
%v17 = llvm.mlir.constant(1 : i32) : i32
%v18 = llvm.insertvalue %v17, %v16[3] : !llvm.array<4 x i32>
llvm.return %v18 : !llvm.array<4 x i32>
}
// Module static: scale
llvm.mlir.global internal @scale(2.50000000000000000e+00 : f64) : f64
// Module static (string): label
llvm.mlir.global internal @label() {addr_space = 0 : i32} : !llvm.ptr {
%v19 = llvm.mlir.addressof @str_0 : !llvm.ptr
llvm.return %v19 : !llvm.ptr
}
func.func @next_id() -> i32 {
%v20 = llvm.mlir.addressof @counter : !llvm.ptr
%v21 = llvm.load %v20 : !llvm.ptr -> i32
%v22 = arith.constant 1 : i32
%v23 = arith.addi %v21, %v22 : i32
%v24 = llvm.mlir.addressof @counter : !llvm.ptr
llvm.store %v23, %v24 : i32, !llvm.ptr
%v25 = llvm.mlir.addressof @counter : !llvm.ptr
%v26 = llvm.load %v25 : !llvm.ptr -> i32
func.return %v26 : i32
}
func.func @main() -> i32 {
%v27 = llvm.mlir.constant(1 : i64) : i64
%v28 = llvm.alloca %v27 x i32 : (i64) -> !llvm.ptr
%v29 = func.call @next_id() : () -> i32
%v30 = func.call @next_id() : () -> i32
%v31 = llvm.mlir.addressof @counter : !llvm.ptr
%v32 = llvm.load %v31 : !llvm.ptr -> i32
%v33 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v34 = llvm.call @printf(%v33, %v32) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v35 = arith.constant 0 : i32
%v36 = arith.constant 9 : i32
%v37 = llvm.mlir.addressof @table : !llvm.ptr
%v38 = arith.constant 2 : i32
%v39 = arith.constant 4 : i32
%v40 = arith.cmpi uge, %v38, %v39 : i32
scf.if %v40 {
%v41 = llvm.mlir.addressof @str_4 : !llvm.ptr
func.call @__flow_fault(%v41) : (!llvm.ptr) -> ()
}
%v42 = arith.extsi %v38 : i32 to i64
%v43 = llvm.getelementptr %v37[0, %v42] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v36, %v43 : i32, !llvm.ptr
%v44 = arith.constant 0 : i32
llvm.store %v44, %v28 : i32, !llvm.ptr
%v45 = arith.constant 0 : i32
%v46 = arith.constant 4 : i32
%v47 = arith.index_cast %v45 : i32 to index
%v48 = arith.index_cast %v46 : i32 to index
%v49 = arith.constant 1 : index
%v50 = arith.constant -1 : index
%v51 = arith.cmpi sle, %v47, %v48 : index
%v52 = arith.select %v51, %v49, %v50 : index
cf.br ^b1(%v47 : index)
^b1(%v53: index):
%v54 = arith.cmpi slt, %v53, %v48 : index
%v55 = arith.cmpi sgt, %v53, %v48 : index
%v56 = arith.select %v51, %v54, %v55 : i1
cf.cond_br %v56, ^b2(%v53 : index), ^b3(%v53 : index)
^b2(%v57: index):
%v58 = llvm.load %v28 : !llvm.ptr -> i32
%v59 = llvm.mlir.addressof @table : !llvm.ptr
%v60 = arith.index_cast %v57 : index to i32
%v61 = arith.constant 4 : i32
%v62 = arith.cmpi uge, %v60, %v61 : i32
scf.if %v62 {
%v63 = llvm.mlir.addressof @str_4 : !llvm.ptr
func.call @__flow_fault(%v63) : (!llvm.ptr) -> ()
}
%v64 = arith.index_cast %v57 : index to i64
%v65 = llvm.getelementptr %v59[0, %v64] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v66 = llvm.load %v65 : !llvm.ptr -> i32
%v67 = arith.addi %v58, %v66 : i32
llvm.store %v67, %v28 : i32, !llvm.ptr
%v68 = arith.addi %v57, %v52 : index
cf.br ^b1(%v68 : index)
^b3(%v69: index):
%v70 = llvm.load %v28 : !llvm.ptr -> i32
%v71 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v72 = llvm.call @printf(%v71, %v70) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v73 = arith.constant 0 : i32
%v74 = llvm.mlir.addressof @scale : !llvm.ptr
%v75 = llvm.load %v74 : !llvm.ptr -> f64
%v76 = llvm.mlir.addressof @str_5 : !llvm.ptr
%v77 = llvm.call @printf(%v76, %v75) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v78 = arith.constant 0 : i32
%v79 = llvm.mlir.addressof @label : !llvm.ptr
%v80 = llvm.load %v79 : !llvm.ptr -> !llvm.ptr
%v81 = llvm.mlir.addressof @str_6 : !llvm.ptr
%v82 = llvm.call @printf(%v81, %v80) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, !llvm.ptr) -> i32
%v83 = arith.constant 0 : i32
%v84 = arith.constant 7 : i32
%v85 = func.call @dep_scale(%v84) : (i32) -> i32
%v86 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v87 = llvm.call @printf(%v86, %v85) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v88 = arith.constant 0 : i32
%v89 = llvm.mlir.addressof @dep_calls : !llvm.ptr
%v90 = llvm.load %v89 : !llvm.ptr -> i32
%v91 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v92 = llvm.call @printf(%v91, %v90) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v93 = arith.constant 0 : i32
%v94 = arith.constant 0 : i32
func.return %v94 : i32
}
}
