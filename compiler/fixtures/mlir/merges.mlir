module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func @merges(%arg0: i32) -> i32 {
%v1 = arith.constant 0 : i32
%v2 = arith.constant 0 : i32
%v3 = arith.constant 0 : i32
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
%v23 = arith.cmpi sle, %v21, %v22 : index
cf.cond_br %v23, ^b4, ^b5
^b4:
%v24 = arith.constant 1 : index
cf.br ^b6(%v21, %v18 : index, i32)
^b6(%v25: index, %v26: i32):
%v27 = arith.cmpi slt, %v25, %v22 : index
cf.cond_br %v27, ^b7(%v25, %v26 : index, i32), ^b8(%v25, %v26 : index, i32)
^b7(%v28: index, %v29: i32):
%v30 = arith.index_cast %v28 : index to i32
%v31 = arith.addi %v29, %v30 : i32
%v32 = arith.addi %v28, %v24 : index
cf.br ^b6(%v32, %v31 : index, i32)
^b5:
%v33 = arith.constant -1 : index
cf.br ^b9(%v21, %v18 : index, i32)
^b9(%v34: index, %v35: i32):
%v36 = arith.cmpi sgt, %v34, %v22 : index
cf.cond_br %v36, ^b10(%v34, %v35 : index, i32), ^b8(%v34, %v35 : index, i32)
^b10(%v37: index, %v38: i32):
%v39 = arith.index_cast %v37 : index to i32
%v40 = arith.addi %v38, %v39 : i32
%v41 = arith.addi %v37, %v33 : index
cf.br ^b9(%v41, %v40 : index, i32)
^b8(%v42: index, %v43: i32):
%v44 = arith.constant 0 : i32
%v45 = arith.index_cast %v44 : i32 to index
%v46 = arith.index_cast %arg0 : i32 to index
%v47 = arith.cmpi sle, %v45, %v46 : index
cf.cond_br %v47, ^b11, ^b12
^b11:
%v48 = arith.constant 1 : index
cf.br ^b13(%v45, %v43 : index, i32)
^b13(%v49: index, %v50: i32):
%v51 = arith.cmpi slt, %v49, %v46 : index
cf.cond_br %v51, ^b14(%v49, %v50 : index, i32), ^b15(%v49, %v50 : index, i32)
^b14(%v52: index, %v53: i32):
%v54 = arith.constant 2 : i32
%v55 = arith.index_cast %v52 : index to i32
%v56 = arith.cmpi eq, %v55, %v54 : i32
cf.cond_br %v56, ^b16, ^b17
^b16:
%v57 = arith.addi %v52, %v48 : index
cf.br ^b13(%v57, %v53 : index, i32)
^b17:
cf.br ^b18
^b18:
%v58 = arith.constant 7 : i32
%v59 = arith.index_cast %v52 : index to i32
%v60 = arith.cmpi eq, %v59, %v58 : i32
cf.cond_br %v60, ^b19, ^b20
^b19:
cf.br ^b15(%v52, %v53 : index, i32)
^b20:
cf.br ^b21
^b21:
%v61 = arith.constant 1 : i32
%v62 = arith.addi %v53, %v61 : i32
%v63 = arith.addi %v52, %v48 : index
cf.br ^b13(%v63, %v62 : index, i32)
^b12:
%v64 = arith.constant -1 : index
cf.br ^b22(%v45, %v43 : index, i32)
^b22(%v65: index, %v66: i32):
%v67 = arith.cmpi sgt, %v65, %v46 : index
cf.cond_br %v67, ^b23(%v65, %v66 : index, i32), ^b15(%v65, %v66 : index, i32)
^b23(%v68: index, %v69: i32):
%v70 = arith.constant 2 : i32
%v71 = arith.index_cast %v68 : index to i32
%v72 = arith.cmpi eq, %v71, %v70 : i32
cf.cond_br %v72, ^b24, ^b25
^b24:
%v73 = arith.addi %v68, %v64 : index
cf.br ^b22(%v73, %v69 : index, i32)
^b25:
cf.br ^b26
^b26:
%v74 = arith.constant 7 : i32
%v75 = arith.index_cast %v68 : index to i32
%v76 = arith.cmpi eq, %v75, %v74 : i32
cf.cond_br %v76, ^b27, ^b28
^b27:
cf.br ^b15(%v68, %v69 : index, i32)
^b28:
cf.br ^b29
^b29:
%v77 = arith.constant 1 : i32
%v78 = arith.addi %v69, %v77 : i32
%v79 = arith.addi %v68, %v64 : index
cf.br ^b22(%v79, %v78 : index, i32)
^b15(%v80: index, %v81: i32):
%v82 = arith.constant 100 : i32
%v83 = arith.cmpi sgt, %v81, %v82 : i32
cf.cond_br %v83, ^b30, ^b31
^b30:
%v84 = arith.constant 100 : i32
cf.br ^b32(%v84 : i32)
^b31:
%v85 = arith.constant 50 : i32
%v86 = arith.cmpi sgt, %v81, %v85 : i32
cf.cond_br %v86, ^b33, ^b34
^b33:
%v87 = arith.constant 50 : i32
cf.br ^b32(%v87 : i32)
^b34:
%v88 = arith.constant 2 : i32
%v89 = arith.muli %v81, %v88 : i32
cf.br ^b32(%v89 : i32)
^b32(%v90: i32):
func.return %v90 : i32
}
func.func @pick(%arg0: i32) -> i32 {
%v91 = arith.constant 0 : i32
%v92 = arith.constant 2 : i32
%v93 = arith.cmpi sgt, %arg0, %v92 : i32
%v94 = scf.if %v93 -> (i32) {
%v95 = arith.constant 5 : i32
scf.yield %v95 : i32
} else {
scf.yield %arg0 : i32
}
func.return %v94 : i32
}
func.func @params(%arg0: i32, %arg1: i32) -> i32 {
%v96 = arith.addi %arg0, %arg1 : i32
%v97 = arith.constant 10 : i32
%v98 = arith.cmpi sgt, %v96, %v97 : i32
%v99 = scf.if %v98 -> (i32) {
%v100 = arith.constant 1 : i32
scf.yield %v100 : i32
} else {
scf.yield %arg1 : i32
}
%v101 = arith.constant 100 : i32
%v102 = arith.muli %v96, %v101 : i32
%v103 = arith.addi %v102, %v99 : i32
func.return %v103 : i32
}
func.func @main() -> i32 {
%v104 = arith.constant 10 : i32
%v105 = func.call @merges(%v104) : (i32) -> i32
%v106 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v107 = llvm.call @printf(%v106, %v105) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v108 = arith.constant 0 : i32
%v109 = arith.constant 3 : i32
%v110 = func.call @merges(%v109) : (i32) -> i32
%v111 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v112 = llvm.call @printf(%v111, %v110) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v113 = arith.constant 0 : i32
%v114 = arith.constant 3 : i32
%v115 = func.call @pick(%v114) : (i32) -> i32
%v116 = arith.constant 1 : i32
%v117 = func.call @pick(%v116) : (i32) -> i32
%v118 = arith.addi %v115, %v117 : i32
%v119 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v120 = llvm.call @printf(%v119, %v118) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v121 = arith.constant 0 : i32
%v122 = arith.constant 4 : i32
%v123 = arith.constant 9 : i32
%v124 = func.call @params(%v122, %v123) : (i32, i32) -> i32
%v125 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v126 = llvm.call @printf(%v125, %v124) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v127 = arith.constant 0 : i32
%v128 = arith.constant 0 : i32
func.return %v128 : i32
}
}
