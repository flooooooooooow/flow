module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
llvm.mlir.global internal constant @str_0("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_1("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_2("array index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<26 x i8>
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
func.func @matmul_naive(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: !llvm.ptr) -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x f32 : (i64) -> !llvm.ptr
%v3 = arith.constant 0 : i32
%v4 = arith.constant 2 : i32
%v5 = arith.index_cast %v3 : i32 to index
%v6 = arith.index_cast %v4 : i32 to index
%v7 = arith.constant 1 : index
cf.br ^b1(%v5 : index)
^b1(%v8: index):
%v9 = arith.cmpi slt, %v8, %v6 : index
cf.cond_br %v9, ^b2(%v8 : index), ^b3(%v8 : index)
^b2(%v10: index):
%v11 = arith.constant 0 : i32
%v12 = arith.constant 2 : i32
%v13 = arith.index_cast %v11 : i32 to index
%v14 = arith.index_cast %v12 : i32 to index
%v15 = arith.constant 1 : index
cf.br ^b4(%v13 : index)
^b4(%v16: index):
%v17 = arith.cmpi slt, %v16, %v14 : index
cf.cond_br %v17, ^b5(%v16 : index), ^b6(%v16 : index)
^b5(%v18: index):
%v19 = arith.constant 0.0 : f64
%v20 = arith.truncf %v19 : f64 to f32
llvm.store %v20, %v2 : f32, !llvm.ptr
%v21 = arith.constant 0 : i32
%v22 = arith.constant 2 : i32
%v23 = arith.index_cast %v21 : i32 to index
%v24 = arith.index_cast %v22 : i32 to index
%v25 = arith.constant 1 : index
cf.br ^b7(%v23 : index)
^b7(%v26: index):
%v27 = arith.cmpi slt, %v26, %v24 : index
cf.cond_br %v27, ^b8(%v26 : index), ^b9(%v26 : index)
^b8(%v28: index):
%v29 = llvm.load %v2 : !llvm.ptr -> f32
%v30 = arith.constant 2 : i32
%v31 = arith.index_cast %v10 : index to i32
%v32 = arith.muli %v31, %v30 : i32
%v33 = arith.index_cast %v28 : index to i32
%v34 = arith.addi %v32, %v33 : i32
%v35 = arith.constant 4 : i32
%v36 = arith.cmpi uge, %v34, %v35 : i32
scf.if %v36 {
%v37 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v37) : (!llvm.ptr) -> ()
}
%v38 = arith.extsi %v34 : i32 to i64
%v39 = llvm.getelementptr %arg1[0, %v38] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f32>
%v40 = llvm.load %v39 : !llvm.ptr -> f32
%v41 = arith.constant 2 : i32
%v42 = arith.index_cast %v28 : index to i32
%v43 = arith.muli %v42, %v41 : i32
%v44 = arith.index_cast %v18 : index to i32
%v45 = arith.addi %v43, %v44 : i32
%v46 = arith.constant 4 : i32
%v47 = arith.cmpi uge, %v45, %v46 : i32
scf.if %v47 {
%v48 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v48) : (!llvm.ptr) -> ()
}
%v49 = arith.extsi %v45 : i32 to i64
%v50 = llvm.getelementptr %arg2[0, %v49] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f32>
%v51 = llvm.load %v50 : !llvm.ptr -> f32
%v52 = llvm.intr.fmuladd(%v40, %v51, %v29) : (f32, f32, f32) -> f32
llvm.store %v52, %v2 : f32, !llvm.ptr
%v53 = arith.addi %v28, %v25 : index
cf.br ^b7(%v53 : index)
^b9(%v54: index):
%v55 = llvm.load %v2 : !llvm.ptr -> f32
%v56 = arith.constant 2 : i32
%v57 = arith.index_cast %v10 : index to i32
%v58 = arith.muli %v57, %v56 : i32
%v59 = arith.index_cast %v18 : index to i32
%v60 = arith.addi %v58, %v59 : i32
%v61 = arith.constant 4 : i32
%v62 = arith.cmpi uge, %v60, %v61 : i32
scf.if %v62 {
%v63 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v63) : (!llvm.ptr) -> ()
}
%v64 = arith.extsi %v60 : i32 to i64
%v65 = llvm.getelementptr %arg0[0, %v64] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f32>
llvm.store %v55, %v65 : f32, !llvm.ptr
%v66 = arith.addi %v18, %v15 : index
cf.br ^b4(%v66 : index)
^b6(%v67: index):
%v68 = arith.addi %v10, %v7 : index
cf.br ^b1(%v68 : index)
^b3(%v69: index):
%v70 = arith.constant 0 : i32
func.return %v70 : i32
}
func.func @main() -> i32 {
%v71 = arith.constant 0 : i32
func.return %v71 : i32
}
}
