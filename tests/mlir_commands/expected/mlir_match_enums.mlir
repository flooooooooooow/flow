module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
// Struct: Pair
// Fields:
//   a: i32
//   b: i32
// Struct: Shape
// Fields:
//   tag: i32
//   Circle_value: i32
// Constant: Shape_Circle
llvm.mlir.global internal constant @Shape_Circle(0 : i32) : i32
// Constant: Shape_Square
llvm.mlir.global internal constant @Shape_Square(1 : i32) : i32
// Constant: Shape_Line
llvm.mlir.global internal constant @Shape_Line(2 : i32) : i32
func.func @classify(%arg0: i32) -> i32 {
%v1 = arith.constant 0 : i32
%v2 = arith.cmpi eq, %arg0, %v1 : i32
cf.cond_br %v2, ^b1, ^b2
^b1:
%v3 = arith.constant 10 : i32
func.return %v3 : i32
^b2:
%v4 = arith.constant 1 : i32
%v5 = arith.constant 0 : i32
%v6 = arith.subi %v5, %v4 : i32
%v7 = arith.cmpi eq, %arg0, %v6 : i32
cf.cond_br %v7, ^b3, ^b4
^b3:
%v8 = arith.constant 11 : i32
func.return %v8 : i32
^b4:
%v9 = arith.constant 1 : i32
%v10 = arith.cmpi eq, %arg0, %v9 : i32
cf.cond_br %v10, ^b5, ^b6
^b5:
%v11 = arith.constant 12 : i32
func.return %v11 : i32
^b6:
%v12 = arith.constant 2 : i32
%v13 = arith.cmpi eq, %arg0, %v12 : i32
cf.cond_br %v13, ^b7, ^b8
^b7:
%v14 = arith.constant 12 : i32
func.return %v14 : i32
^b8:
%v15 = arith.constant 3 : i32
%v16 = arith.cmpi eq, %arg0, %v15 : i32
cf.cond_br %v16, ^b9, ^b10
^b9:
%v17 = arith.constant 12 : i32
func.return %v17 : i32
^b10:
%v18 = arith.constant 1 : i1
%v19 = arith.constant 100 : i32
%v20 = arith.cmpi sgt, %arg0, %v19 : i32
%v21 = arith.andi %v18, %v20 : i1
cf.cond_br %v21, ^b11, ^b12
^b11:
%v22 = arith.constant 13 : i32
func.return %v22 : i32
^b12:
%v23 = arith.constant 14 : i32
func.return %v23 : i32
^b13:
llvm.unreachable
}
func.func @truth(%arg0: i1) -> i32 {
%v24 = arith.constant 1 : i1
%v25 = arith.cmpi eq, %arg0, %v24 : i1
cf.cond_br %v25, ^b14, ^b15
^b14:
%v26 = arith.constant 1 : i32
func.return %v26 : i32
^b15:
%v27 = arith.constant 0 : i1
%v28 = arith.cmpi eq, %arg0, %v27 : i1
cf.cond_br %v28, ^b16, ^b17
^b16:
%v29 = arith.constant 0 : i32
func.return %v29 : i32
^b17:
cf.br ^b18
^b18:
%v30 = arith.constant 7 : i32
func.return %v30 : i32
}
func.func @pair_sum(%arg0: !llvm.struct<(i32, i32)>) -> i32 {
%v31 = llvm.mlir.constant(1 : i64) : i64
%v32 = llvm.alloca %v31 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v33 = llvm.mlir.constant(1 : i64) : i64
%v34 = llvm.alloca %v33 x i32 : (i64) -> !llvm.ptr
%v35 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v36 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v37 = llvm.insertvalue %v36, %v35[0] : !llvm.struct<(i32, i32)>
%v38 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v39 = llvm.insertvalue %v38, %v37[1] : !llvm.struct<(i32, i32)>
llvm.store %v39, %v32 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v40 = arith.constant 0 : i32
llvm.store %v40, %v34 : i32, !llvm.ptr
%v41 = llvm.load %v32 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v42 = arith.constant 1 : i1
%v43 = llvm.extractvalue %v41[0] : !llvm.struct<(i32, i32)>
%v44 = llvm.extractvalue %v41[1] : !llvm.struct<(i32, i32)>
cf.cond_br %v42, ^b19, ^b20
^b19:
%v45 = arith.addi %v43, %v44 : i32
llvm.store %v45, %v34 : i32, !llvm.ptr
cf.br ^b21
^b20:
cf.br ^b21
^b21:
%v46 = llvm.load %v34 : !llvm.ptr -> i32
func.return %v46 : i32
}
func.func @shape_code(%arg0: !llvm.struct<(i32, i32)>) -> i32 {
%v47 = llvm.mlir.constant(1 : i64) : i64
%v48 = llvm.alloca %v47 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v49 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v50 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v51 = llvm.insertvalue %v50, %v49[0] : !llvm.struct<(i32, i32)>
%v52 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v53 = llvm.insertvalue %v52, %v51[1] : !llvm.struct<(i32, i32)>
llvm.store %v53, %v48 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v54 = llvm.load %v48 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v55 = llvm.getelementptr %v48[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, i32)>
%v56 = llvm.load %v55 : !llvm.ptr -> i32
%v57 = arith.constant 0 : i32
%v58 = arith.cmpi eq, %v56, %v57 : i32
cf.cond_br %v58, ^b22, ^b23
^b22:
%v59 = arith.constant 1 : i32
func.return %v59 : i32
^b23:
%v60 = arith.constant 1 : i32
%v61 = arith.cmpi eq, %v56, %v60 : i32
cf.cond_br %v61, ^b24, ^b25
^b24:
%v62 = arith.constant 2 : i32
func.return %v62 : i32
^b25:
%v63 = arith.constant 1 : i1
cf.cond_br %v63, ^b26, ^b27
^b26:
%v64 = arith.constant 3 : i32
func.return %v64 : i32
^b27:
cf.br ^b28
^b28:
llvm.unreachable
}
func.func @tag_of(%arg0: i32) -> i32 {
%v65 = llvm.mlir.constant(1 : i64) : i64
%v66 = llvm.alloca %v65 x i32 : (i64) -> !llvm.ptr
%v67 = arith.constant 0 : i32
llvm.store %v67, %v66 : i32, !llvm.ptr
%v68 = arith.constant 2 : i32
%v69 = arith.cmpi eq, %arg0, %v68 : i32
cf.cond_br %v69, ^b29, ^b30
^b29:
%v70 = arith.constant 30 : i32
llvm.store %v70, %v66 : i32, !llvm.ptr
cf.br ^b31
^b30:
%v71 = arith.constant 1 : i1
cf.cond_br %v71, ^b32, ^b33
^b32:
llvm.store %arg0, %v66 : i32, !llvm.ptr
cf.br ^b31
^b33:
cf.br ^b31
^b31:
%v72 = llvm.load %v66 : !llvm.ptr -> i32
func.return %v72 : i32
}
func.func @main() -> i32 {
%v73 = llvm.mlir.constant(1 : i64) : i64
%v74 = llvm.alloca %v73 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v75 = llvm.mlir.constant(1 : i64) : i64
%v76 = llvm.alloca %v75 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v77 = llvm.mlir.constant(1 : i64) : i64
%v78 = llvm.alloca %v77 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v79 = arith.constant 0 : i32
%v80 = func.call @classify(%v79) : (i32) -> i32
%v81 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v82 = llvm.call @printf(%v81, %v80) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v83 = arith.constant 0 : i32
%v84 = arith.constant 0 : i32
%v85 = arith.constant 1 : i32
%v86 = arith.subi %v84, %v85 : i32
%v87 = func.call @classify(%v86) : (i32) -> i32
%v88 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v89 = llvm.call @printf(%v88, %v87) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v90 = arith.constant 0 : i32
%v91 = arith.constant 2 : i32
%v92 = func.call @classify(%v91) : (i32) -> i32
%v93 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v94 = llvm.call @printf(%v93, %v92) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v95 = arith.constant 0 : i32
%v96 = arith.constant 500 : i32
%v97 = func.call @classify(%v96) : (i32) -> i32
%v98 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v99 = llvm.call @printf(%v98, %v97) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v100 = arith.constant 0 : i32
%v101 = arith.constant 50 : i32
%v102 = func.call @classify(%v101) : (i32) -> i32
%v103 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v104 = llvm.call @printf(%v103, %v102) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v105 = arith.constant 0 : i32
%v106 = arith.constant 1 : i1
%v107 = func.call @truth(%v106) : (i1) -> i32
%v108 = arith.constant 0 : i1
%v109 = func.call @truth(%v108) : (i1) -> i32
%v110 = arith.addi %v107, %v109 : i32
%v111 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v112 = llvm.call @printf(%v111, %v110) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v113 = arith.constant 0 : i32
%v114 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v115 = arith.constant 3 : i32
%v116 = llvm.insertvalue %v115, %v114[0] : !llvm.struct<(i32, i32)>
%v117 = arith.constant 4 : i32
%v118 = llvm.insertvalue %v117, %v116[1] : !llvm.struct<(i32, i32)>
llvm.store %v118, %v74 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v119 = llvm.load %v74 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v120 = func.call @pair_sum(%v119) : (!llvm.struct<(i32, i32)>) -> i32
%v121 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v122 = llvm.call @printf(%v121, %v120) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v123 = arith.constant 0 : i32
%v124 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v125 = arith.constant 0 : i32
%v126 = llvm.insertvalue %v125, %v124[0] : !llvm.struct<(i32, i32)>
%v127 = arith.constant 5 : i32
%v128 = llvm.insertvalue %v127, %v126[1] : !llvm.struct<(i32, i32)>
llvm.store %v128, %v76 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v129 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v130 = arith.constant 1 : i32
%v131 = llvm.insertvalue %v130, %v129[0] : !llvm.struct<(i32, i32)>
%v132 = arith.constant 0 : i32
%v133 = llvm.insertvalue %v132, %v131[1] : !llvm.struct<(i32, i32)>
llvm.store %v133, %v78 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v134 = llvm.load %v76 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v135 = func.call @shape_code(%v134) : (!llvm.struct<(i32, i32)>) -> i32
%v136 = arith.constant 10 : i32
%v137 = arith.muli %v135, %v136 : i32
%v138 = llvm.load %v78 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v139 = func.call @shape_code(%v138) : (!llvm.struct<(i32, i32)>) -> i32
%v140 = arith.addi %v137, %v139 : i32
%v141 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v142 = llvm.call @printf(%v141, %v140) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v143 = arith.constant 0 : i32
%v144 = arith.constant 2 : i32
%v145 = func.call @tag_of(%v144) : (i32) -> i32
%v146 = arith.constant 4 : i32
%v147 = func.call @tag_of(%v146) : (i32) -> i32
%v148 = arith.addi %v145, %v147 : i32
%v149 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v150 = llvm.call @printf(%v149, %v148) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v151 = arith.constant 0 : i32
%v152 = arith.constant 0 : i32
func.return %v152 : i32
}
}
