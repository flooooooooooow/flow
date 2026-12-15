module {
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func @gain(%arg0: i32) -> i32 attributes {flow.deploy = "Pedalboard", flow.partition = "audio", flow.target = "macos-arm64"} {
%v1 = arith.constant 1 : i32
%v2 = arith.addi %arg0, %v1 : i32
func.return %v2 : i32
}
func.func @main() -> i32 {
%v3 = arith.constant 41 : i32
%v4 = func.call @gain(%v3) : (i32) -> i32
%v5 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v6 = llvm.call @printf(%v5, %v4) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v7 = arith.constant 0 : i32
%v8 = arith.constant 0 : i32
func.return %v8 : i32
}
}
