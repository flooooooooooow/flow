module {
func.func private @memset(!llvm.ptr, i32, i64) -> !llvm.ptr
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @Shape__Tag_Circle(0 : i32) : i32
llvm.mlir.global internal constant @Shape__Tag_Square(1 : i32) : i32
llvm.mlir.global internal constant @Shape__Tag_Line(2 : i32) : i32
// Struct: Pair
// Fields:
//   a: i32
//   b: i32
// Enum: Shape__Tag (lowered as tagged struct + variant constants)
// Struct: Shape
// Fields:
//   tag: !llvm.struct<(i32)>
//   Circle_0: i32
func.func @Shape_Circle(%arg0: i32) -> !llvm.struct<(!llvm.struct<(i32)>, i32)> {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v5 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v5, %v2 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v6 = arith.constant 0 : i32
%v7 = arith.constant 8 : i64
%v8 = func.call @memset(%v2, %v6, %v7) : (!llvm.ptr, i32, i64) -> !llvm.ptr
%v9 = llvm.mlir.undef : !llvm.struct<(i32)>
%v10 = arith.constant 0 : i32
%v11 = llvm.insertvalue %v10, %v9[0] : !llvm.struct<(i32)>
%v12 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v11, %v12 : !llvm.struct<(i32)>, !llvm.ptr
%v13 = llvm.getelementptr %v2[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %arg0, %v13 : i32, !llvm.ptr
%v14 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v15 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v16 = llvm.extractvalue %v14[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v17 = llvm.insertvalue %v16, %v15[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v18 = llvm.extractvalue %v14[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v19 = llvm.insertvalue %v18, %v17[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v19, %v4 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v20 = llvm.load %v4 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
func.return %v20 : !llvm.struct<(!llvm.struct<(i32)>, i32)>
}
func.func @Shape_Square() -> !llvm.struct<(!llvm.struct<(i32)>, i32)> {
%v21 = llvm.mlir.constant(1 : i64) : i64
%v22 = llvm.alloca %v21 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v23 = llvm.mlir.constant(1 : i64) : i64
%v24 = llvm.alloca %v23 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v25 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v25, %v22 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v26 = arith.constant 0 : i32
%v27 = arith.constant 8 : i64
%v28 = func.call @memset(%v22, %v26, %v27) : (!llvm.ptr, i32, i64) -> !llvm.ptr
%v29 = llvm.mlir.undef : !llvm.struct<(i32)>
%v30 = arith.constant 1 : i32
%v31 = llvm.insertvalue %v30, %v29[0] : !llvm.struct<(i32)>
%v32 = llvm.getelementptr %v22[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v31, %v32 : !llvm.struct<(i32)>, !llvm.ptr
%v33 = llvm.load %v22 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v34 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v35 = llvm.extractvalue %v33[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v36 = llvm.insertvalue %v35, %v34[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v37 = llvm.extractvalue %v33[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v38 = llvm.insertvalue %v37, %v36[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v38, %v24 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v39 = llvm.load %v24 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
func.return %v39 : !llvm.struct<(!llvm.struct<(i32)>, i32)>
}
func.func @Shape_Line() -> !llvm.struct<(!llvm.struct<(i32)>, i32)> {
%v40 = llvm.mlir.constant(1 : i64) : i64
%v41 = llvm.alloca %v40 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v42 = llvm.mlir.constant(1 : i64) : i64
%v43 = llvm.alloca %v42 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v44 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v44, %v41 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v45 = arith.constant 0 : i32
%v46 = arith.constant 8 : i64
%v47 = func.call @memset(%v41, %v45, %v46) : (!llvm.ptr, i32, i64) -> !llvm.ptr
%v48 = llvm.mlir.undef : !llvm.struct<(i32)>
%v49 = arith.constant 2 : i32
%v50 = llvm.insertvalue %v49, %v48[0] : !llvm.struct<(i32)>
%v51 = llvm.getelementptr %v41[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v50, %v51 : !llvm.struct<(i32)>, !llvm.ptr
%v52 = llvm.load %v41 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v53 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v54 = llvm.extractvalue %v52[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v55 = llvm.insertvalue %v54, %v53[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v56 = llvm.extractvalue %v52[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v57 = llvm.insertvalue %v56, %v55[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v57, %v43 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v58 = llvm.load %v43 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
func.return %v58 : !llvm.struct<(!llvm.struct<(i32)>, i32)>
}
// Constant: LINE
llvm.mlir.global internal constant @LINE(2 : i32) : i32
func.func @classify(%arg0: i32) -> i32 {
%v59 = arith.constant 0 : i32
%v60 = arith.cmpi eq, %arg0, %v59 : i32
cf.cond_br %v60, ^b1, ^b2
^b1:
%v61 = arith.constant 10 : i32
func.return %v61 : i32
^b2:
%v62 = arith.constant 1 : i32
%v63 = arith.constant 0 : i32
%v64 = arith.subi %v63, %v62 : i32
%v65 = arith.cmpi eq, %arg0, %v64 : i32
cf.cond_br %v65, ^b3, ^b4
^b3:
%v66 = arith.constant 11 : i32
func.return %v66 : i32
^b4:
%v67 = arith.constant 1 : i32
%v68 = arith.cmpi eq, %arg0, %v67 : i32
cf.cond_br %v68, ^b5, ^b6
^b5:
%v69 = arith.constant 12 : i32
func.return %v69 : i32
^b6:
%v70 = arith.constant 2 : i32
%v71 = arith.cmpi eq, %arg0, %v70 : i32
cf.cond_br %v71, ^b7, ^b8
^b7:
%v72 = arith.constant 12 : i32
func.return %v72 : i32
^b8:
%v73 = arith.constant 3 : i32
%v74 = arith.cmpi eq, %arg0, %v73 : i32
cf.cond_br %v74, ^b9, ^b10
^b9:
%v75 = arith.constant 12 : i32
func.return %v75 : i32
^b10:
%v76 = arith.constant 1 : i1
cf.cond_br %v76, ^b11, ^b12
^b11:
%v77 = arith.constant 100 : i32
%v78 = arith.cmpi sgt, %arg0, %v77 : i32
cf.cond_br %v78, ^b13, ^b12
^b13:
%v79 = arith.constant 13 : i32
func.return %v79 : i32
^b12:
%v80 = arith.constant 14 : i32
func.return %v80 : i32
^b14:
llvm.unreachable
}
func.func @truth(%arg0: i1) -> i32 {
%v81 = arith.constant 1 : i1
%v82 = arith.cmpi eq, %arg0, %v81 : i1
cf.cond_br %v82, ^b15, ^b16
^b15:
%v83 = arith.constant 1 : i32
func.return %v83 : i32
^b16:
%v84 = arith.constant 0 : i1
%v85 = arith.cmpi eq, %arg0, %v84 : i1
cf.cond_br %v85, ^b17, ^b18
^b17:
%v86 = arith.constant 0 : i32
func.return %v86 : i32
^b18:
cf.br ^b19
^b19:
%v87 = arith.constant 7 : i32
func.return %v87 : i32
}
func.func @pair_sum(%arg0: !llvm.struct<(i32, i32)>) -> i32 {
%v88 = llvm.mlir.constant(1 : i64) : i64
%v89 = llvm.alloca %v88 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v90 = llvm.mlir.constant(1 : i64) : i64
%v91 = llvm.alloca %v90 x i32 : (i64) -> !llvm.ptr
%v92 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v93 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v94 = llvm.insertvalue %v93, %v92[0] : !llvm.struct<(i32, i32)>
%v95 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v96 = llvm.insertvalue %v95, %v94[1] : !llvm.struct<(i32, i32)>
llvm.store %v96, %v89 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v97 = arith.constant 0 : i32
llvm.store %v97, %v91 : i32, !llvm.ptr
%v98 = llvm.load %v89 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v99 = arith.constant 1 : i1
%v100 = llvm.extractvalue %v98[0] : !llvm.struct<(i32, i32)>
%v101 = llvm.extractvalue %v98[1] : !llvm.struct<(i32, i32)>
cf.cond_br %v99, ^b20, ^b21
^b20:
%v102 = arith.addi %v100, %v101 : i32
llvm.store %v102, %v91 : i32, !llvm.ptr
cf.br ^b22
^b21:
cf.br ^b22
^b22:
%v103 = llvm.load %v91 : !llvm.ptr -> i32
func.return %v103 : i32
}
func.func @shape_code(%arg0: !llvm.struct<(!llvm.struct<(i32)>, i32)>) -> i32 {
%v104 = llvm.mlir.constant(1 : i64) : i64
%v105 = llvm.alloca %v104 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v106 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v107 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v108 = llvm.insertvalue %v107, %v106[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v109 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v110 = llvm.insertvalue %v109, %v108[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v110, %v105 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v111 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v112 = llvm.getelementptr %v105[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v113 = llvm.load %v112 : !llvm.ptr -> !llvm.struct<(i32)>
%v114 = llvm.getelementptr %v105[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v115 = llvm.getelementptr %v114[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32)>
%v116 = llvm.load %v115 : !llvm.ptr -> i32
%v117 = arith.constant 0 : i32
%v118 = arith.cmpi eq, %v116, %v117 : i32
cf.cond_br %v118, ^b23, ^b24
^b23:
%v119 = arith.constant 1 : i32
func.return %v119 : i32
^b24:
%v120 = arith.constant 1 : i32
%v121 = arith.cmpi eq, %v116, %v120 : i32
cf.cond_br %v121, ^b25, ^b26
^b25:
%v122 = arith.constant 2 : i32
func.return %v122 : i32
^b26:
%v123 = arith.constant 1 : i1
cf.cond_br %v123, ^b27, ^b28
^b27:
%v124 = arith.constant 3 : i32
func.return %v124 : i32
^b28:
cf.br ^b29
^b29:
llvm.unreachable
}
func.func @tag_of(%arg0: i32) -> i32 {
%v125 = llvm.mlir.constant(1 : i64) : i64
%v126 = llvm.alloca %v125 x i32 : (i64) -> !llvm.ptr
%v127 = arith.constant 0 : i32
llvm.store %v127, %v126 : i32, !llvm.ptr
%v128 = arith.constant 1 : i1
cf.cond_br %v128, ^b30, ^b31
^b30:
%v129 = arith.constant 30 : i32
llvm.store %v129, %v126 : i32, !llvm.ptr
cf.br ^b32
^b31:
%v130 = arith.constant 1 : i1
cf.cond_br %v130, ^b33, ^b34
^b33:
llvm.store %arg0, %v126 : i32, !llvm.ptr
cf.br ^b32
^b34:
cf.br ^b32
^b32:
%v131 = llvm.load %v126 : !llvm.ptr -> i32
func.return %v131 : i32
}
func.func @main() -> i32 {
%v132 = llvm.mlir.constant(1 : i64) : i64
%v133 = llvm.alloca %v132 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v134 = llvm.mlir.constant(1 : i64) : i64
%v135 = llvm.alloca %v134 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v136 = llvm.mlir.constant(1 : i64) : i64
%v137 = llvm.alloca %v136 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v138 = llvm.mlir.constant(1 : i64) : i64
%v139 = llvm.alloca %v138 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v140 = llvm.mlir.constant(1 : i64) : i64
%v141 = llvm.alloca %v140 x !llvm.struct<(!llvm.struct<(i32)>, i32)> : (i64) -> !llvm.ptr
%v142 = arith.constant 0 : i32
%v143 = func.call @classify(%v142) : (i32) -> i32
%v144 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v145 = llvm.call @printf(%v144, %v143) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v146 = arith.constant 0 : i32
%v147 = arith.constant 0 : i32
%v148 = arith.constant 1 : i32
%v149 = arith.subi %v147, %v148 : i32
%v150 = func.call @classify(%v149) : (i32) -> i32
%v151 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v152 = llvm.call @printf(%v151, %v150) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v153 = arith.constant 0 : i32
%v154 = arith.constant 2 : i32
%v155 = func.call @classify(%v154) : (i32) -> i32
%v156 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v157 = llvm.call @printf(%v156, %v155) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v158 = arith.constant 0 : i32
%v159 = arith.constant 500 : i32
%v160 = func.call @classify(%v159) : (i32) -> i32
%v161 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v162 = llvm.call @printf(%v161, %v160) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v163 = arith.constant 0 : i32
%v164 = arith.constant 50 : i32
%v165 = func.call @classify(%v164) : (i32) -> i32
%v166 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v167 = llvm.call @printf(%v166, %v165) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v168 = arith.constant 0 : i32
%v169 = arith.constant 1 : i1
%v170 = func.call @truth(%v169) : (i1) -> i32
%v171 = arith.constant 0 : i1
%v172 = func.call @truth(%v171) : (i1) -> i32
%v173 = arith.addi %v170, %v172 : i32
%v174 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v175 = llvm.call @printf(%v174, %v173) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v176 = arith.constant 0 : i32
%v177 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v178 = arith.constant 3 : i32
%v179 = llvm.insertvalue %v178, %v177[0] : !llvm.struct<(i32, i32)>
%v180 = arith.constant 4 : i32
%v181 = llvm.insertvalue %v180, %v179[1] : !llvm.struct<(i32, i32)>
llvm.store %v181, %v133 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v182 = llvm.load %v133 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v183 = func.call @pair_sum(%v182) : (!llvm.struct<(i32, i32)>) -> i32
%v184 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v185 = llvm.call @printf(%v184, %v183) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v186 = arith.constant 0 : i32
%v187 = arith.constant 5 : i32
%v188 = func.call @Shape_Circle(%v187) : (i32) -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v189 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v190 = llvm.extractvalue %v188[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v191 = llvm.insertvalue %v190, %v189[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v192 = llvm.extractvalue %v188[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v193 = llvm.insertvalue %v192, %v191[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v193, %v135 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v194 = llvm.load %v135 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v194, %v137 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v195 = func.call @Shape_Square() : () -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v196 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v197 = llvm.extractvalue %v195[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v198 = llvm.insertvalue %v197, %v196[0] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v199 = llvm.extractvalue %v195[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v200 = llvm.insertvalue %v199, %v198[1] : !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v200, %v139 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v201 = llvm.load %v139 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
llvm.store %v201, %v141 : !llvm.struct<(!llvm.struct<(i32)>, i32)>, !llvm.ptr
%v202 = llvm.load %v137 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v203 = func.call @shape_code(%v202) : (!llvm.struct<(!llvm.struct<(i32)>, i32)>) -> i32
%v204 = arith.constant 10 : i32
%v205 = arith.muli %v203, %v204 : i32
%v206 = llvm.load %v141 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(i32)>, i32)>
%v207 = func.call @shape_code(%v206) : (!llvm.struct<(!llvm.struct<(i32)>, i32)>) -> i32
%v208 = arith.addi %v205, %v207 : i32
%v209 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v210 = llvm.call @printf(%v209, %v208) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v211 = arith.constant 0 : i32
%v212 = llvm.mlir.addressof @LINE : !llvm.ptr
%v213 = llvm.load %v212 : !llvm.ptr -> i32
%v214 = func.call @tag_of(%v213) : (i32) -> i32
%v215 = arith.constant 4 : i32
%v216 = func.call @tag_of(%v215) : (i32) -> i32
%v217 = arith.addi %v214, %v216 : i32
%v218 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v219 = llvm.call @printf(%v218, %v217) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v220 = arith.constant 0 : i32
%v221 = arith.constant 0 : i32
func.return %v221 : i32
}
}
