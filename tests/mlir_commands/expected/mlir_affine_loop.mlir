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
%v2 = arith.constant 16 : i32
%v3 = arith.index_cast %v1 : i32 to index
%v4 = arith.index_cast %v2 : i32 to index
affine.for %v5 = %v3 to %v4 step 1 {
%v6 = arith.constant 1.0 : f64
%v7 = arith.truncf %v6 : f64 to f32
memref.store %v7, %arg0[%v5] : memref<?xf32>
}
func.return
}
func.func @count() -> () {
%v8 = arith.constant 0 : i32
%v9 = arith.constant 4 : i32
%v10 = arith.index_cast %v8 : i32 to index
%v11 = arith.index_cast %v9 : i32 to index
affine.for %v12 = %v10 to %v11 step 1 {
%v13 = arith.index_cast %v12 : index to i64
%v14 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v15 = llvm.call @printf(%v14, %v13) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v16 = arith.constant 0 : i32
}
func.return
}
func.func @fill_dynamic(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v17 = arith.constant 0 : i32
%v18 = arith.index_cast %v17 : i32 to index
%v19 = arith.index_cast %arg1 : i32 to index
affine.for %v20 = %v18 to %v19 step 1 {
%v21 = arith.constant 2.0 : f64
%v22 = arith.truncf %v21 : f64 to f32
memref.store %v22, %arg0[%v20] : memref<?xf32>
}
func.return
}
func.func @fill_parallel(%arg0: memref<?xf32>, %arg1: i32) -> () {
%v23 = arith.constant 0 : i32
%v24 = arith.index_cast %v23 : i32 to index
%v25 = arith.index_cast %arg1 : i32 to index
affine.parallel (%v26) = (%v24) to (%v25) step (1) {
%v27 = arith.constant 3.0 : f64
%v28 = arith.truncf %v27 : f64 to f32
memref.store %v28, %arg0[%v26] : memref<?xf32>
}
func.return
}
func.func @fill_tiled(%arg0: !llvm.ptr) -> () {
%v29 = arith.constant 0 : i32
%v30 = arith.constant 8 : i32
%v31 = arith.index_cast %v29 : i32 to index
%v32 = arith.index_cast %v30 : i32 to index
affine.for %v33 = %v31 to %v32 step 1 {
%v34 = arith.constant 4.0 : f64
%v35 = arith.index_cast %v33 : index to i32
%v36 = arith.constant 8 : i32
%v37 = arith.cmpi uge, %v35, %v36 : i32
scf.if %v37 {
%v38 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v38) : (!llvm.ptr) -> ()
}
%v39 = arith.truncf %v34 : f64 to f32
%v40 = arith.index_cast %v33 : index to i64
%v41 = llvm.getelementptr %arg0[0, %v40] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<8 x f32>
llvm.store %v39, %v41 : f32, !llvm.ptr
}
func.return
}
func.func @fill_tiled_offset(%arg0: !llvm.ptr) -> () {
%v42 = arith.constant 2 : i32
%v43 = arith.constant 10 : i32
%v44 = arith.index_cast %v42 : i32 to index
%v45 = arith.index_cast %v43 : i32 to index
affine.for %v46 = %v44 to %v45 step 1 {
%v47 = arith.constant 5.0 : f64
%v48 = arith.index_cast %v46 : index to i32
%v49 = arith.constant 12 : i32
%v50 = arith.cmpi uge, %v48, %v49 : i32
scf.if %v50 {
%v51 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v51) : (!llvm.ptr) -> ()
}
%v52 = arith.truncf %v47 : f64 to f32
%v53 = arith.index_cast %v46 : index to i64
%v54 = llvm.getelementptr %arg0[0, %v53] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v52, %v54 : f32, !llvm.ptr
}
func.return
}
func.func @fill_multitiled(%arg0: !llvm.ptr) -> () {
%v55 = arith.constant 0 : i32
%v56 = arith.constant 12 : i32
%v57 = arith.index_cast %v55 : i32 to index
%v58 = arith.index_cast %v56 : i32 to index
affine.for %v59 = %v57 to %v58 step 1 {
%v60 = arith.constant 6.0 : f64
%v61 = arith.index_cast %v59 : index to i32
%v62 = arith.constant 12 : i32
%v63 = arith.cmpi uge, %v61, %v62 : i32
scf.if %v63 {
%v64 = llvm.mlir.addressof @str_3 : !llvm.ptr
func.call @__flow_fault(%v64) : (!llvm.ptr) -> ()
}
%v65 = arith.truncf %v60 : f64 to f32
%v66 = arith.index_cast %v59 : index to i64
%v67 = llvm.getelementptr %arg0[0, %v66] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<12 x f32>
llvm.store %v65, %v67 : f32, !llvm.ptr
}
func.return
}
}
