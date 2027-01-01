module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_1("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_2("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_3("array index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<26 x i8>
func.func private @__flow_fault(%arg0: !llvm.ptr) {
%fd = arith.constant 2 : i32
%pre = llvm.mlir.addressof @str_1 : !llvm.ptr
%n6 = arith.constant 6 : i64
%w0 = func.call @write(%fd, %pre, %n6) : (i32, !llvm.ptr, i64) -> i64
%n = func.call @strlen(%arg0) : (!llvm.ptr) -> i64
%w1 = func.call @write(%fd, %arg0, %n) : (i32, !llvm.ptr, i64) -> i64
%nl = llvm.mlir.addressof @str_2 : !llvm.ptr
%n1 = arith.constant 1 : i64
%w2 = func.call @write(%fd, %nl, %n1) : (i32, !llvm.ptr, i64) -> i64
func.call @abort() : () -> ()
func.return
}
func.func @fill(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v1 = arith.constant 0 : i32
%v2 = arith.index_cast %v1 : i32 to index
%v3 = arith.constant 0 : index
%v4 = arith.constant 16 : i32
%v5 = arith.index_cast %v4 : i32 to index
%v6 = arith.constant 4 : index
affine.for %v7 = %v2 to %v5 step 4 {
%v8 = arith.subi %v5, %v7 : index
%v9 = affine.min affine_map<(d0) -> (d0, 4)> (%v8)
affine.for %v10 = %v3 to %v9 step 1 {
%v11 = arith.addi %v7, %v10 : index
%v12 = arith.constant 1.0 : f64
%v13 = arith.truncf %v12 : f64 to f32
memref.store %v13, %arg0[%v11] : memref<?xf32>
}
}
func.return
}
func.func @count() -> () {
%v14 = arith.constant 0 : i32
%v15 = arith.index_cast %v14 : i32 to index
%v16 = arith.constant 0 : index
%v17 = arith.constant 4 : i32
%v18 = arith.index_cast %v17 : i32 to index
%v19 = arith.constant 4 : index
affine.for %v20 = %v15 to %v18 step 4 {
%v21 = arith.subi %v18, %v20 : index
%v22 = affine.min affine_map<(d0) -> (d0, 4)> (%v21)
affine.for %v23 = %v16 to %v22 step 1 {
%v24 = arith.addi %v20, %v23 : index
%v25 = arith.index_cast %v24 : index to i64
%v26 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v27 = llvm.call @printf(%v26, %v25) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v28 = arith.constant 0 : i32
}
}
func.return
}
func.func @fill_dynamic(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v29 = arith.constant 0 : i32
%v30 = arith.index_cast %v29 : i32 to index
%v31 = arith.constant 0 : index
%v32 = arith.index_cast %arg1 : i32 to index
%v33 = arith.constant 4 : index
affine.for %v34 = %v30 to %v32 step 4 {
%v35 = arith.subi %v32, %v34 : index
%v36 = affine.min affine_map<(d0) -> (d0, 4)> (%v35)
affine.for %v37 = %v31 to %v36 step 1 {
%v38 = arith.addi %v34, %v37 : index
%v39 = arith.constant 2.0 : f64
%v40 = arith.truncf %v39 : f64 to f32
memref.store %v40, %arg0[%v38] : memref<?xf32>
}
}
func.return
}
func.func @fill_parallel(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v41 = arith.constant 0 : i32
%v42 = arith.index_cast %v41 : i32 to index
%v43 = arith.index_cast %arg1 : i32 to index
affine.parallel (%v44) = (%v42) to (%v43) step (1) {
%v45 = arith.constant 3.0 : f64
%v46 = arith.truncf %v45 : f64 to f32
memref.store %v46, %arg0[%v44] : memref<?xf32>
}
func.return
}
func.func @fill_tiled(%arg0: !llvm.ptr) -> () {
%v47 = arith.constant 0 : i32
%v48 = arith.index_cast %v47 : i32 to index
%v49 = arith.constant 0 : index
%v50 = arith.constant 8 : i32
%v51 = arith.index_cast %v50 : i32 to index
%v52 = arith.constant 4 : index
affine.for %v53 = %v48 to %v51 step 4 {
%v54 = arith.subi %v51, %v53 : index
%v55 = affine.min affine_map<(d0) -> (d0, 4)> (%v54)
affine.for %v56 = %v49 to %v55 step 1 {
%v57 = arith.addi %v53, %v56 : index
%v58 = arith.constant 4.0 : f64
%v59 = arith.index_cast %v57 : index to i32
%v60 = arith.constant 8 : i32
%v61 = arith.cmpi uge, %v59, %v60 : i32
scf.if %v61 {
%v62 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v62) : (!llvm.ptr) -> ()
}
%v63 = arith.truncf %v58 : f64 to f32
%v64 = arith.index_cast %v57 : index to i64
%v65 = llvm.getelementptr %arg0[0, %v64] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<8 x f32>
llvm.store %v63, %v65 : f32, !llvm.ptr
}
}
func.return
}
func.func @fill_tiled_offset(%arg0: !llvm.ptr) -> () {
%v66 = arith.constant 2 : i32
%v67 = arith.index_cast %v66 : i32 to index
%v68 = arith.constant 0 : index
%v69 = arith.constant 10 : i32
%v70 = arith.index_cast %v69 : i32 to index
%v71 = arith.constant 4 : index
affine.for %v72 = %v67 to %v70 step 4 {
%v73 = arith.subi %v70, %v72 : index
%v74 = affine.min affine_map<(d0) -> (d0, 4)> (%v73)
affine.for %v75 = %v68 to %v74 step 1 {
%v76 = arith.addi %v72, %v75 : index
%v77 = arith.constant 5.0 : f64
%v78 = arith.index_cast %v76 : index to i32
%v79 = arith.constant 12 : i32
%v80 = arith.cmpi uge, %v78, %v79 : i32
scf.if %v80 {
%v81 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v81) : (!llvm.ptr) -> ()
}
%v82 = arith.truncf %v77 : f64 to f32
%v83 = arith.index_cast %v76 : index to i64
%v84 = llvm.getelementptr %arg0[0, %v83] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v82, %v84 : f32, !llvm.ptr
}
}
func.return
}
func.func @fill_multitiled(%arg0: !llvm.ptr) -> () {
%v85 = arith.constant 0 : i32
%v86 = arith.index_cast %v85 : i32 to index
%v87 = arith.constant 0 : index
%v88 = arith.constant 12 : i32
%v89 = arith.index_cast %v88 : i32 to index
%v90 = arith.constant 4 : index
affine.for %v91 = %v86 to %v89 step 4 {
%v92 = arith.subi %v89, %v91 : index
%v93 = affine.min affine_map<(d0) -> (d0, 4)> (%v92)
affine.for %v94 = %v87 to %v93 step 1 {
%v95 = arith.addi %v91, %v94 : index
%v96 = arith.constant 6.0 : f64
%v97 = arith.index_cast %v95 : index to i32
%v98 = arith.constant 12 : i32
%v99 = arith.cmpi uge, %v97, %v98 : i32
scf.if %v99 {
%v100 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v100) : (!llvm.ptr) -> ()
}
%v101 = arith.truncf %v96 : f64 to f32
%v102 = arith.index_cast %v95 : index to i64
%v103 = llvm.getelementptr %arg0[0, %v102] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v101, %v103 : f32, !llvm.ptr
}
}
func.return
}
}
