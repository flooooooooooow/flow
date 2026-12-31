module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
func.func private @malloc(i64) -> !llvm.ptr
func.func private @memset(!llvm.ptr, i32, i64) -> !llvm.ptr
func.func private @sqrt(f64) -> f64
func.func private @log(f64) -> f64
func.func private @free(!llvm.ptr) -> ()
func.func private @exp(f64) -> f64
func.func private @getenv(!llvm.ptr) -> !llvm.ptr
func.func private @atexit(!llvm.ptr) -> i32
llvm.mlir.global internal @flow_mem_profile_on() {addr_space = 0 : i32} : i32 {
%z = llvm.mlir.constant(0 : i32) : i32
llvm.return %z : i32
}
llvm.mlir.global internal @flow_mem_inited() {addr_space = 0 : i32} : i32 {
%z = llvm.mlir.constant(0 : i32) : i32
llvm.return %z : i32
}
llvm.mlir.global internal @flow_mem_alloc_count() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_alloc_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_temp_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_copy_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_stack_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_arena_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_live_bytes() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_peak_live() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_site_concat() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_map_overflow() {addr_space = 0 : i32} : i64 {
%z = llvm.mlir.constant(0 : i64) : i64
llvm.return %z : i64
}
llvm.mlir.global internal @flow_mem_ptrs() {addr_space = 0 : i32} : !llvm.array<256 x ptr> {
%z = llvm.mlir.zero : !llvm.array<256 x ptr>
llvm.return %z : !llvm.array<256 x ptr>
}
llvm.mlir.global internal @flow_mem_sz() {addr_space = 0 : i32} : !llvm.array<256 x i64> {
%z = llvm.mlir.zero : !llvm.array<256 x i64>
llvm.return %z : !llvm.array<256 x i64>
}
func.func private @flow_mem_profile_init() {
%ip = llvm.mlir.addressof @flow_mem_inited : !llvm.ptr
%iv = llvm.load %ip : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%done = arith.cmpi ne, %iv, %z32 : i32
scf.if %done {
scf.yield
} else {
%one32 = arith.constant 1 : i32
llvm.store %one32, %ip : i32, !llvm.ptr
%name = llvm.mlir.addressof @str_0 : !llvm.ptr
%e = func.call @getenv(%name) : (!llvm.ptr) -> !llvm.ptr
%null = llvm.mlir.zero : !llvm.ptr
%ok = llvm.icmp "ne" %e, %null : !llvm.ptr
%on = scf.if %ok -> (i32) {
%b = llvm.load %e : !llvm.ptr -> i8
%z8 = arith.constant 0 : i8
%nz = arith.cmpi ne, %b, %z8 : i8
%c48 = arith.constant 48 : i8
%is0 = arith.cmpi eq, %b, %c48 : i8
%e1 = llvm.getelementptr %e[1] : (!llvm.ptr) -> !llvm.ptr, i8
%b1 = llvm.load %e1 : !llvm.ptr -> i8
%term = arith.cmpi eq, %b1, %z8 : i8
%zeroish = arith.andi %is0, %term : i1
%keep = arith.andi %nz, %zeroish : i1
%not0 = arith.xori %keep, %nz : i1
%sel = arith.select %not0, %one32, %z32 : i32
scf.yield %sel : i32
} else {
scf.yield %z32 : i32
}
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
llvm.store %on, %op : i32, !llvm.ptr
%onb = arith.cmpi ne, %on, %z32 : i32
scf.if %onb {
%rf = func.constant @flow_mem_report : () -> ()
%rp = builtin.unrealized_conversion_cast %rf : () -> () to !llvm.ptr
%ar = func.call @atexit(%rp) : (!llvm.ptr) -> i32
scf.yield
}
scf.yield
}
func.return
}
func.func private @flow_mem_note_alloc(%n: i64) {
func.call @flow_mem_profile_init() : () -> ()
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%one = arith.constant 1 : i64
%cp = llvm.mlir.addressof @flow_mem_alloc_count : !llvm.ptr
%cv = llvm.load %cp : !llvm.ptr -> i64
%cn = arith.addi %cv, %one : i64
llvm.store %cn, %cp : i64, !llvm.ptr
%bp = llvm.mlir.addressof @flow_mem_alloc_bytes : !llvm.ptr
%bv = llvm.load %bp : !llvm.ptr -> i64
%bn = arith.addi %bv, %n : i64
llvm.store %bn, %bp : i64, !llvm.ptr
%lp = llvm.mlir.addressof @flow_mem_live_bytes : !llvm.ptr
%lv = llvm.load %lp : !llvm.ptr -> i64
%ln = arith.addi %lv, %n : i64
llvm.store %ln, %lp : i64, !llvm.ptr
%pp = llvm.mlir.addressof @flow_mem_peak_live : !llvm.ptr
%pv = llvm.load %pp : !llvm.ptr -> i64
%gt = arith.cmpi sgt, %ln, %pv : i64
%np = arith.select %gt, %ln, %pv : i64
llvm.store %np, %pp : i64, !llvm.ptr
scf.yield
}
func.return
}
func.func private @flow_mem_note_copy(%n: i64) {
func.call @flow_mem_profile_init() : () -> ()
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%bp = llvm.mlir.addressof @flow_mem_copy_bytes : !llvm.ptr
%bv = llvm.load %bp : !llvm.ptr -> i64
%bn = arith.addi %bv, %n : i64
llvm.store %bn, %bp : i64, !llvm.ptr
scf.yield
}
func.return
}
func.func private @flow_mem_note_temp(%n: i64) {
func.call @flow_mem_profile_init() : () -> ()
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%bp = llvm.mlir.addressof @flow_mem_temp_bytes : !llvm.ptr
%bv = llvm.load %bp : !llvm.ptr -> i64
%bn = arith.addi %bv, %n : i64
llvm.store %bn, %bp : i64, !llvm.ptr
%sp = llvm.mlir.addressof @flow_mem_site_concat : !llvm.ptr
%sv = llvm.load %sp : !llvm.ptr -> i64
%sn = arith.addi %sv, %n : i64
llvm.store %sn, %sp : i64, !llvm.ptr
scf.yield
}
func.return
}
func.func private @flow_mem_note_stack(%n: i64) {
func.call @flow_mem_profile_init() : () -> ()
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%bp = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%bv = llvm.load %bp : !llvm.ptr -> i64
%bn = arith.addi %bv, %n : i64
llvm.store %bn, %bp : i64, !llvm.ptr
scf.yield
}
func.return
}
func.func private @flow_mem_note_arena(%n: i64) {
func.call @flow_mem_profile_init() : () -> ()
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%bp = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%bv = llvm.load %bp : !llvm.ptr -> i64
%bn = arith.addi %bv, %n : i64
llvm.store %bn, %bp : i64, !llvm.ptr
scf.yield
}
func.return
}
func.func @flow_mem_malloc(%n: i64) -> !llvm.ptr {
%p = func.call @malloc(%n) : (i64) -> !llvm.ptr
func.call @flow_mem_note_alloc(%n) : (i64) -> ()
func.return %p : !llvm.ptr
}
func.func private @calloc(i64, i64) -> !llvm.ptr
func.func private @realloc(!llvm.ptr, i64) -> !llvm.ptr
func.func @flow_mem_calloc(%c: i64, %s: i64) -> !llvm.ptr {
%p = func.call @calloc(%c, %s) : (i64, i64) -> !llvm.ptr
%n = arith.muli %c, %s : i64
func.call @flow_mem_note_alloc(%n) : (i64) -> ()
func.return %p : !llvm.ptr
}
func.func @flow_mem_realloc(%p: !llvm.ptr, %n: i64) -> !llvm.ptr {
%q = func.call @realloc(%p, %n) : (!llvm.ptr, i64) -> !llvm.ptr
func.call @flow_mem_note_alloc(%n) : (i64) -> ()
func.return %q : !llvm.ptr
}
func.func @flow_mem_free(%p: !llvm.ptr) {
func.call @free(%p) : (!llvm.ptr) -> ()
func.return
}
func.func @flow_mem_memcpy(%d: !llvm.ptr, %s: !llvm.ptr, %n: i64) -> !llvm.ptr {
func.call @flow_mem_note_copy(%n) : (i64) -> ()
%r = func.call @memcpy(%d, %s, %n) : (!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.return %r : !llvm.ptr
}
func.func @flow_mem_report() {
%op = llvm.mlir.addressof @flow_mem_profile_on : !llvm.ptr
%on = llvm.load %op : !llvm.ptr -> i32
%z32 = arith.constant 0 : i32
%yes = arith.cmpi ne, %on, %z32 : i32
scf.if %yes {
%hdr = llvm.mlir.addressof @str_1 : !llvm.ptr
%h = llvm.call @printf(%hdr) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%g_flow_mem_alloc_count = llvm.mlir.addressof @flow_mem_alloc_count : !llvm.ptr
%v_flow_mem_alloc_count = llvm.load %g_flow_mem_alloc_count : !llvm.ptr -> i64
%f_flow_mem_alloc_count = llvm.mlir.addressof @str_2 : !llvm.ptr
%w_flow_mem_alloc_count = llvm.call @printf(%f_flow_mem_alloc_count, %v_flow_mem_alloc_count) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_alloc_bytes = llvm.mlir.addressof @flow_mem_alloc_bytes : !llvm.ptr
%v_flow_mem_alloc_bytes = llvm.load %g_flow_mem_alloc_bytes : !llvm.ptr -> i64
%f_flow_mem_alloc_bytes = llvm.mlir.addressof @str_3 : !llvm.ptr
%w_flow_mem_alloc_bytes = llvm.call @printf(%f_flow_mem_alloc_bytes, %v_flow_mem_alloc_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_peak_live = llvm.mlir.addressof @flow_mem_peak_live : !llvm.ptr
%v_flow_mem_peak_live = llvm.load %g_flow_mem_peak_live : !llvm.ptr -> i64
%f_flow_mem_peak_live = llvm.mlir.addressof @str_4 : !llvm.ptr
%w_flow_mem_peak_live = llvm.call @printf(%f_flow_mem_peak_live, %v_flow_mem_peak_live) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_temp_bytes = llvm.mlir.addressof @flow_mem_temp_bytes : !llvm.ptr
%v_flow_mem_temp_bytes = llvm.load %g_flow_mem_temp_bytes : !llvm.ptr -> i64
%f_flow_mem_temp_bytes = llvm.mlir.addressof @str_5 : !llvm.ptr
%w_flow_mem_temp_bytes = llvm.call @printf(%f_flow_mem_temp_bytes, %v_flow_mem_temp_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_copy_bytes = llvm.mlir.addressof @flow_mem_copy_bytes : !llvm.ptr
%v_flow_mem_copy_bytes = llvm.load %g_flow_mem_copy_bytes : !llvm.ptr -> i64
%f_flow_mem_copy_bytes = llvm.mlir.addressof @str_6 : !llvm.ptr
%w_flow_mem_copy_bytes = llvm.call @printf(%f_flow_mem_copy_bytes, %v_flow_mem_copy_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_stack_bytes = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%v_flow_mem_stack_bytes = llvm.load %g_flow_mem_stack_bytes : !llvm.ptr -> i64
%f_flow_mem_stack_bytes = llvm.mlir.addressof @str_7 : !llvm.ptr
%w_flow_mem_stack_bytes = llvm.call @printf(%f_flow_mem_stack_bytes, %v_flow_mem_stack_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_arena_bytes = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%v_flow_mem_arena_bytes = llvm.load %g_flow_mem_arena_bytes : !llvm.ptr -> i64
%f_flow_mem_arena_bytes = llvm.mlir.addressof @str_8 : !llvm.ptr
%w_flow_mem_arena_bytes = llvm.call @printf(%f_flow_mem_arena_bytes, %v_flow_mem_arena_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%sp = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%sv = llvm.load %sp : !llvm.ptr -> i64
%ap = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%av = llvm.load %ap : !llvm.ptr -> i64
%promo = arith.addi %sv, %av : i64
%pf = llvm.mlir.addressof @str_9 : !llvm.ptr
%ph = llvm.call @printf(%pf, %promo) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_map_overflow = llvm.mlir.addressof @flow_mem_map_overflow : !llvm.ptr
%v_flow_mem_map_overflow = llvm.load %g_flow_mem_map_overflow : !llvm.ptr -> i64
%f_flow_mem_map_overflow = llvm.mlir.addressof @str_10 : !llvm.ptr
%w_flow_mem_map_overflow = llvm.call @printf(%f_flow_mem_map_overflow, %v_flow_mem_map_overflow) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_site_concat = llvm.mlir.addressof @flow_mem_site_concat : !llvm.ptr
%v_flow_mem_site_concat = llvm.load %g_flow_mem_site_concat : !llvm.ptr -> i64
%f_flow_mem_site_concat = llvm.mlir.addressof @str_11 : !llvm.ptr
%w_flow_mem_site_concat = llvm.call @printf(%f_flow_mem_site_concat, %v_flow_mem_site_concat) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
scf.yield
}
func.return
}
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("FLOW_MEM_PROFILE\00") {addr_space = 0 : i32} : !llvm.array<17 x i8>
llvm.mlir.global internal constant @str_1("\0A=== Flow memory profile (#740) ===\0A\00") {addr_space = 0 : i32} : !llvm.array<37 x i8>
llvm.mlir.global internal constant @str_2("allocations: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_3("heap_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_4("peak_live_heap: %lld\0A\00") {addr_space = 0 : i32} : !llvm.array<22 x i8>
llvm.mlir.global internal constant @str_5("temp_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_6("copies: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<14 x i8>
llvm.mlir.global internal constant @str_7("stack_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_8("arena_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_9("promotion_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<23 x i8>
llvm.mlir.global internal constant @str_10("live_map_overflow: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<25 x i8>
llvm.mlir.global internal constant @str_11("site_concat: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_12("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_13("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_14("division by zero\00") {addr_space = 0 : i32} : !llvm.array<17 x i8>
llvm.mlir.global internal constant @str_15("Tensor(\00") {addr_space = 0 : i32} : !llvm.array<8 x i8>
llvm.mlir.global internal constant @str_16("%d\00") {addr_space = 0 : i32} : !llvm.array<3 x i8>
llvm.mlir.global internal constant @str_17(", \00") {addr_space = 0 : i32} : !llvm.array<3 x i8>
llvm.mlir.global internal constant @str_18(")\0A\00") {addr_space = 0 : i32} : !llvm.array<3 x i8>
llvm.mlir.global internal constant @str_19("  [\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_20("%f\00") {addr_space = 0 : i32} : !llvm.array<3 x i8>
llvm.mlir.global internal constant @str_21(", ...\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_22("]\0A\00") {addr_space = 0 : i32} : !llvm.array<3 x i8>
llvm.mlir.global internal constant @str_23("MLIR Tensor Benchmark\0A\00") {addr_space = 0 : i32} : !llvm.array<23 x i8>
llvm.mlir.global internal constant @str_24("=====================\0A\00") {addr_space = 0 : i32} : !llvm.array<23 x i8>
llvm.mlir.global internal constant @str_25("matmul 64x64 sum checkpoint\0A\00") {addr_space = 0 : i32} : !llvm.array<29 x i8>
llvm.mlir.global internal constant @str_26("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_27("matmul 128x128 sum checkpoint\0A\00") {addr_space = 0 : i32} : !llvm.array<31 x i8>
llvm.mlir.global internal constant @str_28("done\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
func.func private @__flow_fault(%arg0: !llvm.ptr) {
%fd = arith.constant 2 : i32
%pre = llvm.mlir.addressof @str_12 : !llvm.ptr
%n6 = arith.constant 6 : i64
%w0 = func.call @write(%fd, %pre, %n6) : (i32, !llvm.ptr, i64) -> i64
%n = func.call @strlen(%arg0) : (!llvm.ptr) -> i64
%w1 = func.call @write(%fd, %arg0, %n) : (i32, !llvm.ptr, i64) -> i64
%nl = llvm.mlir.addressof @str_13 : !llvm.ptr
%n1 = arith.constant 1 : i64
%w2 = func.call @write(%fd, %nl, %n1) : (i32, !llvm.ptr, i64) -> i64
func.call @abort() : () -> ()
func.return
}
// Struct: Tensor
// Fields:
//   data: !llvm.ptr
//   size: i32
//   dim0: i32
//   dim1: i32
//   dim2: i32
//   dim3: i32
func.func @tensor_zeros(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3 = arith.muli %arg0, %arg1 : i32
%v4 = arith.muli %v3, %arg2 : i32
%v5 = arith.muli %v4, %arg3 : i32
%v6 = arith.extsi %v5 : i32 to i64
%v7 = arith.constant 4 : i32
%v8 = arith.extsi %v7 : i32 to i64
%v9 = arith.muli %v6, %v8 : i64
%v10 = func.call @flow_mem_malloc(%v9) : (i64) -> !llvm.ptr
%v11 = arith.constant 0 : i32
%v12 = func.call @memset(%v10, %v11, %v9) : (!llvm.ptr, i32, i64) -> !llvm.ptr
%v13 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v14 = llvm.insertvalue %v10, %v13[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v15 = llvm.insertvalue %v5, %v14[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v16 = llvm.insertvalue %arg0, %v15[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v17 = llvm.insertvalue %arg1, %v16[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v18 = llvm.insertvalue %arg2, %v17[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v19 = llvm.insertvalue %arg3, %v18[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v20 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v21 = llvm.extractvalue %v19[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v22 = llvm.insertvalue %v21, %v20[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v23 = llvm.extractvalue %v19[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v24 = llvm.insertvalue %v23, %v22[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v25 = llvm.extractvalue %v19[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v26 = llvm.insertvalue %v25, %v24[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v27 = llvm.extractvalue %v19[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v28 = llvm.insertvalue %v27, %v26[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v29 = llvm.extractvalue %v19[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v30 = llvm.insertvalue %v29, %v28[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v31 = llvm.extractvalue %v19[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v32 = llvm.insertvalue %v31, %v30[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v32, %v2 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v33 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v33 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_ones(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v34 = llvm.mlir.constant(1 : i64) : i64
%v35 = llvm.alloca %v34 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v36 = llvm.mlir.constant(1 : i64) : i64
%v37 = llvm.alloca %v36 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v38 = llvm.mlir.constant(1 : i64) : i64
%v39 = llvm.alloca %v38 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v40 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v41 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v42 = llvm.extractvalue %v40[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v43 = llvm.insertvalue %v42, %v41[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v44 = llvm.extractvalue %v40[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v45 = llvm.insertvalue %v44, %v43[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v46 = llvm.extractvalue %v40[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v47 = llvm.insertvalue %v46, %v45[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v48 = llvm.extractvalue %v40[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v49 = llvm.insertvalue %v48, %v47[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v50 = llvm.extractvalue %v40[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v51 = llvm.insertvalue %v50, %v49[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v52 = llvm.extractvalue %v40[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v53 = llvm.insertvalue %v52, %v51[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v53, %v35 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v54 = llvm.load %v35 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v54, %v37 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v55 = arith.constant 0 : i32
%v56 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v57 = llvm.getelementptr %v37[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v58 = llvm.load %v57 : !llvm.ptr -> i32
%v59 = arith.index_cast %v55 : i32 to index
%v60 = arith.index_cast %v58 : i32 to index
%v61 = arith.cmpi sle, %v59, %v60 : index
cf.cond_br %v61, ^b1, ^b2
^b1:
%v62 = arith.constant 1 : index
cf.br ^b3(%v59 : index)
^b3(%v63: index):
%v64 = arith.cmpi slt, %v63, %v60 : index
cf.cond_br %v64, ^b4(%v63 : index), ^b5(%v63 : index)
^b4(%v65: index):
%v66 = arith.constant 1.0 : f64
%v67 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v68 = llvm.getelementptr %v37[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v69 = llvm.load %v68 : !llvm.ptr -> !llvm.ptr
%v70 = arith.truncf %v66 : f64 to f32
%v71 = arith.index_cast %v65 : index to i64
%v72 = llvm.getelementptr %v69[%v71] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v70, %v72 : f32, !llvm.ptr
%v73 = arith.addi %v65, %v62 : index
cf.br ^b3(%v73 : index)
^b2:
%v74 = arith.constant -1 : index
cf.br ^b6(%v59 : index)
^b6(%v75: index):
%v76 = arith.cmpi sgt, %v75, %v60 : index
cf.cond_br %v76, ^b7(%v75 : index), ^b5(%v75 : index)
^b7(%v77: index):
%v78 = arith.constant 1.0 : f64
%v79 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v80 = llvm.getelementptr %v37[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v81 = llvm.load %v80 : !llvm.ptr -> !llvm.ptr
%v82 = arith.truncf %v78 : f64 to f32
%v83 = arith.index_cast %v77 : index to i64
%v84 = llvm.getelementptr %v81[%v83] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v82, %v84 : f32, !llvm.ptr
%v85 = arith.addi %v77, %v74 : index
cf.br ^b6(%v85 : index)
^b5(%v86: index):
%v87 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v88 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v89 = llvm.extractvalue %v87[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v90 = llvm.insertvalue %v89, %v88[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v91 = llvm.extractvalue %v87[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v92 = llvm.insertvalue %v91, %v90[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v93 = llvm.extractvalue %v87[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v94 = llvm.insertvalue %v93, %v92[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v95 = llvm.extractvalue %v87[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v96 = llvm.insertvalue %v95, %v94[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v97 = llvm.extractvalue %v87[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v98 = llvm.insertvalue %v97, %v96[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v99 = llvm.extractvalue %v87[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v100 = llvm.insertvalue %v99, %v98[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v100, %v39 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v101 = llvm.load %v39 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v101 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_fill(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v102 = llvm.mlir.constant(1 : i64) : i64
%v103 = llvm.alloca %v102 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v104 = llvm.mlir.constant(1 : i64) : i64
%v105 = llvm.alloca %v104 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v106 = llvm.mlir.constant(1 : i64) : i64
%v107 = llvm.alloca %v106 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v108 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v109 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v110 = llvm.extractvalue %v108[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v111 = llvm.insertvalue %v110, %v109[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v112 = llvm.extractvalue %v108[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v113 = llvm.insertvalue %v112, %v111[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v114 = llvm.extractvalue %v108[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v115 = llvm.insertvalue %v114, %v113[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v116 = llvm.extractvalue %v108[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v117 = llvm.insertvalue %v116, %v115[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v118 = llvm.extractvalue %v108[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v119 = llvm.insertvalue %v118, %v117[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v120 = llvm.extractvalue %v108[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v121 = llvm.insertvalue %v120, %v119[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v121, %v103 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v122 = llvm.load %v103 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v122, %v105 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v123 = arith.constant 0 : i32
%v124 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v125 = llvm.getelementptr %v105[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v126 = llvm.load %v125 : !llvm.ptr -> i32
%v127 = arith.index_cast %v123 : i32 to index
%v128 = arith.index_cast %v126 : i32 to index
%v129 = arith.cmpi sle, %v127, %v128 : index
cf.cond_br %v129, ^b8, ^b9
^b8:
%v130 = arith.constant 1 : index
cf.br ^b10(%v127 : index)
^b10(%v131: index):
%v132 = arith.cmpi slt, %v131, %v128 : index
cf.cond_br %v132, ^b11(%v131 : index), ^b12(%v131 : index)
^b11(%v133: index):
%v134 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v135 = llvm.getelementptr %v105[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v136 = llvm.load %v135 : !llvm.ptr -> !llvm.ptr
%v137 = arith.index_cast %v133 : index to i64
%v138 = llvm.getelementptr %v136[%v137] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg4, %v138 : f32, !llvm.ptr
%v139 = arith.addi %v133, %v130 : index
cf.br ^b10(%v139 : index)
^b9:
%v140 = arith.constant -1 : index
cf.br ^b13(%v127 : index)
^b13(%v141: index):
%v142 = arith.cmpi sgt, %v141, %v128 : index
cf.cond_br %v142, ^b14(%v141 : index), ^b12(%v141 : index)
^b14(%v143: index):
%v144 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v145 = llvm.getelementptr %v105[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v146 = llvm.load %v145 : !llvm.ptr -> !llvm.ptr
%v147 = arith.index_cast %v143 : index to i64
%v148 = llvm.getelementptr %v146[%v147] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg4, %v148 : f32, !llvm.ptr
%v149 = arith.addi %v143, %v140 : index
cf.br ^b13(%v149 : index)
^b12(%v150: index):
%v151 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v152 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v153 = llvm.extractvalue %v151[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v154 = llvm.insertvalue %v153, %v152[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v155 = llvm.extractvalue %v151[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v156 = llvm.insertvalue %v155, %v154[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v157 = llvm.extractvalue %v151[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v158 = llvm.insertvalue %v157, %v156[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v159 = llvm.extractvalue %v151[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v160 = llvm.insertvalue %v159, %v158[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v161 = llvm.extractvalue %v151[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v162 = llvm.insertvalue %v161, %v160[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v163 = llvm.extractvalue %v151[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v164 = llvm.insertvalue %v163, %v162[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v164, %v107 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v165 = llvm.load %v107 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v165 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_rand(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v166 = llvm.mlir.constant(1 : i64) : i64
%v167 = llvm.alloca %v166 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v168 = llvm.mlir.constant(1 : i64) : i64
%v169 = llvm.alloca %v168 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v170 = llvm.mlir.constant(1 : i64) : i64
%v171 = llvm.alloca %v170 x i32 : (i64) -> !llvm.ptr
%v172 = llvm.mlir.constant(1 : i64) : i64
%v173 = llvm.alloca %v172 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v174 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v175 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v176 = llvm.extractvalue %v174[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v177 = llvm.insertvalue %v176, %v175[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v178 = llvm.extractvalue %v174[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v179 = llvm.insertvalue %v178, %v177[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v180 = llvm.extractvalue %v174[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v181 = llvm.insertvalue %v180, %v179[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v182 = llvm.extractvalue %v174[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v183 = llvm.insertvalue %v182, %v181[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v184 = llvm.extractvalue %v174[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v185 = llvm.insertvalue %v184, %v183[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v186 = llvm.extractvalue %v174[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v187 = llvm.insertvalue %v186, %v185[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v187, %v167 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v188 = llvm.load %v167 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v188, %v169 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %arg4, %v171 : i32, !llvm.ptr
%v189 = arith.constant 0 : i32
%v190 = llvm.load %v169 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v191 = llvm.getelementptr %v169[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v192 = llvm.load %v191 : !llvm.ptr -> i32
%v193 = arith.index_cast %v189 : i32 to index
%v194 = arith.index_cast %v192 : i32 to index
%v195 = arith.cmpi sle, %v193, %v194 : index
cf.cond_br %v195, ^b15, ^b16
^b15:
%v196 = arith.constant 1 : index
cf.br ^b17(%v193 : index)
^b17(%v197: index):
%v198 = arith.cmpi slt, %v197, %v194 : index
cf.cond_br %v198, ^b18(%v197 : index), ^b19(%v197 : index)
^b18(%v199: index):
%v200 = llvm.load %v171 : !llvm.ptr -> i32
%v201 = arith.constant 1103515245 : i32
%v202 = arith.muli %v200, %v201 : i32
%v203 = arith.constant 12345 : i32
%v204 = arith.addi %v202, %v203 : i32
%v205 = arith.constant 2147483647 : i32
%v206 = arith.constant 0 : i32
%v207 = arith.cmpi eq, %v205, %v206 : i32
scf.if %v207 {
%v208 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v208) : (!llvm.ptr) -> ()
}
%v209 = arith.remsi %v204, %v205 : i32
llvm.store %v209, %v171 : i32, !llvm.ptr
%v210 = llvm.load %v171 : !llvm.ptr -> i32
%v211 = arith.constant 0 : i32
%v212 = arith.cmpi slt, %v210, %v211 : i32
cf.cond_br %v212, ^b20, ^b21
^b20:
%v213 = arith.constant 0 : i32
%v214 = llvm.load %v171 : !llvm.ptr -> i32
%v215 = arith.subi %v213, %v214 : i32
llvm.store %v215, %v171 : i32, !llvm.ptr
cf.br ^b22
^b21:
cf.br ^b22
^b22:
%v216 = llvm.load %v171 : !llvm.ptr -> i32
%v217 = arith.constant 10000 : i32
%v218 = arith.constant 0 : i32
%v219 = arith.cmpi eq, %v217, %v218 : i32
scf.if %v219 {
%v220 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v220) : (!llvm.ptr) -> ()
}
%v221 = arith.remsi %v216, %v217 : i32
%v222 = arith.constant 10000.0 : f64
%v223 = arith.sitofp %v221 : i32 to f64
%v224 = arith.divf %v223, %v222 : f64
%v225 = llvm.load %v169 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v226 = llvm.getelementptr %v169[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v227 = llvm.load %v226 : !llvm.ptr -> !llvm.ptr
%v228 = arith.truncf %v224 : f64 to f32
%v229 = arith.index_cast %v199 : index to i64
%v230 = llvm.getelementptr %v227[%v229] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v228, %v230 : f32, !llvm.ptr
%v231 = arith.addi %v199, %v196 : index
cf.br ^b17(%v231 : index)
^b16:
%v232 = arith.constant -1 : index
cf.br ^b23(%v193 : index)
^b23(%v233: index):
%v234 = arith.cmpi sgt, %v233, %v194 : index
cf.cond_br %v234, ^b24(%v233 : index), ^b19(%v233 : index)
^b24(%v235: index):
%v236 = llvm.load %v171 : !llvm.ptr -> i32
%v237 = arith.constant 1103515245 : i32
%v238 = arith.muli %v236, %v237 : i32
%v239 = arith.constant 12345 : i32
%v240 = arith.addi %v238, %v239 : i32
%v241 = arith.constant 2147483647 : i32
%v242 = arith.constant 0 : i32
%v243 = arith.cmpi eq, %v241, %v242 : i32
scf.if %v243 {
%v244 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v244) : (!llvm.ptr) -> ()
}
%v245 = arith.remsi %v240, %v241 : i32
llvm.store %v245, %v171 : i32, !llvm.ptr
%v246 = llvm.load %v171 : !llvm.ptr -> i32
%v247 = arith.constant 0 : i32
%v248 = arith.cmpi slt, %v246, %v247 : i32
cf.cond_br %v248, ^b25, ^b26
^b25:
%v249 = arith.constant 0 : i32
%v250 = llvm.load %v171 : !llvm.ptr -> i32
%v251 = arith.subi %v249, %v250 : i32
llvm.store %v251, %v171 : i32, !llvm.ptr
cf.br ^b27
^b26:
cf.br ^b27
^b27:
%v252 = llvm.load %v171 : !llvm.ptr -> i32
%v253 = arith.constant 10000 : i32
%v254 = arith.constant 0 : i32
%v255 = arith.cmpi eq, %v253, %v254 : i32
scf.if %v255 {
%v256 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v256) : (!llvm.ptr) -> ()
}
%v257 = arith.remsi %v252, %v253 : i32
%v258 = arith.constant 10000.0 : f64
%v259 = arith.sitofp %v257 : i32 to f64
%v260 = arith.divf %v259, %v258 : f64
%v261 = llvm.load %v169 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v262 = llvm.getelementptr %v169[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v263 = llvm.load %v262 : !llvm.ptr -> !llvm.ptr
%v264 = arith.truncf %v260 : f64 to f32
%v265 = arith.index_cast %v235 : index to i64
%v266 = llvm.getelementptr %v263[%v265] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v264, %v266 : f32, !llvm.ptr
%v267 = arith.addi %v235, %v232 : index
cf.br ^b23(%v267 : index)
^b19(%v268: index):
%v269 = llvm.load %v169 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v270 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v271 = llvm.extractvalue %v269[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v272 = llvm.insertvalue %v271, %v270[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v273 = llvm.extractvalue %v269[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v274 = llvm.insertvalue %v273, %v272[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v275 = llvm.extractvalue %v269[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v276 = llvm.insertvalue %v275, %v274[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v277 = llvm.extractvalue %v269[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v278 = llvm.insertvalue %v277, %v276[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v279 = llvm.extractvalue %v269[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v280 = llvm.insertvalue %v279, %v278[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v281 = llvm.extractvalue %v269[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v282 = llvm.insertvalue %v281, %v280[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v282, %v173 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v283 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v283 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_randn(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v284 = llvm.mlir.constant(1 : i64) : i64
%v285 = llvm.alloca %v284 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v286 = llvm.mlir.constant(1 : i64) : i64
%v287 = llvm.alloca %v286 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v288 = llvm.mlir.constant(1 : i64) : i64
%v289 = llvm.alloca %v288 x i32 : (i64) -> !llvm.ptr
%v290 = llvm.mlir.constant(1 : i64) : i64
%v291 = llvm.alloca %v290 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v292 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v293 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v294 = llvm.extractvalue %v292[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v295 = llvm.insertvalue %v294, %v293[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v296 = llvm.extractvalue %v292[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v297 = llvm.insertvalue %v296, %v295[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v298 = llvm.extractvalue %v292[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v299 = llvm.insertvalue %v298, %v297[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v300 = llvm.extractvalue %v292[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v301 = llvm.insertvalue %v300, %v299[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v302 = llvm.extractvalue %v292[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v303 = llvm.insertvalue %v302, %v301[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v304 = llvm.extractvalue %v292[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v305 = llvm.insertvalue %v304, %v303[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v305, %v285 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v306 = llvm.load %v285 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v306, %v287 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %arg4, %v289 : i32, !llvm.ptr
%v307 = arith.constant 0 : i32
%v308 = llvm.load %v287 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v309 = llvm.getelementptr %v287[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v310 = llvm.load %v309 : !llvm.ptr -> i32
%v311 = arith.index_cast %v307 : i32 to index
%v312 = arith.index_cast %v310 : i32 to index
%v313 = arith.cmpi sle, %v311, %v312 : index
cf.cond_br %v313, ^b28, ^b29
^b28:
%v314 = arith.constant 1 : index
cf.br ^b30(%v311 : index)
^b30(%v315: index):
%v316 = arith.cmpi slt, %v315, %v312 : index
cf.cond_br %v316, ^b31(%v315 : index), ^b32(%v315 : index)
^b31(%v317: index):
%v318 = llvm.load %v289 : !llvm.ptr -> i32
%v319 = arith.constant 1103515245 : i32
%v320 = arith.muli %v318, %v319 : i32
%v321 = arith.constant 12345 : i32
%v322 = arith.addi %v320, %v321 : i32
%v323 = arith.constant 2147483647 : i32
%v324 = arith.constant 0 : i32
%v325 = arith.cmpi eq, %v323, %v324 : i32
scf.if %v325 {
%v326 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v326) : (!llvm.ptr) -> ()
}
%v327 = arith.remsi %v322, %v323 : i32
llvm.store %v327, %v289 : i32, !llvm.ptr
%v328 = llvm.load %v289 : !llvm.ptr -> i32
%v329 = arith.constant 0 : i32
%v330 = arith.cmpi slt, %v328, %v329 : i32
cf.cond_br %v330, ^b33, ^b34
^b33:
%v331 = arith.constant 0 : i32
%v332 = llvm.load %v289 : !llvm.ptr -> i32
%v333 = arith.subi %v331, %v332 : i32
llvm.store %v333, %v289 : i32, !llvm.ptr
cf.br ^b35
^b34:
cf.br ^b35
^b35:
%v334 = llvm.load %v289 : !llvm.ptr -> i32
%v335 = arith.constant 10000 : i32
%v336 = arith.constant 0 : i32
%v337 = arith.cmpi eq, %v335, %v336 : i32
scf.if %v337 {
%v338 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v338) : (!llvm.ptr) -> ()
}
%v339 = arith.remsi %v334, %v335 : i32
%v340 = arith.constant 1 : i32
%v341 = arith.addi %v339, %v340 : i32
%v342 = arith.constant 10001.0 : f64
%v343 = arith.sitofp %v341 : i32 to f64
%v344 = arith.divf %v343, %v342 : f64
%v345 = llvm.load %v289 : !llvm.ptr -> i32
%v346 = arith.constant 1103515245 : i32
%v347 = arith.muli %v345, %v346 : i32
%v348 = arith.constant 12345 : i32
%v349 = arith.addi %v347, %v348 : i32
%v350 = arith.constant 2147483647 : i32
%v351 = arith.constant 0 : i32
%v352 = arith.cmpi eq, %v350, %v351 : i32
scf.if %v352 {
%v353 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v353) : (!llvm.ptr) -> ()
}
%v354 = arith.remsi %v349, %v350 : i32
llvm.store %v354, %v289 : i32, !llvm.ptr
%v355 = llvm.load %v289 : !llvm.ptr -> i32
%v356 = arith.constant 0 : i32
%v357 = arith.cmpi slt, %v355, %v356 : i32
cf.cond_br %v357, ^b36, ^b37
^b36:
%v358 = arith.constant 0 : i32
%v359 = llvm.load %v289 : !llvm.ptr -> i32
%v360 = arith.subi %v358, %v359 : i32
llvm.store %v360, %v289 : i32, !llvm.ptr
cf.br ^b38
^b37:
cf.br ^b38
^b38:
%v361 = llvm.load %v289 : !llvm.ptr -> i32
%v362 = arith.constant 10000 : i32
%v363 = arith.constant 0 : i32
%v364 = arith.cmpi eq, %v362, %v363 : i32
scf.if %v364 {
%v365 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v365) : (!llvm.ptr) -> ()
}
%v366 = arith.remsi %v361, %v362 : i32
%v367 = arith.constant 10000.0 : f64
%v368 = arith.sitofp %v366 : i32 to f64
%v369 = arith.divf %v368, %v367 : f64
%v370 = arith.constant 0.0 : f64
%v371 = arith.constant 2.0 : f64
%v372 = func.call @log(%v344) : (f64) -> f64
%v373 = arith.negf %v371 : f64
%v374 = llvm.intr.fmuladd(%v373, %v372, %v370) : (f64, f64, f64) -> f64
%v375 = func.call @sqrt(%v374) : (f64) -> f64
%v376 = arith.constant 0.5 : f64
%v377 = arith.mulf %v375, %v376 : f64
%v378 = llvm.load %v287 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v379 = llvm.getelementptr %v287[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v380 = llvm.load %v379 : !llvm.ptr -> !llvm.ptr
%v381 = arith.truncf %v377 : f64 to f32
%v382 = arith.index_cast %v317 : index to i64
%v383 = llvm.getelementptr %v380[%v382] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v381, %v383 : f32, !llvm.ptr
%v384 = arith.addi %v317, %v314 : index
cf.br ^b30(%v384 : index)
^b29:
%v385 = arith.constant -1 : index
cf.br ^b39(%v311 : index)
^b39(%v386: index):
%v387 = arith.cmpi sgt, %v386, %v312 : index
cf.cond_br %v387, ^b40(%v386 : index), ^b32(%v386 : index)
^b40(%v388: index):
%v389 = llvm.load %v289 : !llvm.ptr -> i32
%v390 = arith.constant 1103515245 : i32
%v391 = arith.muli %v389, %v390 : i32
%v392 = arith.constant 12345 : i32
%v393 = arith.addi %v391, %v392 : i32
%v394 = arith.constant 2147483647 : i32
%v395 = arith.constant 0 : i32
%v396 = arith.cmpi eq, %v394, %v395 : i32
scf.if %v396 {
%v397 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v397) : (!llvm.ptr) -> ()
}
%v398 = arith.remsi %v393, %v394 : i32
llvm.store %v398, %v289 : i32, !llvm.ptr
%v399 = llvm.load %v289 : !llvm.ptr -> i32
%v400 = arith.constant 0 : i32
%v401 = arith.cmpi slt, %v399, %v400 : i32
cf.cond_br %v401, ^b41, ^b42
^b41:
%v402 = arith.constant 0 : i32
%v403 = llvm.load %v289 : !llvm.ptr -> i32
%v404 = arith.subi %v402, %v403 : i32
llvm.store %v404, %v289 : i32, !llvm.ptr
cf.br ^b43
^b42:
cf.br ^b43
^b43:
%v405 = llvm.load %v289 : !llvm.ptr -> i32
%v406 = arith.constant 10000 : i32
%v407 = arith.constant 0 : i32
%v408 = arith.cmpi eq, %v406, %v407 : i32
scf.if %v408 {
%v409 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v409) : (!llvm.ptr) -> ()
}
%v410 = arith.remsi %v405, %v406 : i32
%v411 = arith.constant 1 : i32
%v412 = arith.addi %v410, %v411 : i32
%v413 = arith.constant 10001.0 : f64
%v414 = arith.sitofp %v412 : i32 to f64
%v415 = arith.divf %v414, %v413 : f64
%v416 = llvm.load %v289 : !llvm.ptr -> i32
%v417 = arith.constant 1103515245 : i32
%v418 = arith.muli %v416, %v417 : i32
%v419 = arith.constant 12345 : i32
%v420 = arith.addi %v418, %v419 : i32
%v421 = arith.constant 2147483647 : i32
%v422 = arith.constant 0 : i32
%v423 = arith.cmpi eq, %v421, %v422 : i32
scf.if %v423 {
%v424 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v424) : (!llvm.ptr) -> ()
}
%v425 = arith.remsi %v420, %v421 : i32
llvm.store %v425, %v289 : i32, !llvm.ptr
%v426 = llvm.load %v289 : !llvm.ptr -> i32
%v427 = arith.constant 0 : i32
%v428 = arith.cmpi slt, %v426, %v427 : i32
cf.cond_br %v428, ^b44, ^b45
^b44:
%v429 = arith.constant 0 : i32
%v430 = llvm.load %v289 : !llvm.ptr -> i32
%v431 = arith.subi %v429, %v430 : i32
llvm.store %v431, %v289 : i32, !llvm.ptr
cf.br ^b46
^b45:
cf.br ^b46
^b46:
%v432 = llvm.load %v289 : !llvm.ptr -> i32
%v433 = arith.constant 10000 : i32
%v434 = arith.constant 0 : i32
%v435 = arith.cmpi eq, %v433, %v434 : i32
scf.if %v435 {
%v436 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v436) : (!llvm.ptr) -> ()
}
%v437 = arith.remsi %v432, %v433 : i32
%v438 = arith.constant 10000.0 : f64
%v439 = arith.sitofp %v437 : i32 to f64
%v440 = arith.divf %v439, %v438 : f64
%v441 = arith.constant 0.0 : f64
%v442 = arith.constant 2.0 : f64
%v443 = func.call @log(%v415) : (f64) -> f64
%v444 = arith.negf %v442 : f64
%v445 = llvm.intr.fmuladd(%v444, %v443, %v441) : (f64, f64, f64) -> f64
%v446 = func.call @sqrt(%v445) : (f64) -> f64
%v447 = arith.constant 0.5 : f64
%v448 = arith.mulf %v446, %v447 : f64
%v449 = llvm.load %v287 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v450 = llvm.getelementptr %v287[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v451 = llvm.load %v450 : !llvm.ptr -> !llvm.ptr
%v452 = arith.truncf %v448 : f64 to f32
%v453 = arith.index_cast %v388 : index to i64
%v454 = llvm.getelementptr %v451[%v453] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v452, %v454 : f32, !llvm.ptr
%v455 = arith.addi %v388, %v385 : index
cf.br ^b39(%v455 : index)
^b32(%v456: index):
%v457 = llvm.load %v287 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v458 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v459 = llvm.extractvalue %v457[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v460 = llvm.insertvalue %v459, %v458[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v461 = llvm.extractvalue %v457[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v462 = llvm.insertvalue %v461, %v460[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v463 = llvm.extractvalue %v457[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v464 = llvm.insertvalue %v463, %v462[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v465 = llvm.extractvalue %v457[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v466 = llvm.insertvalue %v465, %v464[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v467 = llvm.extractvalue %v457[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v468 = llvm.insertvalue %v467, %v466[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v469 = llvm.extractvalue %v457[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v470 = llvm.insertvalue %v469, %v468[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v470, %v291 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v471 = llvm.load %v291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v471 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_free(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> () {
%v472 = llvm.mlir.constant(1 : i64) : i64
%v473 = llvm.alloca %v472 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v474 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v475 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v476 = llvm.insertvalue %v475, %v474[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v477 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v478 = llvm.insertvalue %v477, %v476[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v479 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v480 = llvm.insertvalue %v479, %v478[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v481 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v482 = llvm.insertvalue %v481, %v480[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v483 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v484 = llvm.insertvalue %v483, %v482[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v485 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v486 = llvm.insertvalue %v485, %v484[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v486, %v473 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v487 = llvm.load %v473 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v488 = llvm.getelementptr %v473[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v489 = llvm.load %v488 : !llvm.ptr -> !llvm.ptr
func.call @flow_mem_free(%v489) : (!llvm.ptr) -> ()
func.return
}
func.func @tensor_idx(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> i32 {
%v490 = llvm.mlir.constant(1 : i64) : i64
%v491 = llvm.alloca %v490 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v492 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v493 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v494 = llvm.insertvalue %v493, %v492[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v495 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v496 = llvm.insertvalue %v495, %v494[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v497 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v498 = llvm.insertvalue %v497, %v496[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v499 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v500 = llvm.insertvalue %v499, %v498[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v501 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v502 = llvm.insertvalue %v501, %v500[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v503 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v504 = llvm.insertvalue %v503, %v502[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v504, %v491 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v505 = llvm.load %v491 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v506 = llvm.getelementptr %v491[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v507 = llvm.load %v506 : !llvm.ptr -> i32
%v508 = arith.muli %arg1, %v507 : i32
%v509 = arith.addi %v508, %arg2 : i32
%v510 = llvm.load %v491 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v511 = llvm.getelementptr %v491[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v512 = llvm.load %v511 : !llvm.ptr -> i32
%v513 = arith.muli %v509, %v512 : i32
%v514 = arith.addi %v513, %arg3 : i32
%v515 = llvm.load %v491 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v516 = llvm.getelementptr %v491[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v517 = llvm.load %v516 : !llvm.ptr -> i32
%v518 = arith.muli %v514, %v517 : i32
%v519 = arith.addi %v518, %arg4 : i32
func.return %v519 : i32
}
func.func @tensor_get(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> f32 {
%v520 = llvm.mlir.constant(1 : i64) : i64
%v521 = llvm.alloca %v520 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v522 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v523 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v524 = llvm.insertvalue %v523, %v522[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v525 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v526 = llvm.insertvalue %v525, %v524[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v527 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v528 = llvm.insertvalue %v527, %v526[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v529 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v530 = llvm.insertvalue %v529, %v528[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v531 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v532 = llvm.insertvalue %v531, %v530[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v533 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v534 = llvm.insertvalue %v533, %v532[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v534, %v521 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v535 = llvm.load %v521 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v536 = llvm.getelementptr %v521[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v537 = llvm.load %v536 : !llvm.ptr -> !llvm.ptr
%v538 = llvm.load %v521 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v539 = func.call @tensor_idx(%v538, %arg1, %arg2, %arg3, %arg4) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v540 = arith.extsi %v539 : i32 to i64
%v541 = llvm.getelementptr %v537[%v540] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v542 = llvm.load %v541 : !llvm.ptr -> f32
func.return %v542 : f32
}
func.func @tensor_set(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32, %arg5: f32) -> () {
%v543 = llvm.mlir.constant(1 : i64) : i64
%v544 = llvm.alloca %v543 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v545 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v546 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v547 = llvm.insertvalue %v546, %v545[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v548 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v549 = llvm.insertvalue %v548, %v547[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v550 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v551 = llvm.insertvalue %v550, %v549[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v552 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v553 = llvm.insertvalue %v552, %v551[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v554 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v555 = llvm.insertvalue %v554, %v553[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v556 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v557 = llvm.insertvalue %v556, %v555[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v557, %v544 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v558 = llvm.load %v544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v559 = llvm.getelementptr %v544[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v560 = llvm.load %v559 : !llvm.ptr -> !llvm.ptr
%v561 = llvm.load %v544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v562 = func.call @tensor_idx(%v561, %arg1, %arg2, %arg3, %arg4) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v563 = arith.extsi %v562 : i32 to i64
%v564 = llvm.getelementptr %v560[%v563] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg5, %v564 : f32, !llvm.ptr
func.return
}
func.func @tensor_get2(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32) -> f32 {
%v565 = llvm.mlir.constant(1 : i64) : i64
%v566 = llvm.alloca %v565 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v567 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v568 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v569 = llvm.insertvalue %v568, %v567[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v570 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v571 = llvm.insertvalue %v570, %v569[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v572 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v573 = llvm.insertvalue %v572, %v571[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v574 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v575 = llvm.insertvalue %v574, %v573[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v576 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v577 = llvm.insertvalue %v576, %v575[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v578 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v579 = llvm.insertvalue %v578, %v577[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v579, %v566 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v580 = llvm.load %v566 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v581 = llvm.getelementptr %v566[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v582 = llvm.load %v581 : !llvm.ptr -> !llvm.ptr
%v583 = llvm.load %v566 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v584 = llvm.getelementptr %v566[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v585 = llvm.load %v584 : !llvm.ptr -> i32
%v586 = arith.muli %arg1, %v585 : i32
%v587 = arith.addi %v586, %arg2 : i32
%v588 = arith.extsi %v587 : i32 to i64
%v589 = llvm.getelementptr %v582[%v588] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v590 = llvm.load %v589 : !llvm.ptr -> f32
func.return %v590 : f32
}
func.func @tensor_set2(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: f32) -> () {
%v591 = llvm.mlir.constant(1 : i64) : i64
%v592 = llvm.alloca %v591 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v593 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v594 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v595 = llvm.insertvalue %v594, %v593[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v596 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v597 = llvm.insertvalue %v596, %v595[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v598 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v599 = llvm.insertvalue %v598, %v597[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v600 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v601 = llvm.insertvalue %v600, %v599[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v602 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v603 = llvm.insertvalue %v602, %v601[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v604 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v605 = llvm.insertvalue %v604, %v603[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v605, %v592 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v606 = llvm.load %v592 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v607 = llvm.getelementptr %v592[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v608 = llvm.load %v607 : !llvm.ptr -> !llvm.ptr
%v609 = llvm.load %v592 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v610 = llvm.getelementptr %v592[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v611 = llvm.load %v610 : !llvm.ptr -> i32
%v612 = arith.muli %arg1, %v611 : i32
%v613 = arith.addi %v612, %arg2 : i32
%v614 = arith.extsi %v613 : i32 to i64
%v615 = llvm.getelementptr %v608[%v614] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg3, %v615 : f32, !llvm.ptr
func.return
}
func.func @tensor_get1(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32) -> f32 {
%v616 = llvm.mlir.constant(1 : i64) : i64
%v617 = llvm.alloca %v616 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v618 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v619 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v620 = llvm.insertvalue %v619, %v618[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v621 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v622 = llvm.insertvalue %v621, %v620[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v623 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v624 = llvm.insertvalue %v623, %v622[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v625 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v626 = llvm.insertvalue %v625, %v624[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v627 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v628 = llvm.insertvalue %v627, %v626[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v629 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v630 = llvm.insertvalue %v629, %v628[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v630, %v617 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v631 = llvm.load %v617 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v632 = llvm.getelementptr %v617[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v633 = llvm.load %v632 : !llvm.ptr -> !llvm.ptr
%v634 = arith.extsi %arg1 : i32 to i64
%v635 = llvm.getelementptr %v633[%v634] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v636 = llvm.load %v635 : !llvm.ptr -> f32
func.return %v636 : f32
}
func.func @tensor_set1(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: f32) -> () {
%v637 = llvm.mlir.constant(1 : i64) : i64
%v638 = llvm.alloca %v637 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v639 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v640 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v641 = llvm.insertvalue %v640, %v639[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v642 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v643 = llvm.insertvalue %v642, %v641[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v644 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v645 = llvm.insertvalue %v644, %v643[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v646 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v647 = llvm.insertvalue %v646, %v645[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v648 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v649 = llvm.insertvalue %v648, %v647[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v650 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v651 = llvm.insertvalue %v650, %v649[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v651, %v638 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v652 = llvm.load %v638 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v653 = llvm.getelementptr %v638[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v654 = llvm.load %v653 : !llvm.ptr -> !llvm.ptr
%v655 = arith.extsi %arg1 : i32 to i64
%v656 = llvm.getelementptr %v654[%v655] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg2, %v656 : f32, !llvm.ptr
func.return
}
func.func @tensor_add(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v657 = llvm.mlir.constant(1 : i64) : i64
%v658 = llvm.alloca %v657 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v659 = llvm.mlir.constant(1 : i64) : i64
%v660 = llvm.alloca %v659 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v661 = llvm.mlir.constant(1 : i64) : i64
%v662 = llvm.alloca %v661 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v663 = llvm.mlir.constant(1 : i64) : i64
%v664 = llvm.alloca %v663 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v665 = llvm.mlir.constant(1 : i64) : i64
%v666 = llvm.alloca %v665 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v667 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v668 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v669 = llvm.insertvalue %v668, %v667[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v670 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v671 = llvm.insertvalue %v670, %v669[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v672 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v673 = llvm.insertvalue %v672, %v671[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v674 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v675 = llvm.insertvalue %v674, %v673[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v676 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v677 = llvm.insertvalue %v676, %v675[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v678 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v679 = llvm.insertvalue %v678, %v677[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v679, %v658 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v680 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v681 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v682 = llvm.insertvalue %v681, %v680[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v683 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v684 = llvm.insertvalue %v683, %v682[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v685 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v686 = llvm.insertvalue %v685, %v684[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v687 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v688 = llvm.insertvalue %v687, %v686[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v689 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v690 = llvm.insertvalue %v689, %v688[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v691 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v692 = llvm.insertvalue %v691, %v690[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v692, %v660 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v693 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v694 = llvm.getelementptr %v658[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v695 = llvm.load %v694 : !llvm.ptr -> i32
%v696 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v697 = llvm.getelementptr %v658[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v698 = llvm.load %v697 : !llvm.ptr -> i32
%v699 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v700 = llvm.getelementptr %v658[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v701 = llvm.load %v700 : !llvm.ptr -> i32
%v702 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v703 = llvm.getelementptr %v658[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v704 = llvm.load %v703 : !llvm.ptr -> i32
%v705 = func.call @tensor_zeros(%v695, %v698, %v701, %v704) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v706 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v707 = llvm.extractvalue %v705[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v708 = llvm.insertvalue %v707, %v706[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v709 = llvm.extractvalue %v705[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v710 = llvm.insertvalue %v709, %v708[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v711 = llvm.extractvalue %v705[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v712 = llvm.insertvalue %v711, %v710[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v713 = llvm.extractvalue %v705[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v714 = llvm.insertvalue %v713, %v712[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v715 = llvm.extractvalue %v705[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v716 = llvm.insertvalue %v715, %v714[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v717 = llvm.extractvalue %v705[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v718 = llvm.insertvalue %v717, %v716[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v718, %v662 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v719 = llvm.load %v662 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v719, %v664 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v720 = arith.constant 0 : i32
%v721 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v722 = llvm.getelementptr %v658[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v723 = llvm.load %v722 : !llvm.ptr -> i32
%v724 = arith.index_cast %v720 : i32 to index
%v725 = arith.index_cast %v723 : i32 to index
%v726 = arith.cmpi sle, %v724, %v725 : index
cf.cond_br %v726, ^b47, ^b48
^b47:
%v727 = arith.constant 1 : index
cf.br ^b49(%v724 : index)
^b49(%v728: index):
%v729 = arith.cmpi slt, %v728, %v725 : index
cf.cond_br %v729, ^b50(%v728 : index), ^b51(%v728 : index)
^b50(%v730: index):
%v731 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v732 = llvm.getelementptr %v658[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v733 = llvm.load %v732 : !llvm.ptr -> !llvm.ptr
%v734 = arith.index_cast %v730 : index to i64
%v735 = llvm.getelementptr %v733[%v734] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v736 = llvm.load %v735 : !llvm.ptr -> f32
%v737 = llvm.load %v660 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v738 = llvm.getelementptr %v660[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v739 = llvm.load %v738 : !llvm.ptr -> !llvm.ptr
%v740 = arith.index_cast %v730 : index to i64
%v741 = llvm.getelementptr %v739[%v740] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v742 = llvm.load %v741 : !llvm.ptr -> f32
%v743 = arith.addf %v736, %v742 : f32
%v744 = llvm.load %v664 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v745 = llvm.getelementptr %v664[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v746 = llvm.load %v745 : !llvm.ptr -> !llvm.ptr
%v747 = arith.index_cast %v730 : index to i64
%v748 = llvm.getelementptr %v746[%v747] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v743, %v748 : f32, !llvm.ptr
%v749 = arith.addi %v730, %v727 : index
cf.br ^b49(%v749 : index)
^b48:
%v750 = arith.constant -1 : index
cf.br ^b52(%v724 : index)
^b52(%v751: index):
%v752 = arith.cmpi sgt, %v751, %v725 : index
cf.cond_br %v752, ^b53(%v751 : index), ^b51(%v751 : index)
^b53(%v753: index):
%v754 = llvm.load %v658 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v755 = llvm.getelementptr %v658[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v756 = llvm.load %v755 : !llvm.ptr -> !llvm.ptr
%v757 = arith.index_cast %v753 : index to i64
%v758 = llvm.getelementptr %v756[%v757] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v759 = llvm.load %v758 : !llvm.ptr -> f32
%v760 = llvm.load %v660 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v761 = llvm.getelementptr %v660[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v762 = llvm.load %v761 : !llvm.ptr -> !llvm.ptr
%v763 = arith.index_cast %v753 : index to i64
%v764 = llvm.getelementptr %v762[%v763] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v765 = llvm.load %v764 : !llvm.ptr -> f32
%v766 = arith.addf %v759, %v765 : f32
%v767 = llvm.load %v664 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v768 = llvm.getelementptr %v664[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v769 = llvm.load %v768 : !llvm.ptr -> !llvm.ptr
%v770 = arith.index_cast %v753 : index to i64
%v771 = llvm.getelementptr %v769[%v770] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v766, %v771 : f32, !llvm.ptr
%v772 = arith.addi %v753, %v750 : index
cf.br ^b52(%v772 : index)
^b51(%v773: index):
%v774 = llvm.load %v664 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v775 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v776 = llvm.extractvalue %v774[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v777 = llvm.insertvalue %v776, %v775[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v778 = llvm.extractvalue %v774[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v779 = llvm.insertvalue %v778, %v777[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v780 = llvm.extractvalue %v774[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v781 = llvm.insertvalue %v780, %v779[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v782 = llvm.extractvalue %v774[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v783 = llvm.insertvalue %v782, %v781[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v784 = llvm.extractvalue %v774[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v785 = llvm.insertvalue %v784, %v783[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v786 = llvm.extractvalue %v774[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v787 = llvm.insertvalue %v786, %v785[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v787, %v666 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v788 = llvm.load %v666 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v788 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sub(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v789 = llvm.mlir.constant(1 : i64) : i64
%v790 = llvm.alloca %v789 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v791 = llvm.mlir.constant(1 : i64) : i64
%v792 = llvm.alloca %v791 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v793 = llvm.mlir.constant(1 : i64) : i64
%v794 = llvm.alloca %v793 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v795 = llvm.mlir.constant(1 : i64) : i64
%v796 = llvm.alloca %v795 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v797 = llvm.mlir.constant(1 : i64) : i64
%v798 = llvm.alloca %v797 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v799 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v800 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v801 = llvm.insertvalue %v800, %v799[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v802 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v803 = llvm.insertvalue %v802, %v801[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v804 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v805 = llvm.insertvalue %v804, %v803[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v806 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v807 = llvm.insertvalue %v806, %v805[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v808 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v809 = llvm.insertvalue %v808, %v807[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v810 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v811 = llvm.insertvalue %v810, %v809[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v811, %v790 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v812 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v813 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v814 = llvm.insertvalue %v813, %v812[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v815 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v816 = llvm.insertvalue %v815, %v814[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v817 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v818 = llvm.insertvalue %v817, %v816[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v819 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v820 = llvm.insertvalue %v819, %v818[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v821 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v822 = llvm.insertvalue %v821, %v820[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v823 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v824 = llvm.insertvalue %v823, %v822[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v824, %v792 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v825 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v826 = llvm.getelementptr %v790[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v827 = llvm.load %v826 : !llvm.ptr -> i32
%v828 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v829 = llvm.getelementptr %v790[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v830 = llvm.load %v829 : !llvm.ptr -> i32
%v831 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v832 = llvm.getelementptr %v790[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v833 = llvm.load %v832 : !llvm.ptr -> i32
%v834 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v835 = llvm.getelementptr %v790[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v836 = llvm.load %v835 : !llvm.ptr -> i32
%v837 = func.call @tensor_zeros(%v827, %v830, %v833, %v836) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v838 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v839 = llvm.extractvalue %v837[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v840 = llvm.insertvalue %v839, %v838[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v841 = llvm.extractvalue %v837[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v842 = llvm.insertvalue %v841, %v840[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v843 = llvm.extractvalue %v837[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v844 = llvm.insertvalue %v843, %v842[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v845 = llvm.extractvalue %v837[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v846 = llvm.insertvalue %v845, %v844[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v847 = llvm.extractvalue %v837[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v848 = llvm.insertvalue %v847, %v846[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v849 = llvm.extractvalue %v837[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v850 = llvm.insertvalue %v849, %v848[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v850, %v794 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v851 = llvm.load %v794 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v851, %v796 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v852 = arith.constant 0 : i32
%v853 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v854 = llvm.getelementptr %v790[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v855 = llvm.load %v854 : !llvm.ptr -> i32
%v856 = arith.index_cast %v852 : i32 to index
%v857 = arith.index_cast %v855 : i32 to index
%v858 = arith.cmpi sle, %v856, %v857 : index
cf.cond_br %v858, ^b54, ^b55
^b54:
%v859 = arith.constant 1 : index
cf.br ^b56(%v856 : index)
^b56(%v860: index):
%v861 = arith.cmpi slt, %v860, %v857 : index
cf.cond_br %v861, ^b57(%v860 : index), ^b58(%v860 : index)
^b57(%v862: index):
%v863 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v864 = llvm.getelementptr %v790[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v865 = llvm.load %v864 : !llvm.ptr -> !llvm.ptr
%v866 = arith.index_cast %v862 : index to i64
%v867 = llvm.getelementptr %v865[%v866] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v868 = llvm.load %v867 : !llvm.ptr -> f32
%v869 = llvm.load %v792 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v870 = llvm.getelementptr %v792[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v871 = llvm.load %v870 : !llvm.ptr -> !llvm.ptr
%v872 = arith.index_cast %v862 : index to i64
%v873 = llvm.getelementptr %v871[%v872] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v874 = llvm.load %v873 : !llvm.ptr -> f32
%v875 = arith.subf %v868, %v874 : f32
%v876 = llvm.load %v796 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v877 = llvm.getelementptr %v796[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v878 = llvm.load %v877 : !llvm.ptr -> !llvm.ptr
%v879 = arith.index_cast %v862 : index to i64
%v880 = llvm.getelementptr %v878[%v879] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v875, %v880 : f32, !llvm.ptr
%v881 = arith.addi %v862, %v859 : index
cf.br ^b56(%v881 : index)
^b55:
%v882 = arith.constant -1 : index
cf.br ^b59(%v856 : index)
^b59(%v883: index):
%v884 = arith.cmpi sgt, %v883, %v857 : index
cf.cond_br %v884, ^b60(%v883 : index), ^b58(%v883 : index)
^b60(%v885: index):
%v886 = llvm.load %v790 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v887 = llvm.getelementptr %v790[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v888 = llvm.load %v887 : !llvm.ptr -> !llvm.ptr
%v889 = arith.index_cast %v885 : index to i64
%v890 = llvm.getelementptr %v888[%v889] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v891 = llvm.load %v890 : !llvm.ptr -> f32
%v892 = llvm.load %v792 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v893 = llvm.getelementptr %v792[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v894 = llvm.load %v893 : !llvm.ptr -> !llvm.ptr
%v895 = arith.index_cast %v885 : index to i64
%v896 = llvm.getelementptr %v894[%v895] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v897 = llvm.load %v896 : !llvm.ptr -> f32
%v898 = arith.subf %v891, %v897 : f32
%v899 = llvm.load %v796 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v900 = llvm.getelementptr %v796[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v901 = llvm.load %v900 : !llvm.ptr -> !llvm.ptr
%v902 = arith.index_cast %v885 : index to i64
%v903 = llvm.getelementptr %v901[%v902] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v898, %v903 : f32, !llvm.ptr
%v904 = arith.addi %v885, %v882 : index
cf.br ^b59(%v904 : index)
^b58(%v905: index):
%v906 = llvm.load %v796 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v907 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v908 = llvm.extractvalue %v906[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v909 = llvm.insertvalue %v908, %v907[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v910 = llvm.extractvalue %v906[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v911 = llvm.insertvalue %v910, %v909[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v912 = llvm.extractvalue %v906[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v913 = llvm.insertvalue %v912, %v911[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v914 = llvm.extractvalue %v906[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v915 = llvm.insertvalue %v914, %v913[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v916 = llvm.extractvalue %v906[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v917 = llvm.insertvalue %v916, %v915[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v918 = llvm.extractvalue %v906[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v919 = llvm.insertvalue %v918, %v917[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v919, %v798 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v920 = llvm.load %v798 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v920 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v921 = llvm.mlir.constant(1 : i64) : i64
%v922 = llvm.alloca %v921 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v923 = llvm.mlir.constant(1 : i64) : i64
%v924 = llvm.alloca %v923 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v925 = llvm.mlir.constant(1 : i64) : i64
%v926 = llvm.alloca %v925 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v927 = llvm.mlir.constant(1 : i64) : i64
%v928 = llvm.alloca %v927 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v929 = llvm.mlir.constant(1 : i64) : i64
%v930 = llvm.alloca %v929 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v931 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v932 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v933 = llvm.insertvalue %v932, %v931[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v934 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v935 = llvm.insertvalue %v934, %v933[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v936 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v937 = llvm.insertvalue %v936, %v935[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v938 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v939 = llvm.insertvalue %v938, %v937[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v940 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v941 = llvm.insertvalue %v940, %v939[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v942 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v943 = llvm.insertvalue %v942, %v941[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v943, %v922 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v944 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v945 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v946 = llvm.insertvalue %v945, %v944[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v947 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v948 = llvm.insertvalue %v947, %v946[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v949 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v950 = llvm.insertvalue %v949, %v948[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v951 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v952 = llvm.insertvalue %v951, %v950[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v953 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v954 = llvm.insertvalue %v953, %v952[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v955 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v956 = llvm.insertvalue %v955, %v954[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v956, %v924 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v957 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v958 = llvm.getelementptr %v922[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v959 = llvm.load %v958 : !llvm.ptr -> i32
%v960 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v961 = llvm.getelementptr %v922[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v962 = llvm.load %v961 : !llvm.ptr -> i32
%v963 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v964 = llvm.getelementptr %v922[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v965 = llvm.load %v964 : !llvm.ptr -> i32
%v966 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v967 = llvm.getelementptr %v922[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v968 = llvm.load %v967 : !llvm.ptr -> i32
%v969 = func.call @tensor_zeros(%v959, %v962, %v965, %v968) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v970 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v971 = llvm.extractvalue %v969[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v972 = llvm.insertvalue %v971, %v970[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v973 = llvm.extractvalue %v969[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v974 = llvm.insertvalue %v973, %v972[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v975 = llvm.extractvalue %v969[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v976 = llvm.insertvalue %v975, %v974[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v977 = llvm.extractvalue %v969[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v978 = llvm.insertvalue %v977, %v976[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v979 = llvm.extractvalue %v969[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v980 = llvm.insertvalue %v979, %v978[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v981 = llvm.extractvalue %v969[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v982 = llvm.insertvalue %v981, %v980[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v982, %v926 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v983 = llvm.load %v926 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v983, %v928 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v984 = arith.constant 0 : i32
%v985 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v986 = llvm.getelementptr %v922[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v987 = llvm.load %v986 : !llvm.ptr -> i32
%v988 = arith.index_cast %v984 : i32 to index
%v989 = arith.index_cast %v987 : i32 to index
%v990 = arith.cmpi sle, %v988, %v989 : index
cf.cond_br %v990, ^b61, ^b62
^b61:
%v991 = arith.constant 1 : index
cf.br ^b63(%v988 : index)
^b63(%v992: index):
%v993 = arith.cmpi slt, %v992, %v989 : index
cf.cond_br %v993, ^b64(%v992 : index), ^b65(%v992 : index)
^b64(%v994: index):
%v995 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v996 = llvm.getelementptr %v922[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v997 = llvm.load %v996 : !llvm.ptr -> !llvm.ptr
%v998 = arith.index_cast %v994 : index to i64
%v999 = llvm.getelementptr %v997[%v998] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1000 = llvm.load %v999 : !llvm.ptr -> f32
%v1001 = llvm.load %v924 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1002 = llvm.getelementptr %v924[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1003 = llvm.load %v1002 : !llvm.ptr -> !llvm.ptr
%v1004 = arith.index_cast %v994 : index to i64
%v1005 = llvm.getelementptr %v1003[%v1004] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1006 = llvm.load %v1005 : !llvm.ptr -> f32
%v1007 = arith.mulf %v1000, %v1006 : f32
%v1008 = llvm.load %v928 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1009 = llvm.getelementptr %v928[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1010 = llvm.load %v1009 : !llvm.ptr -> !llvm.ptr
%v1011 = arith.index_cast %v994 : index to i64
%v1012 = llvm.getelementptr %v1010[%v1011] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1007, %v1012 : f32, !llvm.ptr
%v1013 = arith.addi %v994, %v991 : index
cf.br ^b63(%v1013 : index)
^b62:
%v1014 = arith.constant -1 : index
cf.br ^b66(%v988 : index)
^b66(%v1015: index):
%v1016 = arith.cmpi sgt, %v1015, %v989 : index
cf.cond_br %v1016, ^b67(%v1015 : index), ^b65(%v1015 : index)
^b67(%v1017: index):
%v1018 = llvm.load %v922 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1019 = llvm.getelementptr %v922[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1020 = llvm.load %v1019 : !llvm.ptr -> !llvm.ptr
%v1021 = arith.index_cast %v1017 : index to i64
%v1022 = llvm.getelementptr %v1020[%v1021] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1023 = llvm.load %v1022 : !llvm.ptr -> f32
%v1024 = llvm.load %v924 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1025 = llvm.getelementptr %v924[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1026 = llvm.load %v1025 : !llvm.ptr -> !llvm.ptr
%v1027 = arith.index_cast %v1017 : index to i64
%v1028 = llvm.getelementptr %v1026[%v1027] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1029 = llvm.load %v1028 : !llvm.ptr -> f32
%v1030 = arith.mulf %v1023, %v1029 : f32
%v1031 = llvm.load %v928 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1032 = llvm.getelementptr %v928[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1033 = llvm.load %v1032 : !llvm.ptr -> !llvm.ptr
%v1034 = arith.index_cast %v1017 : index to i64
%v1035 = llvm.getelementptr %v1033[%v1034] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1030, %v1035 : f32, !llvm.ptr
%v1036 = arith.addi %v1017, %v1014 : index
cf.br ^b66(%v1036 : index)
^b65(%v1037: index):
%v1038 = llvm.load %v928 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1039 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1040 = llvm.extractvalue %v1038[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1041 = llvm.insertvalue %v1040, %v1039[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1042 = llvm.extractvalue %v1038[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1043 = llvm.insertvalue %v1042, %v1041[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1044 = llvm.extractvalue %v1038[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1045 = llvm.insertvalue %v1044, %v1043[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1046 = llvm.extractvalue %v1038[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1047 = llvm.insertvalue %v1046, %v1045[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1048 = llvm.extractvalue %v1038[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1049 = llvm.insertvalue %v1048, %v1047[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1050 = llvm.extractvalue %v1038[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1051 = llvm.insertvalue %v1050, %v1049[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1051, %v930 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1052 = llvm.load %v930 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1052 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_div(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1053 = llvm.mlir.constant(1 : i64) : i64
%v1054 = llvm.alloca %v1053 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1055 = llvm.mlir.constant(1 : i64) : i64
%v1056 = llvm.alloca %v1055 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1057 = llvm.mlir.constant(1 : i64) : i64
%v1058 = llvm.alloca %v1057 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1059 = llvm.mlir.constant(1 : i64) : i64
%v1060 = llvm.alloca %v1059 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1061 = llvm.mlir.constant(1 : i64) : i64
%v1062 = llvm.alloca %v1061 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1063 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1064 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1065 = llvm.insertvalue %v1064, %v1063[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1066 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1067 = llvm.insertvalue %v1066, %v1065[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1068 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1069 = llvm.insertvalue %v1068, %v1067[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1070 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1071 = llvm.insertvalue %v1070, %v1069[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1072 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1073 = llvm.insertvalue %v1072, %v1071[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1074 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1075 = llvm.insertvalue %v1074, %v1073[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1075, %v1054 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1076 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1077 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1078 = llvm.insertvalue %v1077, %v1076[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1079 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1080 = llvm.insertvalue %v1079, %v1078[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1081 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1082 = llvm.insertvalue %v1081, %v1080[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1083 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1084 = llvm.insertvalue %v1083, %v1082[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1085 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1086 = llvm.insertvalue %v1085, %v1084[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1087 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1088 = llvm.insertvalue %v1087, %v1086[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1088, %v1056 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1089 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1090 = llvm.getelementptr %v1054[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1091 = llvm.load %v1090 : !llvm.ptr -> i32
%v1092 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1093 = llvm.getelementptr %v1054[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1094 = llvm.load %v1093 : !llvm.ptr -> i32
%v1095 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1096 = llvm.getelementptr %v1054[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1097 = llvm.load %v1096 : !llvm.ptr -> i32
%v1098 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1099 = llvm.getelementptr %v1054[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1100 = llvm.load %v1099 : !llvm.ptr -> i32
%v1101 = func.call @tensor_zeros(%v1091, %v1094, %v1097, %v1100) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1102 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1103 = llvm.extractvalue %v1101[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1104 = llvm.insertvalue %v1103, %v1102[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1105 = llvm.extractvalue %v1101[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1106 = llvm.insertvalue %v1105, %v1104[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1107 = llvm.extractvalue %v1101[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1108 = llvm.insertvalue %v1107, %v1106[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1109 = llvm.extractvalue %v1101[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1110 = llvm.insertvalue %v1109, %v1108[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1111 = llvm.extractvalue %v1101[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1112 = llvm.insertvalue %v1111, %v1110[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1113 = llvm.extractvalue %v1101[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1114 = llvm.insertvalue %v1113, %v1112[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1114, %v1058 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1115 = llvm.load %v1058 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1115, %v1060 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1116 = arith.constant 0 : i32
%v1117 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1118 = llvm.getelementptr %v1054[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1119 = llvm.load %v1118 : !llvm.ptr -> i32
%v1120 = arith.index_cast %v1116 : i32 to index
%v1121 = arith.index_cast %v1119 : i32 to index
%v1122 = arith.cmpi sle, %v1120, %v1121 : index
cf.cond_br %v1122, ^b68, ^b69
^b68:
%v1123 = arith.constant 1 : index
cf.br ^b70(%v1120 : index)
^b70(%v1124: index):
%v1125 = arith.cmpi slt, %v1124, %v1121 : index
cf.cond_br %v1125, ^b71(%v1124 : index), ^b72(%v1124 : index)
^b71(%v1126: index):
%v1127 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1128 = llvm.getelementptr %v1054[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1129 = llvm.load %v1128 : !llvm.ptr -> !llvm.ptr
%v1130 = arith.index_cast %v1126 : index to i64
%v1131 = llvm.getelementptr %v1129[%v1130] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1132 = llvm.load %v1131 : !llvm.ptr -> f32
%v1133 = llvm.load %v1056 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1134 = llvm.getelementptr %v1056[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1135 = llvm.load %v1134 : !llvm.ptr -> !llvm.ptr
%v1136 = arith.index_cast %v1126 : index to i64
%v1137 = llvm.getelementptr %v1135[%v1136] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1138 = llvm.load %v1137 : !llvm.ptr -> f32
%v1139 = arith.divf %v1132, %v1138 : f32
%v1140 = llvm.load %v1060 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1141 = llvm.getelementptr %v1060[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1142 = llvm.load %v1141 : !llvm.ptr -> !llvm.ptr
%v1143 = arith.index_cast %v1126 : index to i64
%v1144 = llvm.getelementptr %v1142[%v1143] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1139, %v1144 : f32, !llvm.ptr
%v1145 = arith.addi %v1126, %v1123 : index
cf.br ^b70(%v1145 : index)
^b69:
%v1146 = arith.constant -1 : index
cf.br ^b73(%v1120 : index)
^b73(%v1147: index):
%v1148 = arith.cmpi sgt, %v1147, %v1121 : index
cf.cond_br %v1148, ^b74(%v1147 : index), ^b72(%v1147 : index)
^b74(%v1149: index):
%v1150 = llvm.load %v1054 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1151 = llvm.getelementptr %v1054[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1152 = llvm.load %v1151 : !llvm.ptr -> !llvm.ptr
%v1153 = arith.index_cast %v1149 : index to i64
%v1154 = llvm.getelementptr %v1152[%v1153] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1155 = llvm.load %v1154 : !llvm.ptr -> f32
%v1156 = llvm.load %v1056 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1157 = llvm.getelementptr %v1056[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1158 = llvm.load %v1157 : !llvm.ptr -> !llvm.ptr
%v1159 = arith.index_cast %v1149 : index to i64
%v1160 = llvm.getelementptr %v1158[%v1159] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1161 = llvm.load %v1160 : !llvm.ptr -> f32
%v1162 = arith.divf %v1155, %v1161 : f32
%v1163 = llvm.load %v1060 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1164 = llvm.getelementptr %v1060[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1165 = llvm.load %v1164 : !llvm.ptr -> !llvm.ptr
%v1166 = arith.index_cast %v1149 : index to i64
%v1167 = llvm.getelementptr %v1165[%v1166] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1162, %v1167 : f32, !llvm.ptr
%v1168 = arith.addi %v1149, %v1146 : index
cf.br ^b73(%v1168 : index)
^b72(%v1169: index):
%v1170 = llvm.load %v1060 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1171 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1172 = llvm.extractvalue %v1170[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1173 = llvm.insertvalue %v1172, %v1171[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1174 = llvm.extractvalue %v1170[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1175 = llvm.insertvalue %v1174, %v1173[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1176 = llvm.extractvalue %v1170[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1177 = llvm.insertvalue %v1176, %v1175[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1178 = llvm.extractvalue %v1170[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1179 = llvm.insertvalue %v1178, %v1177[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1180 = llvm.extractvalue %v1170[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1181 = llvm.insertvalue %v1180, %v1179[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1182 = llvm.extractvalue %v1170[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1183 = llvm.insertvalue %v1182, %v1181[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1183, %v1062 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1184 = llvm.load %v1062 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1184 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_scale(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1185 = llvm.mlir.constant(1 : i64) : i64
%v1186 = llvm.alloca %v1185 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1187 = llvm.mlir.constant(1 : i64) : i64
%v1188 = llvm.alloca %v1187 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1189 = llvm.mlir.constant(1 : i64) : i64
%v1190 = llvm.alloca %v1189 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1191 = llvm.mlir.constant(1 : i64) : i64
%v1192 = llvm.alloca %v1191 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1193 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1194 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1195 = llvm.insertvalue %v1194, %v1193[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1196 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1197 = llvm.insertvalue %v1196, %v1195[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1198 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1199 = llvm.insertvalue %v1198, %v1197[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1200 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1201 = llvm.insertvalue %v1200, %v1199[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1202 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1203 = llvm.insertvalue %v1202, %v1201[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1204 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1205 = llvm.insertvalue %v1204, %v1203[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1205, %v1186 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1206 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1207 = llvm.getelementptr %v1186[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1208 = llvm.load %v1207 : !llvm.ptr -> i32
%v1209 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1210 = llvm.getelementptr %v1186[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1211 = llvm.load %v1210 : !llvm.ptr -> i32
%v1212 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1213 = llvm.getelementptr %v1186[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1214 = llvm.load %v1213 : !llvm.ptr -> i32
%v1215 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1216 = llvm.getelementptr %v1186[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1217 = llvm.load %v1216 : !llvm.ptr -> i32
%v1218 = func.call @tensor_zeros(%v1208, %v1211, %v1214, %v1217) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1219 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1220 = llvm.extractvalue %v1218[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1221 = llvm.insertvalue %v1220, %v1219[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1222 = llvm.extractvalue %v1218[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1223 = llvm.insertvalue %v1222, %v1221[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1224 = llvm.extractvalue %v1218[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1225 = llvm.insertvalue %v1224, %v1223[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1226 = llvm.extractvalue %v1218[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1227 = llvm.insertvalue %v1226, %v1225[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1228 = llvm.extractvalue %v1218[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1229 = llvm.insertvalue %v1228, %v1227[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1230 = llvm.extractvalue %v1218[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1231 = llvm.insertvalue %v1230, %v1229[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1231, %v1188 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1232 = llvm.load %v1188 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1232, %v1190 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1233 = arith.constant 0 : i32
%v1234 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1235 = llvm.getelementptr %v1186[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1236 = llvm.load %v1235 : !llvm.ptr -> i32
%v1237 = arith.index_cast %v1233 : i32 to index
%v1238 = arith.index_cast %v1236 : i32 to index
%v1239 = arith.cmpi sle, %v1237, %v1238 : index
cf.cond_br %v1239, ^b75, ^b76
^b75:
%v1240 = arith.constant 1 : index
cf.br ^b77(%v1237 : index)
^b77(%v1241: index):
%v1242 = arith.cmpi slt, %v1241, %v1238 : index
cf.cond_br %v1242, ^b78(%v1241 : index), ^b79(%v1241 : index)
^b78(%v1243: index):
%v1244 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1245 = llvm.getelementptr %v1186[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1246 = llvm.load %v1245 : !llvm.ptr -> !llvm.ptr
%v1247 = arith.index_cast %v1243 : index to i64
%v1248 = llvm.getelementptr %v1246[%v1247] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1249 = llvm.load %v1248 : !llvm.ptr -> f32
%v1250 = arith.mulf %v1249, %arg1 : f32
%v1251 = llvm.load %v1190 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1252 = llvm.getelementptr %v1190[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1253 = llvm.load %v1252 : !llvm.ptr -> !llvm.ptr
%v1254 = arith.index_cast %v1243 : index to i64
%v1255 = llvm.getelementptr %v1253[%v1254] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1250, %v1255 : f32, !llvm.ptr
%v1256 = arith.addi %v1243, %v1240 : index
cf.br ^b77(%v1256 : index)
^b76:
%v1257 = arith.constant -1 : index
cf.br ^b80(%v1237 : index)
^b80(%v1258: index):
%v1259 = arith.cmpi sgt, %v1258, %v1238 : index
cf.cond_br %v1259, ^b81(%v1258 : index), ^b79(%v1258 : index)
^b81(%v1260: index):
%v1261 = llvm.load %v1186 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1262 = llvm.getelementptr %v1186[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1263 = llvm.load %v1262 : !llvm.ptr -> !llvm.ptr
%v1264 = arith.index_cast %v1260 : index to i64
%v1265 = llvm.getelementptr %v1263[%v1264] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1266 = llvm.load %v1265 : !llvm.ptr -> f32
%v1267 = arith.mulf %v1266, %arg1 : f32
%v1268 = llvm.load %v1190 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1269 = llvm.getelementptr %v1190[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1270 = llvm.load %v1269 : !llvm.ptr -> !llvm.ptr
%v1271 = arith.index_cast %v1260 : index to i64
%v1272 = llvm.getelementptr %v1270[%v1271] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1267, %v1272 : f32, !llvm.ptr
%v1273 = arith.addi %v1260, %v1257 : index
cf.br ^b80(%v1273 : index)
^b79(%v1274: index):
%v1275 = llvm.load %v1190 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1276 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1277 = llvm.extractvalue %v1275[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1278 = llvm.insertvalue %v1277, %v1276[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1279 = llvm.extractvalue %v1275[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1280 = llvm.insertvalue %v1279, %v1278[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1281 = llvm.extractvalue %v1275[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1282 = llvm.insertvalue %v1281, %v1280[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1283 = llvm.extractvalue %v1275[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1284 = llvm.insertvalue %v1283, %v1282[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1285 = llvm.extractvalue %v1275[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1286 = llvm.insertvalue %v1285, %v1284[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1287 = llvm.extractvalue %v1275[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1288 = llvm.insertvalue %v1287, %v1286[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1288, %v1192 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1289 = llvm.load %v1192 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1289 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_add_scalar(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1290 = llvm.mlir.constant(1 : i64) : i64
%v1291 = llvm.alloca %v1290 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1292 = llvm.mlir.constant(1 : i64) : i64
%v1293 = llvm.alloca %v1292 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1294 = llvm.mlir.constant(1 : i64) : i64
%v1295 = llvm.alloca %v1294 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1296 = llvm.mlir.constant(1 : i64) : i64
%v1297 = llvm.alloca %v1296 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1298 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1299 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1300 = llvm.insertvalue %v1299, %v1298[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1301 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1302 = llvm.insertvalue %v1301, %v1300[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1303 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1304 = llvm.insertvalue %v1303, %v1302[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1305 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1306 = llvm.insertvalue %v1305, %v1304[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1307 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1308 = llvm.insertvalue %v1307, %v1306[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1309 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1310 = llvm.insertvalue %v1309, %v1308[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1310, %v1291 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1311 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1312 = llvm.getelementptr %v1291[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1313 = llvm.load %v1312 : !llvm.ptr -> i32
%v1314 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1315 = llvm.getelementptr %v1291[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1316 = llvm.load %v1315 : !llvm.ptr -> i32
%v1317 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1318 = llvm.getelementptr %v1291[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1319 = llvm.load %v1318 : !llvm.ptr -> i32
%v1320 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1321 = llvm.getelementptr %v1291[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1322 = llvm.load %v1321 : !llvm.ptr -> i32
%v1323 = func.call @tensor_zeros(%v1313, %v1316, %v1319, %v1322) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1324 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1325 = llvm.extractvalue %v1323[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1326 = llvm.insertvalue %v1325, %v1324[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1327 = llvm.extractvalue %v1323[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1328 = llvm.insertvalue %v1327, %v1326[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1329 = llvm.extractvalue %v1323[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1330 = llvm.insertvalue %v1329, %v1328[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1331 = llvm.extractvalue %v1323[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1332 = llvm.insertvalue %v1331, %v1330[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1333 = llvm.extractvalue %v1323[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1334 = llvm.insertvalue %v1333, %v1332[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1335 = llvm.extractvalue %v1323[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1336 = llvm.insertvalue %v1335, %v1334[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1336, %v1293 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1337 = llvm.load %v1293 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1337, %v1295 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1338 = arith.constant 0 : i32
%v1339 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1340 = llvm.getelementptr %v1291[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1341 = llvm.load %v1340 : !llvm.ptr -> i32
%v1342 = arith.index_cast %v1338 : i32 to index
%v1343 = arith.index_cast %v1341 : i32 to index
%v1344 = arith.cmpi sle, %v1342, %v1343 : index
cf.cond_br %v1344, ^b82, ^b83
^b82:
%v1345 = arith.constant 1 : index
cf.br ^b84(%v1342 : index)
^b84(%v1346: index):
%v1347 = arith.cmpi slt, %v1346, %v1343 : index
cf.cond_br %v1347, ^b85(%v1346 : index), ^b86(%v1346 : index)
^b85(%v1348: index):
%v1349 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1350 = llvm.getelementptr %v1291[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1351 = llvm.load %v1350 : !llvm.ptr -> !llvm.ptr
%v1352 = arith.index_cast %v1348 : index to i64
%v1353 = llvm.getelementptr %v1351[%v1352] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1354 = llvm.load %v1353 : !llvm.ptr -> f32
%v1355 = arith.addf %v1354, %arg1 : f32
%v1356 = llvm.load %v1295 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1357 = llvm.getelementptr %v1295[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1358 = llvm.load %v1357 : !llvm.ptr -> !llvm.ptr
%v1359 = arith.index_cast %v1348 : index to i64
%v1360 = llvm.getelementptr %v1358[%v1359] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1355, %v1360 : f32, !llvm.ptr
%v1361 = arith.addi %v1348, %v1345 : index
cf.br ^b84(%v1361 : index)
^b83:
%v1362 = arith.constant -1 : index
cf.br ^b87(%v1342 : index)
^b87(%v1363: index):
%v1364 = arith.cmpi sgt, %v1363, %v1343 : index
cf.cond_br %v1364, ^b88(%v1363 : index), ^b86(%v1363 : index)
^b88(%v1365: index):
%v1366 = llvm.load %v1291 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1367 = llvm.getelementptr %v1291[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1368 = llvm.load %v1367 : !llvm.ptr -> !llvm.ptr
%v1369 = arith.index_cast %v1365 : index to i64
%v1370 = llvm.getelementptr %v1368[%v1369] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1371 = llvm.load %v1370 : !llvm.ptr -> f32
%v1372 = arith.addf %v1371, %arg1 : f32
%v1373 = llvm.load %v1295 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1374 = llvm.getelementptr %v1295[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1375 = llvm.load %v1374 : !llvm.ptr -> !llvm.ptr
%v1376 = arith.index_cast %v1365 : index to i64
%v1377 = llvm.getelementptr %v1375[%v1376] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1372, %v1377 : f32, !llvm.ptr
%v1378 = arith.addi %v1365, %v1362 : index
cf.br ^b87(%v1378 : index)
^b86(%v1379: index):
%v1380 = llvm.load %v1295 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1381 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1382 = llvm.extractvalue %v1380[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1383 = llvm.insertvalue %v1382, %v1381[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1384 = llvm.extractvalue %v1380[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1385 = llvm.insertvalue %v1384, %v1383[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1386 = llvm.extractvalue %v1380[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1387 = llvm.insertvalue %v1386, %v1385[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1388 = llvm.extractvalue %v1380[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1389 = llvm.insertvalue %v1388, %v1387[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1390 = llvm.extractvalue %v1380[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1391 = llvm.insertvalue %v1390, %v1389[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1392 = llvm.extractvalue %v1380[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1393 = llvm.insertvalue %v1392, %v1391[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1393, %v1297 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1394 = llvm.load %v1297 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1394 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_neg(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1395 = llvm.mlir.constant(1 : i64) : i64
%v1396 = llvm.alloca %v1395 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1397 = llvm.mlir.constant(1 : i64) : i64
%v1398 = llvm.alloca %v1397 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1399 = llvm.mlir.constant(1 : i64) : i64
%v1400 = llvm.alloca %v1399 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1401 = llvm.mlir.constant(1 : i64) : i64
%v1402 = llvm.alloca %v1401 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1403 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1404 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1405 = llvm.insertvalue %v1404, %v1403[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1406 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1407 = llvm.insertvalue %v1406, %v1405[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1408 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1409 = llvm.insertvalue %v1408, %v1407[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1410 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1411 = llvm.insertvalue %v1410, %v1409[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1412 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1413 = llvm.insertvalue %v1412, %v1411[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1414 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1415 = llvm.insertvalue %v1414, %v1413[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1415, %v1396 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1416 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1417 = llvm.getelementptr %v1396[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1418 = llvm.load %v1417 : !llvm.ptr -> i32
%v1419 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1420 = llvm.getelementptr %v1396[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1421 = llvm.load %v1420 : !llvm.ptr -> i32
%v1422 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1423 = llvm.getelementptr %v1396[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1424 = llvm.load %v1423 : !llvm.ptr -> i32
%v1425 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1426 = llvm.getelementptr %v1396[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1427 = llvm.load %v1426 : !llvm.ptr -> i32
%v1428 = func.call @tensor_zeros(%v1418, %v1421, %v1424, %v1427) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1429 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1430 = llvm.extractvalue %v1428[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1431 = llvm.insertvalue %v1430, %v1429[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1432 = llvm.extractvalue %v1428[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1433 = llvm.insertvalue %v1432, %v1431[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1434 = llvm.extractvalue %v1428[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1435 = llvm.insertvalue %v1434, %v1433[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1436 = llvm.extractvalue %v1428[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1437 = llvm.insertvalue %v1436, %v1435[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1438 = llvm.extractvalue %v1428[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1439 = llvm.insertvalue %v1438, %v1437[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1440 = llvm.extractvalue %v1428[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1441 = llvm.insertvalue %v1440, %v1439[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1441, %v1398 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1442 = llvm.load %v1398 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1442, %v1400 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1443 = arith.constant 0 : i32
%v1444 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1445 = llvm.getelementptr %v1396[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1446 = llvm.load %v1445 : !llvm.ptr -> i32
%v1447 = arith.index_cast %v1443 : i32 to index
%v1448 = arith.index_cast %v1446 : i32 to index
%v1449 = arith.cmpi sle, %v1447, %v1448 : index
cf.cond_br %v1449, ^b89, ^b90
^b89:
%v1450 = arith.constant 1 : index
cf.br ^b91(%v1447 : index)
^b91(%v1451: index):
%v1452 = arith.cmpi slt, %v1451, %v1448 : index
cf.cond_br %v1452, ^b92(%v1451 : index), ^b93(%v1451 : index)
^b92(%v1453: index):
%v1454 = arith.constant 0.0 : f64
%v1455 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1456 = llvm.getelementptr %v1396[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1457 = llvm.load %v1456 : !llvm.ptr -> !llvm.ptr
%v1458 = arith.index_cast %v1453 : index to i64
%v1459 = llvm.getelementptr %v1457[%v1458] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1460 = llvm.load %v1459 : !llvm.ptr -> f32
%v1461 = arith.extf %v1460 : f32 to f64
%v1462 = arith.subf %v1454, %v1461 : f64
%v1463 = llvm.load %v1400 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1464 = llvm.getelementptr %v1400[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1465 = llvm.load %v1464 : !llvm.ptr -> !llvm.ptr
%v1466 = arith.truncf %v1462 : f64 to f32
%v1467 = arith.index_cast %v1453 : index to i64
%v1468 = llvm.getelementptr %v1465[%v1467] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1466, %v1468 : f32, !llvm.ptr
%v1469 = arith.addi %v1453, %v1450 : index
cf.br ^b91(%v1469 : index)
^b90:
%v1470 = arith.constant -1 : index
cf.br ^b94(%v1447 : index)
^b94(%v1471: index):
%v1472 = arith.cmpi sgt, %v1471, %v1448 : index
cf.cond_br %v1472, ^b95(%v1471 : index), ^b93(%v1471 : index)
^b95(%v1473: index):
%v1474 = arith.constant 0.0 : f64
%v1475 = llvm.load %v1396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1476 = llvm.getelementptr %v1396[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1477 = llvm.load %v1476 : !llvm.ptr -> !llvm.ptr
%v1478 = arith.index_cast %v1473 : index to i64
%v1479 = llvm.getelementptr %v1477[%v1478] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1480 = llvm.load %v1479 : !llvm.ptr -> f32
%v1481 = arith.extf %v1480 : f32 to f64
%v1482 = arith.subf %v1474, %v1481 : f64
%v1483 = llvm.load %v1400 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1484 = llvm.getelementptr %v1400[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1485 = llvm.load %v1484 : !llvm.ptr -> !llvm.ptr
%v1486 = arith.truncf %v1482 : f64 to f32
%v1487 = arith.index_cast %v1473 : index to i64
%v1488 = llvm.getelementptr %v1485[%v1487] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1486, %v1488 : f32, !llvm.ptr
%v1489 = arith.addi %v1473, %v1470 : index
cf.br ^b94(%v1489 : index)
^b93(%v1490: index):
%v1491 = llvm.load %v1400 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1492 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1493 = llvm.extractvalue %v1491[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1494 = llvm.insertvalue %v1493, %v1492[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1495 = llvm.extractvalue %v1491[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1496 = llvm.insertvalue %v1495, %v1494[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1497 = llvm.extractvalue %v1491[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1498 = llvm.insertvalue %v1497, %v1496[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1499 = llvm.extractvalue %v1491[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1500 = llvm.insertvalue %v1499, %v1498[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1501 = llvm.extractvalue %v1491[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1502 = llvm.insertvalue %v1501, %v1500[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1503 = llvm.extractvalue %v1491[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1504 = llvm.insertvalue %v1503, %v1502[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1504, %v1402 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1505 = llvm.load %v1402 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1505 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_relu(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1506 = llvm.mlir.constant(1 : i64) : i64
%v1507 = llvm.alloca %v1506 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1508 = llvm.mlir.constant(1 : i64) : i64
%v1509 = llvm.alloca %v1508 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1510 = llvm.mlir.constant(1 : i64) : i64
%v1511 = llvm.alloca %v1510 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1512 = llvm.mlir.constant(1 : i64) : i64
%v1513 = llvm.alloca %v1512 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1514 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1515 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1516 = llvm.insertvalue %v1515, %v1514[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1517 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1518 = llvm.insertvalue %v1517, %v1516[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1519 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1520 = llvm.insertvalue %v1519, %v1518[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1521 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1522 = llvm.insertvalue %v1521, %v1520[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1523 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1524 = llvm.insertvalue %v1523, %v1522[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1525 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1526 = llvm.insertvalue %v1525, %v1524[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1526, %v1507 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1527 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1528 = llvm.getelementptr %v1507[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1529 = llvm.load %v1528 : !llvm.ptr -> i32
%v1530 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1531 = llvm.getelementptr %v1507[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1532 = llvm.load %v1531 : !llvm.ptr -> i32
%v1533 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1534 = llvm.getelementptr %v1507[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1535 = llvm.load %v1534 : !llvm.ptr -> i32
%v1536 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1537 = llvm.getelementptr %v1507[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1538 = llvm.load %v1537 : !llvm.ptr -> i32
%v1539 = func.call @tensor_zeros(%v1529, %v1532, %v1535, %v1538) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1540 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1541 = llvm.extractvalue %v1539[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1542 = llvm.insertvalue %v1541, %v1540[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1543 = llvm.extractvalue %v1539[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1544 = llvm.insertvalue %v1543, %v1542[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1545 = llvm.extractvalue %v1539[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1546 = llvm.insertvalue %v1545, %v1544[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1547 = llvm.extractvalue %v1539[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1548 = llvm.insertvalue %v1547, %v1546[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1549 = llvm.extractvalue %v1539[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1550 = llvm.insertvalue %v1549, %v1548[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1551 = llvm.extractvalue %v1539[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1552 = llvm.insertvalue %v1551, %v1550[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1552, %v1509 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1553 = llvm.load %v1509 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1553, %v1511 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1554 = arith.constant 0 : i32
%v1555 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1556 = llvm.getelementptr %v1507[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1557 = llvm.load %v1556 : !llvm.ptr -> i32
%v1558 = arith.index_cast %v1554 : i32 to index
%v1559 = arith.index_cast %v1557 : i32 to index
%v1560 = arith.cmpi sle, %v1558, %v1559 : index
cf.cond_br %v1560, ^b96, ^b97
^b96:
%v1561 = arith.constant 1 : index
cf.br ^b98(%v1558 : index)
^b98(%v1562: index):
%v1563 = arith.cmpi slt, %v1562, %v1559 : index
cf.cond_br %v1563, ^b99(%v1562 : index), ^b100(%v1562 : index)
^b99(%v1564: index):
%v1565 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1566 = llvm.getelementptr %v1507[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1567 = llvm.load %v1566 : !llvm.ptr -> !llvm.ptr
%v1568 = arith.index_cast %v1564 : index to i64
%v1569 = llvm.getelementptr %v1567[%v1568] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1570 = llvm.load %v1569 : !llvm.ptr -> f32
%v1571 = arith.constant 0.0 : f64
%v1572 = arith.extf %v1570 : f32 to f64
%v1573 = arith.cmpf ogt, %v1572, %v1571 : f64
cf.cond_br %v1573, ^b101, ^b102
^b101:
%v1574 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1575 = llvm.getelementptr %v1507[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1576 = llvm.load %v1575 : !llvm.ptr -> !llvm.ptr
%v1577 = arith.index_cast %v1564 : index to i64
%v1578 = llvm.getelementptr %v1576[%v1577] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1579 = llvm.load %v1578 : !llvm.ptr -> f32
%v1580 = llvm.load %v1511 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1581 = llvm.getelementptr %v1511[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1582 = llvm.load %v1581 : !llvm.ptr -> !llvm.ptr
%v1583 = arith.index_cast %v1564 : index to i64
%v1584 = llvm.getelementptr %v1582[%v1583] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1579, %v1584 : f32, !llvm.ptr
cf.br ^b103
^b102:
%v1585 = arith.constant 0.0 : f64
%v1586 = llvm.load %v1511 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1587 = llvm.getelementptr %v1511[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1588 = llvm.load %v1587 : !llvm.ptr -> !llvm.ptr
%v1589 = arith.truncf %v1585 : f64 to f32
%v1590 = arith.index_cast %v1564 : index to i64
%v1591 = llvm.getelementptr %v1588[%v1590] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1589, %v1591 : f32, !llvm.ptr
cf.br ^b103
^b103:
%v1592 = arith.addi %v1564, %v1561 : index
cf.br ^b98(%v1592 : index)
^b97:
%v1593 = arith.constant -1 : index
cf.br ^b104(%v1558 : index)
^b104(%v1594: index):
%v1595 = arith.cmpi sgt, %v1594, %v1559 : index
cf.cond_br %v1595, ^b105(%v1594 : index), ^b100(%v1594 : index)
^b105(%v1596: index):
%v1597 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1598 = llvm.getelementptr %v1507[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1599 = llvm.load %v1598 : !llvm.ptr -> !llvm.ptr
%v1600 = arith.index_cast %v1596 : index to i64
%v1601 = llvm.getelementptr %v1599[%v1600] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1602 = llvm.load %v1601 : !llvm.ptr -> f32
%v1603 = arith.constant 0.0 : f64
%v1604 = arith.extf %v1602 : f32 to f64
%v1605 = arith.cmpf ogt, %v1604, %v1603 : f64
cf.cond_br %v1605, ^b106, ^b107
^b106:
%v1606 = llvm.load %v1507 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1607 = llvm.getelementptr %v1507[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1608 = llvm.load %v1607 : !llvm.ptr -> !llvm.ptr
%v1609 = arith.index_cast %v1596 : index to i64
%v1610 = llvm.getelementptr %v1608[%v1609] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1611 = llvm.load %v1610 : !llvm.ptr -> f32
%v1612 = llvm.load %v1511 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1613 = llvm.getelementptr %v1511[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1614 = llvm.load %v1613 : !llvm.ptr -> !llvm.ptr
%v1615 = arith.index_cast %v1596 : index to i64
%v1616 = llvm.getelementptr %v1614[%v1615] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1611, %v1616 : f32, !llvm.ptr
cf.br ^b108
^b107:
%v1617 = arith.constant 0.0 : f64
%v1618 = llvm.load %v1511 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1619 = llvm.getelementptr %v1511[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1620 = llvm.load %v1619 : !llvm.ptr -> !llvm.ptr
%v1621 = arith.truncf %v1617 : f64 to f32
%v1622 = arith.index_cast %v1596 : index to i64
%v1623 = llvm.getelementptr %v1620[%v1622] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1621, %v1623 : f32, !llvm.ptr
cf.br ^b108
^b108:
%v1624 = arith.addi %v1596, %v1593 : index
cf.br ^b104(%v1624 : index)
^b100(%v1625: index):
%v1626 = llvm.load %v1511 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1627 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1628 = llvm.extractvalue %v1626[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1629 = llvm.insertvalue %v1628, %v1627[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1630 = llvm.extractvalue %v1626[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1631 = llvm.insertvalue %v1630, %v1629[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1632 = llvm.extractvalue %v1626[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1633 = llvm.insertvalue %v1632, %v1631[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1634 = llvm.extractvalue %v1626[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1635 = llvm.insertvalue %v1634, %v1633[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1636 = llvm.extractvalue %v1626[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1637 = llvm.insertvalue %v1636, %v1635[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1638 = llvm.extractvalue %v1626[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1639 = llvm.insertvalue %v1638, %v1637[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1639, %v1513 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1640 = llvm.load %v1513 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1640 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sigmoid(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1641 = llvm.mlir.constant(1 : i64) : i64
%v1642 = llvm.alloca %v1641 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1643 = llvm.mlir.constant(1 : i64) : i64
%v1644 = llvm.alloca %v1643 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1645 = llvm.mlir.constant(1 : i64) : i64
%v1646 = llvm.alloca %v1645 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1647 = llvm.mlir.constant(1 : i64) : i64
%v1648 = llvm.alloca %v1647 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1649 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1650 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1651 = llvm.insertvalue %v1650, %v1649[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1652 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1653 = llvm.insertvalue %v1652, %v1651[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1654 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1655 = llvm.insertvalue %v1654, %v1653[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1656 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1657 = llvm.insertvalue %v1656, %v1655[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1658 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1659 = llvm.insertvalue %v1658, %v1657[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1660 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1661 = llvm.insertvalue %v1660, %v1659[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1661, %v1642 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1662 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1663 = llvm.getelementptr %v1642[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1664 = llvm.load %v1663 : !llvm.ptr -> i32
%v1665 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1666 = llvm.getelementptr %v1642[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1667 = llvm.load %v1666 : !llvm.ptr -> i32
%v1668 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1669 = llvm.getelementptr %v1642[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1670 = llvm.load %v1669 : !llvm.ptr -> i32
%v1671 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1672 = llvm.getelementptr %v1642[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1673 = llvm.load %v1672 : !llvm.ptr -> i32
%v1674 = func.call @tensor_zeros(%v1664, %v1667, %v1670, %v1673) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1675 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1676 = llvm.extractvalue %v1674[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1677 = llvm.insertvalue %v1676, %v1675[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1678 = llvm.extractvalue %v1674[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1679 = llvm.insertvalue %v1678, %v1677[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1680 = llvm.extractvalue %v1674[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1681 = llvm.insertvalue %v1680, %v1679[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1682 = llvm.extractvalue %v1674[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1683 = llvm.insertvalue %v1682, %v1681[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1684 = llvm.extractvalue %v1674[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1685 = llvm.insertvalue %v1684, %v1683[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1686 = llvm.extractvalue %v1674[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1687 = llvm.insertvalue %v1686, %v1685[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1687, %v1644 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1688 = llvm.load %v1644 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1688, %v1646 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1689 = arith.constant 0 : i32
%v1690 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1691 = llvm.getelementptr %v1642[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1692 = llvm.load %v1691 : !llvm.ptr -> i32
%v1693 = arith.index_cast %v1689 : i32 to index
%v1694 = arith.index_cast %v1692 : i32 to index
%v1695 = arith.cmpi sle, %v1693, %v1694 : index
cf.cond_br %v1695, ^b109, ^b110
^b109:
%v1696 = arith.constant 1 : index
cf.br ^b111(%v1693 : index)
^b111(%v1697: index):
%v1698 = arith.cmpi slt, %v1697, %v1694 : index
cf.cond_br %v1698, ^b112(%v1697 : index), ^b113(%v1697 : index)
^b112(%v1699: index):
%v1700 = arith.constant 0.0 : f64
%v1701 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1702 = llvm.getelementptr %v1642[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1703 = llvm.load %v1702 : !llvm.ptr -> !llvm.ptr
%v1704 = arith.index_cast %v1699 : index to i64
%v1705 = llvm.getelementptr %v1703[%v1704] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1706 = llvm.load %v1705 : !llvm.ptr -> f32
%v1707 = arith.extf %v1706 : f32 to f64
%v1708 = arith.subf %v1700, %v1707 : f64
%v1709 = func.call @exp(%v1708) : (f64) -> f64
%v1710 = arith.constant 1.0 : f64
%v1711 = arith.constant 1.0 : f64
%v1712 = arith.addf %v1711, %v1709 : f64
%v1713 = arith.divf %v1710, %v1712 : f64
%v1714 = llvm.load %v1646 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1715 = llvm.getelementptr %v1646[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1716 = llvm.load %v1715 : !llvm.ptr -> !llvm.ptr
%v1717 = arith.truncf %v1713 : f64 to f32
%v1718 = arith.index_cast %v1699 : index to i64
%v1719 = llvm.getelementptr %v1716[%v1718] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1717, %v1719 : f32, !llvm.ptr
%v1720 = arith.addi %v1699, %v1696 : index
cf.br ^b111(%v1720 : index)
^b110:
%v1721 = arith.constant -1 : index
cf.br ^b114(%v1693 : index)
^b114(%v1722: index):
%v1723 = arith.cmpi sgt, %v1722, %v1694 : index
cf.cond_br %v1723, ^b115(%v1722 : index), ^b113(%v1722 : index)
^b115(%v1724: index):
%v1725 = arith.constant 0.0 : f64
%v1726 = llvm.load %v1642 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1727 = llvm.getelementptr %v1642[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1728 = llvm.load %v1727 : !llvm.ptr -> !llvm.ptr
%v1729 = arith.index_cast %v1724 : index to i64
%v1730 = llvm.getelementptr %v1728[%v1729] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1731 = llvm.load %v1730 : !llvm.ptr -> f32
%v1732 = arith.extf %v1731 : f32 to f64
%v1733 = arith.subf %v1725, %v1732 : f64
%v1734 = func.call @exp(%v1733) : (f64) -> f64
%v1735 = arith.constant 1.0 : f64
%v1736 = arith.constant 1.0 : f64
%v1737 = arith.addf %v1736, %v1734 : f64
%v1738 = arith.divf %v1735, %v1737 : f64
%v1739 = llvm.load %v1646 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1740 = llvm.getelementptr %v1646[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1741 = llvm.load %v1740 : !llvm.ptr -> !llvm.ptr
%v1742 = arith.truncf %v1738 : f64 to f32
%v1743 = arith.index_cast %v1724 : index to i64
%v1744 = llvm.getelementptr %v1741[%v1743] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1742, %v1744 : f32, !llvm.ptr
%v1745 = arith.addi %v1724, %v1721 : index
cf.br ^b114(%v1745 : index)
^b113(%v1746: index):
%v1747 = llvm.load %v1646 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1748 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1749 = llvm.extractvalue %v1747[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1750 = llvm.insertvalue %v1749, %v1748[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1751 = llvm.extractvalue %v1747[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1752 = llvm.insertvalue %v1751, %v1750[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1753 = llvm.extractvalue %v1747[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1754 = llvm.insertvalue %v1753, %v1752[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1755 = llvm.extractvalue %v1747[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1756 = llvm.insertvalue %v1755, %v1754[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1757 = llvm.extractvalue %v1747[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1758 = llvm.insertvalue %v1757, %v1756[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1759 = llvm.extractvalue %v1747[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1760 = llvm.insertvalue %v1759, %v1758[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1760, %v1648 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1761 = llvm.load %v1648 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1761 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_tanh(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1762 = llvm.mlir.constant(1 : i64) : i64
%v1763 = llvm.alloca %v1762 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1764 = llvm.mlir.constant(1 : i64) : i64
%v1765 = llvm.alloca %v1764 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1766 = llvm.mlir.constant(1 : i64) : i64
%v1767 = llvm.alloca %v1766 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1768 = llvm.mlir.constant(1 : i64) : i64
%v1769 = llvm.alloca %v1768 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1770 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1771 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1772 = llvm.insertvalue %v1771, %v1770[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1773 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1774 = llvm.insertvalue %v1773, %v1772[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1775 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1776 = llvm.insertvalue %v1775, %v1774[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1777 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1778 = llvm.insertvalue %v1777, %v1776[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1779 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1780 = llvm.insertvalue %v1779, %v1778[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1781 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1782 = llvm.insertvalue %v1781, %v1780[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1782, %v1763 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1783 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1784 = llvm.getelementptr %v1763[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1785 = llvm.load %v1784 : !llvm.ptr -> i32
%v1786 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1787 = llvm.getelementptr %v1763[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1788 = llvm.load %v1787 : !llvm.ptr -> i32
%v1789 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1790 = llvm.getelementptr %v1763[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1791 = llvm.load %v1790 : !llvm.ptr -> i32
%v1792 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1793 = llvm.getelementptr %v1763[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1794 = llvm.load %v1793 : !llvm.ptr -> i32
%v1795 = func.call @tensor_zeros(%v1785, %v1788, %v1791, %v1794) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1796 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1797 = llvm.extractvalue %v1795[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1798 = llvm.insertvalue %v1797, %v1796[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1799 = llvm.extractvalue %v1795[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1800 = llvm.insertvalue %v1799, %v1798[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1801 = llvm.extractvalue %v1795[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1802 = llvm.insertvalue %v1801, %v1800[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1803 = llvm.extractvalue %v1795[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1804 = llvm.insertvalue %v1803, %v1802[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1805 = llvm.extractvalue %v1795[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1806 = llvm.insertvalue %v1805, %v1804[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1807 = llvm.extractvalue %v1795[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1808 = llvm.insertvalue %v1807, %v1806[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1808, %v1765 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1809 = llvm.load %v1765 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1809, %v1767 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1810 = arith.constant 0 : i32
%v1811 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1812 = llvm.getelementptr %v1763[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1813 = llvm.load %v1812 : !llvm.ptr -> i32
%v1814 = arith.index_cast %v1810 : i32 to index
%v1815 = arith.index_cast %v1813 : i32 to index
%v1816 = arith.cmpi sle, %v1814, %v1815 : index
cf.cond_br %v1816, ^b116, ^b117
^b116:
%v1817 = arith.constant 1 : index
cf.br ^b118(%v1814 : index)
^b118(%v1818: index):
%v1819 = arith.cmpi slt, %v1818, %v1815 : index
cf.cond_br %v1819, ^b119(%v1818 : index), ^b120(%v1818 : index)
^b119(%v1820: index):
%v1821 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1822 = llvm.getelementptr %v1763[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1823 = llvm.load %v1822 : !llvm.ptr -> !llvm.ptr
%v1824 = arith.index_cast %v1820 : index to i64
%v1825 = llvm.getelementptr %v1823[%v1824] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1826 = llvm.load %v1825 : !llvm.ptr -> f32
%v1827 = arith.extf %v1826 : f32 to f64
%v1828 = func.call @exp(%v1827) : (f64) -> f64
%v1829 = arith.constant 0.0 : f64
%v1830 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1831 = llvm.getelementptr %v1763[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1832 = llvm.load %v1831 : !llvm.ptr -> !llvm.ptr
%v1833 = arith.index_cast %v1820 : index to i64
%v1834 = llvm.getelementptr %v1832[%v1833] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1835 = llvm.load %v1834 : !llvm.ptr -> f32
%v1836 = arith.extf %v1835 : f32 to f64
%v1837 = arith.subf %v1829, %v1836 : f64
%v1838 = func.call @exp(%v1837) : (f64) -> f64
%v1839 = arith.subf %v1828, %v1838 : f64
%v1840 = arith.addf %v1828, %v1838 : f64
%v1841 = arith.divf %v1839, %v1840 : f64
%v1842 = llvm.load %v1767 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1843 = llvm.getelementptr %v1767[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1844 = llvm.load %v1843 : !llvm.ptr -> !llvm.ptr
%v1845 = arith.truncf %v1841 : f64 to f32
%v1846 = arith.index_cast %v1820 : index to i64
%v1847 = llvm.getelementptr %v1844[%v1846] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1845, %v1847 : f32, !llvm.ptr
%v1848 = arith.addi %v1820, %v1817 : index
cf.br ^b118(%v1848 : index)
^b117:
%v1849 = arith.constant -1 : index
cf.br ^b121(%v1814 : index)
^b121(%v1850: index):
%v1851 = arith.cmpi sgt, %v1850, %v1815 : index
cf.cond_br %v1851, ^b122(%v1850 : index), ^b120(%v1850 : index)
^b122(%v1852: index):
%v1853 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1854 = llvm.getelementptr %v1763[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1855 = llvm.load %v1854 : !llvm.ptr -> !llvm.ptr
%v1856 = arith.index_cast %v1852 : index to i64
%v1857 = llvm.getelementptr %v1855[%v1856] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1858 = llvm.load %v1857 : !llvm.ptr -> f32
%v1859 = arith.extf %v1858 : f32 to f64
%v1860 = func.call @exp(%v1859) : (f64) -> f64
%v1861 = arith.constant 0.0 : f64
%v1862 = llvm.load %v1763 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1863 = llvm.getelementptr %v1763[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1864 = llvm.load %v1863 : !llvm.ptr -> !llvm.ptr
%v1865 = arith.index_cast %v1852 : index to i64
%v1866 = llvm.getelementptr %v1864[%v1865] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1867 = llvm.load %v1866 : !llvm.ptr -> f32
%v1868 = arith.extf %v1867 : f32 to f64
%v1869 = arith.subf %v1861, %v1868 : f64
%v1870 = func.call @exp(%v1869) : (f64) -> f64
%v1871 = arith.subf %v1860, %v1870 : f64
%v1872 = arith.addf %v1860, %v1870 : f64
%v1873 = arith.divf %v1871, %v1872 : f64
%v1874 = llvm.load %v1767 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1875 = llvm.getelementptr %v1767[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1876 = llvm.load %v1875 : !llvm.ptr -> !llvm.ptr
%v1877 = arith.truncf %v1873 : f64 to f32
%v1878 = arith.index_cast %v1852 : index to i64
%v1879 = llvm.getelementptr %v1876[%v1878] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1877, %v1879 : f32, !llvm.ptr
%v1880 = arith.addi %v1852, %v1849 : index
cf.br ^b121(%v1880 : index)
^b120(%v1881: index):
%v1882 = llvm.load %v1767 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1883 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1884 = llvm.extractvalue %v1882[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1885 = llvm.insertvalue %v1884, %v1883[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1886 = llvm.extractvalue %v1882[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1887 = llvm.insertvalue %v1886, %v1885[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1888 = llvm.extractvalue %v1882[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1889 = llvm.insertvalue %v1888, %v1887[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1890 = llvm.extractvalue %v1882[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1891 = llvm.insertvalue %v1890, %v1889[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1892 = llvm.extractvalue %v1882[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1893 = llvm.insertvalue %v1892, %v1891[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1894 = llvm.extractvalue %v1882[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1895 = llvm.insertvalue %v1894, %v1893[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1895, %v1769 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1896 = llvm.load %v1769 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1896 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_softmax(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1897 = llvm.mlir.constant(1 : i64) : i64
%v1898 = llvm.alloca %v1897 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1899 = llvm.mlir.constant(1 : i64) : i64
%v1900 = llvm.alloca %v1899 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1901 = llvm.mlir.constant(1 : i64) : i64
%v1902 = llvm.alloca %v1901 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1903 = llvm.mlir.constant(1 : i64) : i64
%v1904 = llvm.alloca %v1903 x f32 : (i64) -> !llvm.ptr
%v1905 = llvm.mlir.constant(1 : i64) : i64
%v1906 = llvm.alloca %v1905 x f64 : (i64) -> !llvm.ptr
%v1907 = llvm.mlir.constant(1 : i64) : i64
%v1908 = llvm.alloca %v1907 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1909 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1910 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1911 = llvm.insertvalue %v1910, %v1909[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1912 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1913 = llvm.insertvalue %v1912, %v1911[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1914 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1915 = llvm.insertvalue %v1914, %v1913[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1916 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1917 = llvm.insertvalue %v1916, %v1915[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1918 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1919 = llvm.insertvalue %v1918, %v1917[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1920 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1921 = llvm.insertvalue %v1920, %v1919[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1921, %v1898 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1922 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1923 = llvm.getelementptr %v1898[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1924 = llvm.load %v1923 : !llvm.ptr -> i32
%v1925 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1926 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1927 = llvm.load %v1926 : !llvm.ptr -> i32
%v1928 = arith.constant 1 : i32
%v1929 = arith.constant 1 : i32
%v1930 = func.call @tensor_zeros(%v1924, %v1927, %v1928, %v1929) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1931 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1932 = llvm.extractvalue %v1930[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1933 = llvm.insertvalue %v1932, %v1931[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1934 = llvm.extractvalue %v1930[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1935 = llvm.insertvalue %v1934, %v1933[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1936 = llvm.extractvalue %v1930[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1937 = llvm.insertvalue %v1936, %v1935[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1938 = llvm.extractvalue %v1930[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1939 = llvm.insertvalue %v1938, %v1937[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1940 = llvm.extractvalue %v1930[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1941 = llvm.insertvalue %v1940, %v1939[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1942 = llvm.extractvalue %v1930[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1943 = llvm.insertvalue %v1942, %v1941[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1943, %v1900 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1944 = llvm.load %v1900 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1944, %v1902 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1945 = arith.constant 0 : i32
%v1946 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1947 = llvm.getelementptr %v1898[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1948 = llvm.load %v1947 : !llvm.ptr -> i32
%v1949 = arith.index_cast %v1945 : i32 to index
%v1950 = arith.index_cast %v1948 : i32 to index
%v1951 = arith.cmpi sle, %v1949, %v1950 : index
%v1952 = arith.constant 1 : index
%v1953 = arith.constant -1 : index
%v1954 = arith.select %v1951, %v1952, %v1953 : index
cf.br ^b123(%v1949 : index)
^b123(%v1955: index):
%v1956 = arith.cmpi slt, %v1955, %v1950 : index
%v1957 = arith.cmpi sgt, %v1955, %v1950 : index
%v1958 = arith.select %v1951, %v1956, %v1957 : i1
cf.cond_br %v1958, ^b124(%v1955 : index), ^b125(%v1955 : index)
^b124(%v1959: index):
%v1960 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1961 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1962 = llvm.load %v1961 : !llvm.ptr -> !llvm.ptr
%v1963 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1964 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1965 = llvm.load %v1964 : !llvm.ptr -> i32
%v1966 = arith.index_cast %v1959 : index to i32
%v1967 = arith.muli %v1966, %v1965 : i32
%v1968 = arith.extsi %v1967 : i32 to i64
%v1969 = llvm.getelementptr %v1962[%v1968] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1970 = llvm.load %v1969 : !llvm.ptr -> f32
llvm.store %v1970, %v1904 : f32, !llvm.ptr
%v1971 = arith.constant 1 : i32
%v1972 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1973 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1974 = llvm.load %v1973 : !llvm.ptr -> i32
%v1975 = arith.index_cast %v1971 : i32 to index
%v1976 = arith.index_cast %v1974 : i32 to index
%v1977 = arith.cmpi sle, %v1975, %v1976 : index
cf.cond_br %v1977, ^b126, ^b127
^b126:
%v1978 = arith.constant 1 : index
cf.br ^b128(%v1975 : index)
^b128(%v1979: index):
%v1980 = arith.cmpi slt, %v1979, %v1976 : index
cf.cond_br %v1980, ^b129(%v1979 : index), ^b130(%v1979 : index)
^b129(%v1981: index):
%v1982 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1983 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1984 = llvm.load %v1983 : !llvm.ptr -> !llvm.ptr
%v1985 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1986 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1987 = llvm.load %v1986 : !llvm.ptr -> i32
%v1988 = arith.index_cast %v1959 : index to i32
%v1989 = arith.muli %v1988, %v1987 : i32
%v1990 = arith.index_cast %v1981 : index to i32
%v1991 = arith.addi %v1989, %v1990 : i32
%v1992 = arith.extsi %v1991 : i32 to i64
%v1993 = llvm.getelementptr %v1984[%v1992] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1994 = llvm.load %v1993 : !llvm.ptr -> f32
%v1995 = llvm.load %v1904 : !llvm.ptr -> f32
%v1996 = arith.cmpf ogt, %v1994, %v1995 : f32
cf.cond_br %v1996, ^b131, ^b132
^b131:
%v1997 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1998 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1999 = llvm.load %v1998 : !llvm.ptr -> !llvm.ptr
%v2000 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2001 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2002 = llvm.load %v2001 : !llvm.ptr -> i32
%v2003 = arith.index_cast %v1959 : index to i32
%v2004 = arith.muli %v2003, %v2002 : i32
%v2005 = arith.index_cast %v1981 : index to i32
%v2006 = arith.addi %v2004, %v2005 : i32
%v2007 = arith.extsi %v2006 : i32 to i64
%v2008 = llvm.getelementptr %v1999[%v2007] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2009 = llvm.load %v2008 : !llvm.ptr -> f32
llvm.store %v2009, %v1904 : f32, !llvm.ptr
cf.br ^b133
^b132:
cf.br ^b133
^b133:
%v2010 = arith.addi %v1981, %v1978 : index
cf.br ^b128(%v2010 : index)
^b127:
%v2011 = arith.constant -1 : index
cf.br ^b134(%v1975 : index)
^b134(%v2012: index):
%v2013 = arith.cmpi sgt, %v2012, %v1976 : index
cf.cond_br %v2013, ^b135(%v2012 : index), ^b130(%v2012 : index)
^b135(%v2014: index):
%v2015 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2016 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2017 = llvm.load %v2016 : !llvm.ptr -> !llvm.ptr
%v2018 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2019 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2020 = llvm.load %v2019 : !llvm.ptr -> i32
%v2021 = arith.index_cast %v1959 : index to i32
%v2022 = arith.muli %v2021, %v2020 : i32
%v2023 = arith.index_cast %v2014 : index to i32
%v2024 = arith.addi %v2022, %v2023 : i32
%v2025 = arith.extsi %v2024 : i32 to i64
%v2026 = llvm.getelementptr %v2017[%v2025] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2027 = llvm.load %v2026 : !llvm.ptr -> f32
%v2028 = llvm.load %v1904 : !llvm.ptr -> f32
%v2029 = arith.cmpf ogt, %v2027, %v2028 : f32
cf.cond_br %v2029, ^b136, ^b137
^b136:
%v2030 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2031 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2032 = llvm.load %v2031 : !llvm.ptr -> !llvm.ptr
%v2033 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2034 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2035 = llvm.load %v2034 : !llvm.ptr -> i32
%v2036 = arith.index_cast %v1959 : index to i32
%v2037 = arith.muli %v2036, %v2035 : i32
%v2038 = arith.index_cast %v2014 : index to i32
%v2039 = arith.addi %v2037, %v2038 : i32
%v2040 = arith.extsi %v2039 : i32 to i64
%v2041 = llvm.getelementptr %v2032[%v2040] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2042 = llvm.load %v2041 : !llvm.ptr -> f32
llvm.store %v2042, %v1904 : f32, !llvm.ptr
cf.br ^b138
^b137:
cf.br ^b138
^b138:
%v2043 = arith.addi %v2014, %v2011 : index
cf.br ^b134(%v2043 : index)
^b130(%v2044: index):
%v2045 = arith.constant 0.0 : f64
llvm.store %v2045, %v1906 : f64, !llvm.ptr
%v2046 = arith.constant 0 : i32
%v2047 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2048 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2049 = llvm.load %v2048 : !llvm.ptr -> i32
%v2050 = arith.index_cast %v2046 : i32 to index
%v2051 = arith.index_cast %v2049 : i32 to index
%v2052 = arith.cmpi sle, %v2050, %v2051 : index
cf.cond_br %v2052, ^b139, ^b140
^b139:
%v2053 = arith.constant 1 : index
cf.br ^b141(%v2050 : index)
^b141(%v2054: index):
%v2055 = arith.cmpi slt, %v2054, %v2051 : index
cf.cond_br %v2055, ^b142(%v2054 : index), ^b143(%v2054 : index)
^b142(%v2056: index):
%v2057 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2058 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2059 = llvm.load %v2058 : !llvm.ptr -> !llvm.ptr
%v2060 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2061 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2062 = llvm.load %v2061 : !llvm.ptr -> i32
%v2063 = arith.index_cast %v1959 : index to i32
%v2064 = arith.muli %v2063, %v2062 : i32
%v2065 = arith.index_cast %v2056 : index to i32
%v2066 = arith.addi %v2064, %v2065 : i32
%v2067 = arith.extsi %v2066 : i32 to i64
%v2068 = llvm.getelementptr %v2059[%v2067] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2069 = llvm.load %v2068 : !llvm.ptr -> f32
%v2070 = llvm.load %v1904 : !llvm.ptr -> f32
%v2071 = arith.subf %v2069, %v2070 : f32
%v2072 = arith.extf %v2071 : f32 to f64
%v2073 = func.call @exp(%v2072) : (f64) -> f64
%v2074 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2075 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2076 = llvm.load %v2075 : !llvm.ptr -> !llvm.ptr
%v2077 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2078 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2079 = llvm.load %v2078 : !llvm.ptr -> i32
%v2080 = arith.index_cast %v1959 : index to i32
%v2081 = arith.muli %v2080, %v2079 : i32
%v2082 = arith.index_cast %v2056 : index to i32
%v2083 = arith.addi %v2081, %v2082 : i32
%v2084 = arith.truncf %v2073 : f64 to f32
%v2085 = arith.extsi %v2083 : i32 to i64
%v2086 = llvm.getelementptr %v2076[%v2085] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2084, %v2086 : f32, !llvm.ptr
%v2087 = llvm.load %v1906 : !llvm.ptr -> f64
%v2088 = arith.addf %v2087, %v2073 : f64
llvm.store %v2088, %v1906 : f64, !llvm.ptr
%v2089 = arith.addi %v2056, %v2053 : index
cf.br ^b141(%v2089 : index)
^b140:
%v2090 = arith.constant -1 : index
cf.br ^b144(%v2050 : index)
^b144(%v2091: index):
%v2092 = arith.cmpi sgt, %v2091, %v2051 : index
cf.cond_br %v2092, ^b145(%v2091 : index), ^b143(%v2091 : index)
^b145(%v2093: index):
%v2094 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2095 = llvm.getelementptr %v1898[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2096 = llvm.load %v2095 : !llvm.ptr -> !llvm.ptr
%v2097 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2098 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2099 = llvm.load %v2098 : !llvm.ptr -> i32
%v2100 = arith.index_cast %v1959 : index to i32
%v2101 = arith.muli %v2100, %v2099 : i32
%v2102 = arith.index_cast %v2093 : index to i32
%v2103 = arith.addi %v2101, %v2102 : i32
%v2104 = arith.extsi %v2103 : i32 to i64
%v2105 = llvm.getelementptr %v2096[%v2104] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2106 = llvm.load %v2105 : !llvm.ptr -> f32
%v2107 = llvm.load %v1904 : !llvm.ptr -> f32
%v2108 = arith.subf %v2106, %v2107 : f32
%v2109 = arith.extf %v2108 : f32 to f64
%v2110 = func.call @exp(%v2109) : (f64) -> f64
%v2111 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2112 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2113 = llvm.load %v2112 : !llvm.ptr -> !llvm.ptr
%v2114 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2115 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2116 = llvm.load %v2115 : !llvm.ptr -> i32
%v2117 = arith.index_cast %v1959 : index to i32
%v2118 = arith.muli %v2117, %v2116 : i32
%v2119 = arith.index_cast %v2093 : index to i32
%v2120 = arith.addi %v2118, %v2119 : i32
%v2121 = arith.truncf %v2110 : f64 to f32
%v2122 = arith.extsi %v2120 : i32 to i64
%v2123 = llvm.getelementptr %v2113[%v2122] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2121, %v2123 : f32, !llvm.ptr
%v2124 = llvm.load %v1906 : !llvm.ptr -> f64
%v2125 = arith.addf %v2124, %v2110 : f64
llvm.store %v2125, %v1906 : f64, !llvm.ptr
%v2126 = arith.addi %v2093, %v2090 : index
cf.br ^b144(%v2126 : index)
^b143(%v2127: index):
%v2128 = arith.constant 0 : i32
%v2129 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2130 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2131 = llvm.load %v2130 : !llvm.ptr -> i32
%v2132 = arith.index_cast %v2128 : i32 to index
%v2133 = arith.index_cast %v2131 : i32 to index
%v2134 = arith.cmpi sle, %v2132, %v2133 : index
cf.cond_br %v2134, ^b146, ^b147
^b146:
%v2135 = arith.constant 1 : index
cf.br ^b148(%v2132 : index)
^b148(%v2136: index):
%v2137 = arith.cmpi slt, %v2136, %v2133 : index
cf.cond_br %v2137, ^b149(%v2136 : index), ^b150(%v2136 : index)
^b149(%v2138: index):
%v2139 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2140 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2141 = llvm.load %v2140 : !llvm.ptr -> !llvm.ptr
%v2142 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2143 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2144 = llvm.load %v2143 : !llvm.ptr -> i32
%v2145 = arith.index_cast %v1959 : index to i32
%v2146 = arith.muli %v2145, %v2144 : i32
%v2147 = arith.index_cast %v2138 : index to i32
%v2148 = arith.addi %v2146, %v2147 : i32
%v2149 = arith.extsi %v2148 : i32 to i64
%v2150 = llvm.getelementptr %v2141[%v2149] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2151 = llvm.load %v2150 : !llvm.ptr -> f32
%v2152 = llvm.load %v1906 : !llvm.ptr -> f64
%v2153 = arith.extf %v2151 : f32 to f64
%v2154 = arith.divf %v2153, %v2152 : f64
%v2155 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2156 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2157 = llvm.load %v2156 : !llvm.ptr -> !llvm.ptr
%v2158 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2159 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2160 = llvm.load %v2159 : !llvm.ptr -> i32
%v2161 = arith.index_cast %v1959 : index to i32
%v2162 = arith.muli %v2161, %v2160 : i32
%v2163 = arith.index_cast %v2138 : index to i32
%v2164 = arith.addi %v2162, %v2163 : i32
%v2165 = arith.truncf %v2154 : f64 to f32
%v2166 = arith.extsi %v2164 : i32 to i64
%v2167 = llvm.getelementptr %v2157[%v2166] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2165, %v2167 : f32, !llvm.ptr
%v2168 = arith.addi %v2138, %v2135 : index
cf.br ^b148(%v2168 : index)
^b147:
%v2169 = arith.constant -1 : index
cf.br ^b151(%v2132 : index)
^b151(%v2170: index):
%v2171 = arith.cmpi sgt, %v2170, %v2133 : index
cf.cond_br %v2171, ^b152(%v2170 : index), ^b150(%v2170 : index)
^b152(%v2172: index):
%v2173 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2174 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2175 = llvm.load %v2174 : !llvm.ptr -> !llvm.ptr
%v2176 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2177 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2178 = llvm.load %v2177 : !llvm.ptr -> i32
%v2179 = arith.index_cast %v1959 : index to i32
%v2180 = arith.muli %v2179, %v2178 : i32
%v2181 = arith.index_cast %v2172 : index to i32
%v2182 = arith.addi %v2180, %v2181 : i32
%v2183 = arith.extsi %v2182 : i32 to i64
%v2184 = llvm.getelementptr %v2175[%v2183] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2185 = llvm.load %v2184 : !llvm.ptr -> f32
%v2186 = llvm.load %v1906 : !llvm.ptr -> f64
%v2187 = arith.extf %v2185 : f32 to f64
%v2188 = arith.divf %v2187, %v2186 : f64
%v2189 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2190 = llvm.getelementptr %v1902[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2191 = llvm.load %v2190 : !llvm.ptr -> !llvm.ptr
%v2192 = llvm.load %v1898 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2193 = llvm.getelementptr %v1898[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2194 = llvm.load %v2193 : !llvm.ptr -> i32
%v2195 = arith.index_cast %v1959 : index to i32
%v2196 = arith.muli %v2195, %v2194 : i32
%v2197 = arith.index_cast %v2172 : index to i32
%v2198 = arith.addi %v2196, %v2197 : i32
%v2199 = arith.truncf %v2188 : f64 to f32
%v2200 = arith.extsi %v2198 : i32 to i64
%v2201 = llvm.getelementptr %v2191[%v2200] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2199, %v2201 : f32, !llvm.ptr
%v2202 = arith.addi %v2172, %v2169 : index
cf.br ^b151(%v2202 : index)
^b150(%v2203: index):
%v2204 = arith.addi %v1959, %v1954 : index
cf.br ^b123(%v2204 : index)
^b125(%v2205: index):
%v2206 = llvm.load %v1902 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2207 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2208 = llvm.extractvalue %v2206[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2209 = llvm.insertvalue %v2208, %v2207[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2210 = llvm.extractvalue %v2206[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2211 = llvm.insertvalue %v2210, %v2209[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2212 = llvm.extractvalue %v2206[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2213 = llvm.insertvalue %v2212, %v2211[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2214 = llvm.extractvalue %v2206[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2215 = llvm.insertvalue %v2214, %v2213[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2216 = llvm.extractvalue %v2206[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2217 = llvm.insertvalue %v2216, %v2215[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2218 = llvm.extractvalue %v2206[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2219 = llvm.insertvalue %v2218, %v2217[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2219, %v1908 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2220 = llvm.load %v1908 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2220 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_relu_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2221 = llvm.mlir.constant(1 : i64) : i64
%v2222 = llvm.alloca %v2221 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2223 = llvm.mlir.constant(1 : i64) : i64
%v2224 = llvm.alloca %v2223 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2225 = llvm.mlir.constant(1 : i64) : i64
%v2226 = llvm.alloca %v2225 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2227 = llvm.mlir.constant(1 : i64) : i64
%v2228 = llvm.alloca %v2227 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2229 = llvm.mlir.constant(1 : i64) : i64
%v2230 = llvm.alloca %v2229 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2231 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2232 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2233 = llvm.insertvalue %v2232, %v2231[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2234 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2235 = llvm.insertvalue %v2234, %v2233[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2236 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2237 = llvm.insertvalue %v2236, %v2235[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2238 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2239 = llvm.insertvalue %v2238, %v2237[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2240 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2241 = llvm.insertvalue %v2240, %v2239[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2242 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2243 = llvm.insertvalue %v2242, %v2241[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2243, %v2222 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2244 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2245 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2246 = llvm.insertvalue %v2245, %v2244[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2247 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2248 = llvm.insertvalue %v2247, %v2246[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2249 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2250 = llvm.insertvalue %v2249, %v2248[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2251 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2252 = llvm.insertvalue %v2251, %v2250[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2253 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2254 = llvm.insertvalue %v2253, %v2252[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2255 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2256 = llvm.insertvalue %v2255, %v2254[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2256, %v2224 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2257 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2258 = llvm.getelementptr %v2222[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2259 = llvm.load %v2258 : !llvm.ptr -> i32
%v2260 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2261 = llvm.getelementptr %v2222[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2262 = llvm.load %v2261 : !llvm.ptr -> i32
%v2263 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2264 = llvm.getelementptr %v2222[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2265 = llvm.load %v2264 : !llvm.ptr -> i32
%v2266 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2267 = llvm.getelementptr %v2222[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2268 = llvm.load %v2267 : !llvm.ptr -> i32
%v2269 = func.call @tensor_zeros(%v2259, %v2262, %v2265, %v2268) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2270 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2271 = llvm.extractvalue %v2269[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2272 = llvm.insertvalue %v2271, %v2270[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2273 = llvm.extractvalue %v2269[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2274 = llvm.insertvalue %v2273, %v2272[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2275 = llvm.extractvalue %v2269[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2276 = llvm.insertvalue %v2275, %v2274[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2277 = llvm.extractvalue %v2269[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2278 = llvm.insertvalue %v2277, %v2276[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2279 = llvm.extractvalue %v2269[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2280 = llvm.insertvalue %v2279, %v2278[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2281 = llvm.extractvalue %v2269[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2282 = llvm.insertvalue %v2281, %v2280[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2282, %v2226 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2283 = llvm.load %v2226 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2283, %v2228 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2284 = arith.constant 0 : i32
%v2285 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2286 = llvm.getelementptr %v2222[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2287 = llvm.load %v2286 : !llvm.ptr -> i32
%v2288 = arith.index_cast %v2284 : i32 to index
%v2289 = arith.index_cast %v2287 : i32 to index
%v2290 = arith.cmpi sle, %v2288, %v2289 : index
cf.cond_br %v2290, ^b153, ^b154
^b153:
%v2291 = arith.constant 1 : index
cf.br ^b155(%v2288 : index)
^b155(%v2292: index):
%v2293 = arith.cmpi slt, %v2292, %v2289 : index
cf.cond_br %v2293, ^b156(%v2292 : index), ^b157(%v2292 : index)
^b156(%v2294: index):
%v2295 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2296 = llvm.getelementptr %v2222[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2297 = llvm.load %v2296 : !llvm.ptr -> !llvm.ptr
%v2298 = arith.index_cast %v2294 : index to i64
%v2299 = llvm.getelementptr %v2297[%v2298] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2300 = llvm.load %v2299 : !llvm.ptr -> f32
%v2301 = arith.constant 0.0 : f64
%v2302 = arith.extf %v2300 : f32 to f64
%v2303 = arith.cmpf ogt, %v2302, %v2301 : f64
cf.cond_br %v2303, ^b158, ^b159
^b158:
%v2304 = llvm.load %v2224 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2305 = llvm.getelementptr %v2224[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2306 = llvm.load %v2305 : !llvm.ptr -> !llvm.ptr
%v2307 = arith.index_cast %v2294 : index to i64
%v2308 = llvm.getelementptr %v2306[%v2307] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2309 = llvm.load %v2308 : !llvm.ptr -> f32
%v2310 = llvm.load %v2228 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2311 = llvm.getelementptr %v2228[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2312 = llvm.load %v2311 : !llvm.ptr -> !llvm.ptr
%v2313 = arith.index_cast %v2294 : index to i64
%v2314 = llvm.getelementptr %v2312[%v2313] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2309, %v2314 : f32, !llvm.ptr
cf.br ^b160
^b159:
%v2315 = arith.constant 0.0 : f64
%v2316 = llvm.load %v2228 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2317 = llvm.getelementptr %v2228[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2318 = llvm.load %v2317 : !llvm.ptr -> !llvm.ptr
%v2319 = arith.truncf %v2315 : f64 to f32
%v2320 = arith.index_cast %v2294 : index to i64
%v2321 = llvm.getelementptr %v2318[%v2320] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2319, %v2321 : f32, !llvm.ptr
cf.br ^b160
^b160:
%v2322 = arith.addi %v2294, %v2291 : index
cf.br ^b155(%v2322 : index)
^b154:
%v2323 = arith.constant -1 : index
cf.br ^b161(%v2288 : index)
^b161(%v2324: index):
%v2325 = arith.cmpi sgt, %v2324, %v2289 : index
cf.cond_br %v2325, ^b162(%v2324 : index), ^b157(%v2324 : index)
^b162(%v2326: index):
%v2327 = llvm.load %v2222 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2328 = llvm.getelementptr %v2222[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2329 = llvm.load %v2328 : !llvm.ptr -> !llvm.ptr
%v2330 = arith.index_cast %v2326 : index to i64
%v2331 = llvm.getelementptr %v2329[%v2330] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2332 = llvm.load %v2331 : !llvm.ptr -> f32
%v2333 = arith.constant 0.0 : f64
%v2334 = arith.extf %v2332 : f32 to f64
%v2335 = arith.cmpf ogt, %v2334, %v2333 : f64
cf.cond_br %v2335, ^b163, ^b164
^b163:
%v2336 = llvm.load %v2224 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2337 = llvm.getelementptr %v2224[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2338 = llvm.load %v2337 : !llvm.ptr -> !llvm.ptr
%v2339 = arith.index_cast %v2326 : index to i64
%v2340 = llvm.getelementptr %v2338[%v2339] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2341 = llvm.load %v2340 : !llvm.ptr -> f32
%v2342 = llvm.load %v2228 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2343 = llvm.getelementptr %v2228[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2344 = llvm.load %v2343 : !llvm.ptr -> !llvm.ptr
%v2345 = arith.index_cast %v2326 : index to i64
%v2346 = llvm.getelementptr %v2344[%v2345] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2341, %v2346 : f32, !llvm.ptr
cf.br ^b165
^b164:
%v2347 = arith.constant 0.0 : f64
%v2348 = llvm.load %v2228 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2349 = llvm.getelementptr %v2228[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2350 = llvm.load %v2349 : !llvm.ptr -> !llvm.ptr
%v2351 = arith.truncf %v2347 : f64 to f32
%v2352 = arith.index_cast %v2326 : index to i64
%v2353 = llvm.getelementptr %v2350[%v2352] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2351, %v2353 : f32, !llvm.ptr
cf.br ^b165
^b165:
%v2354 = arith.addi %v2326, %v2323 : index
cf.br ^b161(%v2354 : index)
^b157(%v2355: index):
%v2356 = llvm.load %v2228 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2357 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2358 = llvm.extractvalue %v2356[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2359 = llvm.insertvalue %v2358, %v2357[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2360 = llvm.extractvalue %v2356[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2361 = llvm.insertvalue %v2360, %v2359[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2362 = llvm.extractvalue %v2356[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2363 = llvm.insertvalue %v2362, %v2361[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2364 = llvm.extractvalue %v2356[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2365 = llvm.insertvalue %v2364, %v2363[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2366 = llvm.extractvalue %v2356[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2367 = llvm.insertvalue %v2366, %v2365[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2368 = llvm.extractvalue %v2356[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2369 = llvm.insertvalue %v2368, %v2367[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2369, %v2230 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2370 = llvm.load %v2230 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2370 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sigmoid_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2371 = llvm.mlir.constant(1 : i64) : i64
%v2372 = llvm.alloca %v2371 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2373 = llvm.mlir.constant(1 : i64) : i64
%v2374 = llvm.alloca %v2373 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2375 = llvm.mlir.constant(1 : i64) : i64
%v2376 = llvm.alloca %v2375 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2377 = llvm.mlir.constant(1 : i64) : i64
%v2378 = llvm.alloca %v2377 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2379 = llvm.mlir.constant(1 : i64) : i64
%v2380 = llvm.alloca %v2379 x f32 : (i64) -> !llvm.ptr
%v2381 = llvm.mlir.constant(1 : i64) : i64
%v2382 = llvm.alloca %v2381 x f32 : (i64) -> !llvm.ptr
%v2383 = llvm.mlir.constant(1 : i64) : i64
%v2384 = llvm.alloca %v2383 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2385 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2386 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2387 = llvm.insertvalue %v2386, %v2385[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2388 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2389 = llvm.insertvalue %v2388, %v2387[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2390 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2391 = llvm.insertvalue %v2390, %v2389[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2392 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2393 = llvm.insertvalue %v2392, %v2391[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2394 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2395 = llvm.insertvalue %v2394, %v2393[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2396 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2397 = llvm.insertvalue %v2396, %v2395[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2397, %v2372 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2398 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2399 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2400 = llvm.insertvalue %v2399, %v2398[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2401 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2402 = llvm.insertvalue %v2401, %v2400[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2403 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2404 = llvm.insertvalue %v2403, %v2402[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2405 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2406 = llvm.insertvalue %v2405, %v2404[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2407 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2408 = llvm.insertvalue %v2407, %v2406[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2409 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2410 = llvm.insertvalue %v2409, %v2408[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2410, %v2374 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2411 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2412 = llvm.getelementptr %v2372[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2413 = llvm.load %v2412 : !llvm.ptr -> i32
%v2414 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2415 = llvm.getelementptr %v2372[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2416 = llvm.load %v2415 : !llvm.ptr -> i32
%v2417 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2418 = llvm.getelementptr %v2372[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2419 = llvm.load %v2418 : !llvm.ptr -> i32
%v2420 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2421 = llvm.getelementptr %v2372[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2422 = llvm.load %v2421 : !llvm.ptr -> i32
%v2423 = func.call @tensor_zeros(%v2413, %v2416, %v2419, %v2422) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2424 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2425 = llvm.extractvalue %v2423[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2426 = llvm.insertvalue %v2425, %v2424[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2427 = llvm.extractvalue %v2423[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2428 = llvm.insertvalue %v2427, %v2426[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2429 = llvm.extractvalue %v2423[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2430 = llvm.insertvalue %v2429, %v2428[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2431 = llvm.extractvalue %v2423[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2432 = llvm.insertvalue %v2431, %v2430[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2433 = llvm.extractvalue %v2423[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2434 = llvm.insertvalue %v2433, %v2432[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2435 = llvm.extractvalue %v2423[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2436 = llvm.insertvalue %v2435, %v2434[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2436, %v2376 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2437 = llvm.load %v2376 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2437, %v2378 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2438 = arith.constant 0 : i32
%v2439 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2440 = llvm.getelementptr %v2372[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2441 = llvm.load %v2440 : !llvm.ptr -> i32
%v2442 = arith.index_cast %v2438 : i32 to index
%v2443 = arith.index_cast %v2441 : i32 to index
%v2444 = arith.cmpi sle, %v2442, %v2443 : index
cf.cond_br %v2444, ^b166, ^b167
^b166:
%v2445 = arith.constant 1 : index
cf.br ^b168(%v2442 : index)
^b168(%v2446: index):
%v2447 = arith.cmpi slt, %v2446, %v2443 : index
cf.cond_br %v2447, ^b169(%v2446 : index), ^b170(%v2446 : index)
^b169(%v2448: index):
%v2449 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2450 = llvm.getelementptr %v2372[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2451 = llvm.load %v2450 : !llvm.ptr -> !llvm.ptr
%v2452 = arith.index_cast %v2448 : index to i64
%v2453 = llvm.getelementptr %v2451[%v2452] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2454 = llvm.load %v2453 : !llvm.ptr -> f32
llvm.store %v2454, %v2380 : f32, !llvm.ptr
%v2455 = llvm.load %v2374 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2456 = llvm.getelementptr %v2374[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2457 = llvm.load %v2456 : !llvm.ptr -> !llvm.ptr
%v2458 = arith.index_cast %v2448 : index to i64
%v2459 = llvm.getelementptr %v2457[%v2458] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2460 = llvm.load %v2459 : !llvm.ptr -> f32
%v2461 = llvm.load %v2380 : !llvm.ptr -> f32
%v2462 = arith.mulf %v2460, %v2461 : f32
%v2463 = arith.constant 1.0 : f64
%v2464 = llvm.load %v2380 : !llvm.ptr -> f32
%v2465 = arith.extf %v2464 : f32 to f64
%v2466 = arith.subf %v2463, %v2465 : f64
%v2467 = arith.extf %v2462 : f32 to f64
%v2468 = arith.mulf %v2467, %v2466 : f64
%v2469 = llvm.load %v2378 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2470 = llvm.getelementptr %v2378[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2471 = llvm.load %v2470 : !llvm.ptr -> !llvm.ptr
%v2472 = arith.truncf %v2468 : f64 to f32
%v2473 = arith.index_cast %v2448 : index to i64
%v2474 = llvm.getelementptr %v2471[%v2473] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2472, %v2474 : f32, !llvm.ptr
%v2475 = arith.addi %v2448, %v2445 : index
cf.br ^b168(%v2475 : index)
^b167:
%v2476 = arith.constant -1 : index
cf.br ^b171(%v2442 : index)
^b171(%v2477: index):
%v2478 = arith.cmpi sgt, %v2477, %v2443 : index
cf.cond_br %v2478, ^b172(%v2477 : index), ^b170(%v2477 : index)
^b172(%v2479: index):
%v2480 = llvm.load %v2372 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2481 = llvm.getelementptr %v2372[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2482 = llvm.load %v2481 : !llvm.ptr -> !llvm.ptr
%v2483 = arith.index_cast %v2479 : index to i64
%v2484 = llvm.getelementptr %v2482[%v2483] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2485 = llvm.load %v2484 : !llvm.ptr -> f32
llvm.store %v2485, %v2382 : f32, !llvm.ptr
%v2486 = llvm.load %v2374 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2487 = llvm.getelementptr %v2374[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2488 = llvm.load %v2487 : !llvm.ptr -> !llvm.ptr
%v2489 = arith.index_cast %v2479 : index to i64
%v2490 = llvm.getelementptr %v2488[%v2489] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2491 = llvm.load %v2490 : !llvm.ptr -> f32
%v2492 = llvm.load %v2382 : !llvm.ptr -> f32
%v2493 = arith.mulf %v2491, %v2492 : f32
%v2494 = arith.constant 1.0 : f64
%v2495 = llvm.load %v2382 : !llvm.ptr -> f32
%v2496 = arith.extf %v2495 : f32 to f64
%v2497 = arith.subf %v2494, %v2496 : f64
%v2498 = arith.extf %v2493 : f32 to f64
%v2499 = arith.mulf %v2498, %v2497 : f64
%v2500 = llvm.load %v2378 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2501 = llvm.getelementptr %v2378[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2502 = llvm.load %v2501 : !llvm.ptr -> !llvm.ptr
%v2503 = arith.truncf %v2499 : f64 to f32
%v2504 = arith.index_cast %v2479 : index to i64
%v2505 = llvm.getelementptr %v2502[%v2504] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2503, %v2505 : f32, !llvm.ptr
%v2506 = arith.addi %v2479, %v2476 : index
cf.br ^b171(%v2506 : index)
^b170(%v2507: index):
%v2508 = llvm.load %v2378 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2509 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2510 = llvm.extractvalue %v2508[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2511 = llvm.insertvalue %v2510, %v2509[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2512 = llvm.extractvalue %v2508[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2513 = llvm.insertvalue %v2512, %v2511[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2514 = llvm.extractvalue %v2508[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2515 = llvm.insertvalue %v2514, %v2513[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2516 = llvm.extractvalue %v2508[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2517 = llvm.insertvalue %v2516, %v2515[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2518 = llvm.extractvalue %v2508[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2519 = llvm.insertvalue %v2518, %v2517[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2520 = llvm.extractvalue %v2508[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2521 = llvm.insertvalue %v2520, %v2519[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2521, %v2384 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2522 = llvm.load %v2384 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2522 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_tanh_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2523 = llvm.mlir.constant(1 : i64) : i64
%v2524 = llvm.alloca %v2523 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2525 = llvm.mlir.constant(1 : i64) : i64
%v2526 = llvm.alloca %v2525 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2527 = llvm.mlir.constant(1 : i64) : i64
%v2528 = llvm.alloca %v2527 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2529 = llvm.mlir.constant(1 : i64) : i64
%v2530 = llvm.alloca %v2529 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2531 = llvm.mlir.constant(1 : i64) : i64
%v2532 = llvm.alloca %v2531 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2533 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2534 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2535 = llvm.insertvalue %v2534, %v2533[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2536 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2537 = llvm.insertvalue %v2536, %v2535[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2538 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2539 = llvm.insertvalue %v2538, %v2537[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2540 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2541 = llvm.insertvalue %v2540, %v2539[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2542 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2543 = llvm.insertvalue %v2542, %v2541[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2544 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2545 = llvm.insertvalue %v2544, %v2543[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2545, %v2524 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2546 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2547 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2548 = llvm.insertvalue %v2547, %v2546[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2549 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2550 = llvm.insertvalue %v2549, %v2548[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2551 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2552 = llvm.insertvalue %v2551, %v2550[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2553 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2554 = llvm.insertvalue %v2553, %v2552[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2555 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2556 = llvm.insertvalue %v2555, %v2554[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2557 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2558 = llvm.insertvalue %v2557, %v2556[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2558, %v2526 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2559 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2560 = llvm.getelementptr %v2524[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2561 = llvm.load %v2560 : !llvm.ptr -> i32
%v2562 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2563 = llvm.getelementptr %v2524[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2564 = llvm.load %v2563 : !llvm.ptr -> i32
%v2565 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2566 = llvm.getelementptr %v2524[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2567 = llvm.load %v2566 : !llvm.ptr -> i32
%v2568 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2569 = llvm.getelementptr %v2524[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2570 = llvm.load %v2569 : !llvm.ptr -> i32
%v2571 = func.call @tensor_zeros(%v2561, %v2564, %v2567, %v2570) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2572 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2573 = llvm.extractvalue %v2571[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2574 = llvm.insertvalue %v2573, %v2572[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2575 = llvm.extractvalue %v2571[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2576 = llvm.insertvalue %v2575, %v2574[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2577 = llvm.extractvalue %v2571[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2578 = llvm.insertvalue %v2577, %v2576[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2579 = llvm.extractvalue %v2571[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2580 = llvm.insertvalue %v2579, %v2578[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2581 = llvm.extractvalue %v2571[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2582 = llvm.insertvalue %v2581, %v2580[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2583 = llvm.extractvalue %v2571[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2584 = llvm.insertvalue %v2583, %v2582[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2584, %v2528 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2585 = llvm.load %v2528 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2585, %v2530 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2586 = arith.constant 0 : i32
%v2587 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2588 = llvm.getelementptr %v2524[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2589 = llvm.load %v2588 : !llvm.ptr -> i32
%v2590 = arith.index_cast %v2586 : i32 to index
%v2591 = arith.index_cast %v2589 : i32 to index
%v2592 = arith.cmpi sle, %v2590, %v2591 : index
cf.cond_br %v2592, ^b173, ^b174
^b173:
%v2593 = arith.constant 1 : index
cf.br ^b175(%v2590 : index)
^b175(%v2594: index):
%v2595 = arith.cmpi slt, %v2594, %v2591 : index
cf.cond_br %v2595, ^b176(%v2594 : index), ^b177(%v2594 : index)
^b176(%v2596: index):
%v2597 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2598 = llvm.getelementptr %v2524[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2599 = llvm.load %v2598 : !llvm.ptr -> !llvm.ptr
%v2600 = arith.index_cast %v2596 : index to i64
%v2601 = llvm.getelementptr %v2599[%v2600] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2602 = llvm.load %v2601 : !llvm.ptr -> f32
%v2603 = llvm.load %v2526 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2604 = llvm.getelementptr %v2526[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2605 = llvm.load %v2604 : !llvm.ptr -> !llvm.ptr
%v2606 = arith.index_cast %v2596 : index to i64
%v2607 = llvm.getelementptr %v2605[%v2606] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2608 = llvm.load %v2607 : !llvm.ptr -> f32
%v2609 = arith.constant 1.0 : f64
%v2610 = arith.mulf %v2602, %v2602 : f32
%v2611 = arith.extf %v2610 : f32 to f64
%v2612 = arith.subf %v2609, %v2611 : f64
%v2613 = arith.extf %v2608 : f32 to f64
%v2614 = arith.mulf %v2613, %v2612 : f64
%v2615 = llvm.load %v2530 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2616 = llvm.getelementptr %v2530[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2617 = llvm.load %v2616 : !llvm.ptr -> !llvm.ptr
%v2618 = arith.truncf %v2614 : f64 to f32
%v2619 = arith.index_cast %v2596 : index to i64
%v2620 = llvm.getelementptr %v2617[%v2619] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2618, %v2620 : f32, !llvm.ptr
%v2621 = arith.addi %v2596, %v2593 : index
cf.br ^b175(%v2621 : index)
^b174:
%v2622 = arith.constant -1 : index
cf.br ^b178(%v2590 : index)
^b178(%v2623: index):
%v2624 = arith.cmpi sgt, %v2623, %v2591 : index
cf.cond_br %v2624, ^b179(%v2623 : index), ^b177(%v2623 : index)
^b179(%v2625: index):
%v2626 = llvm.load %v2524 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2627 = llvm.getelementptr %v2524[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2628 = llvm.load %v2627 : !llvm.ptr -> !llvm.ptr
%v2629 = arith.index_cast %v2625 : index to i64
%v2630 = llvm.getelementptr %v2628[%v2629] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2631 = llvm.load %v2630 : !llvm.ptr -> f32
%v2632 = llvm.load %v2526 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2633 = llvm.getelementptr %v2526[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2634 = llvm.load %v2633 : !llvm.ptr -> !llvm.ptr
%v2635 = arith.index_cast %v2625 : index to i64
%v2636 = llvm.getelementptr %v2634[%v2635] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2637 = llvm.load %v2636 : !llvm.ptr -> f32
%v2638 = arith.constant 1.0 : f64
%v2639 = arith.mulf %v2631, %v2631 : f32
%v2640 = arith.extf %v2639 : f32 to f64
%v2641 = arith.subf %v2638, %v2640 : f64
%v2642 = arith.extf %v2637 : f32 to f64
%v2643 = arith.mulf %v2642, %v2641 : f64
%v2644 = llvm.load %v2530 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2645 = llvm.getelementptr %v2530[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2646 = llvm.load %v2645 : !llvm.ptr -> !llvm.ptr
%v2647 = arith.truncf %v2643 : f64 to f32
%v2648 = arith.index_cast %v2625 : index to i64
%v2649 = llvm.getelementptr %v2646[%v2648] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2647, %v2649 : f32, !llvm.ptr
%v2650 = arith.addi %v2625, %v2622 : index
cf.br ^b178(%v2650 : index)
^b177(%v2651: index):
%v2652 = llvm.load %v2530 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2653 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2654 = llvm.extractvalue %v2652[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2655 = llvm.insertvalue %v2654, %v2653[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2656 = llvm.extractvalue %v2652[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2657 = llvm.insertvalue %v2656, %v2655[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2658 = llvm.extractvalue %v2652[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2659 = llvm.insertvalue %v2658, %v2657[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2660 = llvm.extractvalue %v2652[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2661 = llvm.insertvalue %v2660, %v2659[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2662 = llvm.extractvalue %v2652[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2663 = llvm.insertvalue %v2662, %v2661[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2664 = llvm.extractvalue %v2652[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2665 = llvm.insertvalue %v2664, %v2663[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2665, %v2532 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2666 = llvm.load %v2532 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2666 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul_backward_a(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2667 = llvm.mlir.constant(1 : i64) : i64
%v2668 = llvm.alloca %v2667 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2669 = llvm.mlir.constant(1 : i64) : i64
%v2670 = llvm.alloca %v2669 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2671 = llvm.mlir.constant(1 : i64) : i64
%v2672 = llvm.alloca %v2671 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2673 = llvm.mlir.constant(1 : i64) : i64
%v2674 = llvm.alloca %v2673 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2675 = llvm.mlir.constant(1 : i64) : i64
%v2676 = llvm.alloca %v2675 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2677 = llvm.mlir.constant(1 : i64) : i64
%v2678 = llvm.alloca %v2677 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2679 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2680 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2681 = llvm.insertvalue %v2680, %v2679[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2682 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2683 = llvm.insertvalue %v2682, %v2681[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2684 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2685 = llvm.insertvalue %v2684, %v2683[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2686 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2687 = llvm.insertvalue %v2686, %v2685[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2688 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2689 = llvm.insertvalue %v2688, %v2687[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2690 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2691 = llvm.insertvalue %v2690, %v2689[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2691, %v2668 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2692 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2693 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2694 = llvm.insertvalue %v2693, %v2692[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2695 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2696 = llvm.insertvalue %v2695, %v2694[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2697 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2698 = llvm.insertvalue %v2697, %v2696[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2699 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2700 = llvm.insertvalue %v2699, %v2698[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2701 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2702 = llvm.insertvalue %v2701, %v2700[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2703 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2704 = llvm.insertvalue %v2703, %v2702[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2704, %v2670 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2705 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2706 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2707 = llvm.insertvalue %v2706, %v2705[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2708 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2709 = llvm.insertvalue %v2708, %v2707[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2710 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2711 = llvm.insertvalue %v2710, %v2709[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2712 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2713 = llvm.insertvalue %v2712, %v2711[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2714 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2715 = llvm.insertvalue %v2714, %v2713[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2716 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2717 = llvm.insertvalue %v2716, %v2715[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2717, %v2672 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2718 = llvm.load %v2668 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2719 = llvm.getelementptr %v2668[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2720 = llvm.load %v2719 : !llvm.ptr -> i32
%v2721 = llvm.load %v2668 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2722 = llvm.getelementptr %v2668[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2723 = llvm.load %v2722 : !llvm.ptr -> i32
%v2724 = llvm.load %v2668 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2725 = llvm.getelementptr %v2668[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2726 = llvm.load %v2725 : !llvm.ptr -> i32
%v2727 = llvm.load %v2668 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2728 = llvm.getelementptr %v2668[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2729 = llvm.load %v2728 : !llvm.ptr -> i32
%v2730 = func.call @tensor_zeros(%v2720, %v2723, %v2726, %v2729) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2731 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2732 = llvm.extractvalue %v2730[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2733 = llvm.insertvalue %v2732, %v2731[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2734 = llvm.extractvalue %v2730[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2735 = llvm.insertvalue %v2734, %v2733[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2736 = llvm.extractvalue %v2730[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2737 = llvm.insertvalue %v2736, %v2735[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2738 = llvm.extractvalue %v2730[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2739 = llvm.insertvalue %v2738, %v2737[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2740 = llvm.extractvalue %v2730[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2741 = llvm.insertvalue %v2740, %v2739[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2742 = llvm.extractvalue %v2730[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2743 = llvm.insertvalue %v2742, %v2741[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2743, %v2674 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2744 = llvm.load %v2674 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2744, %v2676 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2745 = arith.constant 0 : i32
%v2746 = llvm.load %v2668 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2747 = llvm.getelementptr %v2668[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2748 = llvm.load %v2747 : !llvm.ptr -> i32
%v2749 = arith.index_cast %v2745 : i32 to index
%v2750 = arith.index_cast %v2748 : i32 to index
%v2751 = arith.cmpi sle, %v2749, %v2750 : index
cf.cond_br %v2751, ^b180, ^b181
^b180:
%v2752 = arith.constant 1 : index
cf.br ^b182(%v2749 : index)
^b182(%v2753: index):
%v2754 = arith.cmpi slt, %v2753, %v2750 : index
cf.cond_br %v2754, ^b183(%v2753 : index), ^b184(%v2753 : index)
^b183(%v2755: index):
%v2756 = llvm.load %v2672 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2757 = llvm.getelementptr %v2672[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2758 = llvm.load %v2757 : !llvm.ptr -> !llvm.ptr
%v2759 = arith.index_cast %v2755 : index to i64
%v2760 = llvm.getelementptr %v2758[%v2759] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2761 = llvm.load %v2760 : !llvm.ptr -> f32
%v2762 = llvm.load %v2670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2763 = llvm.getelementptr %v2670[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2764 = llvm.load %v2763 : !llvm.ptr -> !llvm.ptr
%v2765 = arith.index_cast %v2755 : index to i64
%v2766 = llvm.getelementptr %v2764[%v2765] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2767 = llvm.load %v2766 : !llvm.ptr -> f32
%v2768 = arith.mulf %v2761, %v2767 : f32
%v2769 = llvm.load %v2676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2770 = llvm.getelementptr %v2676[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2771 = llvm.load %v2770 : !llvm.ptr -> !llvm.ptr
%v2772 = arith.index_cast %v2755 : index to i64
%v2773 = llvm.getelementptr %v2771[%v2772] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2768, %v2773 : f32, !llvm.ptr
%v2774 = arith.addi %v2755, %v2752 : index
cf.br ^b182(%v2774 : index)
^b181:
%v2775 = arith.constant -1 : index
cf.br ^b185(%v2749 : index)
^b185(%v2776: index):
%v2777 = arith.cmpi sgt, %v2776, %v2750 : index
cf.cond_br %v2777, ^b186(%v2776 : index), ^b184(%v2776 : index)
^b186(%v2778: index):
%v2779 = llvm.load %v2672 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2780 = llvm.getelementptr %v2672[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2781 = llvm.load %v2780 : !llvm.ptr -> !llvm.ptr
%v2782 = arith.index_cast %v2778 : index to i64
%v2783 = llvm.getelementptr %v2781[%v2782] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2784 = llvm.load %v2783 : !llvm.ptr -> f32
%v2785 = llvm.load %v2670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2786 = llvm.getelementptr %v2670[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2787 = llvm.load %v2786 : !llvm.ptr -> !llvm.ptr
%v2788 = arith.index_cast %v2778 : index to i64
%v2789 = llvm.getelementptr %v2787[%v2788] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2790 = llvm.load %v2789 : !llvm.ptr -> f32
%v2791 = arith.mulf %v2784, %v2790 : f32
%v2792 = llvm.load %v2676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2793 = llvm.getelementptr %v2676[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2794 = llvm.load %v2793 : !llvm.ptr -> !llvm.ptr
%v2795 = arith.index_cast %v2778 : index to i64
%v2796 = llvm.getelementptr %v2794[%v2795] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2791, %v2796 : f32, !llvm.ptr
%v2797 = arith.addi %v2778, %v2775 : index
cf.br ^b185(%v2797 : index)
^b184(%v2798: index):
%v2799 = llvm.load %v2676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2800 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2801 = llvm.extractvalue %v2799[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2802 = llvm.insertvalue %v2801, %v2800[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2803 = llvm.extractvalue %v2799[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2804 = llvm.insertvalue %v2803, %v2802[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2805 = llvm.extractvalue %v2799[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2806 = llvm.insertvalue %v2805, %v2804[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2807 = llvm.extractvalue %v2799[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2808 = llvm.insertvalue %v2807, %v2806[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2809 = llvm.extractvalue %v2799[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2810 = llvm.insertvalue %v2809, %v2808[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2811 = llvm.extractvalue %v2799[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2812 = llvm.insertvalue %v2811, %v2810[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2812, %v2678 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2813 = llvm.load %v2678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2813 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul_backward_b(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2814 = llvm.mlir.constant(1 : i64) : i64
%v2815 = llvm.alloca %v2814 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2816 = llvm.mlir.constant(1 : i64) : i64
%v2817 = llvm.alloca %v2816 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2818 = llvm.mlir.constant(1 : i64) : i64
%v2819 = llvm.alloca %v2818 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2820 = llvm.mlir.constant(1 : i64) : i64
%v2821 = llvm.alloca %v2820 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2822 = llvm.mlir.constant(1 : i64) : i64
%v2823 = llvm.alloca %v2822 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2824 = llvm.mlir.constant(1 : i64) : i64
%v2825 = llvm.alloca %v2824 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2826 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2827 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2828 = llvm.insertvalue %v2827, %v2826[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2829 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2830 = llvm.insertvalue %v2829, %v2828[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2831 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2832 = llvm.insertvalue %v2831, %v2830[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2833 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2834 = llvm.insertvalue %v2833, %v2832[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2835 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2836 = llvm.insertvalue %v2835, %v2834[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2837 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2838 = llvm.insertvalue %v2837, %v2836[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2838, %v2815 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2839 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2840 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2841 = llvm.insertvalue %v2840, %v2839[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2842 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2843 = llvm.insertvalue %v2842, %v2841[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2844 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2845 = llvm.insertvalue %v2844, %v2843[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2846 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2847 = llvm.insertvalue %v2846, %v2845[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2848 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2849 = llvm.insertvalue %v2848, %v2847[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2850 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2851 = llvm.insertvalue %v2850, %v2849[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2851, %v2817 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2852 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2853 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2854 = llvm.insertvalue %v2853, %v2852[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2855 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2856 = llvm.insertvalue %v2855, %v2854[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2857 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2858 = llvm.insertvalue %v2857, %v2856[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2859 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2860 = llvm.insertvalue %v2859, %v2858[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2861 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2862 = llvm.insertvalue %v2861, %v2860[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2863 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2864 = llvm.insertvalue %v2863, %v2862[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2864, %v2819 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2865 = llvm.load %v2817 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2866 = llvm.getelementptr %v2817[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2867 = llvm.load %v2866 : !llvm.ptr -> i32
%v2868 = llvm.load %v2817 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2869 = llvm.getelementptr %v2817[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2870 = llvm.load %v2869 : !llvm.ptr -> i32
%v2871 = llvm.load %v2817 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2872 = llvm.getelementptr %v2817[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2873 = llvm.load %v2872 : !llvm.ptr -> i32
%v2874 = llvm.load %v2817 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2875 = llvm.getelementptr %v2817[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2876 = llvm.load %v2875 : !llvm.ptr -> i32
%v2877 = func.call @tensor_zeros(%v2867, %v2870, %v2873, %v2876) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2878 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2879 = llvm.extractvalue %v2877[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2880 = llvm.insertvalue %v2879, %v2878[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2881 = llvm.extractvalue %v2877[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2882 = llvm.insertvalue %v2881, %v2880[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2883 = llvm.extractvalue %v2877[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2884 = llvm.insertvalue %v2883, %v2882[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2885 = llvm.extractvalue %v2877[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2886 = llvm.insertvalue %v2885, %v2884[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2887 = llvm.extractvalue %v2877[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2888 = llvm.insertvalue %v2887, %v2886[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2889 = llvm.extractvalue %v2877[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2890 = llvm.insertvalue %v2889, %v2888[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2890, %v2821 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2891 = llvm.load %v2821 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2891, %v2823 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2892 = arith.constant 0 : i32
%v2893 = llvm.load %v2817 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2894 = llvm.getelementptr %v2817[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2895 = llvm.load %v2894 : !llvm.ptr -> i32
%v2896 = arith.index_cast %v2892 : i32 to index
%v2897 = arith.index_cast %v2895 : i32 to index
%v2898 = arith.cmpi sle, %v2896, %v2897 : index
cf.cond_br %v2898, ^b187, ^b188
^b187:
%v2899 = arith.constant 1 : index
cf.br ^b189(%v2896 : index)
^b189(%v2900: index):
%v2901 = arith.cmpi slt, %v2900, %v2897 : index
cf.cond_br %v2901, ^b190(%v2900 : index), ^b191(%v2900 : index)
^b190(%v2902: index):
%v2903 = llvm.load %v2819 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2904 = llvm.getelementptr %v2819[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2905 = llvm.load %v2904 : !llvm.ptr -> !llvm.ptr
%v2906 = arith.index_cast %v2902 : index to i64
%v2907 = llvm.getelementptr %v2905[%v2906] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2908 = llvm.load %v2907 : !llvm.ptr -> f32
%v2909 = llvm.load %v2815 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2910 = llvm.getelementptr %v2815[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2911 = llvm.load %v2910 : !llvm.ptr -> !llvm.ptr
%v2912 = arith.index_cast %v2902 : index to i64
%v2913 = llvm.getelementptr %v2911[%v2912] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2914 = llvm.load %v2913 : !llvm.ptr -> f32
%v2915 = arith.mulf %v2908, %v2914 : f32
%v2916 = llvm.load %v2823 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2917 = llvm.getelementptr %v2823[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2918 = llvm.load %v2917 : !llvm.ptr -> !llvm.ptr
%v2919 = arith.index_cast %v2902 : index to i64
%v2920 = llvm.getelementptr %v2918[%v2919] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2915, %v2920 : f32, !llvm.ptr
%v2921 = arith.addi %v2902, %v2899 : index
cf.br ^b189(%v2921 : index)
^b188:
%v2922 = arith.constant -1 : index
cf.br ^b192(%v2896 : index)
^b192(%v2923: index):
%v2924 = arith.cmpi sgt, %v2923, %v2897 : index
cf.cond_br %v2924, ^b193(%v2923 : index), ^b191(%v2923 : index)
^b193(%v2925: index):
%v2926 = llvm.load %v2819 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2927 = llvm.getelementptr %v2819[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2928 = llvm.load %v2927 : !llvm.ptr -> !llvm.ptr
%v2929 = arith.index_cast %v2925 : index to i64
%v2930 = llvm.getelementptr %v2928[%v2929] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2931 = llvm.load %v2930 : !llvm.ptr -> f32
%v2932 = llvm.load %v2815 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2933 = llvm.getelementptr %v2815[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2934 = llvm.load %v2933 : !llvm.ptr -> !llvm.ptr
%v2935 = arith.index_cast %v2925 : index to i64
%v2936 = llvm.getelementptr %v2934[%v2935] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2937 = llvm.load %v2936 : !llvm.ptr -> f32
%v2938 = arith.mulf %v2931, %v2937 : f32
%v2939 = llvm.load %v2823 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2940 = llvm.getelementptr %v2823[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2941 = llvm.load %v2940 : !llvm.ptr -> !llvm.ptr
%v2942 = arith.index_cast %v2925 : index to i64
%v2943 = llvm.getelementptr %v2941[%v2942] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2938, %v2943 : f32, !llvm.ptr
%v2944 = arith.addi %v2925, %v2922 : index
cf.br ^b192(%v2944 : index)
^b191(%v2945: index):
%v2946 = llvm.load %v2823 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2947 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2948 = llvm.extractvalue %v2946[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2949 = llvm.insertvalue %v2948, %v2947[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2950 = llvm.extractvalue %v2946[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2951 = llvm.insertvalue %v2950, %v2949[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2952 = llvm.extractvalue %v2946[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2953 = llvm.insertvalue %v2952, %v2951[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2954 = llvm.extractvalue %v2946[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2955 = llvm.insertvalue %v2954, %v2953[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2956 = llvm.extractvalue %v2946[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2957 = llvm.insertvalue %v2956, %v2955[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2958 = llvm.extractvalue %v2946[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2959 = llvm.insertvalue %v2958, %v2957[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2959, %v2825 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2960 = llvm.load %v2825 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2960 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_broadcast_add(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2961 = llvm.mlir.constant(1 : i64) : i64
%v2962 = llvm.alloca %v2961 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2963 = llvm.mlir.constant(1 : i64) : i64
%v2964 = llvm.alloca %v2963 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2965 = llvm.mlir.constant(1 : i64) : i64
%v2966 = llvm.alloca %v2965 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2967 = llvm.mlir.constant(1 : i64) : i64
%v2968 = llvm.alloca %v2967 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2969 = llvm.mlir.constant(1 : i64) : i64
%v2970 = llvm.alloca %v2969 x i32 : (i64) -> !llvm.ptr
%v2971 = llvm.mlir.constant(1 : i64) : i64
%v2972 = llvm.alloca %v2971 x i32 : (i64) -> !llvm.ptr
%v2973 = llvm.mlir.constant(1 : i64) : i64
%v2974 = llvm.alloca %v2973 x i32 : (i64) -> !llvm.ptr
%v2975 = llvm.mlir.constant(1 : i64) : i64
%v2976 = llvm.alloca %v2975 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2977 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2978 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2979 = llvm.insertvalue %v2978, %v2977[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2980 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2981 = llvm.insertvalue %v2980, %v2979[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2982 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2983 = llvm.insertvalue %v2982, %v2981[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2984 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2985 = llvm.insertvalue %v2984, %v2983[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2986 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2987 = llvm.insertvalue %v2986, %v2985[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2988 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2989 = llvm.insertvalue %v2988, %v2987[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2989, %v2962 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2990 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2991 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2992 = llvm.insertvalue %v2991, %v2990[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2993 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2994 = llvm.insertvalue %v2993, %v2992[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2995 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2996 = llvm.insertvalue %v2995, %v2994[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2997 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2998 = llvm.insertvalue %v2997, %v2996[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2999 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3000 = llvm.insertvalue %v2999, %v2998[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3001 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3002 = llvm.insertvalue %v3001, %v3000[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3002, %v2964 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3003 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3004 = llvm.getelementptr %v2962[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3005 = llvm.load %v3004 : !llvm.ptr -> i32
%v3006 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3007 = llvm.getelementptr %v2962[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3008 = llvm.load %v3007 : !llvm.ptr -> i32
%v3009 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3010 = llvm.getelementptr %v2962[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3011 = llvm.load %v3010 : !llvm.ptr -> i32
%v3012 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3013 = llvm.getelementptr %v2962[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3014 = llvm.load %v3013 : !llvm.ptr -> i32
%v3015 = func.call @tensor_zeros(%v3005, %v3008, %v3011, %v3014) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3016 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3017 = llvm.extractvalue %v3015[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3018 = llvm.insertvalue %v3017, %v3016[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3019 = llvm.extractvalue %v3015[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3020 = llvm.insertvalue %v3019, %v3018[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3021 = llvm.extractvalue %v3015[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3022 = llvm.insertvalue %v3021, %v3020[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3023 = llvm.extractvalue %v3015[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3024 = llvm.insertvalue %v3023, %v3022[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3025 = llvm.extractvalue %v3015[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3026 = llvm.insertvalue %v3025, %v3024[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3027 = llvm.extractvalue %v3015[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3028 = llvm.insertvalue %v3027, %v3026[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3028, %v2966 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3029 = llvm.load %v2966 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3029, %v2968 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3030 = arith.constant 0 : i32
%v3031 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3032 = llvm.getelementptr %v2962[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3033 = llvm.load %v3032 : !llvm.ptr -> i32
%v3034 = arith.index_cast %v3030 : i32 to index
%v3035 = arith.index_cast %v3033 : i32 to index
%v3036 = arith.cmpi sle, %v3034, %v3035 : index
%v3037 = arith.constant 1 : index
%v3038 = arith.constant -1 : index
%v3039 = arith.select %v3036, %v3037, %v3038 : index
cf.br ^b194(%v3034 : index)
^b194(%v3040: index):
%v3041 = arith.cmpi slt, %v3040, %v3035 : index
%v3042 = arith.cmpi sgt, %v3040, %v3035 : index
%v3043 = arith.select %v3036, %v3041, %v3042 : i1
cf.cond_br %v3043, ^b195(%v3040 : index), ^b196(%v3040 : index)
^b195(%v3044: index):
%v3045 = arith.constant 0 : i32
llvm.store %v3045, %v2970 : i32, !llvm.ptr
%v3046 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3047 = llvm.getelementptr %v2964[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3048 = llvm.load %v3047 : !llvm.ptr -> i32
%v3049 = arith.constant 1 : i32
%v3050 = arith.cmpi sgt, %v3048, %v3049 : i32
cf.cond_br %v3050, ^b197, ^b198
^b197:
%v3051 = arith.index_cast %v3044 : index to i32
llvm.store %v3051, %v2970 : i32, !llvm.ptr
cf.br ^b199
^b198:
cf.br ^b199
^b199:
%v3052 = arith.constant 0 : i32
%v3053 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3054 = llvm.getelementptr %v2962[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3055 = llvm.load %v3054 : !llvm.ptr -> i32
%v3056 = arith.index_cast %v3052 : i32 to index
%v3057 = arith.index_cast %v3055 : i32 to index
%v3058 = arith.cmpi sle, %v3056, %v3057 : index
cf.cond_br %v3058, ^b200, ^b201
^b200:
%v3059 = arith.constant 1 : index
cf.br ^b202(%v3056 : index)
^b202(%v3060: index):
%v3061 = arith.cmpi slt, %v3060, %v3057 : index
cf.cond_br %v3061, ^b203(%v3060 : index), ^b204(%v3060 : index)
^b203(%v3062: index):
%v3063 = arith.constant 0 : i32
llvm.store %v3063, %v2972 : i32, !llvm.ptr
%v3064 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3065 = llvm.getelementptr %v2964[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3066 = llvm.load %v3065 : !llvm.ptr -> i32
%v3067 = arith.constant 1 : i32
%v3068 = arith.cmpi sgt, %v3066, %v3067 : i32
cf.cond_br %v3068, ^b205, ^b206
^b205:
%v3069 = arith.index_cast %v3062 : index to i32
llvm.store %v3069, %v2972 : i32, !llvm.ptr
cf.br ^b207
^b206:
cf.br ^b207
^b207:
%v3070 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3071 = arith.constant 0 : i32
%v3072 = arith.constant 0 : i32
%v3073 = arith.index_cast %v3044 : index to i32
%v3074 = arith.index_cast %v3062 : index to i32
%v3075 = func.call @tensor_idx(%v3070, %v3073, %v3074, %v3071, %v3072) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3076 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3077 = llvm.load %v2970 : !llvm.ptr -> i32
%v3078 = llvm.load %v2972 : !llvm.ptr -> i32
%v3079 = arith.constant 0 : i32
%v3080 = arith.constant 0 : i32
%v3081 = func.call @tensor_idx(%v3076, %v3077, %v3078, %v3079, %v3080) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3082 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3083 = llvm.getelementptr %v2962[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3084 = llvm.load %v3083 : !llvm.ptr -> !llvm.ptr
%v3085 = arith.extsi %v3075 : i32 to i64
%v3086 = llvm.getelementptr %v3084[%v3085] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3087 = llvm.load %v3086 : !llvm.ptr -> f32
%v3088 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3089 = llvm.getelementptr %v2964[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3090 = llvm.load %v3089 : !llvm.ptr -> !llvm.ptr
%v3091 = arith.extsi %v3081 : i32 to i64
%v3092 = llvm.getelementptr %v3090[%v3091] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3093 = llvm.load %v3092 : !llvm.ptr -> f32
%v3094 = arith.addf %v3087, %v3093 : f32
%v3095 = llvm.load %v2968 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3096 = llvm.getelementptr %v2968[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3097 = llvm.load %v3096 : !llvm.ptr -> !llvm.ptr
%v3098 = arith.extsi %v3075 : i32 to i64
%v3099 = llvm.getelementptr %v3097[%v3098] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3094, %v3099 : f32, !llvm.ptr
%v3100 = arith.addi %v3062, %v3059 : index
cf.br ^b202(%v3100 : index)
^b201:
%v3101 = arith.constant -1 : index
cf.br ^b208(%v3056 : index)
^b208(%v3102: index):
%v3103 = arith.cmpi sgt, %v3102, %v3057 : index
cf.cond_br %v3103, ^b209(%v3102 : index), ^b204(%v3102 : index)
^b209(%v3104: index):
%v3105 = arith.constant 0 : i32
llvm.store %v3105, %v2974 : i32, !llvm.ptr
%v3106 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3107 = llvm.getelementptr %v2964[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3108 = llvm.load %v3107 : !llvm.ptr -> i32
%v3109 = arith.constant 1 : i32
%v3110 = arith.cmpi sgt, %v3108, %v3109 : i32
cf.cond_br %v3110, ^b210, ^b211
^b210:
%v3111 = arith.index_cast %v3104 : index to i32
llvm.store %v3111, %v2974 : i32, !llvm.ptr
cf.br ^b212
^b211:
cf.br ^b212
^b212:
%v3112 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3113 = arith.constant 0 : i32
%v3114 = arith.constant 0 : i32
%v3115 = arith.index_cast %v3044 : index to i32
%v3116 = arith.index_cast %v3104 : index to i32
%v3117 = func.call @tensor_idx(%v3112, %v3115, %v3116, %v3113, %v3114) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3118 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3119 = llvm.load %v2970 : !llvm.ptr -> i32
%v3120 = llvm.load %v2974 : !llvm.ptr -> i32
%v3121 = arith.constant 0 : i32
%v3122 = arith.constant 0 : i32
%v3123 = func.call @tensor_idx(%v3118, %v3119, %v3120, %v3121, %v3122) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3124 = llvm.load %v2962 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3125 = llvm.getelementptr %v2962[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3126 = llvm.load %v3125 : !llvm.ptr -> !llvm.ptr
%v3127 = arith.extsi %v3117 : i32 to i64
%v3128 = llvm.getelementptr %v3126[%v3127] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3129 = llvm.load %v3128 : !llvm.ptr -> f32
%v3130 = llvm.load %v2964 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3131 = llvm.getelementptr %v2964[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3132 = llvm.load %v3131 : !llvm.ptr -> !llvm.ptr
%v3133 = arith.extsi %v3123 : i32 to i64
%v3134 = llvm.getelementptr %v3132[%v3133] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3135 = llvm.load %v3134 : !llvm.ptr -> f32
%v3136 = arith.addf %v3129, %v3135 : f32
%v3137 = llvm.load %v2968 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3138 = llvm.getelementptr %v2968[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3139 = llvm.load %v3138 : !llvm.ptr -> !llvm.ptr
%v3140 = arith.extsi %v3117 : i32 to i64
%v3141 = llvm.getelementptr %v3139[%v3140] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3136, %v3141 : f32, !llvm.ptr
%v3142 = arith.addi %v3104, %v3101 : index
cf.br ^b208(%v3142 : index)
^b204(%v3143: index):
%v3144 = arith.addi %v3044, %v3039 : index
cf.br ^b194(%v3144 : index)
^b196(%v3145: index):
%v3146 = llvm.load %v2968 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3147 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3148 = llvm.extractvalue %v3146[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3149 = llvm.insertvalue %v3148, %v3147[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3150 = llvm.extractvalue %v3146[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3151 = llvm.insertvalue %v3150, %v3149[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3152 = llvm.extractvalue %v3146[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3153 = llvm.insertvalue %v3152, %v3151[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3154 = llvm.extractvalue %v3146[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3155 = llvm.insertvalue %v3154, %v3153[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3156 = llvm.extractvalue %v3146[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3157 = llvm.insertvalue %v3156, %v3155[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3158 = llvm.extractvalue %v3146[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3159 = llvm.insertvalue %v3158, %v3157[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3159, %v2976 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3160 = llvm.load %v2976 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3160 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3161 = llvm.mlir.constant(1 : i64) : i64
%v3162 = llvm.alloca %v3161 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3163 = llvm.mlir.constant(1 : i64) : i64
%v3164 = llvm.alloca %v3163 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3165 = llvm.mlir.constant(1 : i64) : i64
%v3166 = llvm.alloca %v3165 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3167 = llvm.mlir.constant(1 : i64) : i64
%v3168 = llvm.alloca %v3167 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3169 = llvm.mlir.constant(1 : i64) : i64
%v3170 = llvm.alloca %v3169 x f32 : (i64) -> !llvm.ptr
%v3171 = llvm.mlir.constant(1 : i64) : i64
%v3172 = llvm.alloca %v3171 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3173 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3174 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3175 = llvm.insertvalue %v3174, %v3173[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3176 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3177 = llvm.insertvalue %v3176, %v3175[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3178 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3179 = llvm.insertvalue %v3178, %v3177[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3180 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3181 = llvm.insertvalue %v3180, %v3179[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3182 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3183 = llvm.insertvalue %v3182, %v3181[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3184 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3185 = llvm.insertvalue %v3184, %v3183[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3185, %v3162 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3186 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3187 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3188 = llvm.insertvalue %v3187, %v3186[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3189 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3190 = llvm.insertvalue %v3189, %v3188[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3191 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3192 = llvm.insertvalue %v3191, %v3190[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3193 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3194 = llvm.insertvalue %v3193, %v3192[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3195 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3196 = llvm.insertvalue %v3195, %v3194[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3197 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3198 = llvm.insertvalue %v3197, %v3196[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3198, %v3164 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3199 = llvm.load %v3162 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3200 = llvm.getelementptr %v3162[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3201 = llvm.load %v3200 : !llvm.ptr -> i32
%v3202 = llvm.load %v3162 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3203 = llvm.getelementptr %v3162[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3204 = llvm.load %v3203 : !llvm.ptr -> i32
%v3205 = llvm.load %v3164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3206 = llvm.getelementptr %v3164[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3207 = llvm.load %v3206 : !llvm.ptr -> i32
%v3208 = arith.constant 1 : i32
%v3209 = arith.constant 1 : i32
%v3210 = func.call @tensor_zeros(%v3201, %v3207, %v3208, %v3209) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3211 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3212 = llvm.extractvalue %v3210[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3213 = llvm.insertvalue %v3212, %v3211[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3214 = llvm.extractvalue %v3210[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3215 = llvm.insertvalue %v3214, %v3213[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3216 = llvm.extractvalue %v3210[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3217 = llvm.insertvalue %v3216, %v3215[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3218 = llvm.extractvalue %v3210[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3219 = llvm.insertvalue %v3218, %v3217[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3220 = llvm.extractvalue %v3210[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3221 = llvm.insertvalue %v3220, %v3219[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3222 = llvm.extractvalue %v3210[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3223 = llvm.insertvalue %v3222, %v3221[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3223, %v3166 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3224 = llvm.load %v3166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3224, %v3168 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3225 = arith.constant 0 : i32
%v3226 = arith.index_cast %v3225 : i32 to index
%v3227 = arith.index_cast %v3201 : i32 to index
%v3228 = arith.cmpi sle, %v3226, %v3227 : index
%v3229 = arith.constant 1 : index
%v3230 = arith.constant -1 : index
%v3231 = arith.select %v3228, %v3229, %v3230 : index
cf.br ^b213(%v3226 : index)
^b213(%v3232: index):
%v3233 = arith.cmpi slt, %v3232, %v3227 : index
%v3234 = arith.cmpi sgt, %v3232, %v3227 : index
%v3235 = arith.select %v3228, %v3233, %v3234 : i1
cf.cond_br %v3235, ^b214(%v3232 : index), ^b215(%v3232 : index)
^b214(%v3236: index):
%v3237 = arith.constant 0 : i32
%v3238 = arith.index_cast %v3237 : i32 to index
%v3239 = arith.index_cast %v3207 : i32 to index
%v3240 = arith.cmpi sle, %v3238, %v3239 : index
%v3241 = arith.constant 1 : index
%v3242 = arith.constant -1 : index
%v3243 = arith.select %v3240, %v3241, %v3242 : index
cf.br ^b216(%v3238 : index)
^b216(%v3244: index):
%v3245 = arith.cmpi slt, %v3244, %v3239 : index
%v3246 = arith.cmpi sgt, %v3244, %v3239 : index
%v3247 = arith.select %v3240, %v3245, %v3246 : i1
cf.cond_br %v3247, ^b217(%v3244 : index), ^b218(%v3244 : index)
^b217(%v3248: index):
%v3249 = arith.constant 0.0 : f64
%v3250 = arith.truncf %v3249 : f64 to f32
llvm.store %v3250, %v3170 : f32, !llvm.ptr
%v3251 = arith.constant 0 : i32
%v3252 = arith.index_cast %v3251 : i32 to index
%v3253 = arith.index_cast %v3204 : i32 to index
%v3254 = arith.cmpi sle, %v3252, %v3253 : index
cf.cond_br %v3254, ^b219, ^b220
^b219:
%v3255 = arith.constant 1 : index
cf.br ^b221(%v3252 : index)
^b221(%v3256: index):
%v3257 = arith.cmpi slt, %v3256, %v3253 : index
cf.cond_br %v3257, ^b222(%v3256 : index), ^b223(%v3256 : index)
^b222(%v3258: index):
%v3259 = llvm.load %v3170 : !llvm.ptr -> f32
%v3260 = llvm.load %v3162 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3261 = llvm.getelementptr %v3162[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3262 = llvm.load %v3261 : !llvm.ptr -> !llvm.ptr
%v3263 = arith.index_cast %v3236 : index to i32
%v3264 = arith.muli %v3263, %v3204 : i32
%v3265 = arith.index_cast %v3258 : index to i32
%v3266 = arith.addi %v3264, %v3265 : i32
%v3267 = arith.extsi %v3266 : i32 to i64
%v3268 = llvm.getelementptr %v3262[%v3267] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3269 = llvm.load %v3268 : !llvm.ptr -> f32
%v3270 = llvm.load %v3164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3271 = llvm.getelementptr %v3164[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3272 = llvm.load %v3271 : !llvm.ptr -> !llvm.ptr
%v3273 = arith.index_cast %v3258 : index to i32
%v3274 = arith.muli %v3273, %v3207 : i32
%v3275 = arith.index_cast %v3248 : index to i32
%v3276 = arith.addi %v3274, %v3275 : i32
%v3277 = arith.extsi %v3276 : i32 to i64
%v3278 = llvm.getelementptr %v3272[%v3277] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3279 = llvm.load %v3278 : !llvm.ptr -> f32
%v3280 = llvm.intr.fmuladd(%v3269, %v3279, %v3259) : (f32, f32, f32) -> f32
llvm.store %v3280, %v3170 : f32, !llvm.ptr
%v3281 = arith.addi %v3258, %v3255 : index
cf.br ^b221(%v3281 : index)
^b220:
%v3282 = arith.constant -1 : index
cf.br ^b224(%v3252 : index)
^b224(%v3283: index):
%v3284 = arith.cmpi sgt, %v3283, %v3253 : index
cf.cond_br %v3284, ^b225(%v3283 : index), ^b223(%v3283 : index)
^b225(%v3285: index):
%v3286 = llvm.load %v3170 : !llvm.ptr -> f32
%v3287 = llvm.load %v3162 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3288 = llvm.getelementptr %v3162[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3289 = llvm.load %v3288 : !llvm.ptr -> !llvm.ptr
%v3290 = arith.index_cast %v3236 : index to i32
%v3291 = arith.muli %v3290, %v3204 : i32
%v3292 = arith.index_cast %v3285 : index to i32
%v3293 = arith.addi %v3291, %v3292 : i32
%v3294 = arith.extsi %v3293 : i32 to i64
%v3295 = llvm.getelementptr %v3289[%v3294] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3296 = llvm.load %v3295 : !llvm.ptr -> f32
%v3297 = llvm.load %v3164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3298 = llvm.getelementptr %v3164[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3299 = llvm.load %v3298 : !llvm.ptr -> !llvm.ptr
%v3300 = arith.index_cast %v3285 : index to i32
%v3301 = arith.muli %v3300, %v3207 : i32
%v3302 = arith.index_cast %v3248 : index to i32
%v3303 = arith.addi %v3301, %v3302 : i32
%v3304 = arith.extsi %v3303 : i32 to i64
%v3305 = llvm.getelementptr %v3299[%v3304] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3306 = llvm.load %v3305 : !llvm.ptr -> f32
%v3307 = llvm.intr.fmuladd(%v3296, %v3306, %v3286) : (f32, f32, f32) -> f32
llvm.store %v3307, %v3170 : f32, !llvm.ptr
%v3308 = arith.addi %v3285, %v3282 : index
cf.br ^b224(%v3308 : index)
^b223(%v3309: index):
%v3310 = llvm.load %v3170 : !llvm.ptr -> f32
%v3311 = llvm.load %v3168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3312 = llvm.getelementptr %v3168[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3313 = llvm.load %v3312 : !llvm.ptr -> !llvm.ptr
%v3314 = arith.index_cast %v3236 : index to i32
%v3315 = arith.muli %v3314, %v3207 : i32
%v3316 = arith.index_cast %v3248 : index to i32
%v3317 = arith.addi %v3315, %v3316 : i32
%v3318 = arith.extsi %v3317 : i32 to i64
%v3319 = llvm.getelementptr %v3313[%v3318] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3310, %v3319 : f32, !llvm.ptr
%v3320 = arith.addi %v3248, %v3243 : index
cf.br ^b216(%v3320 : index)
^b218(%v3321: index):
%v3322 = arith.addi %v3236, %v3231 : index
cf.br ^b213(%v3322 : index)
^b215(%v3323: index):
%v3324 = llvm.load %v3168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3325 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3326 = llvm.extractvalue %v3324[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3327 = llvm.insertvalue %v3326, %v3325[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3328 = llvm.extractvalue %v3324[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3329 = llvm.insertvalue %v3328, %v3327[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3330 = llvm.extractvalue %v3324[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3331 = llvm.insertvalue %v3330, %v3329[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3332 = llvm.extractvalue %v3324[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3333 = llvm.insertvalue %v3332, %v3331[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3334 = llvm.extractvalue %v3324[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3335 = llvm.insertvalue %v3334, %v3333[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3336 = llvm.extractvalue %v3324[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3337 = llvm.insertvalue %v3336, %v3335[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3337, %v3172 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3338 = llvm.load %v3172 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3338 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul_backward_a(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3339 = llvm.mlir.constant(1 : i64) : i64
%v3340 = llvm.alloca %v3339 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3341 = llvm.mlir.constant(1 : i64) : i64
%v3342 = llvm.alloca %v3341 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3343 = llvm.mlir.constant(1 : i64) : i64
%v3344 = llvm.alloca %v3343 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3345 = llvm.mlir.constant(1 : i64) : i64
%v3346 = llvm.alloca %v3345 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3347 = llvm.mlir.constant(1 : i64) : i64
%v3348 = llvm.alloca %v3347 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3349 = llvm.mlir.constant(1 : i64) : i64
%v3350 = llvm.alloca %v3349 x f32 : (i64) -> !llvm.ptr
%v3351 = llvm.mlir.constant(1 : i64) : i64
%v3352 = llvm.alloca %v3351 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3353 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3354 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3355 = llvm.insertvalue %v3354, %v3353[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3356 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3357 = llvm.insertvalue %v3356, %v3355[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3358 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3359 = llvm.insertvalue %v3358, %v3357[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3360 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3361 = llvm.insertvalue %v3360, %v3359[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3362 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3363 = llvm.insertvalue %v3362, %v3361[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3364 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3365 = llvm.insertvalue %v3364, %v3363[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3365, %v3340 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3366 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3367 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3368 = llvm.insertvalue %v3367, %v3366[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3369 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3370 = llvm.insertvalue %v3369, %v3368[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3371 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3372 = llvm.insertvalue %v3371, %v3370[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3373 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3374 = llvm.insertvalue %v3373, %v3372[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3375 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3376 = llvm.insertvalue %v3375, %v3374[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3377 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3378 = llvm.insertvalue %v3377, %v3376[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3378, %v3342 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3379 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3380 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3381 = llvm.insertvalue %v3380, %v3379[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3382 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3383 = llvm.insertvalue %v3382, %v3381[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3384 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3385 = llvm.insertvalue %v3384, %v3383[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3386 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3387 = llvm.insertvalue %v3386, %v3385[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3388 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3389 = llvm.insertvalue %v3388, %v3387[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3390 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3391 = llvm.insertvalue %v3390, %v3389[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3391, %v3344 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3392 = llvm.load %v3344 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3393 = llvm.getelementptr %v3344[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3394 = llvm.load %v3393 : !llvm.ptr -> i32
%v3395 = llvm.load %v3344 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3396 = llvm.getelementptr %v3344[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3397 = llvm.load %v3396 : !llvm.ptr -> i32
%v3398 = llvm.load %v3340 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3399 = llvm.getelementptr %v3340[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3400 = llvm.load %v3399 : !llvm.ptr -> i32
%v3401 = arith.constant 1 : i32
%v3402 = arith.constant 1 : i32
%v3403 = func.call @tensor_zeros(%v3394, %v3400, %v3401, %v3402) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3404 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3405 = llvm.extractvalue %v3403[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3406 = llvm.insertvalue %v3405, %v3404[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3407 = llvm.extractvalue %v3403[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3408 = llvm.insertvalue %v3407, %v3406[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3409 = llvm.extractvalue %v3403[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3410 = llvm.insertvalue %v3409, %v3408[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3411 = llvm.extractvalue %v3403[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3412 = llvm.insertvalue %v3411, %v3410[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3413 = llvm.extractvalue %v3403[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3414 = llvm.insertvalue %v3413, %v3412[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3415 = llvm.extractvalue %v3403[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3416 = llvm.insertvalue %v3415, %v3414[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3416, %v3346 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3417 = llvm.load %v3346 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3417, %v3348 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3418 = arith.constant 0 : i32
%v3419 = arith.index_cast %v3418 : i32 to index
%v3420 = arith.index_cast %v3394 : i32 to index
%v3421 = arith.cmpi sle, %v3419, %v3420 : index
%v3422 = arith.constant 1 : index
%v3423 = arith.constant -1 : index
%v3424 = arith.select %v3421, %v3422, %v3423 : index
cf.br ^b226(%v3419 : index)
^b226(%v3425: index):
%v3426 = arith.cmpi slt, %v3425, %v3420 : index
%v3427 = arith.cmpi sgt, %v3425, %v3420 : index
%v3428 = arith.select %v3421, %v3426, %v3427 : i1
cf.cond_br %v3428, ^b227(%v3425 : index), ^b228(%v3425 : index)
^b227(%v3429: index):
%v3430 = arith.constant 0 : i32
%v3431 = arith.index_cast %v3430 : i32 to index
%v3432 = arith.index_cast %v3400 : i32 to index
%v3433 = arith.cmpi sle, %v3431, %v3432 : index
%v3434 = arith.constant 1 : index
%v3435 = arith.constant -1 : index
%v3436 = arith.select %v3433, %v3434, %v3435 : index
cf.br ^b229(%v3431 : index)
^b229(%v3437: index):
%v3438 = arith.cmpi slt, %v3437, %v3432 : index
%v3439 = arith.cmpi sgt, %v3437, %v3432 : index
%v3440 = arith.select %v3433, %v3438, %v3439 : i1
cf.cond_br %v3440, ^b230(%v3437 : index), ^b231(%v3437 : index)
^b230(%v3441: index):
%v3442 = arith.constant 0.0 : f64
%v3443 = arith.truncf %v3442 : f64 to f32
llvm.store %v3443, %v3350 : f32, !llvm.ptr
%v3444 = arith.constant 0 : i32
%v3445 = arith.index_cast %v3444 : i32 to index
%v3446 = arith.index_cast %v3397 : i32 to index
%v3447 = arith.cmpi sle, %v3445, %v3446 : index
cf.cond_br %v3447, ^b232, ^b233
^b232:
%v3448 = arith.constant 1 : index
cf.br ^b234(%v3445 : index)
^b234(%v3449: index):
%v3450 = arith.cmpi slt, %v3449, %v3446 : index
cf.cond_br %v3450, ^b235(%v3449 : index), ^b236(%v3449 : index)
^b235(%v3451: index):
%v3452 = llvm.load %v3350 : !llvm.ptr -> f32
%v3453 = llvm.load %v3344 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3454 = llvm.getelementptr %v3344[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3455 = llvm.load %v3454 : !llvm.ptr -> !llvm.ptr
%v3456 = arith.index_cast %v3429 : index to i32
%v3457 = arith.muli %v3456, %v3397 : i32
%v3458 = arith.index_cast %v3451 : index to i32
%v3459 = arith.addi %v3457, %v3458 : i32
%v3460 = arith.extsi %v3459 : i32 to i64
%v3461 = llvm.getelementptr %v3455[%v3460] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3462 = llvm.load %v3461 : !llvm.ptr -> f32
%v3463 = llvm.load %v3342 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3464 = llvm.getelementptr %v3342[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3465 = llvm.load %v3464 : !llvm.ptr -> !llvm.ptr
%v3466 = arith.index_cast %v3441 : index to i32
%v3467 = arith.muli %v3466, %v3397 : i32
%v3468 = arith.index_cast %v3451 : index to i32
%v3469 = arith.addi %v3467, %v3468 : i32
%v3470 = arith.extsi %v3469 : i32 to i64
%v3471 = llvm.getelementptr %v3465[%v3470] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3472 = llvm.load %v3471 : !llvm.ptr -> f32
%v3473 = llvm.intr.fmuladd(%v3462, %v3472, %v3452) : (f32, f32, f32) -> f32
llvm.store %v3473, %v3350 : f32, !llvm.ptr
%v3474 = arith.addi %v3451, %v3448 : index
cf.br ^b234(%v3474 : index)
^b233:
%v3475 = arith.constant -1 : index
cf.br ^b237(%v3445 : index)
^b237(%v3476: index):
%v3477 = arith.cmpi sgt, %v3476, %v3446 : index
cf.cond_br %v3477, ^b238(%v3476 : index), ^b236(%v3476 : index)
^b238(%v3478: index):
%v3479 = llvm.load %v3350 : !llvm.ptr -> f32
%v3480 = llvm.load %v3344 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3481 = llvm.getelementptr %v3344[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3482 = llvm.load %v3481 : !llvm.ptr -> !llvm.ptr
%v3483 = arith.index_cast %v3429 : index to i32
%v3484 = arith.muli %v3483, %v3397 : i32
%v3485 = arith.index_cast %v3478 : index to i32
%v3486 = arith.addi %v3484, %v3485 : i32
%v3487 = arith.extsi %v3486 : i32 to i64
%v3488 = llvm.getelementptr %v3482[%v3487] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3489 = llvm.load %v3488 : !llvm.ptr -> f32
%v3490 = llvm.load %v3342 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3491 = llvm.getelementptr %v3342[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3492 = llvm.load %v3491 : !llvm.ptr -> !llvm.ptr
%v3493 = arith.index_cast %v3441 : index to i32
%v3494 = arith.muli %v3493, %v3397 : i32
%v3495 = arith.index_cast %v3478 : index to i32
%v3496 = arith.addi %v3494, %v3495 : i32
%v3497 = arith.extsi %v3496 : i32 to i64
%v3498 = llvm.getelementptr %v3492[%v3497] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3499 = llvm.load %v3498 : !llvm.ptr -> f32
%v3500 = llvm.intr.fmuladd(%v3489, %v3499, %v3479) : (f32, f32, f32) -> f32
llvm.store %v3500, %v3350 : f32, !llvm.ptr
%v3501 = arith.addi %v3478, %v3475 : index
cf.br ^b237(%v3501 : index)
^b236(%v3502: index):
%v3503 = llvm.load %v3350 : !llvm.ptr -> f32
%v3504 = llvm.load %v3348 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3505 = llvm.getelementptr %v3348[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3506 = llvm.load %v3505 : !llvm.ptr -> !llvm.ptr
%v3507 = arith.index_cast %v3429 : index to i32
%v3508 = arith.muli %v3507, %v3400 : i32
%v3509 = arith.index_cast %v3441 : index to i32
%v3510 = arith.addi %v3508, %v3509 : i32
%v3511 = arith.extsi %v3510 : i32 to i64
%v3512 = llvm.getelementptr %v3506[%v3511] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3503, %v3512 : f32, !llvm.ptr
%v3513 = arith.addi %v3441, %v3436 : index
cf.br ^b229(%v3513 : index)
^b231(%v3514: index):
%v3515 = arith.addi %v3429, %v3424 : index
cf.br ^b226(%v3515 : index)
^b228(%v3516: index):
%v3517 = llvm.load %v3348 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3518 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3519 = llvm.extractvalue %v3517[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3520 = llvm.insertvalue %v3519, %v3518[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3521 = llvm.extractvalue %v3517[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3522 = llvm.insertvalue %v3521, %v3520[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3523 = llvm.extractvalue %v3517[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3524 = llvm.insertvalue %v3523, %v3522[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3525 = llvm.extractvalue %v3517[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3526 = llvm.insertvalue %v3525, %v3524[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3527 = llvm.extractvalue %v3517[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3528 = llvm.insertvalue %v3527, %v3526[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3529 = llvm.extractvalue %v3517[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3530 = llvm.insertvalue %v3529, %v3528[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3530, %v3352 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3531 = llvm.load %v3352 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3531 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul_backward_b(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3532 = llvm.mlir.constant(1 : i64) : i64
%v3533 = llvm.alloca %v3532 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3534 = llvm.mlir.constant(1 : i64) : i64
%v3535 = llvm.alloca %v3534 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3536 = llvm.mlir.constant(1 : i64) : i64
%v3537 = llvm.alloca %v3536 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3538 = llvm.mlir.constant(1 : i64) : i64
%v3539 = llvm.alloca %v3538 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3540 = llvm.mlir.constant(1 : i64) : i64
%v3541 = llvm.alloca %v3540 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3542 = llvm.mlir.constant(1 : i64) : i64
%v3543 = llvm.alloca %v3542 x f32 : (i64) -> !llvm.ptr
%v3544 = llvm.mlir.constant(1 : i64) : i64
%v3545 = llvm.alloca %v3544 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3546 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3547 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3548 = llvm.insertvalue %v3547, %v3546[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3549 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3550 = llvm.insertvalue %v3549, %v3548[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3551 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3552 = llvm.insertvalue %v3551, %v3550[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3553 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3554 = llvm.insertvalue %v3553, %v3552[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3555 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3556 = llvm.insertvalue %v3555, %v3554[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3557 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3558 = llvm.insertvalue %v3557, %v3556[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3558, %v3533 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3559 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3560 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3561 = llvm.insertvalue %v3560, %v3559[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3562 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3563 = llvm.insertvalue %v3562, %v3561[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3564 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3565 = llvm.insertvalue %v3564, %v3563[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3566 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3567 = llvm.insertvalue %v3566, %v3565[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3568 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3569 = llvm.insertvalue %v3568, %v3567[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3570 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3571 = llvm.insertvalue %v3570, %v3569[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3571, %v3535 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3572 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3573 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3574 = llvm.insertvalue %v3573, %v3572[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3575 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3576 = llvm.insertvalue %v3575, %v3574[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3577 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3578 = llvm.insertvalue %v3577, %v3576[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3579 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3580 = llvm.insertvalue %v3579, %v3578[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3581 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3582 = llvm.insertvalue %v3581, %v3580[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3583 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3584 = llvm.insertvalue %v3583, %v3582[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3584, %v3537 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3585 = llvm.load %v3533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3586 = llvm.getelementptr %v3533[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3587 = llvm.load %v3586 : !llvm.ptr -> i32
%v3588 = llvm.load %v3533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3589 = llvm.getelementptr %v3533[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3590 = llvm.load %v3589 : !llvm.ptr -> i32
%v3591 = llvm.load %v3537 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3592 = llvm.getelementptr %v3537[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3593 = llvm.load %v3592 : !llvm.ptr -> i32
%v3594 = arith.constant 1 : i32
%v3595 = arith.constant 1 : i32
%v3596 = func.call @tensor_zeros(%v3590, %v3593, %v3594, %v3595) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3597 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3598 = llvm.extractvalue %v3596[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3599 = llvm.insertvalue %v3598, %v3597[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3600 = llvm.extractvalue %v3596[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3601 = llvm.insertvalue %v3600, %v3599[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3602 = llvm.extractvalue %v3596[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3603 = llvm.insertvalue %v3602, %v3601[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3604 = llvm.extractvalue %v3596[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3605 = llvm.insertvalue %v3604, %v3603[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3606 = llvm.extractvalue %v3596[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3607 = llvm.insertvalue %v3606, %v3605[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3608 = llvm.extractvalue %v3596[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3609 = llvm.insertvalue %v3608, %v3607[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3609, %v3539 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3610 = llvm.load %v3539 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3610, %v3541 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3611 = arith.constant 0 : i32
%v3612 = arith.index_cast %v3611 : i32 to index
%v3613 = arith.index_cast %v3590 : i32 to index
%v3614 = arith.cmpi sle, %v3612, %v3613 : index
%v3615 = arith.constant 1 : index
%v3616 = arith.constant -1 : index
%v3617 = arith.select %v3614, %v3615, %v3616 : index
cf.br ^b239(%v3612 : index)
^b239(%v3618: index):
%v3619 = arith.cmpi slt, %v3618, %v3613 : index
%v3620 = arith.cmpi sgt, %v3618, %v3613 : index
%v3621 = arith.select %v3614, %v3619, %v3620 : i1
cf.cond_br %v3621, ^b240(%v3618 : index), ^b241(%v3618 : index)
^b240(%v3622: index):
%v3623 = arith.constant 0 : i32
%v3624 = arith.index_cast %v3623 : i32 to index
%v3625 = arith.index_cast %v3593 : i32 to index
%v3626 = arith.cmpi sle, %v3624, %v3625 : index
%v3627 = arith.constant 1 : index
%v3628 = arith.constant -1 : index
%v3629 = arith.select %v3626, %v3627, %v3628 : index
cf.br ^b242(%v3624 : index)
^b242(%v3630: index):
%v3631 = arith.cmpi slt, %v3630, %v3625 : index
%v3632 = arith.cmpi sgt, %v3630, %v3625 : index
%v3633 = arith.select %v3626, %v3631, %v3632 : i1
cf.cond_br %v3633, ^b243(%v3630 : index), ^b244(%v3630 : index)
^b243(%v3634: index):
%v3635 = arith.constant 0.0 : f64
%v3636 = arith.truncf %v3635 : f64 to f32
llvm.store %v3636, %v3543 : f32, !llvm.ptr
%v3637 = arith.constant 0 : i32
%v3638 = arith.index_cast %v3637 : i32 to index
%v3639 = arith.index_cast %v3587 : i32 to index
%v3640 = arith.cmpi sle, %v3638, %v3639 : index
cf.cond_br %v3640, ^b245, ^b246
^b245:
%v3641 = arith.constant 1 : index
cf.br ^b247(%v3638 : index)
^b247(%v3642: index):
%v3643 = arith.cmpi slt, %v3642, %v3639 : index
cf.cond_br %v3643, ^b248(%v3642 : index), ^b249(%v3642 : index)
^b248(%v3644: index):
%v3645 = llvm.load %v3543 : !llvm.ptr -> f32
%v3646 = llvm.load %v3533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3647 = llvm.getelementptr %v3533[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3648 = llvm.load %v3647 : !llvm.ptr -> !llvm.ptr
%v3649 = arith.index_cast %v3644 : index to i32
%v3650 = arith.muli %v3649, %v3590 : i32
%v3651 = arith.index_cast %v3622 : index to i32
%v3652 = arith.addi %v3650, %v3651 : i32
%v3653 = arith.extsi %v3652 : i32 to i64
%v3654 = llvm.getelementptr %v3648[%v3653] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3655 = llvm.load %v3654 : !llvm.ptr -> f32
%v3656 = llvm.load %v3537 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3657 = llvm.getelementptr %v3537[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3658 = llvm.load %v3657 : !llvm.ptr -> !llvm.ptr
%v3659 = arith.index_cast %v3644 : index to i32
%v3660 = arith.muli %v3659, %v3593 : i32
%v3661 = arith.index_cast %v3634 : index to i32
%v3662 = arith.addi %v3660, %v3661 : i32
%v3663 = arith.extsi %v3662 : i32 to i64
%v3664 = llvm.getelementptr %v3658[%v3663] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3665 = llvm.load %v3664 : !llvm.ptr -> f32
%v3666 = llvm.intr.fmuladd(%v3655, %v3665, %v3645) : (f32, f32, f32) -> f32
llvm.store %v3666, %v3543 : f32, !llvm.ptr
%v3667 = arith.addi %v3644, %v3641 : index
cf.br ^b247(%v3667 : index)
^b246:
%v3668 = arith.constant -1 : index
cf.br ^b250(%v3638 : index)
^b250(%v3669: index):
%v3670 = arith.cmpi sgt, %v3669, %v3639 : index
cf.cond_br %v3670, ^b251(%v3669 : index), ^b249(%v3669 : index)
^b251(%v3671: index):
%v3672 = llvm.load %v3543 : !llvm.ptr -> f32
%v3673 = llvm.load %v3533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3674 = llvm.getelementptr %v3533[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3675 = llvm.load %v3674 : !llvm.ptr -> !llvm.ptr
%v3676 = arith.index_cast %v3671 : index to i32
%v3677 = arith.muli %v3676, %v3590 : i32
%v3678 = arith.index_cast %v3622 : index to i32
%v3679 = arith.addi %v3677, %v3678 : i32
%v3680 = arith.extsi %v3679 : i32 to i64
%v3681 = llvm.getelementptr %v3675[%v3680] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3682 = llvm.load %v3681 : !llvm.ptr -> f32
%v3683 = llvm.load %v3537 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3684 = llvm.getelementptr %v3537[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3685 = llvm.load %v3684 : !llvm.ptr -> !llvm.ptr
%v3686 = arith.index_cast %v3671 : index to i32
%v3687 = arith.muli %v3686, %v3593 : i32
%v3688 = arith.index_cast %v3634 : index to i32
%v3689 = arith.addi %v3687, %v3688 : i32
%v3690 = arith.extsi %v3689 : i32 to i64
%v3691 = llvm.getelementptr %v3685[%v3690] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3692 = llvm.load %v3691 : !llvm.ptr -> f32
%v3693 = llvm.intr.fmuladd(%v3682, %v3692, %v3672) : (f32, f32, f32) -> f32
llvm.store %v3693, %v3543 : f32, !llvm.ptr
%v3694 = arith.addi %v3671, %v3668 : index
cf.br ^b250(%v3694 : index)
^b249(%v3695: index):
%v3696 = llvm.load %v3543 : !llvm.ptr -> f32
%v3697 = llvm.load %v3541 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3698 = llvm.getelementptr %v3541[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3699 = llvm.load %v3698 : !llvm.ptr -> !llvm.ptr
%v3700 = arith.index_cast %v3622 : index to i32
%v3701 = arith.muli %v3700, %v3593 : i32
%v3702 = arith.index_cast %v3634 : index to i32
%v3703 = arith.addi %v3701, %v3702 : i32
%v3704 = arith.extsi %v3703 : i32 to i64
%v3705 = llvm.getelementptr %v3699[%v3704] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3696, %v3705 : f32, !llvm.ptr
%v3706 = arith.addi %v3634, %v3629 : index
cf.br ^b242(%v3706 : index)
^b244(%v3707: index):
%v3708 = arith.addi %v3622, %v3617 : index
cf.br ^b239(%v3708 : index)
^b241(%v3709: index):
%v3710 = llvm.load %v3541 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3711 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3712 = llvm.extractvalue %v3710[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3713 = llvm.insertvalue %v3712, %v3711[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3714 = llvm.extractvalue %v3710[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3715 = llvm.insertvalue %v3714, %v3713[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3716 = llvm.extractvalue %v3710[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3717 = llvm.insertvalue %v3716, %v3715[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3718 = llvm.extractvalue %v3710[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3719 = llvm.insertvalue %v3718, %v3717[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3720 = llvm.extractvalue %v3710[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3721 = llvm.insertvalue %v3720, %v3719[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3722 = llvm.extractvalue %v3710[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3723 = llvm.insertvalue %v3722, %v3721[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3723, %v3545 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3724 = llvm.load %v3545 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3724 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_transpose(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3725 = llvm.mlir.constant(1 : i64) : i64
%v3726 = llvm.alloca %v3725 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3727 = llvm.mlir.constant(1 : i64) : i64
%v3728 = llvm.alloca %v3727 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3729 = llvm.mlir.constant(1 : i64) : i64
%v3730 = llvm.alloca %v3729 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3731 = llvm.mlir.constant(1 : i64) : i64
%v3732 = llvm.alloca %v3731 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3733 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3734 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3735 = llvm.insertvalue %v3734, %v3733[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3736 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3737 = llvm.insertvalue %v3736, %v3735[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3738 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3739 = llvm.insertvalue %v3738, %v3737[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3740 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3741 = llvm.insertvalue %v3740, %v3739[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3742 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3743 = llvm.insertvalue %v3742, %v3741[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3744 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3745 = llvm.insertvalue %v3744, %v3743[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3745, %v3726 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3746 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3747 = llvm.getelementptr %v3726[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3748 = llvm.load %v3747 : !llvm.ptr -> i32
%v3749 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3750 = llvm.getelementptr %v3726[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3751 = llvm.load %v3750 : !llvm.ptr -> i32
%v3752 = arith.constant 1 : i32
%v3753 = arith.constant 1 : i32
%v3754 = func.call @tensor_zeros(%v3748, %v3751, %v3752, %v3753) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3755 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3756 = llvm.extractvalue %v3754[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3757 = llvm.insertvalue %v3756, %v3755[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3758 = llvm.extractvalue %v3754[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3759 = llvm.insertvalue %v3758, %v3757[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3760 = llvm.extractvalue %v3754[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3761 = llvm.insertvalue %v3760, %v3759[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3762 = llvm.extractvalue %v3754[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3763 = llvm.insertvalue %v3762, %v3761[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3764 = llvm.extractvalue %v3754[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3765 = llvm.insertvalue %v3764, %v3763[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3766 = llvm.extractvalue %v3754[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3767 = llvm.insertvalue %v3766, %v3765[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3767, %v3728 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3768 = llvm.load %v3728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3768, %v3730 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3769 = arith.constant 0 : i32
%v3770 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3771 = llvm.getelementptr %v3726[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3772 = llvm.load %v3771 : !llvm.ptr -> i32
%v3773 = arith.index_cast %v3769 : i32 to index
%v3774 = arith.index_cast %v3772 : i32 to index
%v3775 = arith.cmpi sle, %v3773, %v3774 : index
%v3776 = arith.constant 1 : index
%v3777 = arith.constant -1 : index
%v3778 = arith.select %v3775, %v3776, %v3777 : index
cf.br ^b252(%v3773 : index)
^b252(%v3779: index):
%v3780 = arith.cmpi slt, %v3779, %v3774 : index
%v3781 = arith.cmpi sgt, %v3779, %v3774 : index
%v3782 = arith.select %v3775, %v3780, %v3781 : i1
cf.cond_br %v3782, ^b253(%v3779 : index), ^b254(%v3779 : index)
^b253(%v3783: index):
%v3784 = arith.constant 0 : i32
%v3785 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3786 = llvm.getelementptr %v3726[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3787 = llvm.load %v3786 : !llvm.ptr -> i32
%v3788 = arith.index_cast %v3784 : i32 to index
%v3789 = arith.index_cast %v3787 : i32 to index
%v3790 = arith.cmpi sle, %v3788, %v3789 : index
cf.cond_br %v3790, ^b255, ^b256
^b255:
%v3791 = arith.constant 1 : index
cf.br ^b257(%v3788 : index)
^b257(%v3792: index):
%v3793 = arith.cmpi slt, %v3792, %v3789 : index
cf.cond_br %v3793, ^b258(%v3792 : index), ^b259(%v3792 : index)
^b258(%v3794: index):
%v3795 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3796 = llvm.getelementptr %v3726[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3797 = llvm.load %v3796 : !llvm.ptr -> !llvm.ptr
%v3798 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3799 = llvm.getelementptr %v3726[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3800 = llvm.load %v3799 : !llvm.ptr -> i32
%v3801 = arith.index_cast %v3783 : index to i32
%v3802 = arith.muli %v3801, %v3800 : i32
%v3803 = arith.index_cast %v3794 : index to i32
%v3804 = arith.addi %v3802, %v3803 : i32
%v3805 = arith.extsi %v3804 : i32 to i64
%v3806 = llvm.getelementptr %v3797[%v3805] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3807 = llvm.load %v3806 : !llvm.ptr -> f32
%v3808 = llvm.load %v3730 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3809 = llvm.getelementptr %v3730[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3810 = llvm.load %v3809 : !llvm.ptr -> !llvm.ptr
%v3811 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3812 = llvm.getelementptr %v3726[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3813 = llvm.load %v3812 : !llvm.ptr -> i32
%v3814 = arith.index_cast %v3794 : index to i32
%v3815 = arith.muli %v3814, %v3813 : i32
%v3816 = arith.index_cast %v3783 : index to i32
%v3817 = arith.addi %v3815, %v3816 : i32
%v3818 = arith.extsi %v3817 : i32 to i64
%v3819 = llvm.getelementptr %v3810[%v3818] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3807, %v3819 : f32, !llvm.ptr
%v3820 = arith.addi %v3794, %v3791 : index
cf.br ^b257(%v3820 : index)
^b256:
%v3821 = arith.constant -1 : index
cf.br ^b260(%v3788 : index)
^b260(%v3822: index):
%v3823 = arith.cmpi sgt, %v3822, %v3789 : index
cf.cond_br %v3823, ^b261(%v3822 : index), ^b259(%v3822 : index)
^b261(%v3824: index):
%v3825 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3826 = llvm.getelementptr %v3726[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3827 = llvm.load %v3826 : !llvm.ptr -> !llvm.ptr
%v3828 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3829 = llvm.getelementptr %v3726[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3830 = llvm.load %v3829 : !llvm.ptr -> i32
%v3831 = arith.index_cast %v3783 : index to i32
%v3832 = arith.muli %v3831, %v3830 : i32
%v3833 = arith.index_cast %v3824 : index to i32
%v3834 = arith.addi %v3832, %v3833 : i32
%v3835 = arith.extsi %v3834 : i32 to i64
%v3836 = llvm.getelementptr %v3827[%v3835] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3837 = llvm.load %v3836 : !llvm.ptr -> f32
%v3838 = llvm.load %v3730 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3839 = llvm.getelementptr %v3730[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3840 = llvm.load %v3839 : !llvm.ptr -> !llvm.ptr
%v3841 = llvm.load %v3726 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3842 = llvm.getelementptr %v3726[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3843 = llvm.load %v3842 : !llvm.ptr -> i32
%v3844 = arith.index_cast %v3824 : index to i32
%v3845 = arith.muli %v3844, %v3843 : i32
%v3846 = arith.index_cast %v3783 : index to i32
%v3847 = arith.addi %v3845, %v3846 : i32
%v3848 = arith.extsi %v3847 : i32 to i64
%v3849 = llvm.getelementptr %v3840[%v3848] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3837, %v3849 : f32, !llvm.ptr
%v3850 = arith.addi %v3824, %v3821 : index
cf.br ^b260(%v3850 : index)
^b259(%v3851: index):
%v3852 = arith.addi %v3783, %v3778 : index
cf.br ^b252(%v3852 : index)
^b254(%v3853: index):
%v3854 = llvm.load %v3730 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3855 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3856 = llvm.extractvalue %v3854[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3857 = llvm.insertvalue %v3856, %v3855[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3858 = llvm.extractvalue %v3854[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3859 = llvm.insertvalue %v3858, %v3857[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3860 = llvm.extractvalue %v3854[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3861 = llvm.insertvalue %v3860, %v3859[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3862 = llvm.extractvalue %v3854[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3863 = llvm.insertvalue %v3862, %v3861[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3864 = llvm.extractvalue %v3854[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3865 = llvm.insertvalue %v3864, %v3863[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3866 = llvm.extractvalue %v3854[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3867 = llvm.insertvalue %v3866, %v3865[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3867, %v3732 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3868 = llvm.load %v3732 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3868 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sum(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v3869 = llvm.mlir.constant(1 : i64) : i64
%v3870 = llvm.alloca %v3869 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3871 = llvm.mlir.constant(1 : i64) : i64
%v3872 = llvm.alloca %v3871 x f32 : (i64) -> !llvm.ptr
%v3873 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3874 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3875 = llvm.insertvalue %v3874, %v3873[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3876 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3877 = llvm.insertvalue %v3876, %v3875[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3878 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3879 = llvm.insertvalue %v3878, %v3877[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3880 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3881 = llvm.insertvalue %v3880, %v3879[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3882 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3883 = llvm.insertvalue %v3882, %v3881[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3884 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3885 = llvm.insertvalue %v3884, %v3883[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3885, %v3870 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3886 = arith.constant 0.0 : f64
%v3887 = arith.truncf %v3886 : f64 to f32
llvm.store %v3887, %v3872 : f32, !llvm.ptr
%v3888 = arith.constant 0 : i32
%v3889 = llvm.load %v3870 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3890 = llvm.getelementptr %v3870[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3891 = llvm.load %v3890 : !llvm.ptr -> i32
%v3892 = arith.index_cast %v3888 : i32 to index
%v3893 = arith.index_cast %v3891 : i32 to index
%v3894 = arith.cmpi sle, %v3892, %v3893 : index
cf.cond_br %v3894, ^b262, ^b263
^b262:
%v3895 = arith.constant 1 : index
cf.br ^b264(%v3892 : index)
^b264(%v3896: index):
%v3897 = arith.cmpi slt, %v3896, %v3893 : index
cf.cond_br %v3897, ^b265(%v3896 : index), ^b266(%v3896 : index)
^b265(%v3898: index):
%v3899 = llvm.load %v3872 : !llvm.ptr -> f32
%v3900 = llvm.load %v3870 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3901 = llvm.getelementptr %v3870[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3902 = llvm.load %v3901 : !llvm.ptr -> !llvm.ptr
%v3903 = arith.index_cast %v3898 : index to i64
%v3904 = llvm.getelementptr %v3902[%v3903] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3905 = llvm.load %v3904 : !llvm.ptr -> f32
%v3906 = arith.addf %v3899, %v3905 : f32
llvm.store %v3906, %v3872 : f32, !llvm.ptr
%v3907 = arith.addi %v3898, %v3895 : index
cf.br ^b264(%v3907 : index)
^b263:
%v3908 = arith.constant -1 : index
cf.br ^b267(%v3892 : index)
^b267(%v3909: index):
%v3910 = arith.cmpi sgt, %v3909, %v3893 : index
cf.cond_br %v3910, ^b268(%v3909 : index), ^b266(%v3909 : index)
^b268(%v3911: index):
%v3912 = llvm.load %v3872 : !llvm.ptr -> f32
%v3913 = llvm.load %v3870 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3914 = llvm.getelementptr %v3870[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3915 = llvm.load %v3914 : !llvm.ptr -> !llvm.ptr
%v3916 = arith.index_cast %v3911 : index to i64
%v3917 = llvm.getelementptr %v3915[%v3916] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3918 = llvm.load %v3917 : !llvm.ptr -> f32
%v3919 = arith.addf %v3912, %v3918 : f32
llvm.store %v3919, %v3872 : f32, !llvm.ptr
%v3920 = arith.addi %v3911, %v3908 : index
cf.br ^b267(%v3920 : index)
^b266(%v3921: index):
%v3922 = llvm.load %v3872 : !llvm.ptr -> f32
func.return %v3922 : f32
}
func.func @tensor_mean(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v3923 = llvm.mlir.constant(1 : i64) : i64
%v3924 = llvm.alloca %v3923 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3925 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3926 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3927 = llvm.insertvalue %v3926, %v3925[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3928 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3929 = llvm.insertvalue %v3928, %v3927[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3930 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3931 = llvm.insertvalue %v3930, %v3929[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3932 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3933 = llvm.insertvalue %v3932, %v3931[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3934 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3935 = llvm.insertvalue %v3934, %v3933[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3936 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3937 = llvm.insertvalue %v3936, %v3935[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3937, %v3924 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3938 = llvm.load %v3924 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3939 = func.call @tensor_sum(%v3938) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32
%v3940 = llvm.load %v3924 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3941 = llvm.getelementptr %v3924[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3942 = llvm.load %v3941 : !llvm.ptr -> i32
%v3943 = arith.sitofp %v3942 : i32 to f32
%v3944 = arith.divf %v3939, %v3943 : f32
func.return %v3944 : f32
}
func.func @tensor_max(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v3945 = llvm.mlir.constant(1 : i64) : i64
%v3946 = llvm.alloca %v3945 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3947 = llvm.mlir.constant(1 : i64) : i64
%v3948 = llvm.alloca %v3947 x f32 : (i64) -> !llvm.ptr
%v3949 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3950 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3951 = llvm.insertvalue %v3950, %v3949[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3952 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3953 = llvm.insertvalue %v3952, %v3951[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3954 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3955 = llvm.insertvalue %v3954, %v3953[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3956 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3957 = llvm.insertvalue %v3956, %v3955[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3958 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3959 = llvm.insertvalue %v3958, %v3957[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3960 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3961 = llvm.insertvalue %v3960, %v3959[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3961, %v3946 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3962 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3963 = llvm.getelementptr %v3946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3964 = llvm.load %v3963 : !llvm.ptr -> !llvm.ptr
%v3965 = arith.constant 0 : i32
%v3966 = arith.extsi %v3965 : i32 to i64
%v3967 = llvm.getelementptr %v3964[%v3966] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3968 = llvm.load %v3967 : !llvm.ptr -> f32
llvm.store %v3968, %v3948 : f32, !llvm.ptr
%v3969 = arith.constant 1 : i32
%v3970 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3971 = llvm.getelementptr %v3946[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3972 = llvm.load %v3971 : !llvm.ptr -> i32
%v3973 = arith.index_cast %v3969 : i32 to index
%v3974 = arith.index_cast %v3972 : i32 to index
%v3975 = arith.cmpi sle, %v3973, %v3974 : index
cf.cond_br %v3975, ^b269, ^b270
^b269:
%v3976 = arith.constant 1 : index
cf.br ^b271(%v3973 : index)
^b271(%v3977: index):
%v3978 = arith.cmpi slt, %v3977, %v3974 : index
cf.cond_br %v3978, ^b272(%v3977 : index), ^b273(%v3977 : index)
^b272(%v3979: index):
%v3980 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3981 = llvm.getelementptr %v3946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3982 = llvm.load %v3981 : !llvm.ptr -> !llvm.ptr
%v3983 = arith.index_cast %v3979 : index to i64
%v3984 = llvm.getelementptr %v3982[%v3983] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3985 = llvm.load %v3984 : !llvm.ptr -> f32
%v3986 = llvm.load %v3948 : !llvm.ptr -> f32
%v3987 = arith.cmpf ogt, %v3985, %v3986 : f32
cf.cond_br %v3987, ^b274, ^b275
^b274:
%v3988 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3989 = llvm.getelementptr %v3946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3990 = llvm.load %v3989 : !llvm.ptr -> !llvm.ptr
%v3991 = arith.index_cast %v3979 : index to i64
%v3992 = llvm.getelementptr %v3990[%v3991] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3993 = llvm.load %v3992 : !llvm.ptr -> f32
llvm.store %v3993, %v3948 : f32, !llvm.ptr
cf.br ^b276
^b275:
cf.br ^b276
^b276:
%v3994 = arith.addi %v3979, %v3976 : index
cf.br ^b271(%v3994 : index)
^b270:
%v3995 = arith.constant -1 : index
cf.br ^b277(%v3973 : index)
^b277(%v3996: index):
%v3997 = arith.cmpi sgt, %v3996, %v3974 : index
cf.cond_br %v3997, ^b278(%v3996 : index), ^b273(%v3996 : index)
^b278(%v3998: index):
%v3999 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4000 = llvm.getelementptr %v3946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4001 = llvm.load %v4000 : !llvm.ptr -> !llvm.ptr
%v4002 = arith.index_cast %v3998 : index to i64
%v4003 = llvm.getelementptr %v4001[%v4002] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4004 = llvm.load %v4003 : !llvm.ptr -> f32
%v4005 = llvm.load %v3948 : !llvm.ptr -> f32
%v4006 = arith.cmpf ogt, %v4004, %v4005 : f32
cf.cond_br %v4006, ^b279, ^b280
^b279:
%v4007 = llvm.load %v3946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4008 = llvm.getelementptr %v3946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4009 = llvm.load %v4008 : !llvm.ptr -> !llvm.ptr
%v4010 = arith.index_cast %v3998 : index to i64
%v4011 = llvm.getelementptr %v4009[%v4010] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4012 = llvm.load %v4011 : !llvm.ptr -> f32
llvm.store %v4012, %v3948 : f32, !llvm.ptr
cf.br ^b281
^b280:
cf.br ^b281
^b281:
%v4013 = arith.addi %v3998, %v3995 : index
cf.br ^b277(%v4013 : index)
^b273(%v4014: index):
%v4015 = llvm.load %v3948 : !llvm.ptr -> f32
func.return %v4015 : f32
}
func.func @tensor_min(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v4016 = llvm.mlir.constant(1 : i64) : i64
%v4017 = llvm.alloca %v4016 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4018 = llvm.mlir.constant(1 : i64) : i64
%v4019 = llvm.alloca %v4018 x f32 : (i64) -> !llvm.ptr
%v4020 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4021 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4022 = llvm.insertvalue %v4021, %v4020[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4023 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4024 = llvm.insertvalue %v4023, %v4022[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4025 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4026 = llvm.insertvalue %v4025, %v4024[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4027 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4028 = llvm.insertvalue %v4027, %v4026[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4029 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4030 = llvm.insertvalue %v4029, %v4028[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4031 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4032 = llvm.insertvalue %v4031, %v4030[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4032, %v4017 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4033 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4034 = llvm.getelementptr %v4017[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4035 = llvm.load %v4034 : !llvm.ptr -> !llvm.ptr
%v4036 = arith.constant 0 : i32
%v4037 = arith.extsi %v4036 : i32 to i64
%v4038 = llvm.getelementptr %v4035[%v4037] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4039 = llvm.load %v4038 : !llvm.ptr -> f32
llvm.store %v4039, %v4019 : f32, !llvm.ptr
%v4040 = arith.constant 1 : i32
%v4041 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4042 = llvm.getelementptr %v4017[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4043 = llvm.load %v4042 : !llvm.ptr -> i32
%v4044 = arith.index_cast %v4040 : i32 to index
%v4045 = arith.index_cast %v4043 : i32 to index
%v4046 = arith.cmpi sle, %v4044, %v4045 : index
cf.cond_br %v4046, ^b282, ^b283
^b282:
%v4047 = arith.constant 1 : index
cf.br ^b284(%v4044 : index)
^b284(%v4048: index):
%v4049 = arith.cmpi slt, %v4048, %v4045 : index
cf.cond_br %v4049, ^b285(%v4048 : index), ^b286(%v4048 : index)
^b285(%v4050: index):
%v4051 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4052 = llvm.getelementptr %v4017[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4053 = llvm.load %v4052 : !llvm.ptr -> !llvm.ptr
%v4054 = arith.index_cast %v4050 : index to i64
%v4055 = llvm.getelementptr %v4053[%v4054] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4056 = llvm.load %v4055 : !llvm.ptr -> f32
%v4057 = llvm.load %v4019 : !llvm.ptr -> f32
%v4058 = arith.cmpf olt, %v4056, %v4057 : f32
cf.cond_br %v4058, ^b287, ^b288
^b287:
%v4059 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4060 = llvm.getelementptr %v4017[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4061 = llvm.load %v4060 : !llvm.ptr -> !llvm.ptr
%v4062 = arith.index_cast %v4050 : index to i64
%v4063 = llvm.getelementptr %v4061[%v4062] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4064 = llvm.load %v4063 : !llvm.ptr -> f32
llvm.store %v4064, %v4019 : f32, !llvm.ptr
cf.br ^b289
^b288:
cf.br ^b289
^b289:
%v4065 = arith.addi %v4050, %v4047 : index
cf.br ^b284(%v4065 : index)
^b283:
%v4066 = arith.constant -1 : index
cf.br ^b290(%v4044 : index)
^b290(%v4067: index):
%v4068 = arith.cmpi sgt, %v4067, %v4045 : index
cf.cond_br %v4068, ^b291(%v4067 : index), ^b286(%v4067 : index)
^b291(%v4069: index):
%v4070 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4071 = llvm.getelementptr %v4017[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4072 = llvm.load %v4071 : !llvm.ptr -> !llvm.ptr
%v4073 = arith.index_cast %v4069 : index to i64
%v4074 = llvm.getelementptr %v4072[%v4073] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4075 = llvm.load %v4074 : !llvm.ptr -> f32
%v4076 = llvm.load %v4019 : !llvm.ptr -> f32
%v4077 = arith.cmpf olt, %v4075, %v4076 : f32
cf.cond_br %v4077, ^b292, ^b293
^b292:
%v4078 = llvm.load %v4017 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4079 = llvm.getelementptr %v4017[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4080 = llvm.load %v4079 : !llvm.ptr -> !llvm.ptr
%v4081 = arith.index_cast %v4069 : index to i64
%v4082 = llvm.getelementptr %v4080[%v4081] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4083 = llvm.load %v4082 : !llvm.ptr -> f32
llvm.store %v4083, %v4019 : f32, !llvm.ptr
cf.br ^b294
^b293:
cf.br ^b294
^b294:
%v4084 = arith.addi %v4069, %v4066 : index
cf.br ^b290(%v4084 : index)
^b286(%v4085: index):
%v4086 = llvm.load %v4019 : !llvm.ptr -> f32
func.return %v4086 : f32
}
func.func @tensor_argmax(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> i32 {
%v4087 = llvm.mlir.constant(1 : i64) : i64
%v4088 = llvm.alloca %v4087 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4089 = llvm.mlir.constant(1 : i64) : i64
%v4090 = llvm.alloca %v4089 x i32 : (i64) -> !llvm.ptr
%v4091 = llvm.mlir.constant(1 : i64) : i64
%v4092 = llvm.alloca %v4091 x f32 : (i64) -> !llvm.ptr
%v4093 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4094 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4095 = llvm.insertvalue %v4094, %v4093[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4096 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4097 = llvm.insertvalue %v4096, %v4095[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4098 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4099 = llvm.insertvalue %v4098, %v4097[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4100 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4101 = llvm.insertvalue %v4100, %v4099[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4102 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4103 = llvm.insertvalue %v4102, %v4101[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4104 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4105 = llvm.insertvalue %v4104, %v4103[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4105, %v4088 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4106 = arith.constant 0 : i32
llvm.store %v4106, %v4090 : i32, !llvm.ptr
%v4107 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4108 = llvm.getelementptr %v4088[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4109 = llvm.load %v4108 : !llvm.ptr -> !llvm.ptr
%v4110 = arith.constant 0 : i32
%v4111 = arith.extsi %v4110 : i32 to i64
%v4112 = llvm.getelementptr %v4109[%v4111] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4113 = llvm.load %v4112 : !llvm.ptr -> f32
llvm.store %v4113, %v4092 : f32, !llvm.ptr
%v4114 = arith.constant 1 : i32
%v4115 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4116 = llvm.getelementptr %v4088[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4117 = llvm.load %v4116 : !llvm.ptr -> i32
%v4118 = arith.index_cast %v4114 : i32 to index
%v4119 = arith.index_cast %v4117 : i32 to index
%v4120 = arith.cmpi sle, %v4118, %v4119 : index
cf.cond_br %v4120, ^b295, ^b296
^b295:
%v4121 = arith.constant 1 : index
cf.br ^b297(%v4118 : index)
^b297(%v4122: index):
%v4123 = arith.cmpi slt, %v4122, %v4119 : index
cf.cond_br %v4123, ^b298(%v4122 : index), ^b299(%v4122 : index)
^b298(%v4124: index):
%v4125 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4126 = llvm.getelementptr %v4088[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4127 = llvm.load %v4126 : !llvm.ptr -> !llvm.ptr
%v4128 = arith.index_cast %v4124 : index to i64
%v4129 = llvm.getelementptr %v4127[%v4128] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4130 = llvm.load %v4129 : !llvm.ptr -> f32
%v4131 = llvm.load %v4092 : !llvm.ptr -> f32
%v4132 = arith.cmpf ogt, %v4130, %v4131 : f32
cf.cond_br %v4132, ^b300, ^b301
^b300:
%v4133 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4134 = llvm.getelementptr %v4088[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4135 = llvm.load %v4134 : !llvm.ptr -> !llvm.ptr
%v4136 = arith.index_cast %v4124 : index to i64
%v4137 = llvm.getelementptr %v4135[%v4136] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4138 = llvm.load %v4137 : !llvm.ptr -> f32
llvm.store %v4138, %v4092 : f32, !llvm.ptr
%v4139 = arith.index_cast %v4124 : index to i32
llvm.store %v4139, %v4090 : i32, !llvm.ptr
cf.br ^b302
^b301:
cf.br ^b302
^b302:
%v4140 = arith.addi %v4124, %v4121 : index
cf.br ^b297(%v4140 : index)
^b296:
%v4141 = arith.constant -1 : index
cf.br ^b303(%v4118 : index)
^b303(%v4142: index):
%v4143 = arith.cmpi sgt, %v4142, %v4119 : index
cf.cond_br %v4143, ^b304(%v4142 : index), ^b299(%v4142 : index)
^b304(%v4144: index):
%v4145 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4146 = llvm.getelementptr %v4088[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4147 = llvm.load %v4146 : !llvm.ptr -> !llvm.ptr
%v4148 = arith.index_cast %v4144 : index to i64
%v4149 = llvm.getelementptr %v4147[%v4148] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4150 = llvm.load %v4149 : !llvm.ptr -> f32
%v4151 = llvm.load %v4092 : !llvm.ptr -> f32
%v4152 = arith.cmpf ogt, %v4150, %v4151 : f32
cf.cond_br %v4152, ^b305, ^b306
^b305:
%v4153 = llvm.load %v4088 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4154 = llvm.getelementptr %v4088[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4155 = llvm.load %v4154 : !llvm.ptr -> !llvm.ptr
%v4156 = arith.index_cast %v4144 : index to i64
%v4157 = llvm.getelementptr %v4155[%v4156] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4158 = llvm.load %v4157 : !llvm.ptr -> f32
llvm.store %v4158, %v4092 : f32, !llvm.ptr
%v4159 = arith.index_cast %v4144 : index to i32
llvm.store %v4159, %v4090 : i32, !llvm.ptr
cf.br ^b307
^b306:
cf.br ^b307
^b307:
%v4160 = arith.addi %v4144, %v4141 : index
cf.br ^b303(%v4160 : index)
^b299(%v4161: index):
%v4162 = llvm.load %v4090 : !llvm.ptr -> i32
func.return %v4162 : i32
}
func.func @tensor_copy(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v4163 = llvm.mlir.constant(1 : i64) : i64
%v4164 = llvm.alloca %v4163 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4165 = llvm.mlir.constant(1 : i64) : i64
%v4166 = llvm.alloca %v4165 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4167 = llvm.mlir.constant(1 : i64) : i64
%v4168 = llvm.alloca %v4167 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4169 = llvm.mlir.constant(1 : i64) : i64
%v4170 = llvm.alloca %v4169 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4171 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4172 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4173 = llvm.insertvalue %v4172, %v4171[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4174 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4175 = llvm.insertvalue %v4174, %v4173[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4176 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4177 = llvm.insertvalue %v4176, %v4175[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4178 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4179 = llvm.insertvalue %v4178, %v4177[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4180 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4181 = llvm.insertvalue %v4180, %v4179[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4182 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4183 = llvm.insertvalue %v4182, %v4181[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4183, %v4164 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4184 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4185 = llvm.getelementptr %v4164[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4186 = llvm.load %v4185 : !llvm.ptr -> i32
%v4187 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4188 = llvm.getelementptr %v4164[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4189 = llvm.load %v4188 : !llvm.ptr -> i32
%v4190 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4191 = llvm.getelementptr %v4164[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4192 = llvm.load %v4191 : !llvm.ptr -> i32
%v4193 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4194 = llvm.getelementptr %v4164[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4195 = llvm.load %v4194 : !llvm.ptr -> i32
%v4196 = func.call @tensor_zeros(%v4186, %v4189, %v4192, %v4195) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4197 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4198 = llvm.extractvalue %v4196[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4199 = llvm.insertvalue %v4198, %v4197[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4200 = llvm.extractvalue %v4196[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4201 = llvm.insertvalue %v4200, %v4199[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4202 = llvm.extractvalue %v4196[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4203 = llvm.insertvalue %v4202, %v4201[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4204 = llvm.extractvalue %v4196[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4205 = llvm.insertvalue %v4204, %v4203[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4206 = llvm.extractvalue %v4196[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4207 = llvm.insertvalue %v4206, %v4205[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4208 = llvm.extractvalue %v4196[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4209 = llvm.insertvalue %v4208, %v4207[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4209, %v4166 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4210 = llvm.load %v4166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4210, %v4168 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4211 = arith.constant 0 : i32
%v4212 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4213 = llvm.getelementptr %v4164[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4214 = llvm.load %v4213 : !llvm.ptr -> i32
%v4215 = arith.index_cast %v4211 : i32 to index
%v4216 = arith.index_cast %v4214 : i32 to index
%v4217 = arith.cmpi sle, %v4215, %v4216 : index
cf.cond_br %v4217, ^b308, ^b309
^b308:
%v4218 = arith.constant 1 : index
cf.br ^b310(%v4215 : index)
^b310(%v4219: index):
%v4220 = arith.cmpi slt, %v4219, %v4216 : index
cf.cond_br %v4220, ^b311(%v4219 : index), ^b312(%v4219 : index)
^b311(%v4221: index):
%v4222 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4223 = llvm.getelementptr %v4164[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4224 = llvm.load %v4223 : !llvm.ptr -> !llvm.ptr
%v4225 = arith.index_cast %v4221 : index to i64
%v4226 = llvm.getelementptr %v4224[%v4225] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4227 = llvm.load %v4226 : !llvm.ptr -> f32
%v4228 = llvm.load %v4168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4229 = llvm.getelementptr %v4168[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4230 = llvm.load %v4229 : !llvm.ptr -> !llvm.ptr
%v4231 = arith.index_cast %v4221 : index to i64
%v4232 = llvm.getelementptr %v4230[%v4231] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v4227, %v4232 : f32, !llvm.ptr
%v4233 = arith.addi %v4221, %v4218 : index
cf.br ^b310(%v4233 : index)
^b309:
%v4234 = arith.constant -1 : index
cf.br ^b313(%v4215 : index)
^b313(%v4235: index):
%v4236 = arith.cmpi sgt, %v4235, %v4216 : index
cf.cond_br %v4236, ^b314(%v4235 : index), ^b312(%v4235 : index)
^b314(%v4237: index):
%v4238 = llvm.load %v4164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4239 = llvm.getelementptr %v4164[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4240 = llvm.load %v4239 : !llvm.ptr -> !llvm.ptr
%v4241 = arith.index_cast %v4237 : index to i64
%v4242 = llvm.getelementptr %v4240[%v4241] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4243 = llvm.load %v4242 : !llvm.ptr -> f32
%v4244 = llvm.load %v4168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4245 = llvm.getelementptr %v4168[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4246 = llvm.load %v4245 : !llvm.ptr -> !llvm.ptr
%v4247 = arith.index_cast %v4237 : index to i64
%v4248 = llvm.getelementptr %v4246[%v4247] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v4243, %v4248 : f32, !llvm.ptr
%v4249 = arith.addi %v4237, %v4234 : index
cf.br ^b313(%v4249 : index)
^b312(%v4250: index):
%v4251 = llvm.load %v4168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4252 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4253 = llvm.extractvalue %v4251[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4254 = llvm.insertvalue %v4253, %v4252[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4255 = llvm.extractvalue %v4251[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4256 = llvm.insertvalue %v4255, %v4254[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4257 = llvm.extractvalue %v4251[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4258 = llvm.insertvalue %v4257, %v4256[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4259 = llvm.extractvalue %v4251[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4260 = llvm.insertvalue %v4259, %v4258[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4261 = llvm.extractvalue %v4251[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4262 = llvm.insertvalue %v4261, %v4260[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4263 = llvm.extractvalue %v4251[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4264 = llvm.insertvalue %v4263, %v4262[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4264, %v4170 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4265 = llvm.load %v4170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v4265 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_print(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> () {
%v4266 = llvm.mlir.constant(1 : i64) : i64
%v4267 = llvm.alloca %v4266 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4268 = llvm.mlir.constant(1 : i64) : i64
%v4269 = llvm.alloca %v4268 x i32 : (i64) -> !llvm.ptr
%v4270 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4271 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4272 = llvm.insertvalue %v4271, %v4270[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4273 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4274 = llvm.insertvalue %v4273, %v4272[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4275 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4276 = llvm.insertvalue %v4275, %v4274[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4277 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4278 = llvm.insertvalue %v4277, %v4276[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4279 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4280 = llvm.insertvalue %v4279, %v4278[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4281 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4282 = llvm.insertvalue %v4281, %v4280[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4282, %v4267 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4283 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v4284 = llvm.call @printf(%v4283) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4285 = arith.constant 0 : i32
%v4286 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4287 = llvm.getelementptr %v4267[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4288 = llvm.load %v4287 : !llvm.ptr -> i32
%v4289 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4290 = llvm.call @printf(%v4289, %v4288) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4291 = arith.constant 0 : i32
%v4292 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4293 = llvm.call @printf(%v4292) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4294 = arith.constant 0 : i32
%v4295 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4296 = llvm.getelementptr %v4267[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4297 = llvm.load %v4296 : !llvm.ptr -> i32
%v4298 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4299 = llvm.call @printf(%v4298, %v4297) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4300 = arith.constant 0 : i32
%v4301 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4302 = llvm.call @printf(%v4301) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4303 = arith.constant 0 : i32
%v4304 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4305 = llvm.getelementptr %v4267[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4306 = llvm.load %v4305 : !llvm.ptr -> i32
%v4307 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4308 = llvm.call @printf(%v4307, %v4306) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4309 = arith.constant 0 : i32
%v4310 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4311 = llvm.call @printf(%v4310) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4312 = arith.constant 0 : i32
%v4313 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4314 = llvm.getelementptr %v4267[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4315 = llvm.load %v4314 : !llvm.ptr -> i32
%v4316 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4317 = llvm.call @printf(%v4316, %v4315) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4318 = arith.constant 0 : i32
%v4319 = llvm.mlir.addressof @str_18 : !llvm.ptr
%v4320 = llvm.call @printf(%v4319) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4321 = arith.constant 0 : i32
%v4322 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4323 = llvm.getelementptr %v4267[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4324 = llvm.load %v4323 : !llvm.ptr -> i32
llvm.store %v4324, %v4269 : i32, !llvm.ptr
%v4325 = llvm.load %v4269 : !llvm.ptr -> i32
%v4326 = arith.constant 10 : i32
%v4327 = arith.cmpi sgt, %v4325, %v4326 : i32
cf.cond_br %v4327, ^b315, ^b316
^b315:
%v4328 = arith.constant 10 : i32
llvm.store %v4328, %v4269 : i32, !llvm.ptr
cf.br ^b317
^b316:
cf.br ^b317
^b317:
%v4329 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v4330 = llvm.call @printf(%v4329) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4331 = arith.constant 0 : i32
%v4332 = arith.constant 0 : i32
%v4333 = llvm.load %v4269 : !llvm.ptr -> i32
%v4334 = arith.index_cast %v4332 : i32 to index
%v4335 = arith.index_cast %v4333 : i32 to index
%v4336 = arith.cmpi sle, %v4334, %v4335 : index
cf.cond_br %v4336, ^b318, ^b319
^b318:
%v4337 = arith.constant 1 : index
cf.br ^b320(%v4334 : index)
^b320(%v4338: index):
%v4339 = arith.cmpi slt, %v4338, %v4335 : index
cf.cond_br %v4339, ^b321(%v4338 : index), ^b322(%v4338 : index)
^b321(%v4340: index):
%v4341 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4342 = llvm.getelementptr %v4267[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4343 = llvm.load %v4342 : !llvm.ptr -> !llvm.ptr
%v4344 = arith.index_cast %v4340 : index to i64
%v4345 = llvm.getelementptr %v4343[%v4344] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4346 = llvm.load %v4345 : !llvm.ptr -> f32
%v4347 = arith.extf %v4346 : f32 to f64
%v4348 = llvm.mlir.addressof @str_20 : !llvm.ptr
%v4349 = llvm.call @printf(%v4348, %v4347) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4350 = arith.constant 0 : i32
%v4351 = llvm.load %v4269 : !llvm.ptr -> i32
%v4352 = arith.constant 1 : i32
%v4353 = arith.subi %v4351, %v4352 : i32
%v4354 = arith.index_cast %v4340 : index to i32
%v4355 = arith.cmpi slt, %v4354, %v4353 : i32
cf.cond_br %v4355, ^b323, ^b324
^b323:
%v4356 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4357 = llvm.call @printf(%v4356) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4358 = arith.constant 0 : i32
cf.br ^b325
^b324:
cf.br ^b325
^b325:
%v4359 = arith.addi %v4340, %v4337 : index
cf.br ^b320(%v4359 : index)
^b319:
%v4360 = arith.constant -1 : index
cf.br ^b326(%v4334 : index)
^b326(%v4361: index):
%v4362 = arith.cmpi sgt, %v4361, %v4335 : index
cf.cond_br %v4362, ^b327(%v4361 : index), ^b322(%v4361 : index)
^b327(%v4363: index):
%v4364 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4365 = llvm.getelementptr %v4267[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4366 = llvm.load %v4365 : !llvm.ptr -> !llvm.ptr
%v4367 = arith.index_cast %v4363 : index to i64
%v4368 = llvm.getelementptr %v4366[%v4367] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4369 = llvm.load %v4368 : !llvm.ptr -> f32
%v4370 = arith.extf %v4369 : f32 to f64
%v4371 = llvm.mlir.addressof @str_20 : !llvm.ptr
%v4372 = llvm.call @printf(%v4371, %v4370) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4373 = arith.constant 0 : i32
%v4374 = llvm.load %v4269 : !llvm.ptr -> i32
%v4375 = arith.constant 1 : i32
%v4376 = arith.subi %v4374, %v4375 : i32
%v4377 = arith.index_cast %v4363 : index to i32
%v4378 = arith.cmpi slt, %v4377, %v4376 : i32
cf.cond_br %v4378, ^b328, ^b329
^b328:
%v4379 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4380 = llvm.call @printf(%v4379) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4381 = arith.constant 0 : i32
cf.br ^b330
^b329:
cf.br ^b330
^b330:
%v4382 = arith.addi %v4363, %v4360 : index
cf.br ^b326(%v4382 : index)
^b322(%v4383: index):
%v4384 = llvm.load %v4267 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4385 = llvm.getelementptr %v4267[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4386 = llvm.load %v4385 : !llvm.ptr -> i32
%v4387 = arith.constant 10 : i32
%v4388 = arith.cmpi sgt, %v4386, %v4387 : i32
cf.cond_br %v4388, ^b331, ^b332
^b331:
%v4389 = llvm.mlir.addressof @str_21 : !llvm.ptr
%v4390 = llvm.call @printf(%v4389) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4391 = arith.constant 0 : i32
cf.br ^b333
^b332:
cf.br ^b333
^b333:
%v4392 = llvm.mlir.addressof @str_22 : !llvm.ptr
%v4393 = llvm.call @printf(%v4392) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4394 = arith.constant 0 : i32
func.return
}
func.func @bench_matmul(%arg0: i32, %arg1: i32, %arg2: i32) -> f32 {
%v4395 = llvm.mlir.constant(1 : i64) : i64
%v4396 = llvm.alloca %v4395 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4397 = llvm.mlir.constant(1 : i64) : i64
%v4398 = llvm.alloca %v4397 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4399 = llvm.mlir.constant(1 : i64) : i64
%v4400 = llvm.alloca %v4399 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4401 = llvm.mlir.constant(1 : i64) : i64
%v4402 = llvm.alloca %v4401 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4403 = llvm.mlir.constant(1 : i64) : i64
%v4404 = llvm.alloca %v4403 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4405 = llvm.mlir.constant(1 : i64) : i64
%v4406 = llvm.alloca %v4405 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4407 = arith.constant 1 : i32
%v4408 = arith.constant 1 : i32
%v4409 = arith.constant 42 : i32
%v4410 = func.call @tensor_rand(%arg0, %arg1, %v4407, %v4408, %v4409) : (i32, i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4411 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4412 = llvm.extractvalue %v4410[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4413 = llvm.insertvalue %v4412, %v4411[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4414 = llvm.extractvalue %v4410[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4415 = llvm.insertvalue %v4414, %v4413[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4416 = llvm.extractvalue %v4410[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4417 = llvm.insertvalue %v4416, %v4415[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4418 = llvm.extractvalue %v4410[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4419 = llvm.insertvalue %v4418, %v4417[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4420 = llvm.extractvalue %v4410[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4421 = llvm.insertvalue %v4420, %v4419[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4422 = llvm.extractvalue %v4410[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4423 = llvm.insertvalue %v4422, %v4421[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4423, %v4396 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4424 = llvm.load %v4396 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4424, %v4398 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4425 = arith.constant 1 : i32
%v4426 = arith.constant 1 : i32
%v4427 = arith.constant 99 : i32
%v4428 = func.call @tensor_rand(%arg1, %arg2, %v4425, %v4426, %v4427) : (i32, i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4429 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4430 = llvm.extractvalue %v4428[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4431 = llvm.insertvalue %v4430, %v4429[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4432 = llvm.extractvalue %v4428[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4433 = llvm.insertvalue %v4432, %v4431[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4434 = llvm.extractvalue %v4428[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4435 = llvm.insertvalue %v4434, %v4433[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4436 = llvm.extractvalue %v4428[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4437 = llvm.insertvalue %v4436, %v4435[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4438 = llvm.extractvalue %v4428[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4439 = llvm.insertvalue %v4438, %v4437[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4440 = llvm.extractvalue %v4428[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4441 = llvm.insertvalue %v4440, %v4439[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4441, %v4400 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4442 = llvm.load %v4400 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4442, %v4402 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4443 = llvm.load %v4398 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4444 = llvm.load %v4402 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4445 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4446 = llvm.extractvalue %v4444[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4447 = llvm.insertvalue %v4446, %v4445[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4448 = llvm.extractvalue %v4444[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4449 = llvm.insertvalue %v4448, %v4447[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4450 = llvm.extractvalue %v4444[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4451 = llvm.insertvalue %v4450, %v4449[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4452 = llvm.extractvalue %v4444[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4453 = llvm.insertvalue %v4452, %v4451[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4454 = llvm.extractvalue %v4444[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4455 = llvm.insertvalue %v4454, %v4453[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4456 = llvm.extractvalue %v4444[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4457 = llvm.insertvalue %v4456, %v4455[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4458 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4459 = llvm.extractvalue %v4443[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4460 = llvm.insertvalue %v4459, %v4458[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4461 = llvm.extractvalue %v4443[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4462 = llvm.insertvalue %v4461, %v4460[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4463 = llvm.extractvalue %v4443[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4464 = llvm.insertvalue %v4463, %v4462[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4465 = llvm.extractvalue %v4443[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4466 = llvm.insertvalue %v4465, %v4464[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4467 = llvm.extractvalue %v4443[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4468 = llvm.insertvalue %v4467, %v4466[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4469 = llvm.extractvalue %v4443[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4470 = llvm.insertvalue %v4469, %v4468[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4471 = func.call @tensor_matmul(%v4470, %v4457) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4472 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4473 = llvm.extractvalue %v4471[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4474 = llvm.insertvalue %v4473, %v4472[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4475 = llvm.extractvalue %v4471[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4476 = llvm.insertvalue %v4475, %v4474[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4477 = llvm.extractvalue %v4471[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4478 = llvm.insertvalue %v4477, %v4476[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4479 = llvm.extractvalue %v4471[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4480 = llvm.insertvalue %v4479, %v4478[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4480, %v4404 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4481 = llvm.load %v4404 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4482 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4483 = llvm.extractvalue %v4470[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4484 = llvm.insertvalue %v4483, %v4482[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4485 = llvm.extractvalue %v4470[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4486 = llvm.insertvalue %v4485, %v4484[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4487 = llvm.extractvalue %v4470[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4488 = llvm.insertvalue %v4487, %v4486[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4489 = llvm.extractvalue %v4470[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4490 = llvm.insertvalue %v4489, %v4488[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4491 = llvm.extractvalue %v4470[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4492 = llvm.insertvalue %v4491, %v4490[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4493 = llvm.extractvalue %v4470[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4494 = llvm.insertvalue %v4493, %v4492[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4494, %v4398 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4495 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4496 = llvm.extractvalue %v4457[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4497 = llvm.insertvalue %v4496, %v4495[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4498 = llvm.extractvalue %v4457[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4499 = llvm.insertvalue %v4498, %v4497[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4500 = llvm.extractvalue %v4457[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4501 = llvm.insertvalue %v4500, %v4499[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4502 = llvm.extractvalue %v4457[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4503 = llvm.insertvalue %v4502, %v4501[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4504 = llvm.extractvalue %v4457[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4505 = llvm.insertvalue %v4504, %v4503[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4506 = llvm.extractvalue %v4457[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4507 = llvm.insertvalue %v4506, %v4505[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4507, %v4402 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %v4481, %v4406 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4508 = llvm.load %v4406 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4509 = func.call @tensor_sum(%v4508) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32
%v4510 = llvm.load %v4398 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4510) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
%v4511 = llvm.load %v4402 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4511) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
%v4512 = llvm.load %v4406 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4512) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
func.return %v4509 : f32
}
func.func @main() -> i32 {
%v4513 = llvm.mlir.addressof @str_23 : !llvm.ptr
%v4514 = llvm.call @printf(%v4513) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4515 = arith.constant 0 : i32
%v4516 = llvm.mlir.addressof @str_24 : !llvm.ptr
%v4517 = llvm.call @printf(%v4516) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4518 = arith.constant 0 : i32
%v4519 = arith.constant 64 : i32
%v4520 = arith.constant 64 : i32
%v4521 = arith.constant 64 : i32
%v4522 = func.call @bench_matmul(%v4519, %v4520, %v4521) : (i32, i32, i32) -> f32
%v4523 = arith.constant 128 : i32
%v4524 = arith.constant 128 : i32
%v4525 = arith.constant 128 : i32
%v4526 = func.call @bench_matmul(%v4523, %v4524, %v4525) : (i32, i32, i32) -> f32
%v4527 = llvm.mlir.addressof @str_25 : !llvm.ptr
%v4528 = llvm.call @printf(%v4527) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4529 = arith.constant 0 : i32
%v4530 = arith.extf %v4522 : f32 to f64
%v4531 = llvm.mlir.addressof @str_26 : !llvm.ptr
%v4532 = llvm.call @printf(%v4531, %v4530) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4533 = arith.constant 0 : i32
%v4534 = llvm.mlir.addressof @str_27 : !llvm.ptr
%v4535 = llvm.call @printf(%v4534) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4536 = arith.constant 0 : i32
%v4537 = arith.extf %v4526 : f32 to f64
%v4538 = llvm.mlir.addressof @str_26 : !llvm.ptr
%v4539 = llvm.call @printf(%v4538, %v4537) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4540 = arith.constant 0 : i32
%v4541 = llvm.mlir.addressof @str_28 : !llvm.ptr
%v4542 = llvm.call @printf(%v4541) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4543 = arith.constant 0 : i32
%v4544 = arith.constant 0 : i32
func.return %v4544 : i32
}
}
