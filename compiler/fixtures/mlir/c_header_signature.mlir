module {
func.func private @cbrt(f64) -> f64 attributes {llvm.readnone}
func.func private @cbrtf(f32) -> f32
func.func private @atoll(!llvm.ptr) -> i64
func.func private @strchr(!llvm.ptr, i32) -> !llvm.ptr
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_1("8589934592\00") {addr_space = 0 : i32} : !llvm.array<11 x i8>
llvm.mlir.global internal constant @str_2("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_3("abc\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_4("%s\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func @main() -> i32 {
%v1 = arith.constant 27.0 : f64
%v2 = func.call @cbrt(%v1) : (f64) -> f64
%v3 = arith.constant 2.9 : f64
%v4 = arith.cmpf ogt, %v2, %v3 : f64
%v5 = scf.if %v4 -> (i1) {
%v6 = arith.constant 3.1 : f64
%v7 = arith.cmpf olt, %v2, %v6 : f64
scf.yield %v7 : i1
} else {
%v8 = arith.constant false
scf.yield %v8 : i1
}
%v9 = arith.extui %v5 : i1 to i32
%v10 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v11 = llvm.call @printf(%v10, %v9) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v12 = arith.constant 0 : i32
%v13 = arith.constant 8 : i32
%v14 = arith.sitofp %v13 : i32 to f64
%v15 = func.call @cbrt(%v14) : (f64) -> f64
%v16 = arith.constant 1.9 : f64
%v17 = arith.cmpf ogt, %v15, %v16 : f64
%v18 = arith.extui %v17 : i1 to i32
%v19 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v20 = llvm.call @printf(%v19, %v18) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v21 = arith.constant 0 : i32
%v22 = arith.constant 8.0 : f64
%v23 = arith.truncf %v22 : f64 to f32
%v24 = func.call @cbrtf(%v23) : (f32) -> f32
%v25 = arith.constant 1.9 : f64
%v26 = arith.extf %v24 : f32 to f64
%v27 = arith.cmpf ogt, %v26, %v25 : f64
%v28 = scf.if %v27 -> (i1) {
%v29 = arith.constant 2.1 : f64
%v30 = arith.extf %v24 : f32 to f64
%v31 = arith.cmpf olt, %v30, %v29 : f64
scf.yield %v31 : i1
} else {
%v32 = arith.constant false
scf.yield %v32 : i1
}
%v33 = arith.extui %v28 : i1 to i32
%v34 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v35 = llvm.call @printf(%v34, %v33) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v36 = arith.constant 0 : i32
%v37 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v38 = func.call @atoll(%v37) : (!llvm.ptr) -> i64
%v39 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v40 = llvm.call @printf(%v39, %v38) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v41 = arith.constant 0 : i32
%v42 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v43 = arith.constant 98 : i32
%v44 = func.call @strchr(%v42, %v43) : (!llvm.ptr, i32) -> !llvm.ptr
%v45 = llvm.mlir.addressof @str_4 : !llvm.ptr
%v46 = llvm.call @printf(%v45, %v44) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, !llvm.ptr) -> i32
%v47 = arith.constant 0 : i32
%v48 = arith.constant 0 : i32
func.return %v48 : i32
}
}
