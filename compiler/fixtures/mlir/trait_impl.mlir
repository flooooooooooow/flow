module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("square %d %d\0A\00") {addr_space = 0 : i32} : !llvm.array<14 x i8>
llvm.mlir.global internal constant @str_1("rect %d %d\0A\00") {addr_space = 0 : i32} : !llvm.array<12 x i8>
// Struct: Square
// Fields:
//   side: i32
// Struct: Rect
// Fields:
//   w: i32
//   h: i32
func.func @Square_Shape_area(%arg0: !llvm.struct<(i32)>) -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(i32)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.undef : !llvm.struct<(i32)>
%v4 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32)>
%v5 = llvm.insertvalue %v4, %v3[0] : !llvm.struct<(i32)>
llvm.store %v5, %v2 : !llvm.struct<(i32)>, !llvm.ptr
%v6 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(i32)>
%v7 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32)>
%v8 = llvm.load %v7 : !llvm.ptr -> i32
%v9 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(i32)>
%v10 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32)>
%v11 = llvm.load %v10 : !llvm.ptr -> i32
%v12 = arith.muli %v8, %v11 : i32
func.return %v12 : i32
}
func.func @Square_Shape_scaled(%arg0: !llvm.struct<(i32)>, %arg1: i32) -> i32 {
%v13 = llvm.mlir.constant(1 : i64) : i64
%v14 = llvm.alloca %v13 x !llvm.struct<(i32)> : (i64) -> !llvm.ptr
%v15 = llvm.mlir.undef : !llvm.struct<(i32)>
%v16 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32)>
%v17 = llvm.insertvalue %v16, %v15[0] : !llvm.struct<(i32)>
llvm.store %v17, %v14 : !llvm.struct<(i32)>, !llvm.ptr
%v18 = llvm.load %v14 : !llvm.ptr -> !llvm.struct<(i32)>
%v19 = func.call @Shape_area_Square(%v18) : (!llvm.struct<(i32)>) -> i32
%v20 = arith.muli %v19, %arg1 : i32
func.return %v20 : i32
}
func.func @Shape_area_Square(%arg0: !llvm.struct<(i32)>) -> i32 {
%v21 = llvm.mlir.constant(1 : i64) : i64
%v22 = llvm.alloca %v21 x !llvm.struct<(i32)> : (i64) -> !llvm.ptr
%v23 = llvm.mlir.undef : !llvm.struct<(i32)>
%v24 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32)>
%v25 = llvm.insertvalue %v24, %v23[0] : !llvm.struct<(i32)>
llvm.store %v25, %v22 : !llvm.struct<(i32)>, !llvm.ptr
%v26 = llvm.load %v22 : !llvm.ptr -> !llvm.struct<(i32)>
%v27 = func.call @Square_Shape_area(%v26) : (!llvm.struct<(i32)>) -> i32
func.return %v27 : i32
}
func.func @Shape_scaled_Square_i32(%arg0: !llvm.struct<(i32)>, %arg1: i32) -> i32 {
%v28 = llvm.mlir.constant(1 : i64) : i64
%v29 = llvm.alloca %v28 x !llvm.struct<(i32)> : (i64) -> !llvm.ptr
%v30 = llvm.mlir.undef : !llvm.struct<(i32)>
%v31 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32)>
%v32 = llvm.insertvalue %v31, %v30[0] : !llvm.struct<(i32)>
llvm.store %v32, %v29 : !llvm.struct<(i32)>, !llvm.ptr
%v33 = llvm.load %v29 : !llvm.ptr -> !llvm.struct<(i32)>
%v34 = func.call @Square_Shape_scaled(%v33, %arg1) : (!llvm.struct<(i32)>, i32) -> i32
func.return %v34 : i32
}
func.func @Rect_Shape_area(%arg0: !llvm.struct<(i32, i32)>) -> i32 {
%v35 = llvm.mlir.constant(1 : i64) : i64
%v36 = llvm.alloca %v35 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v37 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v38 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v39 = llvm.insertvalue %v38, %v37[0] : !llvm.struct<(i32, i32)>
%v40 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v41 = llvm.insertvalue %v40, %v39[1] : !llvm.struct<(i32, i32)>
llvm.store %v41, %v36 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v42 = llvm.load %v36 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v43 = llvm.getelementptr %v36[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, i32)>
%v44 = llvm.load %v43 : !llvm.ptr -> i32
%v45 = llvm.load %v36 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v46 = llvm.getelementptr %v36[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, i32)>
%v47 = llvm.load %v46 : !llvm.ptr -> i32
%v48 = arith.muli %v44, %v47 : i32
func.return %v48 : i32
}
func.func @Rect_Shape_scaled(%arg0: !llvm.struct<(i32, i32)>, %arg1: i32) -> i32 {
%v49 = llvm.mlir.constant(1 : i64) : i64
%v50 = llvm.alloca %v49 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v51 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v52 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v53 = llvm.insertvalue %v52, %v51[0] : !llvm.struct<(i32, i32)>
%v54 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v55 = llvm.insertvalue %v54, %v53[1] : !llvm.struct<(i32, i32)>
llvm.store %v55, %v50 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v56 = llvm.load %v50 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v57 = llvm.getelementptr %v50[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, i32)>
%v58 = llvm.load %v57 : !llvm.ptr -> i32
%v59 = llvm.load %v50 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v60 = llvm.getelementptr %v50[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, i32)>
%v61 = llvm.load %v60 : !llvm.ptr -> i32
%v62 = arith.muli %v58, %v61 : i32
%v63 = arith.muli %v62, %arg1 : i32
func.return %v63 : i32
}
func.func @Shape_area_Rect(%arg0: !llvm.struct<(i32, i32)>) -> i32 {
%v64 = llvm.mlir.constant(1 : i64) : i64
%v65 = llvm.alloca %v64 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v66 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v67 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v68 = llvm.insertvalue %v67, %v66[0] : !llvm.struct<(i32, i32)>
%v69 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v70 = llvm.insertvalue %v69, %v68[1] : !llvm.struct<(i32, i32)>
llvm.store %v70, %v65 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v71 = llvm.load %v65 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v72 = func.call @Rect_Shape_area(%v71) : (!llvm.struct<(i32, i32)>) -> i32
func.return %v72 : i32
}
func.func @Shape_scaled_Rect_i32(%arg0: !llvm.struct<(i32, i32)>, %arg1: i32) -> i32 {
%v73 = llvm.mlir.constant(1 : i64) : i64
%v74 = llvm.alloca %v73 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v75 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v76 = llvm.extractvalue %arg0[0] : !llvm.struct<(i32, i32)>
%v77 = llvm.insertvalue %v76, %v75[0] : !llvm.struct<(i32, i32)>
%v78 = llvm.extractvalue %arg0[1] : !llvm.struct<(i32, i32)>
%v79 = llvm.insertvalue %v78, %v77[1] : !llvm.struct<(i32, i32)>
llvm.store %v79, %v74 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v80 = llvm.load %v74 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v81 = func.call @Rect_Shape_scaled(%v80, %arg1) : (!llvm.struct<(i32, i32)>, i32) -> i32
func.return %v81 : i32
}
func.func @main() -> i32 {
%v82 = llvm.mlir.constant(1 : i64) : i64
%v83 = llvm.alloca %v82 x !llvm.struct<(i32)> : (i64) -> !llvm.ptr
%v84 = llvm.mlir.constant(1 : i64) : i64
%v85 = llvm.alloca %v84 x !llvm.struct<(i32, i32)> : (i64) -> !llvm.ptr
%v86 = llvm.mlir.undef : !llvm.struct<(i32)>
%v87 = arith.constant 3 : i32
%v88 = llvm.insertvalue %v87, %v86[0] : !llvm.struct<(i32)>
llvm.store %v88, %v83 : !llvm.struct<(i32)>, !llvm.ptr
%v89 = llvm.mlir.undef : !llvm.struct<(i32, i32)>
%v90 = arith.constant 2 : i32
%v91 = llvm.insertvalue %v90, %v89[0] : !llvm.struct<(i32, i32)>
%v92 = arith.constant 5 : i32
%v93 = llvm.insertvalue %v92, %v91[1] : !llvm.struct<(i32, i32)>
llvm.store %v93, %v85 : !llvm.struct<(i32, i32)>, !llvm.ptr
%v94 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v95 = llvm.load %v83 : !llvm.ptr -> !llvm.struct<(i32)>
%v96 = func.call @Shape_area_Square(%v95) : (!llvm.struct<(i32)>) -> i32
%v97 = llvm.load %v83 : !llvm.ptr -> !llvm.struct<(i32)>
%v98 = arith.constant 2 : i32
%v99 = func.call @Shape_scaled_Square_i32(%v97, %v98) : (!llvm.struct<(i32)>, i32) -> i32
%v100 = llvm.call @printf(%v94, %v96, %v99) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32, i32) -> i32
%v101 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v102 = llvm.load %v85 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v103 = func.call @Shape_area_Rect(%v102) : (!llvm.struct<(i32, i32)>) -> i32
%v104 = llvm.load %v85 : !llvm.ptr -> !llvm.struct<(i32, i32)>
%v105 = arith.constant 3 : i32
%v106 = func.call @Shape_scaled_Rect_i32(%v104, %v105) : (!llvm.struct<(i32, i32)>, i32) -> i32
%v107 = llvm.call @printf(%v101, %v103, %v106) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32, i32) -> i32
%v108 = arith.constant 0 : i32
func.return %v108 : i32
}
}
