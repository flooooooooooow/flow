module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_1("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
func.func @sum_to(%arg0: i32) -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x i32 : (i64) -> !llvm.ptr
%v3 = arith.constant 0 : i32
llvm.store %v3, %v2 : i32, !llvm.ptr
%v4 = arith.constant 0 : i32
%v5 = arith.index_cast %v4 : i32 to index
%v6 = arith.index_cast %arg0 : i32 to index
%v7 = arith.cmpi sle, %v5, %v6 : index
cf.cond_br %v7, ^b1, ^b2
^b1:
%v8 = arith.constant 1 : index
cf.br ^b3(%v5 : index)
^b3(%v9: index):
%v10 = arith.cmpi slt, %v9, %v6 : index
cf.cond_br %v10, ^b4(%v9 : index), ^b5(%v9 : index)
^b4(%v11: index):
%v12 = llvm.load %v2 : !llvm.ptr -> i32
%v13 = arith.index_cast %v11 : index to i32
%v14 = arith.addi %v12, %v13 : i32
llvm.store %v14, %v2 : i32, !llvm.ptr
%v15 = arith.addi %v11, %v8 : index
cf.br ^b3(%v15 : index)
^b2:
%v16 = arith.constant -1 : index
cf.br ^b6(%v5 : index)
^b6(%v17: index):
%v18 = arith.cmpi sgt, %v17, %v6 : index
cf.cond_br %v18, ^b7(%v17 : index), ^b5(%v17 : index)
^b7(%v19: index):
%v20 = llvm.load %v2 : !llvm.ptr -> i32
%v21 = arith.index_cast %v19 : index to i32
%v22 = arith.addi %v20, %v21 : i32
llvm.store %v22, %v2 : i32, !llvm.ptr
%v23 = arith.addi %v19, %v16 : index
cf.br ^b6(%v23 : index)
^b5(%v24: index):
%v25 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v25 : i32
}
func.func @main() -> i32 {
%v26 = llvm.mlir.constant(1 : i64) : i64
%v27 = llvm.alloca %v26 x i32 : (i64) -> !llvm.ptr
%v28 = llvm.mlir.constant(1 : i64) : i64
%v29 = llvm.alloca %v28 x i32 : (i64) -> !llvm.ptr
%v30 = llvm.mlir.constant(1 : i64) : i64
%v31 = llvm.alloca %v30 x i32 : (i64) -> !llvm.ptr
%v32 = llvm.mlir.constant(1 : i64) : i64
%v33 = llvm.alloca %v32 x i32 : (i64) -> !llvm.ptr
%v34 = llvm.mlir.constant(1 : i64) : i64
%v35 = llvm.alloca %v34 x i32 : (i64) -> !llvm.ptr
%v36 = arith.constant 10 : i32
%v37 = func.call @sum_to(%v36) : (i32) -> i32
%v38 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v39 = llvm.call @printf(%v38, %v37) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v40 = arith.constant 0 : i32
%v41 = arith.constant 0 : i32
%v42 = arith.constant 12 : i32
%v43 = arith.index_cast %v41 : i32 to index
%v44 = arith.index_cast %v42 : i32 to index
%v45 = arith.constant 3 : index
scf.for %v46 = %v43 to %v44 step %v45 {
%v47 = arith.constant 4 : i32
%v48 = arith.index_cast %v46 : index to i32
%v49 = arith.cmpi sgt, %v48, %v47 : i32
scf.if %v49 {
%v50 = arith.index_cast %v46 : index to i64
%v51 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v52 = llvm.call @printf(%v51, %v50) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v53 = arith.constant 0 : i32
} else {
%v54 = arith.constant 0 : i32
%v55 = arith.index_cast %v46 : index to i32
%v56 = arith.subi %v54, %v55 : i32
%v57 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v58 = llvm.call @printf(%v57, %v56) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v59 = arith.constant 0 : i32
}
}
%v60 = arith.constant 0 : i32
llvm.store %v60, %v27 : i32, !llvm.ptr
%v61 = arith.constant 10 : i32
%v62 = arith.constant 0 : i32
%v63 = arith.index_cast %v61 : i32 to index
%v64 = arith.index_cast %v62 : i32 to index
%v65 = arith.constant -2 : index
cf.br ^b8(%v63 : index)
^b8(%v66: index):
%v67 = arith.cmpi sgt, %v66, %v64 : index
cf.cond_br %v67, ^b9(%v66 : index), ^b10(%v66 : index)
^b9(%v68: index):
%v69 = llvm.load %v27 : !llvm.ptr -> i32
%v70 = arith.index_cast %v68 : index to i32
%v71 = arith.addi %v69, %v70 : i32
llvm.store %v71, %v27 : i32, !llvm.ptr
%v72 = arith.addi %v68, %v65 : index
cf.br ^b8(%v72 : index)
^b10(%v73: index):
%v74 = llvm.load %v27 : !llvm.ptr -> i32
%v75 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v76 = llvm.call @printf(%v75, %v74) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v77 = arith.constant 0 : i32
%v78 = arith.constant 4 : i32
%v79 = arith.constant 0 : i32
llvm.store %v79, %v29 : i32, !llvm.ptr
%v80 = arith.constant 0 : i32
%v81 = arith.constant 20 : i32
%v82 = arith.index_cast %v80 : i32 to index
%v83 = arith.index_cast %v81 : i32 to index
%v84 = arith.index_cast %v78 : i32 to index
%v85 = arith.constant 0 : index
%v86 = arith.cmpi sgt, %v84, %v85 : index
cf.br ^b11(%v82 : index)
^b11(%v87: index):
%v88 = arith.cmpi slt, %v87, %v83 : index
%v89 = arith.cmpi sgt, %v87, %v83 : index
%v90 = arith.select %v86, %v88, %v89 : i1
cf.cond_br %v90, ^b12(%v87 : index), ^b13(%v87 : index)
^b12(%v91: index):
%v92 = llvm.load %v29 : !llvm.ptr -> i32
%v93 = arith.index_cast %v91 : index to i32
%v94 = arith.addi %v92, %v93 : i32
llvm.store %v94, %v29 : i32, !llvm.ptr
%v95 = arith.addi %v91, %v84 : index
cf.br ^b11(%v95 : index)
^b13(%v96: index):
%v97 = llvm.load %v29 : !llvm.ptr -> i32
%v98 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v99 = llvm.call @printf(%v98, %v97) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v100 = arith.constant 0 : i32
%v101 = arith.constant 0 : i32
llvm.store %v101, %v31 : i32, !llvm.ptr
%v102 = arith.constant 5 : i32
%v103 = arith.constant 0 : i32
%v104 = arith.index_cast %v102 : i32 to index
%v105 = arith.index_cast %v103 : i32 to index
%v106 = arith.cmpi sle, %v104, %v105 : index
cf.cond_br %v106, ^b14, ^b15
^b14:
%v107 = arith.constant 1 : index
cf.br ^b16(%v104 : index)
^b16(%v108: index):
%v109 = arith.cmpi slt, %v108, %v105 : index
cf.cond_br %v109, ^b17(%v108 : index), ^b18(%v108 : index)
^b17(%v110: index):
%v111 = llvm.load %v31 : !llvm.ptr -> i32
%v112 = arith.constant 10 : i32
%v113 = arith.muli %v111, %v112 : i32
%v114 = arith.index_cast %v110 : index to i32
%v115 = arith.addi %v113, %v114 : i32
llvm.store %v115, %v31 : i32, !llvm.ptr
%v116 = arith.addi %v110, %v107 : index
cf.br ^b16(%v116 : index)
^b15:
%v117 = arith.constant -1 : index
cf.br ^b19(%v104 : index)
^b19(%v118: index):
%v119 = arith.cmpi sgt, %v118, %v105 : index
cf.cond_br %v119, ^b20(%v118 : index), ^b18(%v118 : index)
^b20(%v120: index):
%v121 = llvm.load %v31 : !llvm.ptr -> i32
%v122 = arith.constant 10 : i32
%v123 = arith.muli %v121, %v122 : i32
%v124 = arith.index_cast %v120 : index to i32
%v125 = arith.addi %v123, %v124 : i32
llvm.store %v125, %v31 : i32, !llvm.ptr
%v126 = arith.addi %v120, %v117 : index
cf.br ^b19(%v126 : index)
^b18(%v127: index):
%v128 = llvm.load %v31 : !llvm.ptr -> i32
%v129 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v130 = llvm.call @printf(%v129, %v128) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v131 = arith.constant 0 : i32
%v132 = arith.constant 0 : i32
llvm.store %v132, %v33 : i32, !llvm.ptr
%v133 = arith.constant 0 : i32
%v134 = arith.constant 4 : i32
%v135 = arith.index_cast %v133 : i32 to index
%v136 = arith.index_cast %v134 : i32 to index
%v137 = arith.constant 1 : index
cf.br ^b21(%v135 : index)
^b21(%v138: index):
%v139 = arith.cmpi slt, %v138, %v136 : index
cf.cond_br %v139, ^b22(%v138 : index), ^b23(%v138 : index)
^b22(%v140: index):
%v141 = arith.constant 0 : i32
%v142 = arith.constant 4 : i32
%v143 = arith.index_cast %v141 : i32 to index
%v144 = arith.index_cast %v142 : i32 to index
%v145 = arith.constant 1 : index
cf.br ^b24(%v143 : index)
^b24(%v146: index):
%v147 = arith.cmpi slt, %v146, %v144 : index
cf.cond_br %v147, ^b25(%v146 : index), ^b26(%v146 : index)
^b25(%v148: index):
%v149 = arith.cmpi sgt, %v148, %v140 : index
cf.cond_br %v149, ^b27, ^b28
^b27:
cf.br ^b26(%v148 : index)
^b28:
cf.br ^b29
^b29:
%v150 = arith.constant 1 : i32
%v151 = arith.index_cast %v148 : index to i32
%v152 = arith.cmpi eq, %v151, %v150 : i32
cf.cond_br %v152, ^b30, ^b31
^b30:
%v153 = arith.addi %v148, %v145 : index
cf.br ^b24(%v153 : index)
^b31:
cf.br ^b32
^b32:
%v154 = llvm.load %v33 : !llvm.ptr -> i32
%v155 = arith.constant 1 : i32
%v156 = arith.addi %v154, %v155 : i32
llvm.store %v156, %v33 : i32, !llvm.ptr
%v157 = arith.addi %v148, %v145 : index
cf.br ^b24(%v157 : index)
^b26(%v158: index):
%v159 = arith.addi %v140, %v137 : index
cf.br ^b21(%v159 : index)
^b23(%v160: index):
%v161 = llvm.load %v33 : !llvm.ptr -> i32
%v162 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v163 = llvm.call @printf(%v162, %v161) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v164 = arith.constant 0 : i32
%v165 = arith.constant 0 : i32
%v166 = arith.constant 1 : i32
%v167 = arith.subi %v165, %v166 : i32
llvm.store %v167, %v35 : i32, !llvm.ptr
%v168 = arith.constant 0 : i32
%v169 = arith.constant 100 : i32
%v170 = arith.index_cast %v168 : i32 to index
%v171 = arith.index_cast %v169 : i32 to index
%v172 = arith.constant 1 : index
cf.br ^b33(%v170 : index)
^b33(%v173: index):
%v174 = arith.cmpi slt, %v173, %v171 : index
cf.cond_br %v174, ^b34(%v173 : index), ^b35(%v173 : index)
^b34(%v175: index):
%v176 = arith.muli %v175, %v175 : index
%v177 = arith.constant 50 : i32
%v178 = arith.index_cast %v176 : index to i32
%v179 = arith.cmpi sgt, %v178, %v177 : i32
cf.cond_br %v179, ^b36, ^b37
^b36:
%v180 = arith.index_cast %v175 : index to i32
llvm.store %v180, %v35 : i32, !llvm.ptr
cf.br ^b35(%v175 : index)
^b37:
cf.br ^b38
^b38:
%v181 = arith.addi %v175, %v172 : index
cf.br ^b33(%v181 : index)
^b35(%v182: index):
%v183 = llvm.load %v35 : !llvm.ptr -> i32
%v184 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v185 = llvm.call @printf(%v184, %v183) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v186 = arith.constant 0 : i32
%v187 = arith.constant 0 : i32
func.return %v187 : i32
}
}
