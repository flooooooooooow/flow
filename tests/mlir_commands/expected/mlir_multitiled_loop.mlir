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
affine.for %v6 = %v2 to %v5 step 8 {
%v7 = arith.subi %v5, %v6 : index
%v8 = affine.min affine_map<(d0) -> (d0, 8)> (%v7)
affine.for %v9 = %v3 to %v8 step 4 {
%v10 = arith.subi %v8, %v9 : index
%v11 = affine.min affine_map<(d0) -> (d0, 4)> (%v10)
affine.for %v12 = %v3 to %v11 step 1 {
%v13 = arith.addi %v6, %v9 : index
%v14 = arith.addi %v13, %v12 : index
%v15 = arith.constant 1.0 : f64
%v16 = arith.truncf %v15 : f64 to f32
memref.store %v16, %arg0[%v14] : memref<?xf32>
}
}
}
func.return
}
func.func @count() -> () {
%v17 = arith.constant 0 : i32
%v18 = arith.index_cast %v17 : i32 to index
%v19 = arith.constant 0 : index
%v20 = arith.constant 4 : i32
%v21 = arith.index_cast %v20 : i32 to index
affine.for %v22 = %v18 to %v21 step 8 {
%v23 = arith.subi %v21, %v22 : index
%v24 = affine.min affine_map<(d0) -> (d0, 8)> (%v23)
affine.for %v25 = %v19 to %v24 step 4 {
%v26 = arith.subi %v24, %v25 : index
%v27 = affine.min affine_map<(d0) -> (d0, 4)> (%v26)
affine.for %v28 = %v19 to %v27 step 1 {
%v29 = arith.addi %v22, %v25 : index
%v30 = arith.addi %v29, %v28 : index
%v31 = arith.index_cast %v30 : index to i64
%v32 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v33 = llvm.call @printf(%v32, %v31) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v34 = arith.constant 0 : i32
}
}
}
func.return
}
func.func @fill_dynamic(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v35 = arith.constant 0 : i32
%v36 = arith.index_cast %v35 : i32 to index
%v37 = arith.constant 0 : index
%v38 = arith.index_cast %arg1 : i32 to index
affine.for %v39 = %v36 to %v38 step 8 {
%v40 = arith.subi %v38, %v39 : index
%v41 = affine.min affine_map<(d0) -> (d0, 8)> (%v40)
affine.for %v42 = %v37 to %v41 step 4 {
%v43 = arith.subi %v41, %v42 : index
%v44 = affine.min affine_map<(d0) -> (d0, 4)> (%v43)
affine.for %v45 = %v37 to %v44 step 1 {
%v46 = arith.addi %v39, %v42 : index
%v47 = arith.addi %v46, %v45 : index
%v48 = arith.constant 2.0 : f64
%v49 = arith.truncf %v48 : f64 to f32
memref.store %v49, %arg0[%v47] : memref<?xf32>
}
}
}
func.return
}
func.func @fill_parallel(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v50 = arith.constant 0 : i32
%v51 = arith.index_cast %v50 : i32 to index
%v52 = arith.index_cast %arg1 : i32 to index
affine.parallel (%v53) = (%v51) to (%v52) step (1) {
%v54 = arith.constant 3.0 : f64
%v55 = arith.truncf %v54 : f64 to f32
memref.store %v55, %arg0[%v53] : memref<?xf32>
}
func.return
}
func.func @fill_tiled(%arg0: !llvm.ptr) -> () {
%v56 = arith.constant 0 : i32
%v57 = arith.index_cast %v56 : i32 to index
%v58 = arith.constant 0 : index
%v59 = arith.constant 8 : i32
%v60 = arith.index_cast %v59 : i32 to index
affine.for %v61 = %v57 to %v60 step 8 {
%v62 = arith.subi %v60, %v61 : index
%v63 = affine.min affine_map<(d0) -> (d0, 8)> (%v62)
affine.for %v64 = %v58 to %v63 step 4 {
%v65 = arith.subi %v63, %v64 : index
%v66 = affine.min affine_map<(d0) -> (d0, 4)> (%v65)
affine.for %v67 = %v58 to %v66 step 1 {
%v68 = arith.addi %v61, %v64 : index
%v69 = arith.addi %v68, %v67 : index
%v70 = arith.constant 4.0 : f64
%v71 = arith.index_cast %v69 : index to i32
%v72 = arith.constant 8 : i32
%v73 = arith.cmpi uge, %v71, %v72 : i32
scf.if %v73 {
%v74 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v74) : (!llvm.ptr) -> ()
}
%v75 = arith.truncf %v70 : f64 to f32
%v76 = arith.index_cast %v69 : index to i64
%v77 = llvm.getelementptr %arg0[0, %v76] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<8 x f32>
llvm.store %v75, %v77 : f32, !llvm.ptr
}
}
}
func.return
}
func.func @fill_tiled_offset(%arg0: !llvm.ptr) -> () {
%v78 = arith.constant 2 : i32
%v79 = arith.index_cast %v78 : i32 to index
%v80 = arith.constant 0 : index
%v81 = arith.constant 10 : i32
%v82 = arith.index_cast %v81 : i32 to index
affine.for %v83 = %v79 to %v82 step 8 {
%v84 = arith.subi %v82, %v83 : index
%v85 = affine.min affine_map<(d0) -> (d0, 8)> (%v84)
affine.for %v86 = %v80 to %v85 step 4 {
%v87 = arith.subi %v85, %v86 : index
%v88 = affine.min affine_map<(d0) -> (d0, 4)> (%v87)
affine.for %v89 = %v80 to %v88 step 1 {
%v90 = arith.addi %v83, %v86 : index
%v91 = arith.addi %v90, %v89 : index
%v92 = arith.constant 5.0 : f64
%v93 = arith.index_cast %v91 : index to i32
%v94 = arith.constant 12 : i32
%v95 = arith.cmpi uge, %v93, %v94 : i32
scf.if %v95 {
%v96 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v96) : (!llvm.ptr) -> ()
}
%v97 = arith.truncf %v92 : f64 to f32
%v98 = arith.index_cast %v91 : index to i64
%v99 = llvm.getelementptr %arg0[0, %v98] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v97, %v99 : f32, !llvm.ptr
}
}
}
func.return
}
func.func @fill_multitiled(%arg0: !llvm.ptr) -> () {
%v100 = arith.constant 0 : i32
%v101 = arith.index_cast %v100 : i32 to index
%v102 = arith.constant 0 : index
%v103 = arith.constant 12 : i32
%v104 = arith.index_cast %v103 : i32 to index
affine.for %v105 = %v101 to %v104 step 8 {
%v106 = arith.subi %v104, %v105 : index
%v107 = affine.min affine_map<(d0) -> (d0, 8)> (%v106)
affine.for %v108 = %v102 to %v107 step 4 {
%v109 = arith.subi %v107, %v108 : index
%v110 = affine.min affine_map<(d0) -> (d0, 4)> (%v109)
affine.for %v111 = %v102 to %v110 step 1 {
%v112 = arith.addi %v105, %v108 : index
%v113 = arith.addi %v112, %v111 : index
%v114 = arith.constant 6.0 : f64
%v115 = arith.index_cast %v113 : index to i32
%v116 = arith.constant 12 : i32
%v117 = arith.cmpi uge, %v115, %v116 : i32
scf.if %v117 {
%v118 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v118) : (!llvm.ptr) -> ()
}
%v119 = arith.truncf %v114 : f64 to f32
%v120 = arith.index_cast %v113 : index to i64
%v121 = llvm.getelementptr %arg0[0, %v120] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v119, %v121 : f32, !llvm.ptr
}
}
}
func.return
}
}
