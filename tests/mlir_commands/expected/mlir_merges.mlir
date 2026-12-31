module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func @merges(%arg0: i32) -> i32 {
%v1 = llvm.mlir.undef : i32
%v2 = arith.constant 0 : i32
%v3 = llvm.mlir.undef : i32
%v4 = arith.constant 0 : i32
cf.br ^b1(%v2, %v4 : i32, i32)
^b1(%v5: i32, %v6: i32):
%v7 = arith.cmpi slt, %v6, %arg0 : i32
cf.cond_br %v7, ^b2(%v5, %v6 : i32, i32), ^b3(%v5, %v6 : i32, i32)
^b2(%v8: i32, %v9: i32):
%v10 = arith.constant 3 : i32
%v11 = arith.cmpi sgt, %v9, %v10 : i32
%v12 = scf.if %v11 -> (i32) {
%v13 = arith.addi %v8, %v9 : i32
scf.yield %v13 : i32
} else {
%v14 = arith.constant 1 : i32
%v15 = arith.subi %v8, %v14 : i32
scf.yield %v15 : i32
}
%v16 = arith.constant 1 : i32
%v17 = arith.addi %v9, %v16 : i32
cf.br ^b1(%v12, %v17 : i32, i32)
^b3(%v18: i32, %v19: i32):
%v20 = arith.constant 0 : i32
%v21 = arith.index_cast %v20 : i32 to index
%v22 = arith.index_cast %arg0 : i32 to index
%v23 = arith.constant 1 : index
%v24 = arith.constant -1 : index
%v25 = arith.cmpi sle, %v21, %v22 : index
%v26 = arith.select %v25, %v23, %v24 : index
cf.cond_br %v25, ^b4, ^b5
^b4:
%v27 = arith.constant 1 : index
cf.br ^b6(%v21, %v18 : index, i32)
^b6(%v28: index, %v29: i32):
%v30 = arith.cmpi slt, %v28, %v22 : index
cf.cond_br %v30, ^b7(%v28, %v29 : index, i32), ^b8(%v28, %v29 : index, i32)
^b7(%v31: index, %v32: i32):
%v33 = arith.index_cast %v31 : index to i32
%v34 = arith.addi %v32, %v33 : i32
%v35 = arith.addi %v31, %v27 : index
cf.br ^b6(%v35, %v34 : index, i32)
^b5:
%v36 = arith.constant -1 : index
cf.br ^b9(%v21, %v18 : index, i32)
^b9(%v37: index, %v38: i32):
%v39 = arith.cmpi sgt, %v37, %v22 : index
cf.cond_br %v39, ^b10(%v37, %v38 : index, i32), ^b8(%v37, %v38 : index, i32)
^b10(%v40: index, %v41: i32):
%v42 = arith.index_cast %v40 : index to i32
%v43 = arith.addi %v41, %v42 : i32
%v44 = arith.addi %v40, %v36 : index
cf.br ^b9(%v44, %v43 : index, i32)
^b8(%v45: index, %v46: i32):
%v47 = arith.constant 0 : i32
%v48 = arith.index_cast %v47 : i32 to index
%v49 = arith.index_cast %arg0 : i32 to index
%v50 = arith.constant 1 : index
%v51 = arith.constant -1 : index
%v52 = arith.cmpi sle, %v48, %v49 : index
%v53 = arith.select %v52, %v50, %v51 : index
cf.cond_br %v52, ^b11, ^b12
^b11:
%v54 = arith.constant 1 : index
cf.br ^b13(%v48, %v46 : index, i32)
^b13(%v55: index, %v56: i32):
%v57 = arith.cmpi slt, %v55, %v49 : index
cf.cond_br %v57, ^b14(%v55, %v56 : index, i32), ^b15(%v55, %v56 : index, i32)
^b14(%v58: index, %v59: i32):
%v60 = arith.constant 2 : i32
%v61 = arith.index_cast %v58 : index to i32
%v62 = arith.cmpi eq, %v61, %v60 : i32
cf.cond_br %v62, ^b16, ^b17
^b16:
%v63 = arith.addi %v58, %v54 : index
cf.br ^b13(%v63, %v59 : index, i32)
^b17:
cf.br ^b18
^b18:
%v64 = arith.constant 7 : i32
%v65 = arith.index_cast %v58 : index to i32
%v66 = arith.cmpi eq, %v65, %v64 : i32
cf.cond_br %v66, ^b19, ^b20
^b19:
cf.br ^b15(%v58, %v59 : index, i32)
^b20:
cf.br ^b21
^b21:
%v67 = arith.constant 1 : i32
%v68 = arith.addi %v59, %v67 : i32
%v69 = arith.addi %v58, %v54 : index
cf.br ^b13(%v69, %v68 : index, i32)
^b12:
%v70 = arith.constant -1 : index
cf.br ^b22(%v48, %v46 : index, i32)
^b22(%v71: index, %v72: i32):
%v73 = arith.cmpi sgt, %v71, %v49 : index
cf.cond_br %v73, ^b23(%v71, %v72 : index, i32), ^b15(%v71, %v72 : index, i32)
^b23(%v74: index, %v75: i32):
%v76 = arith.constant 2 : i32
%v77 = arith.index_cast %v74 : index to i32
%v78 = arith.cmpi eq, %v77, %v76 : i32
cf.cond_br %v78, ^b24, ^b25
^b24:
%v79 = arith.addi %v74, %v70 : index
cf.br ^b22(%v79, %v75 : index, i32)
^b25:
cf.br ^b26
^b26:
%v80 = arith.constant 7 : i32
%v81 = arith.index_cast %v74 : index to i32
%v82 = arith.cmpi eq, %v81, %v80 : i32
cf.cond_br %v82, ^b27, ^b28
^b27:
cf.br ^b15(%v74, %v75 : index, i32)
^b28:
cf.br ^b29
^b29:
%v83 = arith.constant 1 : i32
%v84 = arith.addi %v75, %v83 : i32
%v85 = arith.addi %v74, %v70 : index
cf.br ^b22(%v85, %v84 : index, i32)
^b15(%v86: index, %v87: i32):
%v88 = arith.constant 100 : i32
%v89 = arith.cmpi sgt, %v87, %v88 : i32
cf.cond_br %v89, ^b30, ^b31
^b30:
%v90 = arith.constant 100 : i32
cf.br ^b32(%v90 : i32)
^b31:
%v91 = arith.constant 50 : i32
%v92 = arith.cmpi sgt, %v87, %v91 : i32
cf.cond_br %v92, ^b33, ^b34
^b33:
%v93 = arith.constant 50 : i32
cf.br ^b32(%v93 : i32)
^b34:
%v94 = arith.constant 2 : i32
%v95 = arith.muli %v87, %v94 : i32
cf.br ^b32(%v95 : i32)
^b32(%v96: i32):
func.return %v96 : i32
}
func.func @pick(%arg0: i32) -> i32 {
%v97 = llvm.mlir.undef : i32
%v98 = arith.constant 2 : i32
%v99 = arith.cmpi sgt, %arg0, %v98 : i32
%v100 = scf.if %v99 -> (i32) {
%v101 = arith.constant 5 : i32
scf.yield %v101 : i32
} else {
scf.yield %arg0 : i32
}
func.return %v100 : i32
}
func.func @params(%arg0: i32, %arg1: i32) -> i32 {
%v102 = arith.addi %arg0, %arg1 : i32
%v103 = arith.constant 10 : i32
%v104 = arith.cmpi sgt, %v102, %v103 : i32
%v105 = scf.if %v104 -> (i32) {
%v106 = arith.constant 1 : i32
scf.yield %v106 : i32
} else {
scf.yield %arg1 : i32
}
%v107 = arith.constant 100 : i32
%v108 = arith.muli %v102, %v107 : i32
%v109 = arith.addi %v108, %v105 : i32
func.return %v109 : i32
}
func.func @main() -> i32 {
%v110 = arith.constant 10 : i32
%v111 = func.call @merges(%v110) : (i32) -> i32
%v112 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v113 = llvm.call @printf(%v112, %v111) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v114 = arith.constant 0 : i32
%v115 = arith.constant 3 : i32
%v116 = func.call @merges(%v115) : (i32) -> i32
%v117 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v118 = llvm.call @printf(%v117, %v116) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v119 = arith.constant 0 : i32
%v120 = arith.constant 3 : i32
%v121 = func.call @pick(%v120) : (i32) -> i32
%v122 = arith.constant 1 : i32
%v123 = func.call @pick(%v122) : (i32) -> i32
%v124 = arith.addi %v121, %v123 : i32
%v125 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v126 = llvm.call @printf(%v125, %v124) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v127 = arith.constant 0 : i32
%v128 = arith.constant 4 : i32
%v129 = arith.constant 9 : i32
%v130 = func.call @params(%v128, %v129) : (i32, i32) -> i32
%v131 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v132 = llvm.call @printf(%v131, %v130) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v133 = arith.constant 0 : i32
%v134 = arith.constant 0 : i32
func.return %v134 : i32
}
}
