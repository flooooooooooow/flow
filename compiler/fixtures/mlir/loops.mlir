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
%v7 = arith.constant 1 : index
%v8 = arith.constant -1 : index
%v9 = arith.cmpi sle, %v5, %v6 : index
%v10 = arith.select %v9, %v7, %v8 : index
cf.cond_br %v9, ^b1, ^b2
^b1:
%v11 = arith.constant 1 : index
cf.br ^b3(%v5 : index)
^b3(%v12: index):
%v13 = arith.cmpi slt, %v12, %v6 : index
cf.cond_br %v13, ^b4(%v12 : index), ^b5(%v12 : index)
^b4(%v14: index):
%v15 = llvm.load %v2 : !llvm.ptr -> i32
%v16 = arith.index_cast %v14 : index to i32
%v17 = arith.addi %v15, %v16 : i32
llvm.store %v17, %v2 : i32, !llvm.ptr
%v18 = arith.addi %v14, %v11 : index
cf.br ^b3(%v18 : index)
^b2:
%v19 = arith.constant -1 : index
cf.br ^b6(%v5 : index)
^b6(%v20: index):
%v21 = arith.cmpi sgt, %v20, %v6 : index
cf.cond_br %v21, ^b7(%v20 : index), ^b5(%v20 : index)
^b7(%v22: index):
%v23 = llvm.load %v2 : !llvm.ptr -> i32
%v24 = arith.index_cast %v22 : index to i32
%v25 = arith.addi %v23, %v24 : i32
llvm.store %v25, %v2 : i32, !llvm.ptr
%v26 = arith.addi %v22, %v19 : index
cf.br ^b6(%v26 : index)
^b5(%v27: index):
%v28 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v28 : i32
}
func.func @main() -> i32 {
%v29 = llvm.mlir.constant(1 : i64) : i64
%v30 = llvm.alloca %v29 x i32 : (i64) -> !llvm.ptr
%v31 = llvm.mlir.constant(1 : i64) : i64
%v32 = llvm.alloca %v31 x i32 : (i64) -> !llvm.ptr
%v33 = llvm.mlir.constant(1 : i64) : i64
%v34 = llvm.alloca %v33 x i32 : (i64) -> !llvm.ptr
%v35 = llvm.mlir.constant(1 : i64) : i64
%v36 = llvm.alloca %v35 x i32 : (i64) -> !llvm.ptr
%v37 = llvm.mlir.constant(1 : i64) : i64
%v38 = llvm.alloca %v37 x i32 : (i64) -> !llvm.ptr
%v39 = arith.constant 10 : i32
%v40 = func.call @sum_to(%v39) : (i32) -> i32
%v41 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v42 = llvm.call @printf(%v41, %v40) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v43 = arith.constant 0 : i32
%v44 = arith.constant 0 : i32
%v45 = arith.constant 12 : i32
%v46 = arith.index_cast %v44 : i32 to index
%v47 = arith.index_cast %v45 : i32 to index
%v48 = arith.constant 3 : index
scf.for %v49 = %v46 to %v47 step %v48 {
%v50 = arith.constant 4 : i32
%v51 = arith.index_cast %v49 : index to i32
%v52 = arith.cmpi sgt, %v51, %v50 : i32
scf.if %v52 {
%v53 = arith.index_cast %v49 : index to i64
%v54 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v55 = llvm.call @printf(%v54, %v53) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v56 = arith.constant 0 : i32
} else {
%v57 = arith.constant 0 : i32
%v58 = arith.index_cast %v49 : index to i32
%v59 = arith.subi %v57, %v58 : i32
%v60 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v61 = llvm.call @printf(%v60, %v59) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v62 = arith.constant 0 : i32
}
}
%v63 = arith.constant 0 : i32
llvm.store %v63, %v30 : i32, !llvm.ptr
%v64 = arith.constant 10 : i32
%v65 = arith.constant 0 : i32
%v66 = arith.index_cast %v64 : i32 to index
%v67 = arith.index_cast %v65 : i32 to index
%v68 = arith.constant -2 : index
cf.br ^b8(%v66 : index)
^b8(%v69: index):
%v70 = arith.cmpi sgt, %v69, %v67 : index
cf.cond_br %v70, ^b9(%v69 : index), ^b10(%v69 : index)
^b9(%v71: index):
%v72 = llvm.load %v30 : !llvm.ptr -> i32
%v73 = arith.index_cast %v71 : index to i32
%v74 = arith.addi %v72, %v73 : i32
llvm.store %v74, %v30 : i32, !llvm.ptr
%v75 = arith.addi %v71, %v68 : index
cf.br ^b8(%v75 : index)
^b10(%v76: index):
%v77 = llvm.load %v30 : !llvm.ptr -> i32
%v78 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v79 = llvm.call @printf(%v78, %v77) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v80 = arith.constant 0 : i32
%v81 = arith.constant 4 : i32
%v82 = arith.constant 0 : i32
llvm.store %v82, %v32 : i32, !llvm.ptr
%v83 = arith.constant 0 : i32
%v84 = arith.constant 20 : i32
%v85 = arith.index_cast %v83 : i32 to index
%v86 = arith.index_cast %v84 : i32 to index
%v87 = arith.index_cast %v81 : i32 to index
%v88 = arith.constant 0 : index
%v89 = arith.cmpi sgt, %v87, %v88 : index
cf.br ^b11(%v85 : index)
^b11(%v90: index):
%v91 = arith.cmpi slt, %v90, %v86 : index
%v92 = arith.cmpi sgt, %v90, %v86 : index
%v93 = arith.select %v89, %v91, %v92 : i1
cf.cond_br %v93, ^b12(%v90 : index), ^b13(%v90 : index)
^b12(%v94: index):
%v95 = llvm.load %v32 : !llvm.ptr -> i32
%v96 = arith.index_cast %v94 : index to i32
%v97 = arith.addi %v95, %v96 : i32
llvm.store %v97, %v32 : i32, !llvm.ptr
%v98 = arith.addi %v94, %v87 : index
cf.br ^b11(%v98 : index)
^b13(%v99: index):
%v100 = llvm.load %v32 : !llvm.ptr -> i32
%v101 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v102 = llvm.call @printf(%v101, %v100) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v103 = arith.constant 0 : i32
%v104 = arith.constant 0 : i32
llvm.store %v104, %v34 : i32, !llvm.ptr
%v105 = arith.constant 5 : i32
%v106 = arith.constant 0 : i32
%v107 = arith.index_cast %v105 : i32 to index
%v108 = arith.index_cast %v106 : i32 to index
%v109 = arith.constant 1 : index
%v110 = arith.constant -1 : index
%v111 = arith.cmpi sle, %v107, %v108 : index
%v112 = arith.select %v111, %v109, %v110 : index
cf.cond_br %v111, ^b14, ^b15
^b14:
%v113 = arith.constant 1 : index
cf.br ^b16(%v107 : index)
^b16(%v114: index):
%v115 = arith.cmpi slt, %v114, %v108 : index
cf.cond_br %v115, ^b17(%v114 : index), ^b18(%v114 : index)
^b17(%v116: index):
%v117 = llvm.load %v34 : !llvm.ptr -> i32
%v118 = arith.constant 10 : i32
%v119 = arith.muli %v117, %v118 : i32
%v120 = arith.index_cast %v116 : index to i32
%v121 = arith.addi %v119, %v120 : i32
llvm.store %v121, %v34 : i32, !llvm.ptr
%v122 = arith.addi %v116, %v113 : index
cf.br ^b16(%v122 : index)
^b15:
%v123 = arith.constant -1 : index
cf.br ^b19(%v107 : index)
^b19(%v124: index):
%v125 = arith.cmpi sgt, %v124, %v108 : index
cf.cond_br %v125, ^b20(%v124 : index), ^b18(%v124 : index)
^b20(%v126: index):
%v127 = llvm.load %v34 : !llvm.ptr -> i32
%v128 = arith.constant 10 : i32
%v129 = arith.muli %v127, %v128 : i32
%v130 = arith.index_cast %v126 : index to i32
%v131 = arith.addi %v129, %v130 : i32
llvm.store %v131, %v34 : i32, !llvm.ptr
%v132 = arith.addi %v126, %v123 : index
cf.br ^b19(%v132 : index)
^b18(%v133: index):
%v134 = llvm.load %v34 : !llvm.ptr -> i32
%v135 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v136 = llvm.call @printf(%v135, %v134) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v137 = arith.constant 0 : i32
%v138 = arith.constant 0 : i32
llvm.store %v138, %v36 : i32, !llvm.ptr
%v139 = arith.constant 0 : i32
%v140 = arith.constant 4 : i32
%v141 = arith.index_cast %v139 : i32 to index
%v142 = arith.index_cast %v140 : i32 to index
%v143 = arith.constant 1 : index
cf.br ^b21(%v141 : index)
^b21(%v144: index):
%v145 = arith.cmpi slt, %v144, %v142 : index
cf.cond_br %v145, ^b22(%v144 : index), ^b23(%v144 : index)
^b22(%v146: index):
%v147 = arith.constant 0 : i32
%v148 = arith.constant 4 : i32
%v149 = arith.index_cast %v147 : i32 to index
%v150 = arith.index_cast %v148 : i32 to index
%v151 = arith.constant 1 : index
cf.br ^b24(%v149 : index)
^b24(%v152: index):
%v153 = arith.cmpi slt, %v152, %v150 : index
cf.cond_br %v153, ^b25(%v152 : index), ^b26(%v152 : index)
^b25(%v154: index):
%v155 = arith.cmpi sgt, %v154, %v146 : index
cf.cond_br %v155, ^b27, ^b28
^b27:
cf.br ^b26(%v154 : index)
^b28:
cf.br ^b29
^b29:
%v156 = arith.constant 1 : i32
%v157 = arith.index_cast %v154 : index to i32
%v158 = arith.cmpi eq, %v157, %v156 : i32
cf.cond_br %v158, ^b30, ^b31
^b30:
%v159 = arith.addi %v154, %v151 : index
cf.br ^b24(%v159 : index)
^b31:
cf.br ^b32
^b32:
%v160 = llvm.load %v36 : !llvm.ptr -> i32
%v161 = arith.constant 1 : i32
%v162 = arith.addi %v160, %v161 : i32
llvm.store %v162, %v36 : i32, !llvm.ptr
%v163 = arith.addi %v154, %v151 : index
cf.br ^b24(%v163 : index)
^b26(%v164: index):
%v165 = arith.addi %v146, %v143 : index
cf.br ^b21(%v165 : index)
^b23(%v166: index):
%v167 = llvm.load %v36 : !llvm.ptr -> i32
%v168 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v169 = llvm.call @printf(%v168, %v167) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v170 = arith.constant 0 : i32
%v171 = arith.constant 0 : i32
%v172 = arith.constant 1 : i32
%v173 = arith.subi %v171, %v172 : i32
llvm.store %v173, %v38 : i32, !llvm.ptr
%v174 = arith.constant 0 : i32
%v175 = arith.constant 100 : i32
%v176 = arith.index_cast %v174 : i32 to index
%v177 = arith.index_cast %v175 : i32 to index
%v178 = arith.constant 1 : index
cf.br ^b33(%v176 : index)
^b33(%v179: index):
%v180 = arith.cmpi slt, %v179, %v177 : index
cf.cond_br %v180, ^b34(%v179 : index), ^b35(%v179 : index)
^b34(%v181: index):
%v182 = arith.muli %v181, %v181 : index
%v183 = arith.constant 50 : i32
%v184 = arith.index_cast %v182 : index to i32
%v185 = arith.cmpi sgt, %v184, %v183 : i32
cf.cond_br %v185, ^b36, ^b37
^b36:
%v186 = arith.index_cast %v181 : index to i32
llvm.store %v186, %v38 : i32, !llvm.ptr
cf.br ^b35(%v181 : index)
^b37:
cf.br ^b38
^b38:
%v187 = arith.addi %v181, %v178 : index
cf.br ^b33(%v187 : index)
^b35(%v188: index):
%v189 = llvm.load %v38 : !llvm.ptr -> i32
%v190 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v191 = llvm.call @printf(%v190, %v189) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v192 = arith.constant 0 : i32
%v193 = arith.constant 0 : i32
func.return %v193 : i32
}
}
