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
%v61 = arith.constant 1 : index
%v62 = arith.constant -1 : index
%v63 = arith.cmpi sle, %v59, %v60 : index
%v64 = arith.select %v63, %v61, %v62 : index
cf.cond_br %v63, ^b1, ^b2
^b1:
%v65 = arith.constant 1 : index
cf.br ^b3(%v59 : index)
^b3(%v66: index):
%v67 = arith.cmpi slt, %v66, %v60 : index
cf.cond_br %v67, ^b4(%v66 : index), ^b5(%v66 : index)
^b4(%v68: index):
%v69 = arith.constant 1.0 : f64
%v70 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v71 = llvm.getelementptr %v37[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v72 = llvm.load %v71 : !llvm.ptr -> !llvm.ptr
%v73 = arith.truncf %v69 : f64 to f32
%v74 = arith.index_cast %v68 : index to i64
%v75 = llvm.getelementptr %v72[%v74] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v73, %v75 : f32, !llvm.ptr
%v76 = arith.addi %v68, %v65 : index
cf.br ^b3(%v76 : index)
^b2:
%v77 = arith.constant -1 : index
cf.br ^b6(%v59 : index)
^b6(%v78: index):
%v79 = arith.cmpi sgt, %v78, %v60 : index
cf.cond_br %v79, ^b7(%v78 : index), ^b5(%v78 : index)
^b7(%v80: index):
%v81 = arith.constant 1.0 : f64
%v82 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v83 = llvm.getelementptr %v37[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v84 = llvm.load %v83 : !llvm.ptr -> !llvm.ptr
%v85 = arith.truncf %v81 : f64 to f32
%v86 = arith.index_cast %v80 : index to i64
%v87 = llvm.getelementptr %v84[%v86] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v85, %v87 : f32, !llvm.ptr
%v88 = arith.addi %v80, %v77 : index
cf.br ^b6(%v88 : index)
^b5(%v89: index):
%v90 = llvm.load %v37 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v91 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v92 = llvm.extractvalue %v90[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v93 = llvm.insertvalue %v92, %v91[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v94 = llvm.extractvalue %v90[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v95 = llvm.insertvalue %v94, %v93[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v96 = llvm.extractvalue %v90[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v97 = llvm.insertvalue %v96, %v95[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v98 = llvm.extractvalue %v90[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v99 = llvm.insertvalue %v98, %v97[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v100 = llvm.extractvalue %v90[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v101 = llvm.insertvalue %v100, %v99[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v102 = llvm.extractvalue %v90[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v103 = llvm.insertvalue %v102, %v101[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v103, %v39 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v104 = llvm.load %v39 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v104 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_fill(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v105 = llvm.mlir.constant(1 : i64) : i64
%v106 = llvm.alloca %v105 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v107 = llvm.mlir.constant(1 : i64) : i64
%v108 = llvm.alloca %v107 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v109 = llvm.mlir.constant(1 : i64) : i64
%v110 = llvm.alloca %v109 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v111 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v112 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v113 = llvm.extractvalue %v111[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v114 = llvm.insertvalue %v113, %v112[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v115 = llvm.extractvalue %v111[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v116 = llvm.insertvalue %v115, %v114[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v117 = llvm.extractvalue %v111[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v118 = llvm.insertvalue %v117, %v116[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v119 = llvm.extractvalue %v111[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v120 = llvm.insertvalue %v119, %v118[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v121 = llvm.extractvalue %v111[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v122 = llvm.insertvalue %v121, %v120[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v123 = llvm.extractvalue %v111[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v124 = llvm.insertvalue %v123, %v122[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v124, %v106 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v125 = llvm.load %v106 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v125, %v108 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v126 = arith.constant 0 : i32
%v127 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v128 = llvm.getelementptr %v108[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v129 = llvm.load %v128 : !llvm.ptr -> i32
%v130 = arith.index_cast %v126 : i32 to index
%v131 = arith.index_cast %v129 : i32 to index
%v132 = arith.constant 1 : index
%v133 = arith.constant -1 : index
%v134 = arith.cmpi sle, %v130, %v131 : index
%v135 = arith.select %v134, %v132, %v133 : index
cf.cond_br %v134, ^b8, ^b9
^b8:
%v136 = arith.constant 1 : index
cf.br ^b10(%v130 : index)
^b10(%v137: index):
%v138 = arith.cmpi slt, %v137, %v131 : index
cf.cond_br %v138, ^b11(%v137 : index), ^b12(%v137 : index)
^b11(%v139: index):
%v140 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v141 = llvm.getelementptr %v108[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v142 = llvm.load %v141 : !llvm.ptr -> !llvm.ptr
%v143 = arith.index_cast %v139 : index to i64
%v144 = llvm.getelementptr %v142[%v143] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg4, %v144 : f32, !llvm.ptr
%v145 = arith.addi %v139, %v136 : index
cf.br ^b10(%v145 : index)
^b9:
%v146 = arith.constant -1 : index
cf.br ^b13(%v130 : index)
^b13(%v147: index):
%v148 = arith.cmpi sgt, %v147, %v131 : index
cf.cond_br %v148, ^b14(%v147 : index), ^b12(%v147 : index)
^b14(%v149: index):
%v150 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v151 = llvm.getelementptr %v108[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v152 = llvm.load %v151 : !llvm.ptr -> !llvm.ptr
%v153 = arith.index_cast %v149 : index to i64
%v154 = llvm.getelementptr %v152[%v153] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg4, %v154 : f32, !llvm.ptr
%v155 = arith.addi %v149, %v146 : index
cf.br ^b13(%v155 : index)
^b12(%v156: index):
%v157 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v158 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v159 = llvm.extractvalue %v157[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v160 = llvm.insertvalue %v159, %v158[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v161 = llvm.extractvalue %v157[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v162 = llvm.insertvalue %v161, %v160[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v163 = llvm.extractvalue %v157[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v164 = llvm.insertvalue %v163, %v162[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v165 = llvm.extractvalue %v157[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v166 = llvm.insertvalue %v165, %v164[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v167 = llvm.extractvalue %v157[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v168 = llvm.insertvalue %v167, %v166[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v169 = llvm.extractvalue %v157[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v170 = llvm.insertvalue %v169, %v168[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v170, %v110 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v171 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v171 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_rand(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v172 = llvm.mlir.constant(1 : i64) : i64
%v173 = llvm.alloca %v172 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v174 = llvm.mlir.constant(1 : i64) : i64
%v175 = llvm.alloca %v174 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v176 = llvm.mlir.constant(1 : i64) : i64
%v177 = llvm.alloca %v176 x i32 : (i64) -> !llvm.ptr
%v178 = llvm.mlir.constant(1 : i64) : i64
%v179 = llvm.alloca %v178 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v180 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v181 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v182 = llvm.extractvalue %v180[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v183 = llvm.insertvalue %v182, %v181[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v184 = llvm.extractvalue %v180[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v185 = llvm.insertvalue %v184, %v183[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v186 = llvm.extractvalue %v180[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v187 = llvm.insertvalue %v186, %v185[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v188 = llvm.extractvalue %v180[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v189 = llvm.insertvalue %v188, %v187[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v190 = llvm.extractvalue %v180[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v191 = llvm.insertvalue %v190, %v189[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v192 = llvm.extractvalue %v180[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v193 = llvm.insertvalue %v192, %v191[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v193, %v173 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v194 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v194, %v175 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %arg4, %v177 : i32, !llvm.ptr
%v195 = arith.constant 0 : i32
%v196 = llvm.load %v175 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v197 = llvm.getelementptr %v175[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v198 = llvm.load %v197 : !llvm.ptr -> i32
%v199 = arith.index_cast %v195 : i32 to index
%v200 = arith.index_cast %v198 : i32 to index
%v201 = arith.constant 1 : index
%v202 = arith.constant -1 : index
%v203 = arith.cmpi sle, %v199, %v200 : index
%v204 = arith.select %v203, %v201, %v202 : index
cf.cond_br %v203, ^b15, ^b16
^b15:
%v205 = arith.constant 1 : index
cf.br ^b17(%v199 : index)
^b17(%v206: index):
%v207 = arith.cmpi slt, %v206, %v200 : index
cf.cond_br %v207, ^b18(%v206 : index), ^b19(%v206 : index)
^b18(%v208: index):
%v209 = llvm.load %v177 : !llvm.ptr -> i32
%v210 = arith.constant 1103515245 : i32
%v211 = arith.muli %v209, %v210 : i32
%v212 = arith.constant 12345 : i32
%v213 = arith.addi %v211, %v212 : i32
%v214 = arith.constant 2147483647 : i32
%v215 = arith.constant 0 : i32
%v216 = arith.cmpi eq, %v214, %v215 : i32
scf.if %v216 {
%v217 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v217) : (!llvm.ptr) -> ()
}
%v218 = arith.remsi %v213, %v214 : i32
llvm.store %v218, %v177 : i32, !llvm.ptr
%v219 = llvm.load %v177 : !llvm.ptr -> i32
%v220 = arith.constant 0 : i32
%v221 = arith.cmpi slt, %v219, %v220 : i32
cf.cond_br %v221, ^b20, ^b21
^b20:
%v222 = arith.constant 0 : i32
%v223 = llvm.load %v177 : !llvm.ptr -> i32
%v224 = arith.subi %v222, %v223 : i32
llvm.store %v224, %v177 : i32, !llvm.ptr
cf.br ^b22
^b21:
cf.br ^b22
^b22:
%v225 = llvm.load %v177 : !llvm.ptr -> i32
%v226 = arith.constant 10000 : i32
%v227 = arith.constant 0 : i32
%v228 = arith.cmpi eq, %v226, %v227 : i32
scf.if %v228 {
%v229 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v229) : (!llvm.ptr) -> ()
}
%v230 = arith.remsi %v225, %v226 : i32
%v231 = arith.constant 10000.0 : f64
%v232 = arith.sitofp %v230 : i32 to f64
%v233 = arith.divf %v232, %v231 : f64
%v234 = llvm.load %v175 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v235 = llvm.getelementptr %v175[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v236 = llvm.load %v235 : !llvm.ptr -> !llvm.ptr
%v237 = arith.truncf %v233 : f64 to f32
%v238 = arith.index_cast %v208 : index to i64
%v239 = llvm.getelementptr %v236[%v238] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v237, %v239 : f32, !llvm.ptr
%v240 = arith.addi %v208, %v205 : index
cf.br ^b17(%v240 : index)
^b16:
%v241 = arith.constant -1 : index
cf.br ^b23(%v199 : index)
^b23(%v242: index):
%v243 = arith.cmpi sgt, %v242, %v200 : index
cf.cond_br %v243, ^b24(%v242 : index), ^b19(%v242 : index)
^b24(%v244: index):
%v245 = llvm.load %v177 : !llvm.ptr -> i32
%v246 = arith.constant 1103515245 : i32
%v247 = arith.muli %v245, %v246 : i32
%v248 = arith.constant 12345 : i32
%v249 = arith.addi %v247, %v248 : i32
%v250 = arith.constant 2147483647 : i32
%v251 = arith.constant 0 : i32
%v252 = arith.cmpi eq, %v250, %v251 : i32
scf.if %v252 {
%v253 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v253) : (!llvm.ptr) -> ()
}
%v254 = arith.remsi %v249, %v250 : i32
llvm.store %v254, %v177 : i32, !llvm.ptr
%v255 = llvm.load %v177 : !llvm.ptr -> i32
%v256 = arith.constant 0 : i32
%v257 = arith.cmpi slt, %v255, %v256 : i32
cf.cond_br %v257, ^b25, ^b26
^b25:
%v258 = arith.constant 0 : i32
%v259 = llvm.load %v177 : !llvm.ptr -> i32
%v260 = arith.subi %v258, %v259 : i32
llvm.store %v260, %v177 : i32, !llvm.ptr
cf.br ^b27
^b26:
cf.br ^b27
^b27:
%v261 = llvm.load %v177 : !llvm.ptr -> i32
%v262 = arith.constant 10000 : i32
%v263 = arith.constant 0 : i32
%v264 = arith.cmpi eq, %v262, %v263 : i32
scf.if %v264 {
%v265 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v265) : (!llvm.ptr) -> ()
}
%v266 = arith.remsi %v261, %v262 : i32
%v267 = arith.constant 10000.0 : f64
%v268 = arith.sitofp %v266 : i32 to f64
%v269 = arith.divf %v268, %v267 : f64
%v270 = llvm.load %v175 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v271 = llvm.getelementptr %v175[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v272 = llvm.load %v271 : !llvm.ptr -> !llvm.ptr
%v273 = arith.truncf %v269 : f64 to f32
%v274 = arith.index_cast %v244 : index to i64
%v275 = llvm.getelementptr %v272[%v274] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v273, %v275 : f32, !llvm.ptr
%v276 = arith.addi %v244, %v241 : index
cf.br ^b23(%v276 : index)
^b19(%v277: index):
%v278 = llvm.load %v175 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v279 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v280 = llvm.extractvalue %v278[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v281 = llvm.insertvalue %v280, %v279[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v282 = llvm.extractvalue %v278[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v283 = llvm.insertvalue %v282, %v281[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v284 = llvm.extractvalue %v278[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v285 = llvm.insertvalue %v284, %v283[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v286 = llvm.extractvalue %v278[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v287 = llvm.insertvalue %v286, %v285[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v288 = llvm.extractvalue %v278[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v289 = llvm.insertvalue %v288, %v287[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v290 = llvm.extractvalue %v278[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v291 = llvm.insertvalue %v290, %v289[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v291, %v179 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v292 = llvm.load %v179 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v292 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_randn(%arg0: i32, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v293 = llvm.mlir.constant(1 : i64) : i64
%v294 = llvm.alloca %v293 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v295 = llvm.mlir.constant(1 : i64) : i64
%v296 = llvm.alloca %v295 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v297 = llvm.mlir.constant(1 : i64) : i64
%v298 = llvm.alloca %v297 x i32 : (i64) -> !llvm.ptr
%v299 = llvm.mlir.constant(1 : i64) : i64
%v300 = llvm.alloca %v299 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v301 = func.call @tensor_zeros(%arg0, %arg1, %arg2, %arg3) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v302 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v303 = llvm.extractvalue %v301[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v304 = llvm.insertvalue %v303, %v302[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v305 = llvm.extractvalue %v301[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v306 = llvm.insertvalue %v305, %v304[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v307 = llvm.extractvalue %v301[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v308 = llvm.insertvalue %v307, %v306[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v309 = llvm.extractvalue %v301[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v310 = llvm.insertvalue %v309, %v308[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v311 = llvm.extractvalue %v301[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v312 = llvm.insertvalue %v311, %v310[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v313 = llvm.extractvalue %v301[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v314 = llvm.insertvalue %v313, %v312[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v314, %v294 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v315 = llvm.load %v294 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v315, %v296 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %arg4, %v298 : i32, !llvm.ptr
%v316 = arith.constant 0 : i32
%v317 = llvm.load %v296 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v318 = llvm.getelementptr %v296[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v319 = llvm.load %v318 : !llvm.ptr -> i32
%v320 = arith.index_cast %v316 : i32 to index
%v321 = arith.index_cast %v319 : i32 to index
%v322 = arith.constant 1 : index
%v323 = arith.constant -1 : index
%v324 = arith.cmpi sle, %v320, %v321 : index
%v325 = arith.select %v324, %v322, %v323 : index
cf.cond_br %v324, ^b28, ^b29
^b28:
%v326 = arith.constant 1 : index
cf.br ^b30(%v320 : index)
^b30(%v327: index):
%v328 = arith.cmpi slt, %v327, %v321 : index
cf.cond_br %v328, ^b31(%v327 : index), ^b32(%v327 : index)
^b31(%v329: index):
%v330 = llvm.load %v298 : !llvm.ptr -> i32
%v331 = arith.constant 1103515245 : i32
%v332 = arith.muli %v330, %v331 : i32
%v333 = arith.constant 12345 : i32
%v334 = arith.addi %v332, %v333 : i32
%v335 = arith.constant 2147483647 : i32
%v336 = arith.constant 0 : i32
%v337 = arith.cmpi eq, %v335, %v336 : i32
scf.if %v337 {
%v338 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v338) : (!llvm.ptr) -> ()
}
%v339 = arith.remsi %v334, %v335 : i32
llvm.store %v339, %v298 : i32, !llvm.ptr
%v340 = llvm.load %v298 : !llvm.ptr -> i32
%v341 = arith.constant 0 : i32
%v342 = arith.cmpi slt, %v340, %v341 : i32
cf.cond_br %v342, ^b33, ^b34
^b33:
%v343 = arith.constant 0 : i32
%v344 = llvm.load %v298 : !llvm.ptr -> i32
%v345 = arith.subi %v343, %v344 : i32
llvm.store %v345, %v298 : i32, !llvm.ptr
cf.br ^b35
^b34:
cf.br ^b35
^b35:
%v346 = llvm.load %v298 : !llvm.ptr -> i32
%v347 = arith.constant 10000 : i32
%v348 = arith.constant 0 : i32
%v349 = arith.cmpi eq, %v347, %v348 : i32
scf.if %v349 {
%v350 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v350) : (!llvm.ptr) -> ()
}
%v351 = arith.remsi %v346, %v347 : i32
%v352 = arith.constant 1 : i32
%v353 = arith.addi %v351, %v352 : i32
%v354 = arith.constant 10001.0 : f64
%v355 = arith.sitofp %v353 : i32 to f64
%v356 = arith.divf %v355, %v354 : f64
%v357 = llvm.load %v298 : !llvm.ptr -> i32
%v358 = arith.constant 1103515245 : i32
%v359 = arith.muli %v357, %v358 : i32
%v360 = arith.constant 12345 : i32
%v361 = arith.addi %v359, %v360 : i32
%v362 = arith.constant 2147483647 : i32
%v363 = arith.constant 0 : i32
%v364 = arith.cmpi eq, %v362, %v363 : i32
scf.if %v364 {
%v365 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v365) : (!llvm.ptr) -> ()
}
%v366 = arith.remsi %v361, %v362 : i32
llvm.store %v366, %v298 : i32, !llvm.ptr
%v367 = llvm.load %v298 : !llvm.ptr -> i32
%v368 = arith.constant 0 : i32
%v369 = arith.cmpi slt, %v367, %v368 : i32
cf.cond_br %v369, ^b36, ^b37
^b36:
%v370 = arith.constant 0 : i32
%v371 = llvm.load %v298 : !llvm.ptr -> i32
%v372 = arith.subi %v370, %v371 : i32
llvm.store %v372, %v298 : i32, !llvm.ptr
cf.br ^b38
^b37:
cf.br ^b38
^b38:
%v373 = llvm.load %v298 : !llvm.ptr -> i32
%v374 = arith.constant 10000 : i32
%v375 = arith.constant 0 : i32
%v376 = arith.cmpi eq, %v374, %v375 : i32
scf.if %v376 {
%v377 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v377) : (!llvm.ptr) -> ()
}
%v378 = arith.remsi %v373, %v374 : i32
%v379 = arith.constant 10000.0 : f64
%v380 = arith.sitofp %v378 : i32 to f64
%v381 = arith.divf %v380, %v379 : f64
%v382 = arith.constant 0.0 : f64
%v383 = arith.constant 2.0 : f64
%v384 = func.call @log(%v356) : (f64) -> f64
%v385 = arith.negf %v383 : f64
%v386 = llvm.intr.fmuladd(%v385, %v384, %v382) : (f64, f64, f64) -> f64
%v387 = func.call @sqrt(%v386) : (f64) -> f64
%v388 = arith.constant 0.5 : f64
%v389 = arith.mulf %v387, %v388 : f64
%v390 = llvm.load %v296 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v391 = llvm.getelementptr %v296[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v392 = llvm.load %v391 : !llvm.ptr -> !llvm.ptr
%v393 = arith.truncf %v389 : f64 to f32
%v394 = arith.index_cast %v329 : index to i64
%v395 = llvm.getelementptr %v392[%v394] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v393, %v395 : f32, !llvm.ptr
%v396 = arith.addi %v329, %v326 : index
cf.br ^b30(%v396 : index)
^b29:
%v397 = arith.constant -1 : index
cf.br ^b39(%v320 : index)
^b39(%v398: index):
%v399 = arith.cmpi sgt, %v398, %v321 : index
cf.cond_br %v399, ^b40(%v398 : index), ^b32(%v398 : index)
^b40(%v400: index):
%v401 = llvm.load %v298 : !llvm.ptr -> i32
%v402 = arith.constant 1103515245 : i32
%v403 = arith.muli %v401, %v402 : i32
%v404 = arith.constant 12345 : i32
%v405 = arith.addi %v403, %v404 : i32
%v406 = arith.constant 2147483647 : i32
%v407 = arith.constant 0 : i32
%v408 = arith.cmpi eq, %v406, %v407 : i32
scf.if %v408 {
%v409 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v409) : (!llvm.ptr) -> ()
}
%v410 = arith.remsi %v405, %v406 : i32
llvm.store %v410, %v298 : i32, !llvm.ptr
%v411 = llvm.load %v298 : !llvm.ptr -> i32
%v412 = arith.constant 0 : i32
%v413 = arith.cmpi slt, %v411, %v412 : i32
cf.cond_br %v413, ^b41, ^b42
^b41:
%v414 = arith.constant 0 : i32
%v415 = llvm.load %v298 : !llvm.ptr -> i32
%v416 = arith.subi %v414, %v415 : i32
llvm.store %v416, %v298 : i32, !llvm.ptr
cf.br ^b43
^b42:
cf.br ^b43
^b43:
%v417 = llvm.load %v298 : !llvm.ptr -> i32
%v418 = arith.constant 10000 : i32
%v419 = arith.constant 0 : i32
%v420 = arith.cmpi eq, %v418, %v419 : i32
scf.if %v420 {
%v421 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v421) : (!llvm.ptr) -> ()
}
%v422 = arith.remsi %v417, %v418 : i32
%v423 = arith.constant 1 : i32
%v424 = arith.addi %v422, %v423 : i32
%v425 = arith.constant 10001.0 : f64
%v426 = arith.sitofp %v424 : i32 to f64
%v427 = arith.divf %v426, %v425 : f64
%v428 = llvm.load %v298 : !llvm.ptr -> i32
%v429 = arith.constant 1103515245 : i32
%v430 = arith.muli %v428, %v429 : i32
%v431 = arith.constant 12345 : i32
%v432 = arith.addi %v430, %v431 : i32
%v433 = arith.constant 2147483647 : i32
%v434 = arith.constant 0 : i32
%v435 = arith.cmpi eq, %v433, %v434 : i32
scf.if %v435 {
%v436 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v436) : (!llvm.ptr) -> ()
}
%v437 = arith.remsi %v432, %v433 : i32
llvm.store %v437, %v298 : i32, !llvm.ptr
%v438 = llvm.load %v298 : !llvm.ptr -> i32
%v439 = arith.constant 0 : i32
%v440 = arith.cmpi slt, %v438, %v439 : i32
cf.cond_br %v440, ^b44, ^b45
^b44:
%v441 = arith.constant 0 : i32
%v442 = llvm.load %v298 : !llvm.ptr -> i32
%v443 = arith.subi %v441, %v442 : i32
llvm.store %v443, %v298 : i32, !llvm.ptr
cf.br ^b46
^b45:
cf.br ^b46
^b46:
%v444 = llvm.load %v298 : !llvm.ptr -> i32
%v445 = arith.constant 10000 : i32
%v446 = arith.constant 0 : i32
%v447 = arith.cmpi eq, %v445, %v446 : i32
scf.if %v447 {
%v448 = llvm.mlir.addressof @str_14 : !llvm.ptr
func.call @__flow_fault(%v448) : (!llvm.ptr) -> ()
}
%v449 = arith.remsi %v444, %v445 : i32
%v450 = arith.constant 10000.0 : f64
%v451 = arith.sitofp %v449 : i32 to f64
%v452 = arith.divf %v451, %v450 : f64
%v453 = arith.constant 0.0 : f64
%v454 = arith.constant 2.0 : f64
%v455 = func.call @log(%v427) : (f64) -> f64
%v456 = arith.negf %v454 : f64
%v457 = llvm.intr.fmuladd(%v456, %v455, %v453) : (f64, f64, f64) -> f64
%v458 = func.call @sqrt(%v457) : (f64) -> f64
%v459 = arith.constant 0.5 : f64
%v460 = arith.mulf %v458, %v459 : f64
%v461 = llvm.load %v296 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v462 = llvm.getelementptr %v296[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v463 = llvm.load %v462 : !llvm.ptr -> !llvm.ptr
%v464 = arith.truncf %v460 : f64 to f32
%v465 = arith.index_cast %v400 : index to i64
%v466 = llvm.getelementptr %v463[%v465] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v464, %v466 : f32, !llvm.ptr
%v467 = arith.addi %v400, %v397 : index
cf.br ^b39(%v467 : index)
^b32(%v468: index):
%v469 = llvm.load %v296 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v470 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v471 = llvm.extractvalue %v469[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v472 = llvm.insertvalue %v471, %v470[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v473 = llvm.extractvalue %v469[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v474 = llvm.insertvalue %v473, %v472[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v475 = llvm.extractvalue %v469[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v476 = llvm.insertvalue %v475, %v474[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v477 = llvm.extractvalue %v469[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v478 = llvm.insertvalue %v477, %v476[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v479 = llvm.extractvalue %v469[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v480 = llvm.insertvalue %v479, %v478[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v481 = llvm.extractvalue %v469[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v482 = llvm.insertvalue %v481, %v480[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v482, %v300 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v483 = llvm.load %v300 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v483 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_free(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> () {
%v484 = llvm.mlir.constant(1 : i64) : i64
%v485 = llvm.alloca %v484 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v486 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v487 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v488 = llvm.insertvalue %v487, %v486[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v489 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v490 = llvm.insertvalue %v489, %v488[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v491 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v492 = llvm.insertvalue %v491, %v490[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v493 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v494 = llvm.insertvalue %v493, %v492[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v495 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v496 = llvm.insertvalue %v495, %v494[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v497 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v498 = llvm.insertvalue %v497, %v496[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v498, %v485 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v499 = llvm.load %v485 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v500 = llvm.getelementptr %v485[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v501 = llvm.load %v500 : !llvm.ptr -> !llvm.ptr
func.call @flow_mem_free(%v501) : (!llvm.ptr) -> ()
func.return
}
func.func @tensor_idx(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> i32 {
%v502 = llvm.mlir.constant(1 : i64) : i64
%v503 = llvm.alloca %v502 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v504 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v505 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v506 = llvm.insertvalue %v505, %v504[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v507 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v508 = llvm.insertvalue %v507, %v506[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v509 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v510 = llvm.insertvalue %v509, %v508[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v511 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v512 = llvm.insertvalue %v511, %v510[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v513 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v514 = llvm.insertvalue %v513, %v512[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v515 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v516 = llvm.insertvalue %v515, %v514[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v516, %v503 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v517 = llvm.load %v503 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v518 = llvm.getelementptr %v503[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v519 = llvm.load %v518 : !llvm.ptr -> i32
%v520 = arith.muli %arg1, %v519 : i32
%v521 = arith.addi %v520, %arg2 : i32
%v522 = llvm.load %v503 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v523 = llvm.getelementptr %v503[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v524 = llvm.load %v523 : !llvm.ptr -> i32
%v525 = arith.muli %v521, %v524 : i32
%v526 = arith.addi %v525, %arg3 : i32
%v527 = llvm.load %v503 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v528 = llvm.getelementptr %v503[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v529 = llvm.load %v528 : !llvm.ptr -> i32
%v530 = arith.muli %v526, %v529 : i32
%v531 = arith.addi %v530, %arg4 : i32
func.return %v531 : i32
}
func.func @tensor_get(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32) -> f32 {
%v532 = llvm.mlir.constant(1 : i64) : i64
%v533 = llvm.alloca %v532 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v534 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v535 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v536 = llvm.insertvalue %v535, %v534[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v537 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v538 = llvm.insertvalue %v537, %v536[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v539 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v540 = llvm.insertvalue %v539, %v538[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v541 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v542 = llvm.insertvalue %v541, %v540[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v543 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v544 = llvm.insertvalue %v543, %v542[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v545 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v546 = llvm.insertvalue %v545, %v544[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v546, %v533 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v547 = llvm.load %v533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v548 = llvm.getelementptr %v533[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v549 = llvm.load %v548 : !llvm.ptr -> !llvm.ptr
%v550 = llvm.load %v533 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v551 = func.call @tensor_idx(%v550, %arg1, %arg2, %arg3, %arg4) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v552 = arith.extsi %v551 : i32 to i64
%v553 = llvm.getelementptr %v549[%v552] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v554 = llvm.load %v553 : !llvm.ptr -> f32
func.return %v554 : f32
}
func.func @tensor_set(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: i32, %arg4: i32, %arg5: f32) -> () {
%v555 = llvm.mlir.constant(1 : i64) : i64
%v556 = llvm.alloca %v555 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v557 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v558 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v559 = llvm.insertvalue %v558, %v557[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v560 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v561 = llvm.insertvalue %v560, %v559[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v562 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v563 = llvm.insertvalue %v562, %v561[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v564 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v565 = llvm.insertvalue %v564, %v563[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v566 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v567 = llvm.insertvalue %v566, %v565[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v568 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v569 = llvm.insertvalue %v568, %v567[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v569, %v556 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v570 = llvm.load %v556 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v571 = llvm.getelementptr %v556[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v572 = llvm.load %v571 : !llvm.ptr -> !llvm.ptr
%v573 = llvm.load %v556 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v574 = func.call @tensor_idx(%v573, %arg1, %arg2, %arg3, %arg4) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v575 = arith.extsi %v574 : i32 to i64
%v576 = llvm.getelementptr %v572[%v575] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg5, %v576 : f32, !llvm.ptr
func.return
}
func.func @tensor_get2(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32) -> f32 {
%v577 = llvm.mlir.constant(1 : i64) : i64
%v578 = llvm.alloca %v577 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v579 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v580 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v581 = llvm.insertvalue %v580, %v579[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v582 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v583 = llvm.insertvalue %v582, %v581[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v584 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v585 = llvm.insertvalue %v584, %v583[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v586 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v587 = llvm.insertvalue %v586, %v585[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v588 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v589 = llvm.insertvalue %v588, %v587[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v590 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v591 = llvm.insertvalue %v590, %v589[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v591, %v578 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v592 = llvm.load %v578 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v593 = llvm.getelementptr %v578[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v594 = llvm.load %v593 : !llvm.ptr -> !llvm.ptr
%v595 = llvm.load %v578 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v596 = llvm.getelementptr %v578[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v597 = llvm.load %v596 : !llvm.ptr -> i32
%v598 = arith.muli %arg1, %v597 : i32
%v599 = arith.addi %v598, %arg2 : i32
%v600 = arith.extsi %v599 : i32 to i64
%v601 = llvm.getelementptr %v594[%v600] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v602 = llvm.load %v601 : !llvm.ptr -> f32
func.return %v602 : f32
}
func.func @tensor_set2(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: i32, %arg3: f32) -> () {
%v603 = llvm.mlir.constant(1 : i64) : i64
%v604 = llvm.alloca %v603 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v605 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v606 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v607 = llvm.insertvalue %v606, %v605[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v608 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v609 = llvm.insertvalue %v608, %v607[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v610 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v611 = llvm.insertvalue %v610, %v609[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v612 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v613 = llvm.insertvalue %v612, %v611[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v614 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v615 = llvm.insertvalue %v614, %v613[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v616 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v617 = llvm.insertvalue %v616, %v615[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v617, %v604 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v618 = llvm.load %v604 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v619 = llvm.getelementptr %v604[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v620 = llvm.load %v619 : !llvm.ptr -> !llvm.ptr
%v621 = llvm.load %v604 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v622 = llvm.getelementptr %v604[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v623 = llvm.load %v622 : !llvm.ptr -> i32
%v624 = arith.muli %arg1, %v623 : i32
%v625 = arith.addi %v624, %arg2 : i32
%v626 = arith.extsi %v625 : i32 to i64
%v627 = llvm.getelementptr %v620[%v626] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg3, %v627 : f32, !llvm.ptr
func.return
}
func.func @tensor_get1(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32) -> f32 {
%v628 = llvm.mlir.constant(1 : i64) : i64
%v629 = llvm.alloca %v628 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v630 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v631 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v632 = llvm.insertvalue %v631, %v630[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v633 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v634 = llvm.insertvalue %v633, %v632[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v635 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v636 = llvm.insertvalue %v635, %v634[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v637 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v638 = llvm.insertvalue %v637, %v636[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v639 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v640 = llvm.insertvalue %v639, %v638[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v641 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v642 = llvm.insertvalue %v641, %v640[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v642, %v629 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v643 = llvm.load %v629 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v644 = llvm.getelementptr %v629[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v645 = llvm.load %v644 : !llvm.ptr -> !llvm.ptr
%v646 = arith.extsi %arg1 : i32 to i64
%v647 = llvm.getelementptr %v645[%v646] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v648 = llvm.load %v647 : !llvm.ptr -> f32
func.return %v648 : f32
}
func.func @tensor_set1(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: i32, %arg2: f32) -> () {
%v649 = llvm.mlir.constant(1 : i64) : i64
%v650 = llvm.alloca %v649 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v651 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v652 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v653 = llvm.insertvalue %v652, %v651[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v654 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v655 = llvm.insertvalue %v654, %v653[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v656 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v657 = llvm.insertvalue %v656, %v655[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v658 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v659 = llvm.insertvalue %v658, %v657[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v660 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v661 = llvm.insertvalue %v660, %v659[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v662 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v663 = llvm.insertvalue %v662, %v661[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v663, %v650 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v664 = llvm.load %v650 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v665 = llvm.getelementptr %v650[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v666 = llvm.load %v665 : !llvm.ptr -> !llvm.ptr
%v667 = arith.extsi %arg1 : i32 to i64
%v668 = llvm.getelementptr %v666[%v667] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %arg2, %v668 : f32, !llvm.ptr
func.return
}
func.func @tensor_add(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v669 = llvm.mlir.constant(1 : i64) : i64
%v670 = llvm.alloca %v669 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v671 = llvm.mlir.constant(1 : i64) : i64
%v672 = llvm.alloca %v671 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v673 = llvm.mlir.constant(1 : i64) : i64
%v674 = llvm.alloca %v673 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v675 = llvm.mlir.constant(1 : i64) : i64
%v676 = llvm.alloca %v675 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v677 = llvm.mlir.constant(1 : i64) : i64
%v678 = llvm.alloca %v677 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v679 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v680 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v681 = llvm.insertvalue %v680, %v679[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v682 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v683 = llvm.insertvalue %v682, %v681[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v684 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v685 = llvm.insertvalue %v684, %v683[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v686 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v687 = llvm.insertvalue %v686, %v685[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v688 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v689 = llvm.insertvalue %v688, %v687[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v690 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v691 = llvm.insertvalue %v690, %v689[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v691, %v670 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v692 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v693 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v694 = llvm.insertvalue %v693, %v692[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v695 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v696 = llvm.insertvalue %v695, %v694[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v697 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v698 = llvm.insertvalue %v697, %v696[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v699 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v700 = llvm.insertvalue %v699, %v698[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v701 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v702 = llvm.insertvalue %v701, %v700[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v703 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v704 = llvm.insertvalue %v703, %v702[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v704, %v672 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v705 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v706 = llvm.getelementptr %v670[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v707 = llvm.load %v706 : !llvm.ptr -> i32
%v708 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v709 = llvm.getelementptr %v670[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v710 = llvm.load %v709 : !llvm.ptr -> i32
%v711 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v712 = llvm.getelementptr %v670[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v713 = llvm.load %v712 : !llvm.ptr -> i32
%v714 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v715 = llvm.getelementptr %v670[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v716 = llvm.load %v715 : !llvm.ptr -> i32
%v717 = func.call @tensor_zeros(%v707, %v710, %v713, %v716) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v718 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v719 = llvm.extractvalue %v717[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v720 = llvm.insertvalue %v719, %v718[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v721 = llvm.extractvalue %v717[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v722 = llvm.insertvalue %v721, %v720[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v723 = llvm.extractvalue %v717[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v724 = llvm.insertvalue %v723, %v722[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v725 = llvm.extractvalue %v717[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v726 = llvm.insertvalue %v725, %v724[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v727 = llvm.extractvalue %v717[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v728 = llvm.insertvalue %v727, %v726[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v729 = llvm.extractvalue %v717[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v730 = llvm.insertvalue %v729, %v728[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v730, %v674 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v731 = llvm.load %v674 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v731, %v676 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v732 = arith.constant 0 : i32
%v733 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v734 = llvm.getelementptr %v670[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v735 = llvm.load %v734 : !llvm.ptr -> i32
%v736 = arith.index_cast %v732 : i32 to index
%v737 = arith.index_cast %v735 : i32 to index
%v738 = arith.constant 1 : index
%v739 = arith.constant -1 : index
%v740 = arith.cmpi sle, %v736, %v737 : index
%v741 = arith.select %v740, %v738, %v739 : index
cf.cond_br %v740, ^b47, ^b48
^b47:
%v742 = arith.constant 1 : index
cf.br ^b49(%v736 : index)
^b49(%v743: index):
%v744 = arith.cmpi slt, %v743, %v737 : index
cf.cond_br %v744, ^b50(%v743 : index), ^b51(%v743 : index)
^b50(%v745: index):
%v746 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v747 = llvm.getelementptr %v670[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v748 = llvm.load %v747 : !llvm.ptr -> !llvm.ptr
%v749 = arith.index_cast %v745 : index to i64
%v750 = llvm.getelementptr %v748[%v749] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v751 = llvm.load %v750 : !llvm.ptr -> f32
%v752 = llvm.load %v672 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v753 = llvm.getelementptr %v672[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v754 = llvm.load %v753 : !llvm.ptr -> !llvm.ptr
%v755 = arith.index_cast %v745 : index to i64
%v756 = llvm.getelementptr %v754[%v755] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v757 = llvm.load %v756 : !llvm.ptr -> f32
%v758 = arith.addf %v751, %v757 : f32
%v759 = llvm.load %v676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v760 = llvm.getelementptr %v676[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v761 = llvm.load %v760 : !llvm.ptr -> !llvm.ptr
%v762 = arith.index_cast %v745 : index to i64
%v763 = llvm.getelementptr %v761[%v762] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v758, %v763 : f32, !llvm.ptr
%v764 = arith.addi %v745, %v742 : index
cf.br ^b49(%v764 : index)
^b48:
%v765 = arith.constant -1 : index
cf.br ^b52(%v736 : index)
^b52(%v766: index):
%v767 = arith.cmpi sgt, %v766, %v737 : index
cf.cond_br %v767, ^b53(%v766 : index), ^b51(%v766 : index)
^b53(%v768: index):
%v769 = llvm.load %v670 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v770 = llvm.getelementptr %v670[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v771 = llvm.load %v770 : !llvm.ptr -> !llvm.ptr
%v772 = arith.index_cast %v768 : index to i64
%v773 = llvm.getelementptr %v771[%v772] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v774 = llvm.load %v773 : !llvm.ptr -> f32
%v775 = llvm.load %v672 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v776 = llvm.getelementptr %v672[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v777 = llvm.load %v776 : !llvm.ptr -> !llvm.ptr
%v778 = arith.index_cast %v768 : index to i64
%v779 = llvm.getelementptr %v777[%v778] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v780 = llvm.load %v779 : !llvm.ptr -> f32
%v781 = arith.addf %v774, %v780 : f32
%v782 = llvm.load %v676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v783 = llvm.getelementptr %v676[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v784 = llvm.load %v783 : !llvm.ptr -> !llvm.ptr
%v785 = arith.index_cast %v768 : index to i64
%v786 = llvm.getelementptr %v784[%v785] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v781, %v786 : f32, !llvm.ptr
%v787 = arith.addi %v768, %v765 : index
cf.br ^b52(%v787 : index)
^b51(%v788: index):
%v789 = llvm.load %v676 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v790 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v791 = llvm.extractvalue %v789[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v792 = llvm.insertvalue %v791, %v790[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v793 = llvm.extractvalue %v789[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v794 = llvm.insertvalue %v793, %v792[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v795 = llvm.extractvalue %v789[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v796 = llvm.insertvalue %v795, %v794[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v797 = llvm.extractvalue %v789[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v798 = llvm.insertvalue %v797, %v796[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v799 = llvm.extractvalue %v789[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v800 = llvm.insertvalue %v799, %v798[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v801 = llvm.extractvalue %v789[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v802 = llvm.insertvalue %v801, %v800[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v802, %v678 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v803 = llvm.load %v678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v803 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sub(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v804 = llvm.mlir.constant(1 : i64) : i64
%v805 = llvm.alloca %v804 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v806 = llvm.mlir.constant(1 : i64) : i64
%v807 = llvm.alloca %v806 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v808 = llvm.mlir.constant(1 : i64) : i64
%v809 = llvm.alloca %v808 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v810 = llvm.mlir.constant(1 : i64) : i64
%v811 = llvm.alloca %v810 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v812 = llvm.mlir.constant(1 : i64) : i64
%v813 = llvm.alloca %v812 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v814 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v815 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v816 = llvm.insertvalue %v815, %v814[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v817 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v818 = llvm.insertvalue %v817, %v816[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v819 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v820 = llvm.insertvalue %v819, %v818[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v821 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v822 = llvm.insertvalue %v821, %v820[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v823 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v824 = llvm.insertvalue %v823, %v822[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v825 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v826 = llvm.insertvalue %v825, %v824[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v826, %v805 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v827 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v828 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v829 = llvm.insertvalue %v828, %v827[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v830 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v831 = llvm.insertvalue %v830, %v829[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v832 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v833 = llvm.insertvalue %v832, %v831[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v834 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v835 = llvm.insertvalue %v834, %v833[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v836 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v837 = llvm.insertvalue %v836, %v835[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v838 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v839 = llvm.insertvalue %v838, %v837[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v839, %v807 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v840 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v841 = llvm.getelementptr %v805[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v842 = llvm.load %v841 : !llvm.ptr -> i32
%v843 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v844 = llvm.getelementptr %v805[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v845 = llvm.load %v844 : !llvm.ptr -> i32
%v846 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v847 = llvm.getelementptr %v805[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v848 = llvm.load %v847 : !llvm.ptr -> i32
%v849 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v850 = llvm.getelementptr %v805[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v851 = llvm.load %v850 : !llvm.ptr -> i32
%v852 = func.call @tensor_zeros(%v842, %v845, %v848, %v851) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v853 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v854 = llvm.extractvalue %v852[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v855 = llvm.insertvalue %v854, %v853[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v856 = llvm.extractvalue %v852[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v857 = llvm.insertvalue %v856, %v855[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v858 = llvm.extractvalue %v852[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v859 = llvm.insertvalue %v858, %v857[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v860 = llvm.extractvalue %v852[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v861 = llvm.insertvalue %v860, %v859[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v862 = llvm.extractvalue %v852[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v863 = llvm.insertvalue %v862, %v861[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v864 = llvm.extractvalue %v852[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v865 = llvm.insertvalue %v864, %v863[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v865, %v809 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v866 = llvm.load %v809 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v866, %v811 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v867 = arith.constant 0 : i32
%v868 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v869 = llvm.getelementptr %v805[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v870 = llvm.load %v869 : !llvm.ptr -> i32
%v871 = arith.index_cast %v867 : i32 to index
%v872 = arith.index_cast %v870 : i32 to index
%v873 = arith.constant 1 : index
%v874 = arith.constant -1 : index
%v875 = arith.cmpi sle, %v871, %v872 : index
%v876 = arith.select %v875, %v873, %v874 : index
cf.cond_br %v875, ^b54, ^b55
^b54:
%v877 = arith.constant 1 : index
cf.br ^b56(%v871 : index)
^b56(%v878: index):
%v879 = arith.cmpi slt, %v878, %v872 : index
cf.cond_br %v879, ^b57(%v878 : index), ^b58(%v878 : index)
^b57(%v880: index):
%v881 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v882 = llvm.getelementptr %v805[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v883 = llvm.load %v882 : !llvm.ptr -> !llvm.ptr
%v884 = arith.index_cast %v880 : index to i64
%v885 = llvm.getelementptr %v883[%v884] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v886 = llvm.load %v885 : !llvm.ptr -> f32
%v887 = llvm.load %v807 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v888 = llvm.getelementptr %v807[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v889 = llvm.load %v888 : !llvm.ptr -> !llvm.ptr
%v890 = arith.index_cast %v880 : index to i64
%v891 = llvm.getelementptr %v889[%v890] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v892 = llvm.load %v891 : !llvm.ptr -> f32
%v893 = arith.subf %v886, %v892 : f32
%v894 = llvm.load %v811 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v895 = llvm.getelementptr %v811[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v896 = llvm.load %v895 : !llvm.ptr -> !llvm.ptr
%v897 = arith.index_cast %v880 : index to i64
%v898 = llvm.getelementptr %v896[%v897] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v893, %v898 : f32, !llvm.ptr
%v899 = arith.addi %v880, %v877 : index
cf.br ^b56(%v899 : index)
^b55:
%v900 = arith.constant -1 : index
cf.br ^b59(%v871 : index)
^b59(%v901: index):
%v902 = arith.cmpi sgt, %v901, %v872 : index
cf.cond_br %v902, ^b60(%v901 : index), ^b58(%v901 : index)
^b60(%v903: index):
%v904 = llvm.load %v805 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v905 = llvm.getelementptr %v805[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v906 = llvm.load %v905 : !llvm.ptr -> !llvm.ptr
%v907 = arith.index_cast %v903 : index to i64
%v908 = llvm.getelementptr %v906[%v907] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v909 = llvm.load %v908 : !llvm.ptr -> f32
%v910 = llvm.load %v807 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v911 = llvm.getelementptr %v807[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v912 = llvm.load %v911 : !llvm.ptr -> !llvm.ptr
%v913 = arith.index_cast %v903 : index to i64
%v914 = llvm.getelementptr %v912[%v913] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v915 = llvm.load %v914 : !llvm.ptr -> f32
%v916 = arith.subf %v909, %v915 : f32
%v917 = llvm.load %v811 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v918 = llvm.getelementptr %v811[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v919 = llvm.load %v918 : !llvm.ptr -> !llvm.ptr
%v920 = arith.index_cast %v903 : index to i64
%v921 = llvm.getelementptr %v919[%v920] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v916, %v921 : f32, !llvm.ptr
%v922 = arith.addi %v903, %v900 : index
cf.br ^b59(%v922 : index)
^b58(%v923: index):
%v924 = llvm.load %v811 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v925 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v926 = llvm.extractvalue %v924[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v927 = llvm.insertvalue %v926, %v925[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v928 = llvm.extractvalue %v924[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v929 = llvm.insertvalue %v928, %v927[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v930 = llvm.extractvalue %v924[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v931 = llvm.insertvalue %v930, %v929[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v932 = llvm.extractvalue %v924[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v933 = llvm.insertvalue %v932, %v931[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v934 = llvm.extractvalue %v924[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v935 = llvm.insertvalue %v934, %v933[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v936 = llvm.extractvalue %v924[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v937 = llvm.insertvalue %v936, %v935[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v937, %v813 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v938 = llvm.load %v813 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v938 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v939 = llvm.mlir.constant(1 : i64) : i64
%v940 = llvm.alloca %v939 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v941 = llvm.mlir.constant(1 : i64) : i64
%v942 = llvm.alloca %v941 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v943 = llvm.mlir.constant(1 : i64) : i64
%v944 = llvm.alloca %v943 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v945 = llvm.mlir.constant(1 : i64) : i64
%v946 = llvm.alloca %v945 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v947 = llvm.mlir.constant(1 : i64) : i64
%v948 = llvm.alloca %v947 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v949 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v950 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v951 = llvm.insertvalue %v950, %v949[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v952 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v953 = llvm.insertvalue %v952, %v951[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v954 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v955 = llvm.insertvalue %v954, %v953[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v956 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v957 = llvm.insertvalue %v956, %v955[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v958 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v959 = llvm.insertvalue %v958, %v957[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v960 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v961 = llvm.insertvalue %v960, %v959[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v961, %v940 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v962 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v963 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v964 = llvm.insertvalue %v963, %v962[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v965 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v966 = llvm.insertvalue %v965, %v964[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v967 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v968 = llvm.insertvalue %v967, %v966[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v969 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v970 = llvm.insertvalue %v969, %v968[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v971 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v972 = llvm.insertvalue %v971, %v970[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v973 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v974 = llvm.insertvalue %v973, %v972[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v974, %v942 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v975 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v976 = llvm.getelementptr %v940[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v977 = llvm.load %v976 : !llvm.ptr -> i32
%v978 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v979 = llvm.getelementptr %v940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v980 = llvm.load %v979 : !llvm.ptr -> i32
%v981 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v982 = llvm.getelementptr %v940[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v983 = llvm.load %v982 : !llvm.ptr -> i32
%v984 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v985 = llvm.getelementptr %v940[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v986 = llvm.load %v985 : !llvm.ptr -> i32
%v987 = func.call @tensor_zeros(%v977, %v980, %v983, %v986) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v988 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v989 = llvm.extractvalue %v987[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v990 = llvm.insertvalue %v989, %v988[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v991 = llvm.extractvalue %v987[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v992 = llvm.insertvalue %v991, %v990[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v993 = llvm.extractvalue %v987[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v994 = llvm.insertvalue %v993, %v992[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v995 = llvm.extractvalue %v987[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v996 = llvm.insertvalue %v995, %v994[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v997 = llvm.extractvalue %v987[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v998 = llvm.insertvalue %v997, %v996[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v999 = llvm.extractvalue %v987[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1000 = llvm.insertvalue %v999, %v998[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1000, %v944 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1001 = llvm.load %v944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1001, %v946 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1002 = arith.constant 0 : i32
%v1003 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1004 = llvm.getelementptr %v940[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1005 = llvm.load %v1004 : !llvm.ptr -> i32
%v1006 = arith.index_cast %v1002 : i32 to index
%v1007 = arith.index_cast %v1005 : i32 to index
%v1008 = arith.constant 1 : index
%v1009 = arith.constant -1 : index
%v1010 = arith.cmpi sle, %v1006, %v1007 : index
%v1011 = arith.select %v1010, %v1008, %v1009 : index
cf.cond_br %v1010, ^b61, ^b62
^b61:
%v1012 = arith.constant 1 : index
cf.br ^b63(%v1006 : index)
^b63(%v1013: index):
%v1014 = arith.cmpi slt, %v1013, %v1007 : index
cf.cond_br %v1014, ^b64(%v1013 : index), ^b65(%v1013 : index)
^b64(%v1015: index):
%v1016 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1017 = llvm.getelementptr %v940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1018 = llvm.load %v1017 : !llvm.ptr -> !llvm.ptr
%v1019 = arith.index_cast %v1015 : index to i64
%v1020 = llvm.getelementptr %v1018[%v1019] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1021 = llvm.load %v1020 : !llvm.ptr -> f32
%v1022 = llvm.load %v942 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1023 = llvm.getelementptr %v942[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1024 = llvm.load %v1023 : !llvm.ptr -> !llvm.ptr
%v1025 = arith.index_cast %v1015 : index to i64
%v1026 = llvm.getelementptr %v1024[%v1025] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1027 = llvm.load %v1026 : !llvm.ptr -> f32
%v1028 = arith.mulf %v1021, %v1027 : f32
%v1029 = llvm.load %v946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1030 = llvm.getelementptr %v946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1031 = llvm.load %v1030 : !llvm.ptr -> !llvm.ptr
%v1032 = arith.index_cast %v1015 : index to i64
%v1033 = llvm.getelementptr %v1031[%v1032] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1028, %v1033 : f32, !llvm.ptr
%v1034 = arith.addi %v1015, %v1012 : index
cf.br ^b63(%v1034 : index)
^b62:
%v1035 = arith.constant -1 : index
cf.br ^b66(%v1006 : index)
^b66(%v1036: index):
%v1037 = arith.cmpi sgt, %v1036, %v1007 : index
cf.cond_br %v1037, ^b67(%v1036 : index), ^b65(%v1036 : index)
^b67(%v1038: index):
%v1039 = llvm.load %v940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1040 = llvm.getelementptr %v940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1041 = llvm.load %v1040 : !llvm.ptr -> !llvm.ptr
%v1042 = arith.index_cast %v1038 : index to i64
%v1043 = llvm.getelementptr %v1041[%v1042] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1044 = llvm.load %v1043 : !llvm.ptr -> f32
%v1045 = llvm.load %v942 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1046 = llvm.getelementptr %v942[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1047 = llvm.load %v1046 : !llvm.ptr -> !llvm.ptr
%v1048 = arith.index_cast %v1038 : index to i64
%v1049 = llvm.getelementptr %v1047[%v1048] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1050 = llvm.load %v1049 : !llvm.ptr -> f32
%v1051 = arith.mulf %v1044, %v1050 : f32
%v1052 = llvm.load %v946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1053 = llvm.getelementptr %v946[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1054 = llvm.load %v1053 : !llvm.ptr -> !llvm.ptr
%v1055 = arith.index_cast %v1038 : index to i64
%v1056 = llvm.getelementptr %v1054[%v1055] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1051, %v1056 : f32, !llvm.ptr
%v1057 = arith.addi %v1038, %v1035 : index
cf.br ^b66(%v1057 : index)
^b65(%v1058: index):
%v1059 = llvm.load %v946 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1060 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1061 = llvm.extractvalue %v1059[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1062 = llvm.insertvalue %v1061, %v1060[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1063 = llvm.extractvalue %v1059[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1064 = llvm.insertvalue %v1063, %v1062[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1065 = llvm.extractvalue %v1059[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1066 = llvm.insertvalue %v1065, %v1064[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1067 = llvm.extractvalue %v1059[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1068 = llvm.insertvalue %v1067, %v1066[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1069 = llvm.extractvalue %v1059[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1070 = llvm.insertvalue %v1069, %v1068[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1071 = llvm.extractvalue %v1059[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1072 = llvm.insertvalue %v1071, %v1070[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1072, %v948 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1073 = llvm.load %v948 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1073 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_div(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1074 = llvm.mlir.constant(1 : i64) : i64
%v1075 = llvm.alloca %v1074 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1076 = llvm.mlir.constant(1 : i64) : i64
%v1077 = llvm.alloca %v1076 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1078 = llvm.mlir.constant(1 : i64) : i64
%v1079 = llvm.alloca %v1078 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1080 = llvm.mlir.constant(1 : i64) : i64
%v1081 = llvm.alloca %v1080 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1082 = llvm.mlir.constant(1 : i64) : i64
%v1083 = llvm.alloca %v1082 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1084 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1085 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1086 = llvm.insertvalue %v1085, %v1084[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1087 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1088 = llvm.insertvalue %v1087, %v1086[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1089 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1090 = llvm.insertvalue %v1089, %v1088[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1091 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1092 = llvm.insertvalue %v1091, %v1090[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1093 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1094 = llvm.insertvalue %v1093, %v1092[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1095 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1096 = llvm.insertvalue %v1095, %v1094[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1096, %v1075 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1097 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1098 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1099 = llvm.insertvalue %v1098, %v1097[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1100 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1101 = llvm.insertvalue %v1100, %v1099[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1102 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1103 = llvm.insertvalue %v1102, %v1101[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1104 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1105 = llvm.insertvalue %v1104, %v1103[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1106 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1107 = llvm.insertvalue %v1106, %v1105[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1108 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1109 = llvm.insertvalue %v1108, %v1107[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1109, %v1077 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1110 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1111 = llvm.getelementptr %v1075[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1112 = llvm.load %v1111 : !llvm.ptr -> i32
%v1113 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1114 = llvm.getelementptr %v1075[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1115 = llvm.load %v1114 : !llvm.ptr -> i32
%v1116 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1117 = llvm.getelementptr %v1075[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1118 = llvm.load %v1117 : !llvm.ptr -> i32
%v1119 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1120 = llvm.getelementptr %v1075[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1121 = llvm.load %v1120 : !llvm.ptr -> i32
%v1122 = func.call @tensor_zeros(%v1112, %v1115, %v1118, %v1121) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1123 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1124 = llvm.extractvalue %v1122[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1125 = llvm.insertvalue %v1124, %v1123[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1126 = llvm.extractvalue %v1122[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1127 = llvm.insertvalue %v1126, %v1125[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1128 = llvm.extractvalue %v1122[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1129 = llvm.insertvalue %v1128, %v1127[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1130 = llvm.extractvalue %v1122[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1131 = llvm.insertvalue %v1130, %v1129[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1132 = llvm.extractvalue %v1122[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1133 = llvm.insertvalue %v1132, %v1131[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1134 = llvm.extractvalue %v1122[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1135 = llvm.insertvalue %v1134, %v1133[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1135, %v1079 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1136 = llvm.load %v1079 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1136, %v1081 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1137 = arith.constant 0 : i32
%v1138 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1139 = llvm.getelementptr %v1075[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1140 = llvm.load %v1139 : !llvm.ptr -> i32
%v1141 = arith.index_cast %v1137 : i32 to index
%v1142 = arith.index_cast %v1140 : i32 to index
%v1143 = arith.constant 1 : index
%v1144 = arith.constant -1 : index
%v1145 = arith.cmpi sle, %v1141, %v1142 : index
%v1146 = arith.select %v1145, %v1143, %v1144 : index
cf.cond_br %v1145, ^b68, ^b69
^b68:
%v1147 = arith.constant 1 : index
cf.br ^b70(%v1141 : index)
^b70(%v1148: index):
%v1149 = arith.cmpi slt, %v1148, %v1142 : index
cf.cond_br %v1149, ^b71(%v1148 : index), ^b72(%v1148 : index)
^b71(%v1150: index):
%v1151 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1152 = llvm.getelementptr %v1075[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1153 = llvm.load %v1152 : !llvm.ptr -> !llvm.ptr
%v1154 = arith.index_cast %v1150 : index to i64
%v1155 = llvm.getelementptr %v1153[%v1154] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1156 = llvm.load %v1155 : !llvm.ptr -> f32
%v1157 = llvm.load %v1077 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1158 = llvm.getelementptr %v1077[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1159 = llvm.load %v1158 : !llvm.ptr -> !llvm.ptr
%v1160 = arith.index_cast %v1150 : index to i64
%v1161 = llvm.getelementptr %v1159[%v1160] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1162 = llvm.load %v1161 : !llvm.ptr -> f32
%v1163 = arith.divf %v1156, %v1162 : f32
%v1164 = llvm.load %v1081 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1165 = llvm.getelementptr %v1081[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1166 = llvm.load %v1165 : !llvm.ptr -> !llvm.ptr
%v1167 = arith.index_cast %v1150 : index to i64
%v1168 = llvm.getelementptr %v1166[%v1167] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1163, %v1168 : f32, !llvm.ptr
%v1169 = arith.addi %v1150, %v1147 : index
cf.br ^b70(%v1169 : index)
^b69:
%v1170 = arith.constant -1 : index
cf.br ^b73(%v1141 : index)
^b73(%v1171: index):
%v1172 = arith.cmpi sgt, %v1171, %v1142 : index
cf.cond_br %v1172, ^b74(%v1171 : index), ^b72(%v1171 : index)
^b74(%v1173: index):
%v1174 = llvm.load %v1075 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1175 = llvm.getelementptr %v1075[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1176 = llvm.load %v1175 : !llvm.ptr -> !llvm.ptr
%v1177 = arith.index_cast %v1173 : index to i64
%v1178 = llvm.getelementptr %v1176[%v1177] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1179 = llvm.load %v1178 : !llvm.ptr -> f32
%v1180 = llvm.load %v1077 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1181 = llvm.getelementptr %v1077[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1182 = llvm.load %v1181 : !llvm.ptr -> !llvm.ptr
%v1183 = arith.index_cast %v1173 : index to i64
%v1184 = llvm.getelementptr %v1182[%v1183] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1185 = llvm.load %v1184 : !llvm.ptr -> f32
%v1186 = arith.divf %v1179, %v1185 : f32
%v1187 = llvm.load %v1081 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1188 = llvm.getelementptr %v1081[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1189 = llvm.load %v1188 : !llvm.ptr -> !llvm.ptr
%v1190 = arith.index_cast %v1173 : index to i64
%v1191 = llvm.getelementptr %v1189[%v1190] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1186, %v1191 : f32, !llvm.ptr
%v1192 = arith.addi %v1173, %v1170 : index
cf.br ^b73(%v1192 : index)
^b72(%v1193: index):
%v1194 = llvm.load %v1081 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1195 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1196 = llvm.extractvalue %v1194[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1197 = llvm.insertvalue %v1196, %v1195[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1198 = llvm.extractvalue %v1194[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1199 = llvm.insertvalue %v1198, %v1197[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1200 = llvm.extractvalue %v1194[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1201 = llvm.insertvalue %v1200, %v1199[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1202 = llvm.extractvalue %v1194[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1203 = llvm.insertvalue %v1202, %v1201[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1204 = llvm.extractvalue %v1194[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1205 = llvm.insertvalue %v1204, %v1203[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1206 = llvm.extractvalue %v1194[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1207 = llvm.insertvalue %v1206, %v1205[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1207, %v1083 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1208 = llvm.load %v1083 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1208 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_scale(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1209 = llvm.mlir.constant(1 : i64) : i64
%v1210 = llvm.alloca %v1209 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1211 = llvm.mlir.constant(1 : i64) : i64
%v1212 = llvm.alloca %v1211 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1213 = llvm.mlir.constant(1 : i64) : i64
%v1214 = llvm.alloca %v1213 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1215 = llvm.mlir.constant(1 : i64) : i64
%v1216 = llvm.alloca %v1215 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1217 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1218 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1219 = llvm.insertvalue %v1218, %v1217[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1220 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1221 = llvm.insertvalue %v1220, %v1219[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1222 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1223 = llvm.insertvalue %v1222, %v1221[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1224 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1225 = llvm.insertvalue %v1224, %v1223[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1226 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1227 = llvm.insertvalue %v1226, %v1225[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1228 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1229 = llvm.insertvalue %v1228, %v1227[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1229, %v1210 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1230 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1231 = llvm.getelementptr %v1210[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1232 = llvm.load %v1231 : !llvm.ptr -> i32
%v1233 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1234 = llvm.getelementptr %v1210[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1235 = llvm.load %v1234 : !llvm.ptr -> i32
%v1236 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1237 = llvm.getelementptr %v1210[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1238 = llvm.load %v1237 : !llvm.ptr -> i32
%v1239 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1240 = llvm.getelementptr %v1210[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1241 = llvm.load %v1240 : !llvm.ptr -> i32
%v1242 = func.call @tensor_zeros(%v1232, %v1235, %v1238, %v1241) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1243 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1244 = llvm.extractvalue %v1242[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1245 = llvm.insertvalue %v1244, %v1243[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1246 = llvm.extractvalue %v1242[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1247 = llvm.insertvalue %v1246, %v1245[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1248 = llvm.extractvalue %v1242[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1249 = llvm.insertvalue %v1248, %v1247[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1250 = llvm.extractvalue %v1242[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1251 = llvm.insertvalue %v1250, %v1249[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1252 = llvm.extractvalue %v1242[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1253 = llvm.insertvalue %v1252, %v1251[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1254 = llvm.extractvalue %v1242[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1255 = llvm.insertvalue %v1254, %v1253[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1255, %v1212 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1256 = llvm.load %v1212 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1256, %v1214 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1257 = arith.constant 0 : i32
%v1258 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1259 = llvm.getelementptr %v1210[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1260 = llvm.load %v1259 : !llvm.ptr -> i32
%v1261 = arith.index_cast %v1257 : i32 to index
%v1262 = arith.index_cast %v1260 : i32 to index
%v1263 = arith.constant 1 : index
%v1264 = arith.constant -1 : index
%v1265 = arith.cmpi sle, %v1261, %v1262 : index
%v1266 = arith.select %v1265, %v1263, %v1264 : index
cf.cond_br %v1265, ^b75, ^b76
^b75:
%v1267 = arith.constant 1 : index
cf.br ^b77(%v1261 : index)
^b77(%v1268: index):
%v1269 = arith.cmpi slt, %v1268, %v1262 : index
cf.cond_br %v1269, ^b78(%v1268 : index), ^b79(%v1268 : index)
^b78(%v1270: index):
%v1271 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1272 = llvm.getelementptr %v1210[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1273 = llvm.load %v1272 : !llvm.ptr -> !llvm.ptr
%v1274 = arith.index_cast %v1270 : index to i64
%v1275 = llvm.getelementptr %v1273[%v1274] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1276 = llvm.load %v1275 : !llvm.ptr -> f32
%v1277 = arith.mulf %v1276, %arg1 : f32
%v1278 = llvm.load %v1214 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1279 = llvm.getelementptr %v1214[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1280 = llvm.load %v1279 : !llvm.ptr -> !llvm.ptr
%v1281 = arith.index_cast %v1270 : index to i64
%v1282 = llvm.getelementptr %v1280[%v1281] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1277, %v1282 : f32, !llvm.ptr
%v1283 = arith.addi %v1270, %v1267 : index
cf.br ^b77(%v1283 : index)
^b76:
%v1284 = arith.constant -1 : index
cf.br ^b80(%v1261 : index)
^b80(%v1285: index):
%v1286 = arith.cmpi sgt, %v1285, %v1262 : index
cf.cond_br %v1286, ^b81(%v1285 : index), ^b79(%v1285 : index)
^b81(%v1287: index):
%v1288 = llvm.load %v1210 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1289 = llvm.getelementptr %v1210[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1290 = llvm.load %v1289 : !llvm.ptr -> !llvm.ptr
%v1291 = arith.index_cast %v1287 : index to i64
%v1292 = llvm.getelementptr %v1290[%v1291] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1293 = llvm.load %v1292 : !llvm.ptr -> f32
%v1294 = arith.mulf %v1293, %arg1 : f32
%v1295 = llvm.load %v1214 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1296 = llvm.getelementptr %v1214[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1297 = llvm.load %v1296 : !llvm.ptr -> !llvm.ptr
%v1298 = arith.index_cast %v1287 : index to i64
%v1299 = llvm.getelementptr %v1297[%v1298] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1294, %v1299 : f32, !llvm.ptr
%v1300 = arith.addi %v1287, %v1284 : index
cf.br ^b80(%v1300 : index)
^b79(%v1301: index):
%v1302 = llvm.load %v1214 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1303 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1304 = llvm.extractvalue %v1302[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1305 = llvm.insertvalue %v1304, %v1303[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1306 = llvm.extractvalue %v1302[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1307 = llvm.insertvalue %v1306, %v1305[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1308 = llvm.extractvalue %v1302[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1309 = llvm.insertvalue %v1308, %v1307[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1310 = llvm.extractvalue %v1302[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1311 = llvm.insertvalue %v1310, %v1309[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1312 = llvm.extractvalue %v1302[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1313 = llvm.insertvalue %v1312, %v1311[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1314 = llvm.extractvalue %v1302[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1315 = llvm.insertvalue %v1314, %v1313[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1315, %v1216 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1316 = llvm.load %v1216 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1316 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_add_scalar(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: f32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1317 = llvm.mlir.constant(1 : i64) : i64
%v1318 = llvm.alloca %v1317 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1319 = llvm.mlir.constant(1 : i64) : i64
%v1320 = llvm.alloca %v1319 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1321 = llvm.mlir.constant(1 : i64) : i64
%v1322 = llvm.alloca %v1321 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1323 = llvm.mlir.constant(1 : i64) : i64
%v1324 = llvm.alloca %v1323 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1325 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1326 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1327 = llvm.insertvalue %v1326, %v1325[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1328 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1329 = llvm.insertvalue %v1328, %v1327[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1330 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1331 = llvm.insertvalue %v1330, %v1329[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1332 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1333 = llvm.insertvalue %v1332, %v1331[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1334 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1335 = llvm.insertvalue %v1334, %v1333[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1336 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1337 = llvm.insertvalue %v1336, %v1335[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1337, %v1318 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1338 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1339 = llvm.getelementptr %v1318[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1340 = llvm.load %v1339 : !llvm.ptr -> i32
%v1341 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1342 = llvm.getelementptr %v1318[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1343 = llvm.load %v1342 : !llvm.ptr -> i32
%v1344 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1345 = llvm.getelementptr %v1318[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1346 = llvm.load %v1345 : !llvm.ptr -> i32
%v1347 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1348 = llvm.getelementptr %v1318[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1349 = llvm.load %v1348 : !llvm.ptr -> i32
%v1350 = func.call @tensor_zeros(%v1340, %v1343, %v1346, %v1349) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1351 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1352 = llvm.extractvalue %v1350[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1353 = llvm.insertvalue %v1352, %v1351[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1354 = llvm.extractvalue %v1350[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1355 = llvm.insertvalue %v1354, %v1353[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1356 = llvm.extractvalue %v1350[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1357 = llvm.insertvalue %v1356, %v1355[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1358 = llvm.extractvalue %v1350[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1359 = llvm.insertvalue %v1358, %v1357[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1360 = llvm.extractvalue %v1350[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1361 = llvm.insertvalue %v1360, %v1359[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1362 = llvm.extractvalue %v1350[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1363 = llvm.insertvalue %v1362, %v1361[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1363, %v1320 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1364 = llvm.load %v1320 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1364, %v1322 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1365 = arith.constant 0 : i32
%v1366 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1367 = llvm.getelementptr %v1318[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1368 = llvm.load %v1367 : !llvm.ptr -> i32
%v1369 = arith.index_cast %v1365 : i32 to index
%v1370 = arith.index_cast %v1368 : i32 to index
%v1371 = arith.constant 1 : index
%v1372 = arith.constant -1 : index
%v1373 = arith.cmpi sle, %v1369, %v1370 : index
%v1374 = arith.select %v1373, %v1371, %v1372 : index
cf.cond_br %v1373, ^b82, ^b83
^b82:
%v1375 = arith.constant 1 : index
cf.br ^b84(%v1369 : index)
^b84(%v1376: index):
%v1377 = arith.cmpi slt, %v1376, %v1370 : index
cf.cond_br %v1377, ^b85(%v1376 : index), ^b86(%v1376 : index)
^b85(%v1378: index):
%v1379 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1380 = llvm.getelementptr %v1318[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1381 = llvm.load %v1380 : !llvm.ptr -> !llvm.ptr
%v1382 = arith.index_cast %v1378 : index to i64
%v1383 = llvm.getelementptr %v1381[%v1382] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1384 = llvm.load %v1383 : !llvm.ptr -> f32
%v1385 = arith.addf %v1384, %arg1 : f32
%v1386 = llvm.load %v1322 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1387 = llvm.getelementptr %v1322[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1388 = llvm.load %v1387 : !llvm.ptr -> !llvm.ptr
%v1389 = arith.index_cast %v1378 : index to i64
%v1390 = llvm.getelementptr %v1388[%v1389] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1385, %v1390 : f32, !llvm.ptr
%v1391 = arith.addi %v1378, %v1375 : index
cf.br ^b84(%v1391 : index)
^b83:
%v1392 = arith.constant -1 : index
cf.br ^b87(%v1369 : index)
^b87(%v1393: index):
%v1394 = arith.cmpi sgt, %v1393, %v1370 : index
cf.cond_br %v1394, ^b88(%v1393 : index), ^b86(%v1393 : index)
^b88(%v1395: index):
%v1396 = llvm.load %v1318 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1397 = llvm.getelementptr %v1318[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1398 = llvm.load %v1397 : !llvm.ptr -> !llvm.ptr
%v1399 = arith.index_cast %v1395 : index to i64
%v1400 = llvm.getelementptr %v1398[%v1399] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1401 = llvm.load %v1400 : !llvm.ptr -> f32
%v1402 = arith.addf %v1401, %arg1 : f32
%v1403 = llvm.load %v1322 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1404 = llvm.getelementptr %v1322[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1405 = llvm.load %v1404 : !llvm.ptr -> !llvm.ptr
%v1406 = arith.index_cast %v1395 : index to i64
%v1407 = llvm.getelementptr %v1405[%v1406] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1402, %v1407 : f32, !llvm.ptr
%v1408 = arith.addi %v1395, %v1392 : index
cf.br ^b87(%v1408 : index)
^b86(%v1409: index):
%v1410 = llvm.load %v1322 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1411 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1412 = llvm.extractvalue %v1410[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1413 = llvm.insertvalue %v1412, %v1411[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1414 = llvm.extractvalue %v1410[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1415 = llvm.insertvalue %v1414, %v1413[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1416 = llvm.extractvalue %v1410[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1417 = llvm.insertvalue %v1416, %v1415[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1418 = llvm.extractvalue %v1410[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1419 = llvm.insertvalue %v1418, %v1417[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1420 = llvm.extractvalue %v1410[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1421 = llvm.insertvalue %v1420, %v1419[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1422 = llvm.extractvalue %v1410[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1423 = llvm.insertvalue %v1422, %v1421[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1423, %v1324 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1424 = llvm.load %v1324 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1424 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_neg(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1425 = llvm.mlir.constant(1 : i64) : i64
%v1426 = llvm.alloca %v1425 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1427 = llvm.mlir.constant(1 : i64) : i64
%v1428 = llvm.alloca %v1427 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1429 = llvm.mlir.constant(1 : i64) : i64
%v1430 = llvm.alloca %v1429 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1431 = llvm.mlir.constant(1 : i64) : i64
%v1432 = llvm.alloca %v1431 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1433 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1434 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1435 = llvm.insertvalue %v1434, %v1433[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1436 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1437 = llvm.insertvalue %v1436, %v1435[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1438 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1439 = llvm.insertvalue %v1438, %v1437[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1440 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1441 = llvm.insertvalue %v1440, %v1439[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1442 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1443 = llvm.insertvalue %v1442, %v1441[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1444 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1445 = llvm.insertvalue %v1444, %v1443[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1445, %v1426 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1446 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1447 = llvm.getelementptr %v1426[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1448 = llvm.load %v1447 : !llvm.ptr -> i32
%v1449 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1450 = llvm.getelementptr %v1426[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1451 = llvm.load %v1450 : !llvm.ptr -> i32
%v1452 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1453 = llvm.getelementptr %v1426[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1454 = llvm.load %v1453 : !llvm.ptr -> i32
%v1455 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1456 = llvm.getelementptr %v1426[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1457 = llvm.load %v1456 : !llvm.ptr -> i32
%v1458 = func.call @tensor_zeros(%v1448, %v1451, %v1454, %v1457) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1459 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1460 = llvm.extractvalue %v1458[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1461 = llvm.insertvalue %v1460, %v1459[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1462 = llvm.extractvalue %v1458[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1463 = llvm.insertvalue %v1462, %v1461[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1464 = llvm.extractvalue %v1458[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1465 = llvm.insertvalue %v1464, %v1463[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1466 = llvm.extractvalue %v1458[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1467 = llvm.insertvalue %v1466, %v1465[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1468 = llvm.extractvalue %v1458[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1469 = llvm.insertvalue %v1468, %v1467[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1470 = llvm.extractvalue %v1458[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1471 = llvm.insertvalue %v1470, %v1469[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1471, %v1428 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1472 = llvm.load %v1428 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1472, %v1430 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1473 = arith.constant 0 : i32
%v1474 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1475 = llvm.getelementptr %v1426[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1476 = llvm.load %v1475 : !llvm.ptr -> i32
%v1477 = arith.index_cast %v1473 : i32 to index
%v1478 = arith.index_cast %v1476 : i32 to index
%v1479 = arith.constant 1 : index
%v1480 = arith.constant -1 : index
%v1481 = arith.cmpi sle, %v1477, %v1478 : index
%v1482 = arith.select %v1481, %v1479, %v1480 : index
cf.cond_br %v1481, ^b89, ^b90
^b89:
%v1483 = arith.constant 1 : index
cf.br ^b91(%v1477 : index)
^b91(%v1484: index):
%v1485 = arith.cmpi slt, %v1484, %v1478 : index
cf.cond_br %v1485, ^b92(%v1484 : index), ^b93(%v1484 : index)
^b92(%v1486: index):
%v1487 = arith.constant 0.0 : f64
%v1488 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1489 = llvm.getelementptr %v1426[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1490 = llvm.load %v1489 : !llvm.ptr -> !llvm.ptr
%v1491 = arith.index_cast %v1486 : index to i64
%v1492 = llvm.getelementptr %v1490[%v1491] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1493 = llvm.load %v1492 : !llvm.ptr -> f32
%v1494 = arith.extf %v1493 : f32 to f64
%v1495 = arith.subf %v1487, %v1494 : f64
%v1496 = llvm.load %v1430 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1497 = llvm.getelementptr %v1430[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1498 = llvm.load %v1497 : !llvm.ptr -> !llvm.ptr
%v1499 = arith.truncf %v1495 : f64 to f32
%v1500 = arith.index_cast %v1486 : index to i64
%v1501 = llvm.getelementptr %v1498[%v1500] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1499, %v1501 : f32, !llvm.ptr
%v1502 = arith.addi %v1486, %v1483 : index
cf.br ^b91(%v1502 : index)
^b90:
%v1503 = arith.constant -1 : index
cf.br ^b94(%v1477 : index)
^b94(%v1504: index):
%v1505 = arith.cmpi sgt, %v1504, %v1478 : index
cf.cond_br %v1505, ^b95(%v1504 : index), ^b93(%v1504 : index)
^b95(%v1506: index):
%v1507 = arith.constant 0.0 : f64
%v1508 = llvm.load %v1426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1509 = llvm.getelementptr %v1426[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1510 = llvm.load %v1509 : !llvm.ptr -> !llvm.ptr
%v1511 = arith.index_cast %v1506 : index to i64
%v1512 = llvm.getelementptr %v1510[%v1511] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1513 = llvm.load %v1512 : !llvm.ptr -> f32
%v1514 = arith.extf %v1513 : f32 to f64
%v1515 = arith.subf %v1507, %v1514 : f64
%v1516 = llvm.load %v1430 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1517 = llvm.getelementptr %v1430[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1518 = llvm.load %v1517 : !llvm.ptr -> !llvm.ptr
%v1519 = arith.truncf %v1515 : f64 to f32
%v1520 = arith.index_cast %v1506 : index to i64
%v1521 = llvm.getelementptr %v1518[%v1520] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1519, %v1521 : f32, !llvm.ptr
%v1522 = arith.addi %v1506, %v1503 : index
cf.br ^b94(%v1522 : index)
^b93(%v1523: index):
%v1524 = llvm.load %v1430 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1525 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1526 = llvm.extractvalue %v1524[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1527 = llvm.insertvalue %v1526, %v1525[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1528 = llvm.extractvalue %v1524[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1529 = llvm.insertvalue %v1528, %v1527[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1530 = llvm.extractvalue %v1524[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1531 = llvm.insertvalue %v1530, %v1529[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1532 = llvm.extractvalue %v1524[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1533 = llvm.insertvalue %v1532, %v1531[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1534 = llvm.extractvalue %v1524[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1535 = llvm.insertvalue %v1534, %v1533[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1536 = llvm.extractvalue %v1524[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1537 = llvm.insertvalue %v1536, %v1535[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1537, %v1432 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1538 = llvm.load %v1432 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1538 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_relu(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1539 = llvm.mlir.constant(1 : i64) : i64
%v1540 = llvm.alloca %v1539 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1541 = llvm.mlir.constant(1 : i64) : i64
%v1542 = llvm.alloca %v1541 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1543 = llvm.mlir.constant(1 : i64) : i64
%v1544 = llvm.alloca %v1543 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1545 = llvm.mlir.constant(1 : i64) : i64
%v1546 = llvm.alloca %v1545 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1547 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1548 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1549 = llvm.insertvalue %v1548, %v1547[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1550 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1551 = llvm.insertvalue %v1550, %v1549[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1552 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1553 = llvm.insertvalue %v1552, %v1551[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1554 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1555 = llvm.insertvalue %v1554, %v1553[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1556 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1557 = llvm.insertvalue %v1556, %v1555[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1558 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1559 = llvm.insertvalue %v1558, %v1557[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1559, %v1540 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1560 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1561 = llvm.getelementptr %v1540[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1562 = llvm.load %v1561 : !llvm.ptr -> i32
%v1563 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1564 = llvm.getelementptr %v1540[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1565 = llvm.load %v1564 : !llvm.ptr -> i32
%v1566 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1567 = llvm.getelementptr %v1540[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1568 = llvm.load %v1567 : !llvm.ptr -> i32
%v1569 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1570 = llvm.getelementptr %v1540[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1571 = llvm.load %v1570 : !llvm.ptr -> i32
%v1572 = func.call @tensor_zeros(%v1562, %v1565, %v1568, %v1571) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1573 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1574 = llvm.extractvalue %v1572[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1575 = llvm.insertvalue %v1574, %v1573[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1576 = llvm.extractvalue %v1572[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1577 = llvm.insertvalue %v1576, %v1575[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1578 = llvm.extractvalue %v1572[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1579 = llvm.insertvalue %v1578, %v1577[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1580 = llvm.extractvalue %v1572[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1581 = llvm.insertvalue %v1580, %v1579[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1582 = llvm.extractvalue %v1572[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1583 = llvm.insertvalue %v1582, %v1581[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1584 = llvm.extractvalue %v1572[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1585 = llvm.insertvalue %v1584, %v1583[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1585, %v1542 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1586 = llvm.load %v1542 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1586, %v1544 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1587 = arith.constant 0 : i32
%v1588 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1589 = llvm.getelementptr %v1540[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1590 = llvm.load %v1589 : !llvm.ptr -> i32
%v1591 = arith.index_cast %v1587 : i32 to index
%v1592 = arith.index_cast %v1590 : i32 to index
%v1593 = arith.constant 1 : index
%v1594 = arith.constant -1 : index
%v1595 = arith.cmpi sle, %v1591, %v1592 : index
%v1596 = arith.select %v1595, %v1593, %v1594 : index
cf.cond_br %v1595, ^b96, ^b97
^b96:
%v1597 = arith.constant 1 : index
cf.br ^b98(%v1591 : index)
^b98(%v1598: index):
%v1599 = arith.cmpi slt, %v1598, %v1592 : index
cf.cond_br %v1599, ^b99(%v1598 : index), ^b100(%v1598 : index)
^b99(%v1600: index):
%v1601 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1602 = llvm.getelementptr %v1540[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1603 = llvm.load %v1602 : !llvm.ptr -> !llvm.ptr
%v1604 = arith.index_cast %v1600 : index to i64
%v1605 = llvm.getelementptr %v1603[%v1604] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1606 = llvm.load %v1605 : !llvm.ptr -> f32
%v1607 = arith.constant 0.0 : f64
%v1608 = arith.extf %v1606 : f32 to f64
%v1609 = arith.cmpf ogt, %v1608, %v1607 : f64
cf.cond_br %v1609, ^b101, ^b102
^b101:
%v1610 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1611 = llvm.getelementptr %v1540[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1612 = llvm.load %v1611 : !llvm.ptr -> !llvm.ptr
%v1613 = arith.index_cast %v1600 : index to i64
%v1614 = llvm.getelementptr %v1612[%v1613] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1615 = llvm.load %v1614 : !llvm.ptr -> f32
%v1616 = llvm.load %v1544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1617 = llvm.getelementptr %v1544[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1618 = llvm.load %v1617 : !llvm.ptr -> !llvm.ptr
%v1619 = arith.index_cast %v1600 : index to i64
%v1620 = llvm.getelementptr %v1618[%v1619] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1615, %v1620 : f32, !llvm.ptr
cf.br ^b103
^b102:
%v1621 = arith.constant 0.0 : f64
%v1622 = llvm.load %v1544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1623 = llvm.getelementptr %v1544[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1624 = llvm.load %v1623 : !llvm.ptr -> !llvm.ptr
%v1625 = arith.truncf %v1621 : f64 to f32
%v1626 = arith.index_cast %v1600 : index to i64
%v1627 = llvm.getelementptr %v1624[%v1626] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1625, %v1627 : f32, !llvm.ptr
cf.br ^b103
^b103:
%v1628 = arith.addi %v1600, %v1597 : index
cf.br ^b98(%v1628 : index)
^b97:
%v1629 = arith.constant -1 : index
cf.br ^b104(%v1591 : index)
^b104(%v1630: index):
%v1631 = arith.cmpi sgt, %v1630, %v1592 : index
cf.cond_br %v1631, ^b105(%v1630 : index), ^b100(%v1630 : index)
^b105(%v1632: index):
%v1633 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1634 = llvm.getelementptr %v1540[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1635 = llvm.load %v1634 : !llvm.ptr -> !llvm.ptr
%v1636 = arith.index_cast %v1632 : index to i64
%v1637 = llvm.getelementptr %v1635[%v1636] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1638 = llvm.load %v1637 : !llvm.ptr -> f32
%v1639 = arith.constant 0.0 : f64
%v1640 = arith.extf %v1638 : f32 to f64
%v1641 = arith.cmpf ogt, %v1640, %v1639 : f64
cf.cond_br %v1641, ^b106, ^b107
^b106:
%v1642 = llvm.load %v1540 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1643 = llvm.getelementptr %v1540[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1644 = llvm.load %v1643 : !llvm.ptr -> !llvm.ptr
%v1645 = arith.index_cast %v1632 : index to i64
%v1646 = llvm.getelementptr %v1644[%v1645] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1647 = llvm.load %v1646 : !llvm.ptr -> f32
%v1648 = llvm.load %v1544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1649 = llvm.getelementptr %v1544[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1650 = llvm.load %v1649 : !llvm.ptr -> !llvm.ptr
%v1651 = arith.index_cast %v1632 : index to i64
%v1652 = llvm.getelementptr %v1650[%v1651] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1647, %v1652 : f32, !llvm.ptr
cf.br ^b108
^b107:
%v1653 = arith.constant 0.0 : f64
%v1654 = llvm.load %v1544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1655 = llvm.getelementptr %v1544[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1656 = llvm.load %v1655 : !llvm.ptr -> !llvm.ptr
%v1657 = arith.truncf %v1653 : f64 to f32
%v1658 = arith.index_cast %v1632 : index to i64
%v1659 = llvm.getelementptr %v1656[%v1658] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1657, %v1659 : f32, !llvm.ptr
cf.br ^b108
^b108:
%v1660 = arith.addi %v1632, %v1629 : index
cf.br ^b104(%v1660 : index)
^b100(%v1661: index):
%v1662 = llvm.load %v1544 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1663 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1664 = llvm.extractvalue %v1662[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1665 = llvm.insertvalue %v1664, %v1663[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1666 = llvm.extractvalue %v1662[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1667 = llvm.insertvalue %v1666, %v1665[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1668 = llvm.extractvalue %v1662[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1669 = llvm.insertvalue %v1668, %v1667[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1670 = llvm.extractvalue %v1662[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1671 = llvm.insertvalue %v1670, %v1669[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1672 = llvm.extractvalue %v1662[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1673 = llvm.insertvalue %v1672, %v1671[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1674 = llvm.extractvalue %v1662[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1675 = llvm.insertvalue %v1674, %v1673[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1675, %v1546 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1676 = llvm.load %v1546 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1676 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sigmoid(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1677 = llvm.mlir.constant(1 : i64) : i64
%v1678 = llvm.alloca %v1677 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1679 = llvm.mlir.constant(1 : i64) : i64
%v1680 = llvm.alloca %v1679 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1681 = llvm.mlir.constant(1 : i64) : i64
%v1682 = llvm.alloca %v1681 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1683 = llvm.mlir.constant(1 : i64) : i64
%v1684 = llvm.alloca %v1683 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1685 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1686 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1687 = llvm.insertvalue %v1686, %v1685[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1688 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1689 = llvm.insertvalue %v1688, %v1687[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1690 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1691 = llvm.insertvalue %v1690, %v1689[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1692 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1693 = llvm.insertvalue %v1692, %v1691[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1694 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1695 = llvm.insertvalue %v1694, %v1693[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1696 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1697 = llvm.insertvalue %v1696, %v1695[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1697, %v1678 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1698 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1699 = llvm.getelementptr %v1678[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1700 = llvm.load %v1699 : !llvm.ptr -> i32
%v1701 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1702 = llvm.getelementptr %v1678[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1703 = llvm.load %v1702 : !llvm.ptr -> i32
%v1704 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1705 = llvm.getelementptr %v1678[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1706 = llvm.load %v1705 : !llvm.ptr -> i32
%v1707 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1708 = llvm.getelementptr %v1678[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1709 = llvm.load %v1708 : !llvm.ptr -> i32
%v1710 = func.call @tensor_zeros(%v1700, %v1703, %v1706, %v1709) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1711 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1712 = llvm.extractvalue %v1710[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1713 = llvm.insertvalue %v1712, %v1711[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1714 = llvm.extractvalue %v1710[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1715 = llvm.insertvalue %v1714, %v1713[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1716 = llvm.extractvalue %v1710[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1717 = llvm.insertvalue %v1716, %v1715[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1718 = llvm.extractvalue %v1710[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1719 = llvm.insertvalue %v1718, %v1717[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1720 = llvm.extractvalue %v1710[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1721 = llvm.insertvalue %v1720, %v1719[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1722 = llvm.extractvalue %v1710[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1723 = llvm.insertvalue %v1722, %v1721[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1723, %v1680 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1724 = llvm.load %v1680 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1724, %v1682 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1725 = arith.constant 0 : i32
%v1726 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1727 = llvm.getelementptr %v1678[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1728 = llvm.load %v1727 : !llvm.ptr -> i32
%v1729 = arith.index_cast %v1725 : i32 to index
%v1730 = arith.index_cast %v1728 : i32 to index
%v1731 = arith.constant 1 : index
%v1732 = arith.constant -1 : index
%v1733 = arith.cmpi sle, %v1729, %v1730 : index
%v1734 = arith.select %v1733, %v1731, %v1732 : index
cf.cond_br %v1733, ^b109, ^b110
^b109:
%v1735 = arith.constant 1 : index
cf.br ^b111(%v1729 : index)
^b111(%v1736: index):
%v1737 = arith.cmpi slt, %v1736, %v1730 : index
cf.cond_br %v1737, ^b112(%v1736 : index), ^b113(%v1736 : index)
^b112(%v1738: index):
%v1739 = arith.constant 0.0 : f64
%v1740 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1741 = llvm.getelementptr %v1678[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1742 = llvm.load %v1741 : !llvm.ptr -> !llvm.ptr
%v1743 = arith.index_cast %v1738 : index to i64
%v1744 = llvm.getelementptr %v1742[%v1743] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1745 = llvm.load %v1744 : !llvm.ptr -> f32
%v1746 = arith.extf %v1745 : f32 to f64
%v1747 = arith.subf %v1739, %v1746 : f64
%v1748 = func.call @exp(%v1747) : (f64) -> f64
%v1749 = arith.constant 1.0 : f64
%v1750 = arith.constant 1.0 : f64
%v1751 = arith.addf %v1750, %v1748 : f64
%v1752 = arith.divf %v1749, %v1751 : f64
%v1753 = llvm.load %v1682 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1754 = llvm.getelementptr %v1682[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1755 = llvm.load %v1754 : !llvm.ptr -> !llvm.ptr
%v1756 = arith.truncf %v1752 : f64 to f32
%v1757 = arith.index_cast %v1738 : index to i64
%v1758 = llvm.getelementptr %v1755[%v1757] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1756, %v1758 : f32, !llvm.ptr
%v1759 = arith.addi %v1738, %v1735 : index
cf.br ^b111(%v1759 : index)
^b110:
%v1760 = arith.constant -1 : index
cf.br ^b114(%v1729 : index)
^b114(%v1761: index):
%v1762 = arith.cmpi sgt, %v1761, %v1730 : index
cf.cond_br %v1762, ^b115(%v1761 : index), ^b113(%v1761 : index)
^b115(%v1763: index):
%v1764 = arith.constant 0.0 : f64
%v1765 = llvm.load %v1678 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1766 = llvm.getelementptr %v1678[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1767 = llvm.load %v1766 : !llvm.ptr -> !llvm.ptr
%v1768 = arith.index_cast %v1763 : index to i64
%v1769 = llvm.getelementptr %v1767[%v1768] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1770 = llvm.load %v1769 : !llvm.ptr -> f32
%v1771 = arith.extf %v1770 : f32 to f64
%v1772 = arith.subf %v1764, %v1771 : f64
%v1773 = func.call @exp(%v1772) : (f64) -> f64
%v1774 = arith.constant 1.0 : f64
%v1775 = arith.constant 1.0 : f64
%v1776 = arith.addf %v1775, %v1773 : f64
%v1777 = arith.divf %v1774, %v1776 : f64
%v1778 = llvm.load %v1682 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1779 = llvm.getelementptr %v1682[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1780 = llvm.load %v1779 : !llvm.ptr -> !llvm.ptr
%v1781 = arith.truncf %v1777 : f64 to f32
%v1782 = arith.index_cast %v1763 : index to i64
%v1783 = llvm.getelementptr %v1780[%v1782] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1781, %v1783 : f32, !llvm.ptr
%v1784 = arith.addi %v1763, %v1760 : index
cf.br ^b114(%v1784 : index)
^b113(%v1785: index):
%v1786 = llvm.load %v1682 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1787 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1788 = llvm.extractvalue %v1786[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1789 = llvm.insertvalue %v1788, %v1787[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1790 = llvm.extractvalue %v1786[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1791 = llvm.insertvalue %v1790, %v1789[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1792 = llvm.extractvalue %v1786[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1793 = llvm.insertvalue %v1792, %v1791[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1794 = llvm.extractvalue %v1786[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1795 = llvm.insertvalue %v1794, %v1793[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1796 = llvm.extractvalue %v1786[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1797 = llvm.insertvalue %v1796, %v1795[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1798 = llvm.extractvalue %v1786[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1799 = llvm.insertvalue %v1798, %v1797[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1799, %v1684 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1800 = llvm.load %v1684 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1800 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_tanh(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1801 = llvm.mlir.constant(1 : i64) : i64
%v1802 = llvm.alloca %v1801 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1803 = llvm.mlir.constant(1 : i64) : i64
%v1804 = llvm.alloca %v1803 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1805 = llvm.mlir.constant(1 : i64) : i64
%v1806 = llvm.alloca %v1805 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1807 = llvm.mlir.constant(1 : i64) : i64
%v1808 = llvm.alloca %v1807 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1809 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1810 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1811 = llvm.insertvalue %v1810, %v1809[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1812 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1813 = llvm.insertvalue %v1812, %v1811[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1814 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1815 = llvm.insertvalue %v1814, %v1813[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1816 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1817 = llvm.insertvalue %v1816, %v1815[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1818 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1819 = llvm.insertvalue %v1818, %v1817[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1820 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1821 = llvm.insertvalue %v1820, %v1819[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1821, %v1802 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1822 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1823 = llvm.getelementptr %v1802[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1824 = llvm.load %v1823 : !llvm.ptr -> i32
%v1825 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1826 = llvm.getelementptr %v1802[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1827 = llvm.load %v1826 : !llvm.ptr -> i32
%v1828 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1829 = llvm.getelementptr %v1802[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1830 = llvm.load %v1829 : !llvm.ptr -> i32
%v1831 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1832 = llvm.getelementptr %v1802[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1833 = llvm.load %v1832 : !llvm.ptr -> i32
%v1834 = func.call @tensor_zeros(%v1824, %v1827, %v1830, %v1833) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1835 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1836 = llvm.extractvalue %v1834[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1837 = llvm.insertvalue %v1836, %v1835[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1838 = llvm.extractvalue %v1834[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1839 = llvm.insertvalue %v1838, %v1837[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1840 = llvm.extractvalue %v1834[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1841 = llvm.insertvalue %v1840, %v1839[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1842 = llvm.extractvalue %v1834[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1843 = llvm.insertvalue %v1842, %v1841[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1844 = llvm.extractvalue %v1834[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1845 = llvm.insertvalue %v1844, %v1843[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1846 = llvm.extractvalue %v1834[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1847 = llvm.insertvalue %v1846, %v1845[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1847, %v1804 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1848 = llvm.load %v1804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1848, %v1806 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1849 = arith.constant 0 : i32
%v1850 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1851 = llvm.getelementptr %v1802[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1852 = llvm.load %v1851 : !llvm.ptr -> i32
%v1853 = arith.index_cast %v1849 : i32 to index
%v1854 = arith.index_cast %v1852 : i32 to index
%v1855 = arith.constant 1 : index
%v1856 = arith.constant -1 : index
%v1857 = arith.cmpi sle, %v1853, %v1854 : index
%v1858 = arith.select %v1857, %v1855, %v1856 : index
cf.cond_br %v1857, ^b116, ^b117
^b116:
%v1859 = arith.constant 1 : index
cf.br ^b118(%v1853 : index)
^b118(%v1860: index):
%v1861 = arith.cmpi slt, %v1860, %v1854 : index
cf.cond_br %v1861, ^b119(%v1860 : index), ^b120(%v1860 : index)
^b119(%v1862: index):
%v1863 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1864 = llvm.getelementptr %v1802[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1865 = llvm.load %v1864 : !llvm.ptr -> !llvm.ptr
%v1866 = arith.index_cast %v1862 : index to i64
%v1867 = llvm.getelementptr %v1865[%v1866] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1868 = llvm.load %v1867 : !llvm.ptr -> f32
%v1869 = arith.extf %v1868 : f32 to f64
%v1870 = func.call @exp(%v1869) : (f64) -> f64
%v1871 = arith.constant 0.0 : f64
%v1872 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1873 = llvm.getelementptr %v1802[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1874 = llvm.load %v1873 : !llvm.ptr -> !llvm.ptr
%v1875 = arith.index_cast %v1862 : index to i64
%v1876 = llvm.getelementptr %v1874[%v1875] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1877 = llvm.load %v1876 : !llvm.ptr -> f32
%v1878 = arith.extf %v1877 : f32 to f64
%v1879 = arith.subf %v1871, %v1878 : f64
%v1880 = func.call @exp(%v1879) : (f64) -> f64
%v1881 = arith.subf %v1870, %v1880 : f64
%v1882 = arith.addf %v1870, %v1880 : f64
%v1883 = arith.divf %v1881, %v1882 : f64
%v1884 = llvm.load %v1806 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1885 = llvm.getelementptr %v1806[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1886 = llvm.load %v1885 : !llvm.ptr -> !llvm.ptr
%v1887 = arith.truncf %v1883 : f64 to f32
%v1888 = arith.index_cast %v1862 : index to i64
%v1889 = llvm.getelementptr %v1886[%v1888] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1887, %v1889 : f32, !llvm.ptr
%v1890 = arith.addi %v1862, %v1859 : index
cf.br ^b118(%v1890 : index)
^b117:
%v1891 = arith.constant -1 : index
cf.br ^b121(%v1853 : index)
^b121(%v1892: index):
%v1893 = arith.cmpi sgt, %v1892, %v1854 : index
cf.cond_br %v1893, ^b122(%v1892 : index), ^b120(%v1892 : index)
^b122(%v1894: index):
%v1895 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1896 = llvm.getelementptr %v1802[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1897 = llvm.load %v1896 : !llvm.ptr -> !llvm.ptr
%v1898 = arith.index_cast %v1894 : index to i64
%v1899 = llvm.getelementptr %v1897[%v1898] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1900 = llvm.load %v1899 : !llvm.ptr -> f32
%v1901 = arith.extf %v1900 : f32 to f64
%v1902 = func.call @exp(%v1901) : (f64) -> f64
%v1903 = arith.constant 0.0 : f64
%v1904 = llvm.load %v1802 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1905 = llvm.getelementptr %v1802[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1906 = llvm.load %v1905 : !llvm.ptr -> !llvm.ptr
%v1907 = arith.index_cast %v1894 : index to i64
%v1908 = llvm.getelementptr %v1906[%v1907] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v1909 = llvm.load %v1908 : !llvm.ptr -> f32
%v1910 = arith.extf %v1909 : f32 to f64
%v1911 = arith.subf %v1903, %v1910 : f64
%v1912 = func.call @exp(%v1911) : (f64) -> f64
%v1913 = arith.subf %v1902, %v1912 : f64
%v1914 = arith.addf %v1902, %v1912 : f64
%v1915 = arith.divf %v1913, %v1914 : f64
%v1916 = llvm.load %v1806 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1917 = llvm.getelementptr %v1806[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1918 = llvm.load %v1917 : !llvm.ptr -> !llvm.ptr
%v1919 = arith.truncf %v1915 : f64 to f32
%v1920 = arith.index_cast %v1894 : index to i64
%v1921 = llvm.getelementptr %v1918[%v1920] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v1919, %v1921 : f32, !llvm.ptr
%v1922 = arith.addi %v1894, %v1891 : index
cf.br ^b121(%v1922 : index)
^b120(%v1923: index):
%v1924 = llvm.load %v1806 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1925 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1926 = llvm.extractvalue %v1924[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1927 = llvm.insertvalue %v1926, %v1925[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1928 = llvm.extractvalue %v1924[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1929 = llvm.insertvalue %v1928, %v1927[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1930 = llvm.extractvalue %v1924[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1931 = llvm.insertvalue %v1930, %v1929[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1932 = llvm.extractvalue %v1924[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1933 = llvm.insertvalue %v1932, %v1931[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1934 = llvm.extractvalue %v1924[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1935 = llvm.insertvalue %v1934, %v1933[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1936 = llvm.extractvalue %v1924[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1937 = llvm.insertvalue %v1936, %v1935[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1937, %v1808 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1938 = llvm.load %v1808 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v1938 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_softmax(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v1939 = llvm.mlir.constant(1 : i64) : i64
%v1940 = llvm.alloca %v1939 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1941 = llvm.mlir.constant(1 : i64) : i64
%v1942 = llvm.alloca %v1941 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1943 = llvm.mlir.constant(1 : i64) : i64
%v1944 = llvm.alloca %v1943 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1945 = llvm.mlir.constant(1 : i64) : i64
%v1946 = llvm.alloca %v1945 x f32 : (i64) -> !llvm.ptr
%v1947 = llvm.mlir.constant(1 : i64) : i64
%v1948 = llvm.alloca %v1947 x f64 : (i64) -> !llvm.ptr
%v1949 = llvm.mlir.constant(1 : i64) : i64
%v1950 = llvm.alloca %v1949 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v1951 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1952 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1953 = llvm.insertvalue %v1952, %v1951[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1954 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1955 = llvm.insertvalue %v1954, %v1953[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1956 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1957 = llvm.insertvalue %v1956, %v1955[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1958 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1959 = llvm.insertvalue %v1958, %v1957[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1960 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1961 = llvm.insertvalue %v1960, %v1959[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1962 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1963 = llvm.insertvalue %v1962, %v1961[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1963, %v1940 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1964 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1965 = llvm.getelementptr %v1940[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1966 = llvm.load %v1965 : !llvm.ptr -> i32
%v1967 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1968 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1969 = llvm.load %v1968 : !llvm.ptr -> i32
%v1970 = arith.constant 1 : i32
%v1971 = arith.constant 1 : i32
%v1972 = func.call @tensor_zeros(%v1966, %v1969, %v1970, %v1971) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1973 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1974 = llvm.extractvalue %v1972[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1975 = llvm.insertvalue %v1974, %v1973[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1976 = llvm.extractvalue %v1972[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1977 = llvm.insertvalue %v1976, %v1975[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1978 = llvm.extractvalue %v1972[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1979 = llvm.insertvalue %v1978, %v1977[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1980 = llvm.extractvalue %v1972[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1981 = llvm.insertvalue %v1980, %v1979[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1982 = llvm.extractvalue %v1972[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1983 = llvm.insertvalue %v1982, %v1981[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1984 = llvm.extractvalue %v1972[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1985 = llvm.insertvalue %v1984, %v1983[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1985, %v1942 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1986 = llvm.load %v1942 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v1986, %v1944 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v1987 = arith.constant 0 : i32
%v1988 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1989 = llvm.getelementptr %v1940[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v1990 = llvm.load %v1989 : !llvm.ptr -> i32
%v1991 = arith.index_cast %v1987 : i32 to index
%v1992 = arith.index_cast %v1990 : i32 to index
%v1993 = arith.constant 1 : index
%v1994 = arith.constant -1 : index
%v1995 = arith.cmpi sle, %v1991, %v1992 : index
%v1996 = arith.select %v1995, %v1993, %v1994 : index
cf.br ^b123(%v1991 : index)
^b123(%v1997: index):
%v1998 = arith.cmpi slt, %v1997, %v1992 : index
%v1999 = arith.cmpi sgt, %v1997, %v1992 : index
%v2000 = arith.select %v1995, %v1998, %v1999 : i1
cf.cond_br %v2000, ^b124(%v1997 : index), ^b125(%v1997 : index)
^b124(%v2001: index):
%v2002 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2003 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2004 = llvm.load %v2003 : !llvm.ptr -> !llvm.ptr
%v2005 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2006 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2007 = llvm.load %v2006 : !llvm.ptr -> i32
%v2008 = arith.index_cast %v2001 : index to i32
%v2009 = arith.muli %v2008, %v2007 : i32
%v2010 = arith.extsi %v2009 : i32 to i64
%v2011 = llvm.getelementptr %v2004[%v2010] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2012 = llvm.load %v2011 : !llvm.ptr -> f32
llvm.store %v2012, %v1946 : f32, !llvm.ptr
%v2013 = arith.constant 1 : i32
%v2014 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2015 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2016 = llvm.load %v2015 : !llvm.ptr -> i32
%v2017 = arith.index_cast %v2013 : i32 to index
%v2018 = arith.index_cast %v2016 : i32 to index
%v2019 = arith.constant 1 : index
%v2020 = arith.constant -1 : index
%v2021 = arith.cmpi sle, %v2017, %v2018 : index
%v2022 = arith.select %v2021, %v2019, %v2020 : index
cf.cond_br %v2021, ^b126, ^b127
^b126:
%v2023 = arith.constant 1 : index
cf.br ^b128(%v2017 : index)
^b128(%v2024: index):
%v2025 = arith.cmpi slt, %v2024, %v2018 : index
cf.cond_br %v2025, ^b129(%v2024 : index), ^b130(%v2024 : index)
^b129(%v2026: index):
%v2027 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2028 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2029 = llvm.load %v2028 : !llvm.ptr -> !llvm.ptr
%v2030 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2031 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2032 = llvm.load %v2031 : !llvm.ptr -> i32
%v2033 = arith.index_cast %v2001 : index to i32
%v2034 = arith.muli %v2033, %v2032 : i32
%v2035 = arith.index_cast %v2026 : index to i32
%v2036 = arith.addi %v2034, %v2035 : i32
%v2037 = arith.extsi %v2036 : i32 to i64
%v2038 = llvm.getelementptr %v2029[%v2037] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2039 = llvm.load %v2038 : !llvm.ptr -> f32
%v2040 = llvm.load %v1946 : !llvm.ptr -> f32
%v2041 = arith.cmpf ogt, %v2039, %v2040 : f32
cf.cond_br %v2041, ^b131, ^b132
^b131:
%v2042 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2043 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2044 = llvm.load %v2043 : !llvm.ptr -> !llvm.ptr
%v2045 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2046 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2047 = llvm.load %v2046 : !llvm.ptr -> i32
%v2048 = arith.index_cast %v2001 : index to i32
%v2049 = arith.muli %v2048, %v2047 : i32
%v2050 = arith.index_cast %v2026 : index to i32
%v2051 = arith.addi %v2049, %v2050 : i32
%v2052 = arith.extsi %v2051 : i32 to i64
%v2053 = llvm.getelementptr %v2044[%v2052] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2054 = llvm.load %v2053 : !llvm.ptr -> f32
llvm.store %v2054, %v1946 : f32, !llvm.ptr
cf.br ^b133
^b132:
cf.br ^b133
^b133:
%v2055 = arith.addi %v2026, %v2023 : index
cf.br ^b128(%v2055 : index)
^b127:
%v2056 = arith.constant -1 : index
cf.br ^b134(%v2017 : index)
^b134(%v2057: index):
%v2058 = arith.cmpi sgt, %v2057, %v2018 : index
cf.cond_br %v2058, ^b135(%v2057 : index), ^b130(%v2057 : index)
^b135(%v2059: index):
%v2060 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2061 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2062 = llvm.load %v2061 : !llvm.ptr -> !llvm.ptr
%v2063 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2064 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2065 = llvm.load %v2064 : !llvm.ptr -> i32
%v2066 = arith.index_cast %v2001 : index to i32
%v2067 = arith.muli %v2066, %v2065 : i32
%v2068 = arith.index_cast %v2059 : index to i32
%v2069 = arith.addi %v2067, %v2068 : i32
%v2070 = arith.extsi %v2069 : i32 to i64
%v2071 = llvm.getelementptr %v2062[%v2070] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2072 = llvm.load %v2071 : !llvm.ptr -> f32
%v2073 = llvm.load %v1946 : !llvm.ptr -> f32
%v2074 = arith.cmpf ogt, %v2072, %v2073 : f32
cf.cond_br %v2074, ^b136, ^b137
^b136:
%v2075 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2076 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2077 = llvm.load %v2076 : !llvm.ptr -> !llvm.ptr
%v2078 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2079 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2080 = llvm.load %v2079 : !llvm.ptr -> i32
%v2081 = arith.index_cast %v2001 : index to i32
%v2082 = arith.muli %v2081, %v2080 : i32
%v2083 = arith.index_cast %v2059 : index to i32
%v2084 = arith.addi %v2082, %v2083 : i32
%v2085 = arith.extsi %v2084 : i32 to i64
%v2086 = llvm.getelementptr %v2077[%v2085] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2087 = llvm.load %v2086 : !llvm.ptr -> f32
llvm.store %v2087, %v1946 : f32, !llvm.ptr
cf.br ^b138
^b137:
cf.br ^b138
^b138:
%v2088 = arith.addi %v2059, %v2056 : index
cf.br ^b134(%v2088 : index)
^b130(%v2089: index):
%v2090 = arith.constant 0.0 : f64
llvm.store %v2090, %v1948 : f64, !llvm.ptr
%v2091 = arith.constant 0 : i32
%v2092 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2093 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2094 = llvm.load %v2093 : !llvm.ptr -> i32
%v2095 = arith.index_cast %v2091 : i32 to index
%v2096 = arith.index_cast %v2094 : i32 to index
%v2097 = arith.constant 1 : index
%v2098 = arith.constant -1 : index
%v2099 = arith.cmpi sle, %v2095, %v2096 : index
%v2100 = arith.select %v2099, %v2097, %v2098 : index
cf.cond_br %v2099, ^b139, ^b140
^b139:
%v2101 = arith.constant 1 : index
cf.br ^b141(%v2095 : index)
^b141(%v2102: index):
%v2103 = arith.cmpi slt, %v2102, %v2096 : index
cf.cond_br %v2103, ^b142(%v2102 : index), ^b143(%v2102 : index)
^b142(%v2104: index):
%v2105 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2106 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2107 = llvm.load %v2106 : !llvm.ptr -> !llvm.ptr
%v2108 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2109 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2110 = llvm.load %v2109 : !llvm.ptr -> i32
%v2111 = arith.index_cast %v2001 : index to i32
%v2112 = arith.muli %v2111, %v2110 : i32
%v2113 = arith.index_cast %v2104 : index to i32
%v2114 = arith.addi %v2112, %v2113 : i32
%v2115 = arith.extsi %v2114 : i32 to i64
%v2116 = llvm.getelementptr %v2107[%v2115] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2117 = llvm.load %v2116 : !llvm.ptr -> f32
%v2118 = llvm.load %v1946 : !llvm.ptr -> f32
%v2119 = arith.subf %v2117, %v2118 : f32
%v2120 = arith.extf %v2119 : f32 to f64
%v2121 = func.call @exp(%v2120) : (f64) -> f64
%v2122 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2123 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2124 = llvm.load %v2123 : !llvm.ptr -> !llvm.ptr
%v2125 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2126 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2127 = llvm.load %v2126 : !llvm.ptr -> i32
%v2128 = arith.index_cast %v2001 : index to i32
%v2129 = arith.muli %v2128, %v2127 : i32
%v2130 = arith.index_cast %v2104 : index to i32
%v2131 = arith.addi %v2129, %v2130 : i32
%v2132 = arith.truncf %v2121 : f64 to f32
%v2133 = arith.extsi %v2131 : i32 to i64
%v2134 = llvm.getelementptr %v2124[%v2133] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2132, %v2134 : f32, !llvm.ptr
%v2135 = llvm.load %v1948 : !llvm.ptr -> f64
%v2136 = arith.addf %v2135, %v2121 : f64
llvm.store %v2136, %v1948 : f64, !llvm.ptr
%v2137 = arith.addi %v2104, %v2101 : index
cf.br ^b141(%v2137 : index)
^b140:
%v2138 = arith.constant -1 : index
cf.br ^b144(%v2095 : index)
^b144(%v2139: index):
%v2140 = arith.cmpi sgt, %v2139, %v2096 : index
cf.cond_br %v2140, ^b145(%v2139 : index), ^b143(%v2139 : index)
^b145(%v2141: index):
%v2142 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2143 = llvm.getelementptr %v1940[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2144 = llvm.load %v2143 : !llvm.ptr -> !llvm.ptr
%v2145 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2146 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2147 = llvm.load %v2146 : !llvm.ptr -> i32
%v2148 = arith.index_cast %v2001 : index to i32
%v2149 = arith.muli %v2148, %v2147 : i32
%v2150 = arith.index_cast %v2141 : index to i32
%v2151 = arith.addi %v2149, %v2150 : i32
%v2152 = arith.extsi %v2151 : i32 to i64
%v2153 = llvm.getelementptr %v2144[%v2152] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2154 = llvm.load %v2153 : !llvm.ptr -> f32
%v2155 = llvm.load %v1946 : !llvm.ptr -> f32
%v2156 = arith.subf %v2154, %v2155 : f32
%v2157 = arith.extf %v2156 : f32 to f64
%v2158 = func.call @exp(%v2157) : (f64) -> f64
%v2159 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2160 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2161 = llvm.load %v2160 : !llvm.ptr -> !llvm.ptr
%v2162 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2163 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2164 = llvm.load %v2163 : !llvm.ptr -> i32
%v2165 = arith.index_cast %v2001 : index to i32
%v2166 = arith.muli %v2165, %v2164 : i32
%v2167 = arith.index_cast %v2141 : index to i32
%v2168 = arith.addi %v2166, %v2167 : i32
%v2169 = arith.truncf %v2158 : f64 to f32
%v2170 = arith.extsi %v2168 : i32 to i64
%v2171 = llvm.getelementptr %v2161[%v2170] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2169, %v2171 : f32, !llvm.ptr
%v2172 = llvm.load %v1948 : !llvm.ptr -> f64
%v2173 = arith.addf %v2172, %v2158 : f64
llvm.store %v2173, %v1948 : f64, !llvm.ptr
%v2174 = arith.addi %v2141, %v2138 : index
cf.br ^b144(%v2174 : index)
^b143(%v2175: index):
%v2176 = arith.constant 0 : i32
%v2177 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2178 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2179 = llvm.load %v2178 : !llvm.ptr -> i32
%v2180 = arith.index_cast %v2176 : i32 to index
%v2181 = arith.index_cast %v2179 : i32 to index
%v2182 = arith.constant 1 : index
%v2183 = arith.constant -1 : index
%v2184 = arith.cmpi sle, %v2180, %v2181 : index
%v2185 = arith.select %v2184, %v2182, %v2183 : index
cf.cond_br %v2184, ^b146, ^b147
^b146:
%v2186 = arith.constant 1 : index
cf.br ^b148(%v2180 : index)
^b148(%v2187: index):
%v2188 = arith.cmpi slt, %v2187, %v2181 : index
cf.cond_br %v2188, ^b149(%v2187 : index), ^b150(%v2187 : index)
^b149(%v2189: index):
%v2190 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2191 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2192 = llvm.load %v2191 : !llvm.ptr -> !llvm.ptr
%v2193 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2194 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2195 = llvm.load %v2194 : !llvm.ptr -> i32
%v2196 = arith.index_cast %v2001 : index to i32
%v2197 = arith.muli %v2196, %v2195 : i32
%v2198 = arith.index_cast %v2189 : index to i32
%v2199 = arith.addi %v2197, %v2198 : i32
%v2200 = arith.extsi %v2199 : i32 to i64
%v2201 = llvm.getelementptr %v2192[%v2200] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2202 = llvm.load %v2201 : !llvm.ptr -> f32
%v2203 = llvm.load %v1948 : !llvm.ptr -> f64
%v2204 = arith.extf %v2202 : f32 to f64
%v2205 = arith.divf %v2204, %v2203 : f64
%v2206 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2207 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2208 = llvm.load %v2207 : !llvm.ptr -> !llvm.ptr
%v2209 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2210 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2211 = llvm.load %v2210 : !llvm.ptr -> i32
%v2212 = arith.index_cast %v2001 : index to i32
%v2213 = arith.muli %v2212, %v2211 : i32
%v2214 = arith.index_cast %v2189 : index to i32
%v2215 = arith.addi %v2213, %v2214 : i32
%v2216 = arith.truncf %v2205 : f64 to f32
%v2217 = arith.extsi %v2215 : i32 to i64
%v2218 = llvm.getelementptr %v2208[%v2217] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2216, %v2218 : f32, !llvm.ptr
%v2219 = arith.addi %v2189, %v2186 : index
cf.br ^b148(%v2219 : index)
^b147:
%v2220 = arith.constant -1 : index
cf.br ^b151(%v2180 : index)
^b151(%v2221: index):
%v2222 = arith.cmpi sgt, %v2221, %v2181 : index
cf.cond_br %v2222, ^b152(%v2221 : index), ^b150(%v2221 : index)
^b152(%v2223: index):
%v2224 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2225 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2226 = llvm.load %v2225 : !llvm.ptr -> !llvm.ptr
%v2227 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2228 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2229 = llvm.load %v2228 : !llvm.ptr -> i32
%v2230 = arith.index_cast %v2001 : index to i32
%v2231 = arith.muli %v2230, %v2229 : i32
%v2232 = arith.index_cast %v2223 : index to i32
%v2233 = arith.addi %v2231, %v2232 : i32
%v2234 = arith.extsi %v2233 : i32 to i64
%v2235 = llvm.getelementptr %v2226[%v2234] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2236 = llvm.load %v2235 : !llvm.ptr -> f32
%v2237 = llvm.load %v1948 : !llvm.ptr -> f64
%v2238 = arith.extf %v2236 : f32 to f64
%v2239 = arith.divf %v2238, %v2237 : f64
%v2240 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2241 = llvm.getelementptr %v1944[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2242 = llvm.load %v2241 : !llvm.ptr -> !llvm.ptr
%v2243 = llvm.load %v1940 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2244 = llvm.getelementptr %v1940[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2245 = llvm.load %v2244 : !llvm.ptr -> i32
%v2246 = arith.index_cast %v2001 : index to i32
%v2247 = arith.muli %v2246, %v2245 : i32
%v2248 = arith.index_cast %v2223 : index to i32
%v2249 = arith.addi %v2247, %v2248 : i32
%v2250 = arith.truncf %v2239 : f64 to f32
%v2251 = arith.extsi %v2249 : i32 to i64
%v2252 = llvm.getelementptr %v2242[%v2251] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2250, %v2252 : f32, !llvm.ptr
%v2253 = arith.addi %v2223, %v2220 : index
cf.br ^b151(%v2253 : index)
^b150(%v2254: index):
%v2255 = arith.addi %v2001, %v1996 : index
cf.br ^b123(%v2255 : index)
^b125(%v2256: index):
%v2257 = llvm.load %v1944 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2258 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2259 = llvm.extractvalue %v2257[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2260 = llvm.insertvalue %v2259, %v2258[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2261 = llvm.extractvalue %v2257[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2262 = llvm.insertvalue %v2261, %v2260[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2263 = llvm.extractvalue %v2257[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2264 = llvm.insertvalue %v2263, %v2262[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2265 = llvm.extractvalue %v2257[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2266 = llvm.insertvalue %v2265, %v2264[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2267 = llvm.extractvalue %v2257[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2268 = llvm.insertvalue %v2267, %v2266[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2269 = llvm.extractvalue %v2257[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2270 = llvm.insertvalue %v2269, %v2268[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2270, %v1950 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2271 = llvm.load %v1950 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2271 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_relu_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2272 = llvm.mlir.constant(1 : i64) : i64
%v2273 = llvm.alloca %v2272 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2274 = llvm.mlir.constant(1 : i64) : i64
%v2275 = llvm.alloca %v2274 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2276 = llvm.mlir.constant(1 : i64) : i64
%v2277 = llvm.alloca %v2276 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2278 = llvm.mlir.constant(1 : i64) : i64
%v2279 = llvm.alloca %v2278 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2280 = llvm.mlir.constant(1 : i64) : i64
%v2281 = llvm.alloca %v2280 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2282 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2283 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2284 = llvm.insertvalue %v2283, %v2282[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2285 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2286 = llvm.insertvalue %v2285, %v2284[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2287 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2288 = llvm.insertvalue %v2287, %v2286[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2289 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2290 = llvm.insertvalue %v2289, %v2288[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2291 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2292 = llvm.insertvalue %v2291, %v2290[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2293 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2294 = llvm.insertvalue %v2293, %v2292[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2294, %v2273 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2295 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2296 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2297 = llvm.insertvalue %v2296, %v2295[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2298 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2299 = llvm.insertvalue %v2298, %v2297[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2300 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2301 = llvm.insertvalue %v2300, %v2299[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2302 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2303 = llvm.insertvalue %v2302, %v2301[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2304 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2305 = llvm.insertvalue %v2304, %v2303[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2306 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2307 = llvm.insertvalue %v2306, %v2305[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2307, %v2275 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2308 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2309 = llvm.getelementptr %v2273[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2310 = llvm.load %v2309 : !llvm.ptr -> i32
%v2311 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2312 = llvm.getelementptr %v2273[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2313 = llvm.load %v2312 : !llvm.ptr -> i32
%v2314 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2315 = llvm.getelementptr %v2273[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2316 = llvm.load %v2315 : !llvm.ptr -> i32
%v2317 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2318 = llvm.getelementptr %v2273[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2319 = llvm.load %v2318 : !llvm.ptr -> i32
%v2320 = func.call @tensor_zeros(%v2310, %v2313, %v2316, %v2319) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2321 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2322 = llvm.extractvalue %v2320[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2323 = llvm.insertvalue %v2322, %v2321[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2324 = llvm.extractvalue %v2320[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2325 = llvm.insertvalue %v2324, %v2323[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2326 = llvm.extractvalue %v2320[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2327 = llvm.insertvalue %v2326, %v2325[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2328 = llvm.extractvalue %v2320[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2329 = llvm.insertvalue %v2328, %v2327[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2330 = llvm.extractvalue %v2320[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2331 = llvm.insertvalue %v2330, %v2329[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2332 = llvm.extractvalue %v2320[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2333 = llvm.insertvalue %v2332, %v2331[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2333, %v2277 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2334 = llvm.load %v2277 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2334, %v2279 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2335 = arith.constant 0 : i32
%v2336 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2337 = llvm.getelementptr %v2273[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2338 = llvm.load %v2337 : !llvm.ptr -> i32
%v2339 = arith.index_cast %v2335 : i32 to index
%v2340 = arith.index_cast %v2338 : i32 to index
%v2341 = arith.constant 1 : index
%v2342 = arith.constant -1 : index
%v2343 = arith.cmpi sle, %v2339, %v2340 : index
%v2344 = arith.select %v2343, %v2341, %v2342 : index
cf.cond_br %v2343, ^b153, ^b154
^b153:
%v2345 = arith.constant 1 : index
cf.br ^b155(%v2339 : index)
^b155(%v2346: index):
%v2347 = arith.cmpi slt, %v2346, %v2340 : index
cf.cond_br %v2347, ^b156(%v2346 : index), ^b157(%v2346 : index)
^b156(%v2348: index):
%v2349 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2350 = llvm.getelementptr %v2273[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2351 = llvm.load %v2350 : !llvm.ptr -> !llvm.ptr
%v2352 = arith.index_cast %v2348 : index to i64
%v2353 = llvm.getelementptr %v2351[%v2352] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2354 = llvm.load %v2353 : !llvm.ptr -> f32
%v2355 = arith.constant 0.0 : f64
%v2356 = arith.extf %v2354 : f32 to f64
%v2357 = arith.cmpf ogt, %v2356, %v2355 : f64
cf.cond_br %v2357, ^b158, ^b159
^b158:
%v2358 = llvm.load %v2275 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2359 = llvm.getelementptr %v2275[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2360 = llvm.load %v2359 : !llvm.ptr -> !llvm.ptr
%v2361 = arith.index_cast %v2348 : index to i64
%v2362 = llvm.getelementptr %v2360[%v2361] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2363 = llvm.load %v2362 : !llvm.ptr -> f32
%v2364 = llvm.load %v2279 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2365 = llvm.getelementptr %v2279[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2366 = llvm.load %v2365 : !llvm.ptr -> !llvm.ptr
%v2367 = arith.index_cast %v2348 : index to i64
%v2368 = llvm.getelementptr %v2366[%v2367] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2363, %v2368 : f32, !llvm.ptr
cf.br ^b160
^b159:
%v2369 = arith.constant 0.0 : f64
%v2370 = llvm.load %v2279 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2371 = llvm.getelementptr %v2279[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2372 = llvm.load %v2371 : !llvm.ptr -> !llvm.ptr
%v2373 = arith.truncf %v2369 : f64 to f32
%v2374 = arith.index_cast %v2348 : index to i64
%v2375 = llvm.getelementptr %v2372[%v2374] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2373, %v2375 : f32, !llvm.ptr
cf.br ^b160
^b160:
%v2376 = arith.addi %v2348, %v2345 : index
cf.br ^b155(%v2376 : index)
^b154:
%v2377 = arith.constant -1 : index
cf.br ^b161(%v2339 : index)
^b161(%v2378: index):
%v2379 = arith.cmpi sgt, %v2378, %v2340 : index
cf.cond_br %v2379, ^b162(%v2378 : index), ^b157(%v2378 : index)
^b162(%v2380: index):
%v2381 = llvm.load %v2273 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2382 = llvm.getelementptr %v2273[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2383 = llvm.load %v2382 : !llvm.ptr -> !llvm.ptr
%v2384 = arith.index_cast %v2380 : index to i64
%v2385 = llvm.getelementptr %v2383[%v2384] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2386 = llvm.load %v2385 : !llvm.ptr -> f32
%v2387 = arith.constant 0.0 : f64
%v2388 = arith.extf %v2386 : f32 to f64
%v2389 = arith.cmpf ogt, %v2388, %v2387 : f64
cf.cond_br %v2389, ^b163, ^b164
^b163:
%v2390 = llvm.load %v2275 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2391 = llvm.getelementptr %v2275[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2392 = llvm.load %v2391 : !llvm.ptr -> !llvm.ptr
%v2393 = arith.index_cast %v2380 : index to i64
%v2394 = llvm.getelementptr %v2392[%v2393] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2395 = llvm.load %v2394 : !llvm.ptr -> f32
%v2396 = llvm.load %v2279 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2397 = llvm.getelementptr %v2279[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2398 = llvm.load %v2397 : !llvm.ptr -> !llvm.ptr
%v2399 = arith.index_cast %v2380 : index to i64
%v2400 = llvm.getelementptr %v2398[%v2399] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2395, %v2400 : f32, !llvm.ptr
cf.br ^b165
^b164:
%v2401 = arith.constant 0.0 : f64
%v2402 = llvm.load %v2279 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2403 = llvm.getelementptr %v2279[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2404 = llvm.load %v2403 : !llvm.ptr -> !llvm.ptr
%v2405 = arith.truncf %v2401 : f64 to f32
%v2406 = arith.index_cast %v2380 : index to i64
%v2407 = llvm.getelementptr %v2404[%v2406] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2405, %v2407 : f32, !llvm.ptr
cf.br ^b165
^b165:
%v2408 = arith.addi %v2380, %v2377 : index
cf.br ^b161(%v2408 : index)
^b157(%v2409: index):
%v2410 = llvm.load %v2279 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2411 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2412 = llvm.extractvalue %v2410[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2413 = llvm.insertvalue %v2412, %v2411[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2414 = llvm.extractvalue %v2410[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2415 = llvm.insertvalue %v2414, %v2413[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2416 = llvm.extractvalue %v2410[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2417 = llvm.insertvalue %v2416, %v2415[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2418 = llvm.extractvalue %v2410[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2419 = llvm.insertvalue %v2418, %v2417[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2420 = llvm.extractvalue %v2410[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2421 = llvm.insertvalue %v2420, %v2419[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2422 = llvm.extractvalue %v2410[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2423 = llvm.insertvalue %v2422, %v2421[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2423, %v2281 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2424 = llvm.load %v2281 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2424 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sigmoid_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2425 = llvm.mlir.constant(1 : i64) : i64
%v2426 = llvm.alloca %v2425 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2427 = llvm.mlir.constant(1 : i64) : i64
%v2428 = llvm.alloca %v2427 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2429 = llvm.mlir.constant(1 : i64) : i64
%v2430 = llvm.alloca %v2429 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2431 = llvm.mlir.constant(1 : i64) : i64
%v2432 = llvm.alloca %v2431 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2433 = llvm.mlir.constant(1 : i64) : i64
%v2434 = llvm.alloca %v2433 x f32 : (i64) -> !llvm.ptr
%v2435 = llvm.mlir.constant(1 : i64) : i64
%v2436 = llvm.alloca %v2435 x f32 : (i64) -> !llvm.ptr
%v2437 = llvm.mlir.constant(1 : i64) : i64
%v2438 = llvm.alloca %v2437 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2439 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2440 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2441 = llvm.insertvalue %v2440, %v2439[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2442 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2443 = llvm.insertvalue %v2442, %v2441[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2444 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2445 = llvm.insertvalue %v2444, %v2443[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2446 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2447 = llvm.insertvalue %v2446, %v2445[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2448 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2449 = llvm.insertvalue %v2448, %v2447[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2450 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2451 = llvm.insertvalue %v2450, %v2449[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2451, %v2426 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2452 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2453 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2454 = llvm.insertvalue %v2453, %v2452[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2455 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2456 = llvm.insertvalue %v2455, %v2454[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2457 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2458 = llvm.insertvalue %v2457, %v2456[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2459 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2460 = llvm.insertvalue %v2459, %v2458[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2461 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2462 = llvm.insertvalue %v2461, %v2460[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2463 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2464 = llvm.insertvalue %v2463, %v2462[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2464, %v2428 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2465 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2466 = llvm.getelementptr %v2426[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2467 = llvm.load %v2466 : !llvm.ptr -> i32
%v2468 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2469 = llvm.getelementptr %v2426[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2470 = llvm.load %v2469 : !llvm.ptr -> i32
%v2471 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2472 = llvm.getelementptr %v2426[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2473 = llvm.load %v2472 : !llvm.ptr -> i32
%v2474 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2475 = llvm.getelementptr %v2426[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2476 = llvm.load %v2475 : !llvm.ptr -> i32
%v2477 = func.call @tensor_zeros(%v2467, %v2470, %v2473, %v2476) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2478 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2479 = llvm.extractvalue %v2477[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2480 = llvm.insertvalue %v2479, %v2478[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2481 = llvm.extractvalue %v2477[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2482 = llvm.insertvalue %v2481, %v2480[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2483 = llvm.extractvalue %v2477[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2484 = llvm.insertvalue %v2483, %v2482[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2485 = llvm.extractvalue %v2477[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2486 = llvm.insertvalue %v2485, %v2484[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2487 = llvm.extractvalue %v2477[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2488 = llvm.insertvalue %v2487, %v2486[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2489 = llvm.extractvalue %v2477[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2490 = llvm.insertvalue %v2489, %v2488[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2490, %v2430 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2491 = llvm.load %v2430 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2491, %v2432 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2492 = arith.constant 0 : i32
%v2493 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2494 = llvm.getelementptr %v2426[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2495 = llvm.load %v2494 : !llvm.ptr -> i32
%v2496 = arith.index_cast %v2492 : i32 to index
%v2497 = arith.index_cast %v2495 : i32 to index
%v2498 = arith.constant 1 : index
%v2499 = arith.constant -1 : index
%v2500 = arith.cmpi sle, %v2496, %v2497 : index
%v2501 = arith.select %v2500, %v2498, %v2499 : index
cf.cond_br %v2500, ^b166, ^b167
^b166:
%v2502 = arith.constant 1 : index
cf.br ^b168(%v2496 : index)
^b168(%v2503: index):
%v2504 = arith.cmpi slt, %v2503, %v2497 : index
cf.cond_br %v2504, ^b169(%v2503 : index), ^b170(%v2503 : index)
^b169(%v2505: index):
%v2506 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2507 = llvm.getelementptr %v2426[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2508 = llvm.load %v2507 : !llvm.ptr -> !llvm.ptr
%v2509 = arith.index_cast %v2505 : index to i64
%v2510 = llvm.getelementptr %v2508[%v2509] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2511 = llvm.load %v2510 : !llvm.ptr -> f32
llvm.store %v2511, %v2434 : f32, !llvm.ptr
%v2512 = llvm.load %v2428 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2513 = llvm.getelementptr %v2428[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2514 = llvm.load %v2513 : !llvm.ptr -> !llvm.ptr
%v2515 = arith.index_cast %v2505 : index to i64
%v2516 = llvm.getelementptr %v2514[%v2515] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2517 = llvm.load %v2516 : !llvm.ptr -> f32
%v2518 = llvm.load %v2434 : !llvm.ptr -> f32
%v2519 = arith.mulf %v2517, %v2518 : f32
%v2520 = arith.constant 1.0 : f64
%v2521 = llvm.load %v2434 : !llvm.ptr -> f32
%v2522 = arith.extf %v2521 : f32 to f64
%v2523 = arith.subf %v2520, %v2522 : f64
%v2524 = arith.extf %v2519 : f32 to f64
%v2525 = arith.mulf %v2524, %v2523 : f64
%v2526 = llvm.load %v2432 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2527 = llvm.getelementptr %v2432[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2528 = llvm.load %v2527 : !llvm.ptr -> !llvm.ptr
%v2529 = arith.truncf %v2525 : f64 to f32
%v2530 = arith.index_cast %v2505 : index to i64
%v2531 = llvm.getelementptr %v2528[%v2530] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2529, %v2531 : f32, !llvm.ptr
%v2532 = arith.addi %v2505, %v2502 : index
cf.br ^b168(%v2532 : index)
^b167:
%v2533 = arith.constant -1 : index
cf.br ^b171(%v2496 : index)
^b171(%v2534: index):
%v2535 = arith.cmpi sgt, %v2534, %v2497 : index
cf.cond_br %v2535, ^b172(%v2534 : index), ^b170(%v2534 : index)
^b172(%v2536: index):
%v2537 = llvm.load %v2426 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2538 = llvm.getelementptr %v2426[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2539 = llvm.load %v2538 : !llvm.ptr -> !llvm.ptr
%v2540 = arith.index_cast %v2536 : index to i64
%v2541 = llvm.getelementptr %v2539[%v2540] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2542 = llvm.load %v2541 : !llvm.ptr -> f32
llvm.store %v2542, %v2436 : f32, !llvm.ptr
%v2543 = llvm.load %v2428 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2544 = llvm.getelementptr %v2428[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2545 = llvm.load %v2544 : !llvm.ptr -> !llvm.ptr
%v2546 = arith.index_cast %v2536 : index to i64
%v2547 = llvm.getelementptr %v2545[%v2546] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2548 = llvm.load %v2547 : !llvm.ptr -> f32
%v2549 = llvm.load %v2436 : !llvm.ptr -> f32
%v2550 = arith.mulf %v2548, %v2549 : f32
%v2551 = arith.constant 1.0 : f64
%v2552 = llvm.load %v2436 : !llvm.ptr -> f32
%v2553 = arith.extf %v2552 : f32 to f64
%v2554 = arith.subf %v2551, %v2553 : f64
%v2555 = arith.extf %v2550 : f32 to f64
%v2556 = arith.mulf %v2555, %v2554 : f64
%v2557 = llvm.load %v2432 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2558 = llvm.getelementptr %v2432[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2559 = llvm.load %v2558 : !llvm.ptr -> !llvm.ptr
%v2560 = arith.truncf %v2556 : f64 to f32
%v2561 = arith.index_cast %v2536 : index to i64
%v2562 = llvm.getelementptr %v2559[%v2561] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2560, %v2562 : f32, !llvm.ptr
%v2563 = arith.addi %v2536, %v2533 : index
cf.br ^b171(%v2563 : index)
^b170(%v2564: index):
%v2565 = llvm.load %v2432 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2566 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2567 = llvm.extractvalue %v2565[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2568 = llvm.insertvalue %v2567, %v2566[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2569 = llvm.extractvalue %v2565[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2570 = llvm.insertvalue %v2569, %v2568[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2571 = llvm.extractvalue %v2565[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2572 = llvm.insertvalue %v2571, %v2570[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2573 = llvm.extractvalue %v2565[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2574 = llvm.insertvalue %v2573, %v2572[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2575 = llvm.extractvalue %v2565[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2576 = llvm.insertvalue %v2575, %v2574[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2577 = llvm.extractvalue %v2565[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2578 = llvm.insertvalue %v2577, %v2576[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2578, %v2438 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2579 = llvm.load %v2438 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2579 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_tanh_backward(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2580 = llvm.mlir.constant(1 : i64) : i64
%v2581 = llvm.alloca %v2580 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2582 = llvm.mlir.constant(1 : i64) : i64
%v2583 = llvm.alloca %v2582 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2584 = llvm.mlir.constant(1 : i64) : i64
%v2585 = llvm.alloca %v2584 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2586 = llvm.mlir.constant(1 : i64) : i64
%v2587 = llvm.alloca %v2586 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2588 = llvm.mlir.constant(1 : i64) : i64
%v2589 = llvm.alloca %v2588 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2590 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2591 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2592 = llvm.insertvalue %v2591, %v2590[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2593 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2594 = llvm.insertvalue %v2593, %v2592[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2595 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2596 = llvm.insertvalue %v2595, %v2594[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2597 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2598 = llvm.insertvalue %v2597, %v2596[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2599 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2600 = llvm.insertvalue %v2599, %v2598[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2601 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2602 = llvm.insertvalue %v2601, %v2600[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2602, %v2581 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2603 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2604 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2605 = llvm.insertvalue %v2604, %v2603[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2606 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2607 = llvm.insertvalue %v2606, %v2605[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2608 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2609 = llvm.insertvalue %v2608, %v2607[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2610 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2611 = llvm.insertvalue %v2610, %v2609[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2612 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2613 = llvm.insertvalue %v2612, %v2611[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2614 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2615 = llvm.insertvalue %v2614, %v2613[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2615, %v2583 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2616 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2617 = llvm.getelementptr %v2581[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2618 = llvm.load %v2617 : !llvm.ptr -> i32
%v2619 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2620 = llvm.getelementptr %v2581[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2621 = llvm.load %v2620 : !llvm.ptr -> i32
%v2622 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2623 = llvm.getelementptr %v2581[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2624 = llvm.load %v2623 : !llvm.ptr -> i32
%v2625 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2626 = llvm.getelementptr %v2581[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2627 = llvm.load %v2626 : !llvm.ptr -> i32
%v2628 = func.call @tensor_zeros(%v2618, %v2621, %v2624, %v2627) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2629 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2630 = llvm.extractvalue %v2628[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2631 = llvm.insertvalue %v2630, %v2629[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2632 = llvm.extractvalue %v2628[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2633 = llvm.insertvalue %v2632, %v2631[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2634 = llvm.extractvalue %v2628[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2635 = llvm.insertvalue %v2634, %v2633[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2636 = llvm.extractvalue %v2628[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2637 = llvm.insertvalue %v2636, %v2635[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2638 = llvm.extractvalue %v2628[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2639 = llvm.insertvalue %v2638, %v2637[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2640 = llvm.extractvalue %v2628[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2641 = llvm.insertvalue %v2640, %v2639[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2641, %v2585 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2642 = llvm.load %v2585 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2642, %v2587 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2643 = arith.constant 0 : i32
%v2644 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2645 = llvm.getelementptr %v2581[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2646 = llvm.load %v2645 : !llvm.ptr -> i32
%v2647 = arith.index_cast %v2643 : i32 to index
%v2648 = arith.index_cast %v2646 : i32 to index
%v2649 = arith.constant 1 : index
%v2650 = arith.constant -1 : index
%v2651 = arith.cmpi sle, %v2647, %v2648 : index
%v2652 = arith.select %v2651, %v2649, %v2650 : index
cf.cond_br %v2651, ^b173, ^b174
^b173:
%v2653 = arith.constant 1 : index
cf.br ^b175(%v2647 : index)
^b175(%v2654: index):
%v2655 = arith.cmpi slt, %v2654, %v2648 : index
cf.cond_br %v2655, ^b176(%v2654 : index), ^b177(%v2654 : index)
^b176(%v2656: index):
%v2657 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2658 = llvm.getelementptr %v2581[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2659 = llvm.load %v2658 : !llvm.ptr -> !llvm.ptr
%v2660 = arith.index_cast %v2656 : index to i64
%v2661 = llvm.getelementptr %v2659[%v2660] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2662 = llvm.load %v2661 : !llvm.ptr -> f32
%v2663 = llvm.load %v2583 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2664 = llvm.getelementptr %v2583[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2665 = llvm.load %v2664 : !llvm.ptr -> !llvm.ptr
%v2666 = arith.index_cast %v2656 : index to i64
%v2667 = llvm.getelementptr %v2665[%v2666] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2668 = llvm.load %v2667 : !llvm.ptr -> f32
%v2669 = arith.constant 1.0 : f64
%v2670 = arith.mulf %v2662, %v2662 : f32
%v2671 = arith.extf %v2670 : f32 to f64
%v2672 = arith.subf %v2669, %v2671 : f64
%v2673 = arith.extf %v2668 : f32 to f64
%v2674 = arith.mulf %v2673, %v2672 : f64
%v2675 = llvm.load %v2587 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2676 = llvm.getelementptr %v2587[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2677 = llvm.load %v2676 : !llvm.ptr -> !llvm.ptr
%v2678 = arith.truncf %v2674 : f64 to f32
%v2679 = arith.index_cast %v2656 : index to i64
%v2680 = llvm.getelementptr %v2677[%v2679] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2678, %v2680 : f32, !llvm.ptr
%v2681 = arith.addi %v2656, %v2653 : index
cf.br ^b175(%v2681 : index)
^b174:
%v2682 = arith.constant -1 : index
cf.br ^b178(%v2647 : index)
^b178(%v2683: index):
%v2684 = arith.cmpi sgt, %v2683, %v2648 : index
cf.cond_br %v2684, ^b179(%v2683 : index), ^b177(%v2683 : index)
^b179(%v2685: index):
%v2686 = llvm.load %v2581 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2687 = llvm.getelementptr %v2581[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2688 = llvm.load %v2687 : !llvm.ptr -> !llvm.ptr
%v2689 = arith.index_cast %v2685 : index to i64
%v2690 = llvm.getelementptr %v2688[%v2689] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2691 = llvm.load %v2690 : !llvm.ptr -> f32
%v2692 = llvm.load %v2583 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2693 = llvm.getelementptr %v2583[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2694 = llvm.load %v2693 : !llvm.ptr -> !llvm.ptr
%v2695 = arith.index_cast %v2685 : index to i64
%v2696 = llvm.getelementptr %v2694[%v2695] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2697 = llvm.load %v2696 : !llvm.ptr -> f32
%v2698 = arith.constant 1.0 : f64
%v2699 = arith.mulf %v2691, %v2691 : f32
%v2700 = arith.extf %v2699 : f32 to f64
%v2701 = arith.subf %v2698, %v2700 : f64
%v2702 = arith.extf %v2697 : f32 to f64
%v2703 = arith.mulf %v2702, %v2701 : f64
%v2704 = llvm.load %v2587 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2705 = llvm.getelementptr %v2587[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2706 = llvm.load %v2705 : !llvm.ptr -> !llvm.ptr
%v2707 = arith.truncf %v2703 : f64 to f32
%v2708 = arith.index_cast %v2685 : index to i64
%v2709 = llvm.getelementptr %v2706[%v2708] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2707, %v2709 : f32, !llvm.ptr
%v2710 = arith.addi %v2685, %v2682 : index
cf.br ^b178(%v2710 : index)
^b177(%v2711: index):
%v2712 = llvm.load %v2587 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2713 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2714 = llvm.extractvalue %v2712[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2715 = llvm.insertvalue %v2714, %v2713[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2716 = llvm.extractvalue %v2712[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2717 = llvm.insertvalue %v2716, %v2715[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2718 = llvm.extractvalue %v2712[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2719 = llvm.insertvalue %v2718, %v2717[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2720 = llvm.extractvalue %v2712[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2721 = llvm.insertvalue %v2720, %v2719[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2722 = llvm.extractvalue %v2712[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2723 = llvm.insertvalue %v2722, %v2721[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2724 = llvm.extractvalue %v2712[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2725 = llvm.insertvalue %v2724, %v2723[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2725, %v2589 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2726 = llvm.load %v2589 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2726 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul_backward_a(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2727 = llvm.mlir.constant(1 : i64) : i64
%v2728 = llvm.alloca %v2727 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2729 = llvm.mlir.constant(1 : i64) : i64
%v2730 = llvm.alloca %v2729 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2731 = llvm.mlir.constant(1 : i64) : i64
%v2732 = llvm.alloca %v2731 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2733 = llvm.mlir.constant(1 : i64) : i64
%v2734 = llvm.alloca %v2733 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2735 = llvm.mlir.constant(1 : i64) : i64
%v2736 = llvm.alloca %v2735 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2737 = llvm.mlir.constant(1 : i64) : i64
%v2738 = llvm.alloca %v2737 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2739 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2740 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2741 = llvm.insertvalue %v2740, %v2739[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2742 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2743 = llvm.insertvalue %v2742, %v2741[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2744 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2745 = llvm.insertvalue %v2744, %v2743[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2746 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2747 = llvm.insertvalue %v2746, %v2745[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2748 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2749 = llvm.insertvalue %v2748, %v2747[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2750 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2751 = llvm.insertvalue %v2750, %v2749[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2751, %v2728 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2752 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2753 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2754 = llvm.insertvalue %v2753, %v2752[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2755 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2756 = llvm.insertvalue %v2755, %v2754[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2757 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2758 = llvm.insertvalue %v2757, %v2756[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2759 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2760 = llvm.insertvalue %v2759, %v2758[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2761 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2762 = llvm.insertvalue %v2761, %v2760[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2763 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2764 = llvm.insertvalue %v2763, %v2762[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2764, %v2730 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2765 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2766 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2767 = llvm.insertvalue %v2766, %v2765[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2768 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2769 = llvm.insertvalue %v2768, %v2767[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2770 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2771 = llvm.insertvalue %v2770, %v2769[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2772 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2773 = llvm.insertvalue %v2772, %v2771[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2774 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2775 = llvm.insertvalue %v2774, %v2773[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2776 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2777 = llvm.insertvalue %v2776, %v2775[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2777, %v2732 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2778 = llvm.load %v2728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2779 = llvm.getelementptr %v2728[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2780 = llvm.load %v2779 : !llvm.ptr -> i32
%v2781 = llvm.load %v2728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2782 = llvm.getelementptr %v2728[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2783 = llvm.load %v2782 : !llvm.ptr -> i32
%v2784 = llvm.load %v2728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2785 = llvm.getelementptr %v2728[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2786 = llvm.load %v2785 : !llvm.ptr -> i32
%v2787 = llvm.load %v2728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2788 = llvm.getelementptr %v2728[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2789 = llvm.load %v2788 : !llvm.ptr -> i32
%v2790 = func.call @tensor_zeros(%v2780, %v2783, %v2786, %v2789) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2791 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2792 = llvm.extractvalue %v2790[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2793 = llvm.insertvalue %v2792, %v2791[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2794 = llvm.extractvalue %v2790[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2795 = llvm.insertvalue %v2794, %v2793[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2796 = llvm.extractvalue %v2790[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2797 = llvm.insertvalue %v2796, %v2795[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2798 = llvm.extractvalue %v2790[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2799 = llvm.insertvalue %v2798, %v2797[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2800 = llvm.extractvalue %v2790[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2801 = llvm.insertvalue %v2800, %v2799[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2802 = llvm.extractvalue %v2790[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2803 = llvm.insertvalue %v2802, %v2801[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2803, %v2734 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2804 = llvm.load %v2734 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2804, %v2736 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2805 = arith.constant 0 : i32
%v2806 = llvm.load %v2728 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2807 = llvm.getelementptr %v2728[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2808 = llvm.load %v2807 : !llvm.ptr -> i32
%v2809 = arith.index_cast %v2805 : i32 to index
%v2810 = arith.index_cast %v2808 : i32 to index
%v2811 = arith.constant 1 : index
%v2812 = arith.constant -1 : index
%v2813 = arith.cmpi sle, %v2809, %v2810 : index
%v2814 = arith.select %v2813, %v2811, %v2812 : index
cf.cond_br %v2813, ^b180, ^b181
^b180:
%v2815 = arith.constant 1 : index
cf.br ^b182(%v2809 : index)
^b182(%v2816: index):
%v2817 = arith.cmpi slt, %v2816, %v2810 : index
cf.cond_br %v2817, ^b183(%v2816 : index), ^b184(%v2816 : index)
^b183(%v2818: index):
%v2819 = llvm.load %v2732 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2820 = llvm.getelementptr %v2732[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2821 = llvm.load %v2820 : !llvm.ptr -> !llvm.ptr
%v2822 = arith.index_cast %v2818 : index to i64
%v2823 = llvm.getelementptr %v2821[%v2822] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2824 = llvm.load %v2823 : !llvm.ptr -> f32
%v2825 = llvm.load %v2730 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2826 = llvm.getelementptr %v2730[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2827 = llvm.load %v2826 : !llvm.ptr -> !llvm.ptr
%v2828 = arith.index_cast %v2818 : index to i64
%v2829 = llvm.getelementptr %v2827[%v2828] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2830 = llvm.load %v2829 : !llvm.ptr -> f32
%v2831 = arith.mulf %v2824, %v2830 : f32
%v2832 = llvm.load %v2736 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2833 = llvm.getelementptr %v2736[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2834 = llvm.load %v2833 : !llvm.ptr -> !llvm.ptr
%v2835 = arith.index_cast %v2818 : index to i64
%v2836 = llvm.getelementptr %v2834[%v2835] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2831, %v2836 : f32, !llvm.ptr
%v2837 = arith.addi %v2818, %v2815 : index
cf.br ^b182(%v2837 : index)
^b181:
%v2838 = arith.constant -1 : index
cf.br ^b185(%v2809 : index)
^b185(%v2839: index):
%v2840 = arith.cmpi sgt, %v2839, %v2810 : index
cf.cond_br %v2840, ^b186(%v2839 : index), ^b184(%v2839 : index)
^b186(%v2841: index):
%v2842 = llvm.load %v2732 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2843 = llvm.getelementptr %v2732[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2844 = llvm.load %v2843 : !llvm.ptr -> !llvm.ptr
%v2845 = arith.index_cast %v2841 : index to i64
%v2846 = llvm.getelementptr %v2844[%v2845] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2847 = llvm.load %v2846 : !llvm.ptr -> f32
%v2848 = llvm.load %v2730 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2849 = llvm.getelementptr %v2730[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2850 = llvm.load %v2849 : !llvm.ptr -> !llvm.ptr
%v2851 = arith.index_cast %v2841 : index to i64
%v2852 = llvm.getelementptr %v2850[%v2851] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2853 = llvm.load %v2852 : !llvm.ptr -> f32
%v2854 = arith.mulf %v2847, %v2853 : f32
%v2855 = llvm.load %v2736 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2856 = llvm.getelementptr %v2736[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2857 = llvm.load %v2856 : !llvm.ptr -> !llvm.ptr
%v2858 = arith.index_cast %v2841 : index to i64
%v2859 = llvm.getelementptr %v2857[%v2858] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2854, %v2859 : f32, !llvm.ptr
%v2860 = arith.addi %v2841, %v2838 : index
cf.br ^b185(%v2860 : index)
^b184(%v2861: index):
%v2862 = llvm.load %v2736 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2863 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2864 = llvm.extractvalue %v2862[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2865 = llvm.insertvalue %v2864, %v2863[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2866 = llvm.extractvalue %v2862[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2867 = llvm.insertvalue %v2866, %v2865[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2868 = llvm.extractvalue %v2862[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2869 = llvm.insertvalue %v2868, %v2867[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2870 = llvm.extractvalue %v2862[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2871 = llvm.insertvalue %v2870, %v2869[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2872 = llvm.extractvalue %v2862[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2873 = llvm.insertvalue %v2872, %v2871[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2874 = llvm.extractvalue %v2862[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2875 = llvm.insertvalue %v2874, %v2873[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2875, %v2738 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2876 = llvm.load %v2738 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v2876 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_mul_backward_b(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v2877 = llvm.mlir.constant(1 : i64) : i64
%v2878 = llvm.alloca %v2877 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2879 = llvm.mlir.constant(1 : i64) : i64
%v2880 = llvm.alloca %v2879 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2881 = llvm.mlir.constant(1 : i64) : i64
%v2882 = llvm.alloca %v2881 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2883 = llvm.mlir.constant(1 : i64) : i64
%v2884 = llvm.alloca %v2883 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2885 = llvm.mlir.constant(1 : i64) : i64
%v2886 = llvm.alloca %v2885 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2887 = llvm.mlir.constant(1 : i64) : i64
%v2888 = llvm.alloca %v2887 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v2889 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2890 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2891 = llvm.insertvalue %v2890, %v2889[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2892 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2893 = llvm.insertvalue %v2892, %v2891[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2894 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2895 = llvm.insertvalue %v2894, %v2893[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2896 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2897 = llvm.insertvalue %v2896, %v2895[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2898 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2899 = llvm.insertvalue %v2898, %v2897[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2900 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2901 = llvm.insertvalue %v2900, %v2899[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2901, %v2878 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2902 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2903 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2904 = llvm.insertvalue %v2903, %v2902[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2905 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2906 = llvm.insertvalue %v2905, %v2904[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2907 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2908 = llvm.insertvalue %v2907, %v2906[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2909 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2910 = llvm.insertvalue %v2909, %v2908[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2911 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2912 = llvm.insertvalue %v2911, %v2910[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2913 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2914 = llvm.insertvalue %v2913, %v2912[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2914, %v2880 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2915 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2916 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2917 = llvm.insertvalue %v2916, %v2915[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2918 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2919 = llvm.insertvalue %v2918, %v2917[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2920 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2921 = llvm.insertvalue %v2920, %v2919[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2922 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2923 = llvm.insertvalue %v2922, %v2921[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2924 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2925 = llvm.insertvalue %v2924, %v2923[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2926 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2927 = llvm.insertvalue %v2926, %v2925[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2927, %v2882 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2928 = llvm.load %v2880 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2929 = llvm.getelementptr %v2880[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2930 = llvm.load %v2929 : !llvm.ptr -> i32
%v2931 = llvm.load %v2880 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2932 = llvm.getelementptr %v2880[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2933 = llvm.load %v2932 : !llvm.ptr -> i32
%v2934 = llvm.load %v2880 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2935 = llvm.getelementptr %v2880[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2936 = llvm.load %v2935 : !llvm.ptr -> i32
%v2937 = llvm.load %v2880 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2938 = llvm.getelementptr %v2880[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2939 = llvm.load %v2938 : !llvm.ptr -> i32
%v2940 = func.call @tensor_zeros(%v2930, %v2933, %v2936, %v2939) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2941 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2942 = llvm.extractvalue %v2940[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2943 = llvm.insertvalue %v2942, %v2941[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2944 = llvm.extractvalue %v2940[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2945 = llvm.insertvalue %v2944, %v2943[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2946 = llvm.extractvalue %v2940[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2947 = llvm.insertvalue %v2946, %v2945[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2948 = llvm.extractvalue %v2940[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2949 = llvm.insertvalue %v2948, %v2947[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2950 = llvm.extractvalue %v2940[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2951 = llvm.insertvalue %v2950, %v2949[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2952 = llvm.extractvalue %v2940[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2953 = llvm.insertvalue %v2952, %v2951[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2953, %v2884 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2954 = llvm.load %v2884 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v2954, %v2886 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v2955 = arith.constant 0 : i32
%v2956 = llvm.load %v2880 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2957 = llvm.getelementptr %v2880[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2958 = llvm.load %v2957 : !llvm.ptr -> i32
%v2959 = arith.index_cast %v2955 : i32 to index
%v2960 = arith.index_cast %v2958 : i32 to index
%v2961 = arith.constant 1 : index
%v2962 = arith.constant -1 : index
%v2963 = arith.cmpi sle, %v2959, %v2960 : index
%v2964 = arith.select %v2963, %v2961, %v2962 : index
cf.cond_br %v2963, ^b187, ^b188
^b187:
%v2965 = arith.constant 1 : index
cf.br ^b189(%v2959 : index)
^b189(%v2966: index):
%v2967 = arith.cmpi slt, %v2966, %v2960 : index
cf.cond_br %v2967, ^b190(%v2966 : index), ^b191(%v2966 : index)
^b190(%v2968: index):
%v2969 = llvm.load %v2882 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2970 = llvm.getelementptr %v2882[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2971 = llvm.load %v2970 : !llvm.ptr -> !llvm.ptr
%v2972 = arith.index_cast %v2968 : index to i64
%v2973 = llvm.getelementptr %v2971[%v2972] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2974 = llvm.load %v2973 : !llvm.ptr -> f32
%v2975 = llvm.load %v2878 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2976 = llvm.getelementptr %v2878[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2977 = llvm.load %v2976 : !llvm.ptr -> !llvm.ptr
%v2978 = arith.index_cast %v2968 : index to i64
%v2979 = llvm.getelementptr %v2977[%v2978] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2980 = llvm.load %v2979 : !llvm.ptr -> f32
%v2981 = arith.mulf %v2974, %v2980 : f32
%v2982 = llvm.load %v2886 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2983 = llvm.getelementptr %v2886[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2984 = llvm.load %v2983 : !llvm.ptr -> !llvm.ptr
%v2985 = arith.index_cast %v2968 : index to i64
%v2986 = llvm.getelementptr %v2984[%v2985] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v2981, %v2986 : f32, !llvm.ptr
%v2987 = arith.addi %v2968, %v2965 : index
cf.br ^b189(%v2987 : index)
^b188:
%v2988 = arith.constant -1 : index
cf.br ^b192(%v2959 : index)
^b192(%v2989: index):
%v2990 = arith.cmpi sgt, %v2989, %v2960 : index
cf.cond_br %v2990, ^b193(%v2989 : index), ^b191(%v2989 : index)
^b193(%v2991: index):
%v2992 = llvm.load %v2882 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2993 = llvm.getelementptr %v2882[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2994 = llvm.load %v2993 : !llvm.ptr -> !llvm.ptr
%v2995 = arith.index_cast %v2991 : index to i64
%v2996 = llvm.getelementptr %v2994[%v2995] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v2997 = llvm.load %v2996 : !llvm.ptr -> f32
%v2998 = llvm.load %v2878 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v2999 = llvm.getelementptr %v2878[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3000 = llvm.load %v2999 : !llvm.ptr -> !llvm.ptr
%v3001 = arith.index_cast %v2991 : index to i64
%v3002 = llvm.getelementptr %v3000[%v3001] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3003 = llvm.load %v3002 : !llvm.ptr -> f32
%v3004 = arith.mulf %v2997, %v3003 : f32
%v3005 = llvm.load %v2886 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3006 = llvm.getelementptr %v2886[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3007 = llvm.load %v3006 : !llvm.ptr -> !llvm.ptr
%v3008 = arith.index_cast %v2991 : index to i64
%v3009 = llvm.getelementptr %v3007[%v3008] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3004, %v3009 : f32, !llvm.ptr
%v3010 = arith.addi %v2991, %v2988 : index
cf.br ^b192(%v3010 : index)
^b191(%v3011: index):
%v3012 = llvm.load %v2886 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3013 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3014 = llvm.extractvalue %v3012[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3015 = llvm.insertvalue %v3014, %v3013[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3016 = llvm.extractvalue %v3012[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3017 = llvm.insertvalue %v3016, %v3015[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3018 = llvm.extractvalue %v3012[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3019 = llvm.insertvalue %v3018, %v3017[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3020 = llvm.extractvalue %v3012[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3021 = llvm.insertvalue %v3020, %v3019[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3022 = llvm.extractvalue %v3012[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3023 = llvm.insertvalue %v3022, %v3021[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3024 = llvm.extractvalue %v3012[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3025 = llvm.insertvalue %v3024, %v3023[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3025, %v2888 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3026 = llvm.load %v2888 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3026 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_broadcast_add(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3027 = llvm.mlir.constant(1 : i64) : i64
%v3028 = llvm.alloca %v3027 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3029 = llvm.mlir.constant(1 : i64) : i64
%v3030 = llvm.alloca %v3029 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3031 = llvm.mlir.constant(1 : i64) : i64
%v3032 = llvm.alloca %v3031 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3033 = llvm.mlir.constant(1 : i64) : i64
%v3034 = llvm.alloca %v3033 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3035 = llvm.mlir.constant(1 : i64) : i64
%v3036 = llvm.alloca %v3035 x i32 : (i64) -> !llvm.ptr
%v3037 = llvm.mlir.constant(1 : i64) : i64
%v3038 = llvm.alloca %v3037 x i32 : (i64) -> !llvm.ptr
%v3039 = llvm.mlir.constant(1 : i64) : i64
%v3040 = llvm.alloca %v3039 x i32 : (i64) -> !llvm.ptr
%v3041 = llvm.mlir.constant(1 : i64) : i64
%v3042 = llvm.alloca %v3041 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3043 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3044 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3045 = llvm.insertvalue %v3044, %v3043[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3046 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3047 = llvm.insertvalue %v3046, %v3045[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3048 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3049 = llvm.insertvalue %v3048, %v3047[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3050 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3051 = llvm.insertvalue %v3050, %v3049[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3052 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3053 = llvm.insertvalue %v3052, %v3051[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3054 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3055 = llvm.insertvalue %v3054, %v3053[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3055, %v3028 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3056 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3057 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3058 = llvm.insertvalue %v3057, %v3056[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3059 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3060 = llvm.insertvalue %v3059, %v3058[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3061 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3062 = llvm.insertvalue %v3061, %v3060[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3063 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3064 = llvm.insertvalue %v3063, %v3062[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3065 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3066 = llvm.insertvalue %v3065, %v3064[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3067 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3068 = llvm.insertvalue %v3067, %v3066[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3068, %v3030 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3069 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3070 = llvm.getelementptr %v3028[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3071 = llvm.load %v3070 : !llvm.ptr -> i32
%v3072 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3073 = llvm.getelementptr %v3028[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3074 = llvm.load %v3073 : !llvm.ptr -> i32
%v3075 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3076 = llvm.getelementptr %v3028[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3077 = llvm.load %v3076 : !llvm.ptr -> i32
%v3078 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3079 = llvm.getelementptr %v3028[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3080 = llvm.load %v3079 : !llvm.ptr -> i32
%v3081 = func.call @tensor_zeros(%v3071, %v3074, %v3077, %v3080) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3082 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3083 = llvm.extractvalue %v3081[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3084 = llvm.insertvalue %v3083, %v3082[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3085 = llvm.extractvalue %v3081[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3086 = llvm.insertvalue %v3085, %v3084[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3087 = llvm.extractvalue %v3081[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3088 = llvm.insertvalue %v3087, %v3086[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3089 = llvm.extractvalue %v3081[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3090 = llvm.insertvalue %v3089, %v3088[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3091 = llvm.extractvalue %v3081[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3092 = llvm.insertvalue %v3091, %v3090[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3093 = llvm.extractvalue %v3081[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3094 = llvm.insertvalue %v3093, %v3092[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3094, %v3032 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3095 = llvm.load %v3032 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3095, %v3034 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3096 = arith.constant 0 : i32
%v3097 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3098 = llvm.getelementptr %v3028[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3099 = llvm.load %v3098 : !llvm.ptr -> i32
%v3100 = arith.index_cast %v3096 : i32 to index
%v3101 = arith.index_cast %v3099 : i32 to index
%v3102 = arith.constant 1 : index
%v3103 = arith.constant -1 : index
%v3104 = arith.cmpi sle, %v3100, %v3101 : index
%v3105 = arith.select %v3104, %v3102, %v3103 : index
cf.br ^b194(%v3100 : index)
^b194(%v3106: index):
%v3107 = arith.cmpi slt, %v3106, %v3101 : index
%v3108 = arith.cmpi sgt, %v3106, %v3101 : index
%v3109 = arith.select %v3104, %v3107, %v3108 : i1
cf.cond_br %v3109, ^b195(%v3106 : index), ^b196(%v3106 : index)
^b195(%v3110: index):
%v3111 = arith.constant 0 : i32
llvm.store %v3111, %v3036 : i32, !llvm.ptr
%v3112 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3113 = llvm.getelementptr %v3030[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3114 = llvm.load %v3113 : !llvm.ptr -> i32
%v3115 = arith.constant 1 : i32
%v3116 = arith.cmpi sgt, %v3114, %v3115 : i32
cf.cond_br %v3116, ^b197, ^b198
^b197:
%v3117 = arith.index_cast %v3110 : index to i32
llvm.store %v3117, %v3036 : i32, !llvm.ptr
cf.br ^b199
^b198:
cf.br ^b199
^b199:
%v3118 = arith.constant 0 : i32
%v3119 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3120 = llvm.getelementptr %v3028[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3121 = llvm.load %v3120 : !llvm.ptr -> i32
%v3122 = arith.index_cast %v3118 : i32 to index
%v3123 = arith.index_cast %v3121 : i32 to index
%v3124 = arith.constant 1 : index
%v3125 = arith.constant -1 : index
%v3126 = arith.cmpi sle, %v3122, %v3123 : index
%v3127 = arith.select %v3126, %v3124, %v3125 : index
cf.cond_br %v3126, ^b200, ^b201
^b200:
%v3128 = arith.constant 1 : index
cf.br ^b202(%v3122 : index)
^b202(%v3129: index):
%v3130 = arith.cmpi slt, %v3129, %v3123 : index
cf.cond_br %v3130, ^b203(%v3129 : index), ^b204(%v3129 : index)
^b203(%v3131: index):
%v3132 = arith.constant 0 : i32
llvm.store %v3132, %v3038 : i32, !llvm.ptr
%v3133 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3134 = llvm.getelementptr %v3030[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3135 = llvm.load %v3134 : !llvm.ptr -> i32
%v3136 = arith.constant 1 : i32
%v3137 = arith.cmpi sgt, %v3135, %v3136 : i32
cf.cond_br %v3137, ^b205, ^b206
^b205:
%v3138 = arith.index_cast %v3131 : index to i32
llvm.store %v3138, %v3038 : i32, !llvm.ptr
cf.br ^b207
^b206:
cf.br ^b207
^b207:
%v3139 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3140 = arith.constant 0 : i32
%v3141 = arith.constant 0 : i32
%v3142 = arith.index_cast %v3110 : index to i32
%v3143 = arith.index_cast %v3131 : index to i32
%v3144 = func.call @tensor_idx(%v3139, %v3142, %v3143, %v3140, %v3141) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3145 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3146 = llvm.load %v3036 : !llvm.ptr -> i32
%v3147 = llvm.load %v3038 : !llvm.ptr -> i32
%v3148 = arith.constant 0 : i32
%v3149 = arith.constant 0 : i32
%v3150 = func.call @tensor_idx(%v3145, %v3146, %v3147, %v3148, %v3149) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3151 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3152 = llvm.getelementptr %v3028[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3153 = llvm.load %v3152 : !llvm.ptr -> !llvm.ptr
%v3154 = arith.extsi %v3144 : i32 to i64
%v3155 = llvm.getelementptr %v3153[%v3154] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3156 = llvm.load %v3155 : !llvm.ptr -> f32
%v3157 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3158 = llvm.getelementptr %v3030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3159 = llvm.load %v3158 : !llvm.ptr -> !llvm.ptr
%v3160 = arith.extsi %v3150 : i32 to i64
%v3161 = llvm.getelementptr %v3159[%v3160] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3162 = llvm.load %v3161 : !llvm.ptr -> f32
%v3163 = arith.addf %v3156, %v3162 : f32
%v3164 = llvm.load %v3034 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3165 = llvm.getelementptr %v3034[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3166 = llvm.load %v3165 : !llvm.ptr -> !llvm.ptr
%v3167 = arith.extsi %v3144 : i32 to i64
%v3168 = llvm.getelementptr %v3166[%v3167] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3163, %v3168 : f32, !llvm.ptr
%v3169 = arith.addi %v3131, %v3128 : index
cf.br ^b202(%v3169 : index)
^b201:
%v3170 = arith.constant -1 : index
cf.br ^b208(%v3122 : index)
^b208(%v3171: index):
%v3172 = arith.cmpi sgt, %v3171, %v3123 : index
cf.cond_br %v3172, ^b209(%v3171 : index), ^b204(%v3171 : index)
^b209(%v3173: index):
%v3174 = arith.constant 0 : i32
llvm.store %v3174, %v3040 : i32, !llvm.ptr
%v3175 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3176 = llvm.getelementptr %v3030[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3177 = llvm.load %v3176 : !llvm.ptr -> i32
%v3178 = arith.constant 1 : i32
%v3179 = arith.cmpi sgt, %v3177, %v3178 : i32
cf.cond_br %v3179, ^b210, ^b211
^b210:
%v3180 = arith.index_cast %v3173 : index to i32
llvm.store %v3180, %v3040 : i32, !llvm.ptr
cf.br ^b212
^b211:
cf.br ^b212
^b212:
%v3181 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3182 = arith.constant 0 : i32
%v3183 = arith.constant 0 : i32
%v3184 = arith.index_cast %v3110 : index to i32
%v3185 = arith.index_cast %v3173 : index to i32
%v3186 = func.call @tensor_idx(%v3181, %v3184, %v3185, %v3182, %v3183) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3187 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3188 = llvm.load %v3036 : !llvm.ptr -> i32
%v3189 = llvm.load %v3040 : !llvm.ptr -> i32
%v3190 = arith.constant 0 : i32
%v3191 = arith.constant 0 : i32
%v3192 = func.call @tensor_idx(%v3187, %v3188, %v3189, %v3190, %v3191) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, i32, i32, i32, i32) -> i32
%v3193 = llvm.load %v3028 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3194 = llvm.getelementptr %v3028[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3195 = llvm.load %v3194 : !llvm.ptr -> !llvm.ptr
%v3196 = arith.extsi %v3186 : i32 to i64
%v3197 = llvm.getelementptr %v3195[%v3196] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3198 = llvm.load %v3197 : !llvm.ptr -> f32
%v3199 = llvm.load %v3030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3200 = llvm.getelementptr %v3030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3201 = llvm.load %v3200 : !llvm.ptr -> !llvm.ptr
%v3202 = arith.extsi %v3192 : i32 to i64
%v3203 = llvm.getelementptr %v3201[%v3202] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3204 = llvm.load %v3203 : !llvm.ptr -> f32
%v3205 = arith.addf %v3198, %v3204 : f32
%v3206 = llvm.load %v3034 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3207 = llvm.getelementptr %v3034[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3208 = llvm.load %v3207 : !llvm.ptr -> !llvm.ptr
%v3209 = arith.extsi %v3186 : i32 to i64
%v3210 = llvm.getelementptr %v3208[%v3209] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3205, %v3210 : f32, !llvm.ptr
%v3211 = arith.addi %v3173, %v3170 : index
cf.br ^b208(%v3211 : index)
^b204(%v3212: index):
%v3213 = arith.addi %v3110, %v3105 : index
cf.br ^b194(%v3213 : index)
^b196(%v3214: index):
%v3215 = llvm.load %v3034 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3216 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3217 = llvm.extractvalue %v3215[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3218 = llvm.insertvalue %v3217, %v3216[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3219 = llvm.extractvalue %v3215[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3220 = llvm.insertvalue %v3219, %v3218[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3221 = llvm.extractvalue %v3215[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3222 = llvm.insertvalue %v3221, %v3220[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3223 = llvm.extractvalue %v3215[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3224 = llvm.insertvalue %v3223, %v3222[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3225 = llvm.extractvalue %v3215[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3226 = llvm.insertvalue %v3225, %v3224[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3227 = llvm.extractvalue %v3215[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3228 = llvm.insertvalue %v3227, %v3226[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3228, %v3042 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3229 = llvm.load %v3042 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3229 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3230 = llvm.mlir.constant(1 : i64) : i64
%v3231 = llvm.alloca %v3230 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3232 = llvm.mlir.constant(1 : i64) : i64
%v3233 = llvm.alloca %v3232 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3234 = llvm.mlir.constant(1 : i64) : i64
%v3235 = llvm.alloca %v3234 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3236 = llvm.mlir.constant(1 : i64) : i64
%v3237 = llvm.alloca %v3236 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3238 = llvm.mlir.constant(1 : i64) : i64
%v3239 = llvm.alloca %v3238 x f32 : (i64) -> !llvm.ptr
%v3240 = llvm.mlir.constant(1 : i64) : i64
%v3241 = llvm.alloca %v3240 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3242 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3243 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3244 = llvm.insertvalue %v3243, %v3242[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3245 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3246 = llvm.insertvalue %v3245, %v3244[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3247 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3248 = llvm.insertvalue %v3247, %v3246[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3249 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3250 = llvm.insertvalue %v3249, %v3248[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3251 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3252 = llvm.insertvalue %v3251, %v3250[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3253 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3254 = llvm.insertvalue %v3253, %v3252[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3254, %v3231 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3255 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3256 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3257 = llvm.insertvalue %v3256, %v3255[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3258 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3259 = llvm.insertvalue %v3258, %v3257[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3260 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3261 = llvm.insertvalue %v3260, %v3259[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3262 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3263 = llvm.insertvalue %v3262, %v3261[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3264 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3265 = llvm.insertvalue %v3264, %v3263[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3266 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3267 = llvm.insertvalue %v3266, %v3265[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3267, %v3233 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3268 = llvm.load %v3231 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3269 = llvm.getelementptr %v3231[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3270 = llvm.load %v3269 : !llvm.ptr -> i32
%v3271 = llvm.load %v3231 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3272 = llvm.getelementptr %v3231[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3273 = llvm.load %v3272 : !llvm.ptr -> i32
%v3274 = llvm.load %v3233 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3275 = llvm.getelementptr %v3233[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3276 = llvm.load %v3275 : !llvm.ptr -> i32
%v3277 = arith.constant 1 : i32
%v3278 = arith.constant 1 : i32
%v3279 = func.call @tensor_zeros(%v3270, %v3276, %v3277, %v3278) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3280 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3281 = llvm.extractvalue %v3279[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3282 = llvm.insertvalue %v3281, %v3280[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3283 = llvm.extractvalue %v3279[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3284 = llvm.insertvalue %v3283, %v3282[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3285 = llvm.extractvalue %v3279[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3286 = llvm.insertvalue %v3285, %v3284[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3287 = llvm.extractvalue %v3279[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3288 = llvm.insertvalue %v3287, %v3286[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3289 = llvm.extractvalue %v3279[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3290 = llvm.insertvalue %v3289, %v3288[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3291 = llvm.extractvalue %v3279[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3292 = llvm.insertvalue %v3291, %v3290[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3292, %v3235 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3293 = llvm.load %v3235 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3293, %v3237 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3294 = arith.constant 0 : i32
%v3295 = arith.index_cast %v3294 : i32 to index
%v3296 = arith.index_cast %v3270 : i32 to index
%v3297 = arith.constant 1 : index
%v3298 = arith.constant -1 : index
%v3299 = arith.cmpi sle, %v3295, %v3296 : index
%v3300 = arith.select %v3299, %v3297, %v3298 : index
cf.br ^b213(%v3295 : index)
^b213(%v3301: index):
%v3302 = arith.cmpi slt, %v3301, %v3296 : index
%v3303 = arith.cmpi sgt, %v3301, %v3296 : index
%v3304 = arith.select %v3299, %v3302, %v3303 : i1
cf.cond_br %v3304, ^b214(%v3301 : index), ^b215(%v3301 : index)
^b214(%v3305: index):
%v3306 = arith.constant 0 : i32
%v3307 = arith.index_cast %v3306 : i32 to index
%v3308 = arith.index_cast %v3276 : i32 to index
%v3309 = arith.constant 1 : index
%v3310 = arith.constant -1 : index
%v3311 = arith.cmpi sle, %v3307, %v3308 : index
%v3312 = arith.select %v3311, %v3309, %v3310 : index
cf.br ^b216(%v3307 : index)
^b216(%v3313: index):
%v3314 = arith.cmpi slt, %v3313, %v3308 : index
%v3315 = arith.cmpi sgt, %v3313, %v3308 : index
%v3316 = arith.select %v3311, %v3314, %v3315 : i1
cf.cond_br %v3316, ^b217(%v3313 : index), ^b218(%v3313 : index)
^b217(%v3317: index):
%v3318 = arith.constant 0.0 : f64
%v3319 = arith.truncf %v3318 : f64 to f32
llvm.store %v3319, %v3239 : f32, !llvm.ptr
%v3320 = arith.constant 0 : i32
%v3321 = arith.index_cast %v3320 : i32 to index
%v3322 = arith.index_cast %v3273 : i32 to index
%v3323 = arith.constant 1 : index
%v3324 = arith.constant -1 : index
%v3325 = arith.cmpi sle, %v3321, %v3322 : index
%v3326 = arith.select %v3325, %v3323, %v3324 : index
cf.cond_br %v3325, ^b219, ^b220
^b219:
%v3327 = arith.constant 1 : index
cf.br ^b221(%v3321 : index)
^b221(%v3328: index):
%v3329 = arith.cmpi slt, %v3328, %v3322 : index
cf.cond_br %v3329, ^b222(%v3328 : index), ^b223(%v3328 : index)
^b222(%v3330: index):
%v3331 = llvm.load %v3239 : !llvm.ptr -> f32
%v3332 = llvm.load %v3231 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3333 = llvm.getelementptr %v3231[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3334 = llvm.load %v3333 : !llvm.ptr -> !llvm.ptr
%v3335 = arith.index_cast %v3305 : index to i32
%v3336 = arith.muli %v3335, %v3273 : i32
%v3337 = arith.index_cast %v3330 : index to i32
%v3338 = arith.addi %v3336, %v3337 : i32
%v3339 = arith.extsi %v3338 : i32 to i64
%v3340 = llvm.getelementptr %v3334[%v3339] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3341 = llvm.load %v3340 : !llvm.ptr -> f32
%v3342 = llvm.load %v3233 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3343 = llvm.getelementptr %v3233[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3344 = llvm.load %v3343 : !llvm.ptr -> !llvm.ptr
%v3345 = arith.index_cast %v3330 : index to i32
%v3346 = arith.muli %v3345, %v3276 : i32
%v3347 = arith.index_cast %v3317 : index to i32
%v3348 = arith.addi %v3346, %v3347 : i32
%v3349 = arith.extsi %v3348 : i32 to i64
%v3350 = llvm.getelementptr %v3344[%v3349] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3351 = llvm.load %v3350 : !llvm.ptr -> f32
%v3352 = llvm.intr.fmuladd(%v3341, %v3351, %v3331) : (f32, f32, f32) -> f32
llvm.store %v3352, %v3239 : f32, !llvm.ptr
%v3353 = arith.addi %v3330, %v3327 : index
cf.br ^b221(%v3353 : index)
^b220:
%v3354 = arith.constant -1 : index
cf.br ^b224(%v3321 : index)
^b224(%v3355: index):
%v3356 = arith.cmpi sgt, %v3355, %v3322 : index
cf.cond_br %v3356, ^b225(%v3355 : index), ^b223(%v3355 : index)
^b225(%v3357: index):
%v3358 = llvm.load %v3239 : !llvm.ptr -> f32
%v3359 = llvm.load %v3231 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3360 = llvm.getelementptr %v3231[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3361 = llvm.load %v3360 : !llvm.ptr -> !llvm.ptr
%v3362 = arith.index_cast %v3305 : index to i32
%v3363 = arith.muli %v3362, %v3273 : i32
%v3364 = arith.index_cast %v3357 : index to i32
%v3365 = arith.addi %v3363, %v3364 : i32
%v3366 = arith.extsi %v3365 : i32 to i64
%v3367 = llvm.getelementptr %v3361[%v3366] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3368 = llvm.load %v3367 : !llvm.ptr -> f32
%v3369 = llvm.load %v3233 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3370 = llvm.getelementptr %v3233[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3371 = llvm.load %v3370 : !llvm.ptr -> !llvm.ptr
%v3372 = arith.index_cast %v3357 : index to i32
%v3373 = arith.muli %v3372, %v3276 : i32
%v3374 = arith.index_cast %v3317 : index to i32
%v3375 = arith.addi %v3373, %v3374 : i32
%v3376 = arith.extsi %v3375 : i32 to i64
%v3377 = llvm.getelementptr %v3371[%v3376] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3378 = llvm.load %v3377 : !llvm.ptr -> f32
%v3379 = llvm.intr.fmuladd(%v3368, %v3378, %v3358) : (f32, f32, f32) -> f32
llvm.store %v3379, %v3239 : f32, !llvm.ptr
%v3380 = arith.addi %v3357, %v3354 : index
cf.br ^b224(%v3380 : index)
^b223(%v3381: index):
%v3382 = llvm.load %v3239 : !llvm.ptr -> f32
%v3383 = llvm.load %v3237 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3384 = llvm.getelementptr %v3237[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3385 = llvm.load %v3384 : !llvm.ptr -> !llvm.ptr
%v3386 = arith.index_cast %v3305 : index to i32
%v3387 = arith.muli %v3386, %v3276 : i32
%v3388 = arith.index_cast %v3317 : index to i32
%v3389 = arith.addi %v3387, %v3388 : i32
%v3390 = arith.extsi %v3389 : i32 to i64
%v3391 = llvm.getelementptr %v3385[%v3390] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3382, %v3391 : f32, !llvm.ptr
%v3392 = arith.addi %v3317, %v3312 : index
cf.br ^b216(%v3392 : index)
^b218(%v3393: index):
%v3394 = arith.addi %v3305, %v3300 : index
cf.br ^b213(%v3394 : index)
^b215(%v3395: index):
%v3396 = llvm.load %v3237 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3397 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3398 = llvm.extractvalue %v3396[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3399 = llvm.insertvalue %v3398, %v3397[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3400 = llvm.extractvalue %v3396[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3401 = llvm.insertvalue %v3400, %v3399[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3402 = llvm.extractvalue %v3396[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3403 = llvm.insertvalue %v3402, %v3401[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3404 = llvm.extractvalue %v3396[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3405 = llvm.insertvalue %v3404, %v3403[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3406 = llvm.extractvalue %v3396[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3407 = llvm.insertvalue %v3406, %v3405[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3408 = llvm.extractvalue %v3396[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3409 = llvm.insertvalue %v3408, %v3407[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3409, %v3241 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3410 = llvm.load %v3241 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3410 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul_backward_a(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3411 = llvm.mlir.constant(1 : i64) : i64
%v3412 = llvm.alloca %v3411 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3413 = llvm.mlir.constant(1 : i64) : i64
%v3414 = llvm.alloca %v3413 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3415 = llvm.mlir.constant(1 : i64) : i64
%v3416 = llvm.alloca %v3415 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3417 = llvm.mlir.constant(1 : i64) : i64
%v3418 = llvm.alloca %v3417 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3419 = llvm.mlir.constant(1 : i64) : i64
%v3420 = llvm.alloca %v3419 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3421 = llvm.mlir.constant(1 : i64) : i64
%v3422 = llvm.alloca %v3421 x f32 : (i64) -> !llvm.ptr
%v3423 = llvm.mlir.constant(1 : i64) : i64
%v3424 = llvm.alloca %v3423 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3425 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3426 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3427 = llvm.insertvalue %v3426, %v3425[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3428 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3429 = llvm.insertvalue %v3428, %v3427[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3430 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3431 = llvm.insertvalue %v3430, %v3429[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3432 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3433 = llvm.insertvalue %v3432, %v3431[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3434 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3435 = llvm.insertvalue %v3434, %v3433[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3436 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3437 = llvm.insertvalue %v3436, %v3435[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3437, %v3412 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3438 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3439 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3440 = llvm.insertvalue %v3439, %v3438[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3441 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3442 = llvm.insertvalue %v3441, %v3440[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3443 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3444 = llvm.insertvalue %v3443, %v3442[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3445 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3446 = llvm.insertvalue %v3445, %v3444[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3447 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3448 = llvm.insertvalue %v3447, %v3446[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3449 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3450 = llvm.insertvalue %v3449, %v3448[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3450, %v3414 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3451 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3452 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3453 = llvm.insertvalue %v3452, %v3451[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3454 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3455 = llvm.insertvalue %v3454, %v3453[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3456 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3457 = llvm.insertvalue %v3456, %v3455[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3458 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3459 = llvm.insertvalue %v3458, %v3457[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3460 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3461 = llvm.insertvalue %v3460, %v3459[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3462 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3463 = llvm.insertvalue %v3462, %v3461[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3463, %v3416 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3464 = llvm.load %v3416 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3465 = llvm.getelementptr %v3416[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3466 = llvm.load %v3465 : !llvm.ptr -> i32
%v3467 = llvm.load %v3416 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3468 = llvm.getelementptr %v3416[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3469 = llvm.load %v3468 : !llvm.ptr -> i32
%v3470 = llvm.load %v3412 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3471 = llvm.getelementptr %v3412[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3472 = llvm.load %v3471 : !llvm.ptr -> i32
%v3473 = arith.constant 1 : i32
%v3474 = arith.constant 1 : i32
%v3475 = func.call @tensor_zeros(%v3466, %v3472, %v3473, %v3474) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3476 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3477 = llvm.extractvalue %v3475[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3478 = llvm.insertvalue %v3477, %v3476[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3479 = llvm.extractvalue %v3475[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3480 = llvm.insertvalue %v3479, %v3478[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3481 = llvm.extractvalue %v3475[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3482 = llvm.insertvalue %v3481, %v3480[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3483 = llvm.extractvalue %v3475[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3484 = llvm.insertvalue %v3483, %v3482[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3485 = llvm.extractvalue %v3475[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3486 = llvm.insertvalue %v3485, %v3484[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3487 = llvm.extractvalue %v3475[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3488 = llvm.insertvalue %v3487, %v3486[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3488, %v3418 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3489 = llvm.load %v3418 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3489, %v3420 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3490 = arith.constant 0 : i32
%v3491 = arith.index_cast %v3490 : i32 to index
%v3492 = arith.index_cast %v3466 : i32 to index
%v3493 = arith.constant 1 : index
%v3494 = arith.constant -1 : index
%v3495 = arith.cmpi sle, %v3491, %v3492 : index
%v3496 = arith.select %v3495, %v3493, %v3494 : index
cf.br ^b226(%v3491 : index)
^b226(%v3497: index):
%v3498 = arith.cmpi slt, %v3497, %v3492 : index
%v3499 = arith.cmpi sgt, %v3497, %v3492 : index
%v3500 = arith.select %v3495, %v3498, %v3499 : i1
cf.cond_br %v3500, ^b227(%v3497 : index), ^b228(%v3497 : index)
^b227(%v3501: index):
%v3502 = arith.constant 0 : i32
%v3503 = arith.index_cast %v3502 : i32 to index
%v3504 = arith.index_cast %v3472 : i32 to index
%v3505 = arith.constant 1 : index
%v3506 = arith.constant -1 : index
%v3507 = arith.cmpi sle, %v3503, %v3504 : index
%v3508 = arith.select %v3507, %v3505, %v3506 : index
cf.br ^b229(%v3503 : index)
^b229(%v3509: index):
%v3510 = arith.cmpi slt, %v3509, %v3504 : index
%v3511 = arith.cmpi sgt, %v3509, %v3504 : index
%v3512 = arith.select %v3507, %v3510, %v3511 : i1
cf.cond_br %v3512, ^b230(%v3509 : index), ^b231(%v3509 : index)
^b230(%v3513: index):
%v3514 = arith.constant 0.0 : f64
%v3515 = arith.truncf %v3514 : f64 to f32
llvm.store %v3515, %v3422 : f32, !llvm.ptr
%v3516 = arith.constant 0 : i32
%v3517 = arith.index_cast %v3516 : i32 to index
%v3518 = arith.index_cast %v3469 : i32 to index
%v3519 = arith.constant 1 : index
%v3520 = arith.constant -1 : index
%v3521 = arith.cmpi sle, %v3517, %v3518 : index
%v3522 = arith.select %v3521, %v3519, %v3520 : index
cf.cond_br %v3521, ^b232, ^b233
^b232:
%v3523 = arith.constant 1 : index
cf.br ^b234(%v3517 : index)
^b234(%v3524: index):
%v3525 = arith.cmpi slt, %v3524, %v3518 : index
cf.cond_br %v3525, ^b235(%v3524 : index), ^b236(%v3524 : index)
^b235(%v3526: index):
%v3527 = llvm.load %v3422 : !llvm.ptr -> f32
%v3528 = llvm.load %v3416 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3529 = llvm.getelementptr %v3416[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3530 = llvm.load %v3529 : !llvm.ptr -> !llvm.ptr
%v3531 = arith.index_cast %v3501 : index to i32
%v3532 = arith.muli %v3531, %v3469 : i32
%v3533 = arith.index_cast %v3526 : index to i32
%v3534 = arith.addi %v3532, %v3533 : i32
%v3535 = arith.extsi %v3534 : i32 to i64
%v3536 = llvm.getelementptr %v3530[%v3535] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3537 = llvm.load %v3536 : !llvm.ptr -> f32
%v3538 = llvm.load %v3414 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3539 = llvm.getelementptr %v3414[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3540 = llvm.load %v3539 : !llvm.ptr -> !llvm.ptr
%v3541 = arith.index_cast %v3513 : index to i32
%v3542 = arith.muli %v3541, %v3469 : i32
%v3543 = arith.index_cast %v3526 : index to i32
%v3544 = arith.addi %v3542, %v3543 : i32
%v3545 = arith.extsi %v3544 : i32 to i64
%v3546 = llvm.getelementptr %v3540[%v3545] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3547 = llvm.load %v3546 : !llvm.ptr -> f32
%v3548 = llvm.intr.fmuladd(%v3537, %v3547, %v3527) : (f32, f32, f32) -> f32
llvm.store %v3548, %v3422 : f32, !llvm.ptr
%v3549 = arith.addi %v3526, %v3523 : index
cf.br ^b234(%v3549 : index)
^b233:
%v3550 = arith.constant -1 : index
cf.br ^b237(%v3517 : index)
^b237(%v3551: index):
%v3552 = arith.cmpi sgt, %v3551, %v3518 : index
cf.cond_br %v3552, ^b238(%v3551 : index), ^b236(%v3551 : index)
^b238(%v3553: index):
%v3554 = llvm.load %v3422 : !llvm.ptr -> f32
%v3555 = llvm.load %v3416 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3556 = llvm.getelementptr %v3416[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3557 = llvm.load %v3556 : !llvm.ptr -> !llvm.ptr
%v3558 = arith.index_cast %v3501 : index to i32
%v3559 = arith.muli %v3558, %v3469 : i32
%v3560 = arith.index_cast %v3553 : index to i32
%v3561 = arith.addi %v3559, %v3560 : i32
%v3562 = arith.extsi %v3561 : i32 to i64
%v3563 = llvm.getelementptr %v3557[%v3562] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3564 = llvm.load %v3563 : !llvm.ptr -> f32
%v3565 = llvm.load %v3414 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3566 = llvm.getelementptr %v3414[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3567 = llvm.load %v3566 : !llvm.ptr -> !llvm.ptr
%v3568 = arith.index_cast %v3513 : index to i32
%v3569 = arith.muli %v3568, %v3469 : i32
%v3570 = arith.index_cast %v3553 : index to i32
%v3571 = arith.addi %v3569, %v3570 : i32
%v3572 = arith.extsi %v3571 : i32 to i64
%v3573 = llvm.getelementptr %v3567[%v3572] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3574 = llvm.load %v3573 : !llvm.ptr -> f32
%v3575 = llvm.intr.fmuladd(%v3564, %v3574, %v3554) : (f32, f32, f32) -> f32
llvm.store %v3575, %v3422 : f32, !llvm.ptr
%v3576 = arith.addi %v3553, %v3550 : index
cf.br ^b237(%v3576 : index)
^b236(%v3577: index):
%v3578 = llvm.load %v3422 : !llvm.ptr -> f32
%v3579 = llvm.load %v3420 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3580 = llvm.getelementptr %v3420[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3581 = llvm.load %v3580 : !llvm.ptr -> !llvm.ptr
%v3582 = arith.index_cast %v3501 : index to i32
%v3583 = arith.muli %v3582, %v3472 : i32
%v3584 = arith.index_cast %v3513 : index to i32
%v3585 = arith.addi %v3583, %v3584 : i32
%v3586 = arith.extsi %v3585 : i32 to i64
%v3587 = llvm.getelementptr %v3581[%v3586] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3578, %v3587 : f32, !llvm.ptr
%v3588 = arith.addi %v3513, %v3508 : index
cf.br ^b229(%v3588 : index)
^b231(%v3589: index):
%v3590 = arith.addi %v3501, %v3496 : index
cf.br ^b226(%v3590 : index)
^b228(%v3591: index):
%v3592 = llvm.load %v3420 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3593 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3594 = llvm.extractvalue %v3592[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3595 = llvm.insertvalue %v3594, %v3593[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3596 = llvm.extractvalue %v3592[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3597 = llvm.insertvalue %v3596, %v3595[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3598 = llvm.extractvalue %v3592[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3599 = llvm.insertvalue %v3598, %v3597[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3600 = llvm.extractvalue %v3592[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3601 = llvm.insertvalue %v3600, %v3599[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3602 = llvm.extractvalue %v3592[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3603 = llvm.insertvalue %v3602, %v3601[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3604 = llvm.extractvalue %v3592[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3605 = llvm.insertvalue %v3604, %v3603[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3605, %v3424 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3606 = llvm.load %v3424 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3606 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_matmul_backward_b(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg1: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, %arg2: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3607 = llvm.mlir.constant(1 : i64) : i64
%v3608 = llvm.alloca %v3607 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3609 = llvm.mlir.constant(1 : i64) : i64
%v3610 = llvm.alloca %v3609 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3611 = llvm.mlir.constant(1 : i64) : i64
%v3612 = llvm.alloca %v3611 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3613 = llvm.mlir.constant(1 : i64) : i64
%v3614 = llvm.alloca %v3613 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3615 = llvm.mlir.constant(1 : i64) : i64
%v3616 = llvm.alloca %v3615 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3617 = llvm.mlir.constant(1 : i64) : i64
%v3618 = llvm.alloca %v3617 x f32 : (i64) -> !llvm.ptr
%v3619 = llvm.mlir.constant(1 : i64) : i64
%v3620 = llvm.alloca %v3619 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3621 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3622 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3623 = llvm.insertvalue %v3622, %v3621[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3624 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3625 = llvm.insertvalue %v3624, %v3623[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3626 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3627 = llvm.insertvalue %v3626, %v3625[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3628 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3629 = llvm.insertvalue %v3628, %v3627[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3630 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3631 = llvm.insertvalue %v3630, %v3629[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3632 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3633 = llvm.insertvalue %v3632, %v3631[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3633, %v3608 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3634 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3635 = llvm.extractvalue %arg1[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3636 = llvm.insertvalue %v3635, %v3634[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3637 = llvm.extractvalue %arg1[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3638 = llvm.insertvalue %v3637, %v3636[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3639 = llvm.extractvalue %arg1[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3640 = llvm.insertvalue %v3639, %v3638[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3641 = llvm.extractvalue %arg1[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3642 = llvm.insertvalue %v3641, %v3640[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3643 = llvm.extractvalue %arg1[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3644 = llvm.insertvalue %v3643, %v3642[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3645 = llvm.extractvalue %arg1[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3646 = llvm.insertvalue %v3645, %v3644[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3646, %v3610 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3647 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3648 = llvm.extractvalue %arg2[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3649 = llvm.insertvalue %v3648, %v3647[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3650 = llvm.extractvalue %arg2[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3651 = llvm.insertvalue %v3650, %v3649[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3652 = llvm.extractvalue %arg2[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3653 = llvm.insertvalue %v3652, %v3651[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3654 = llvm.extractvalue %arg2[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3655 = llvm.insertvalue %v3654, %v3653[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3656 = llvm.extractvalue %arg2[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3657 = llvm.insertvalue %v3656, %v3655[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3658 = llvm.extractvalue %arg2[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3659 = llvm.insertvalue %v3658, %v3657[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3659, %v3612 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3660 = llvm.load %v3608 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3661 = llvm.getelementptr %v3608[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3662 = llvm.load %v3661 : !llvm.ptr -> i32
%v3663 = llvm.load %v3608 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3664 = llvm.getelementptr %v3608[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3665 = llvm.load %v3664 : !llvm.ptr -> i32
%v3666 = llvm.load %v3612 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3667 = llvm.getelementptr %v3612[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3668 = llvm.load %v3667 : !llvm.ptr -> i32
%v3669 = arith.constant 1 : i32
%v3670 = arith.constant 1 : i32
%v3671 = func.call @tensor_zeros(%v3665, %v3668, %v3669, %v3670) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3672 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3673 = llvm.extractvalue %v3671[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3674 = llvm.insertvalue %v3673, %v3672[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3675 = llvm.extractvalue %v3671[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3676 = llvm.insertvalue %v3675, %v3674[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3677 = llvm.extractvalue %v3671[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3678 = llvm.insertvalue %v3677, %v3676[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3679 = llvm.extractvalue %v3671[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3680 = llvm.insertvalue %v3679, %v3678[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3681 = llvm.extractvalue %v3671[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3682 = llvm.insertvalue %v3681, %v3680[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3683 = llvm.extractvalue %v3671[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3684 = llvm.insertvalue %v3683, %v3682[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3684, %v3614 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3685 = llvm.load %v3614 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3685, %v3616 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3686 = arith.constant 0 : i32
%v3687 = arith.index_cast %v3686 : i32 to index
%v3688 = arith.index_cast %v3665 : i32 to index
%v3689 = arith.constant 1 : index
%v3690 = arith.constant -1 : index
%v3691 = arith.cmpi sle, %v3687, %v3688 : index
%v3692 = arith.select %v3691, %v3689, %v3690 : index
cf.br ^b239(%v3687 : index)
^b239(%v3693: index):
%v3694 = arith.cmpi slt, %v3693, %v3688 : index
%v3695 = arith.cmpi sgt, %v3693, %v3688 : index
%v3696 = arith.select %v3691, %v3694, %v3695 : i1
cf.cond_br %v3696, ^b240(%v3693 : index), ^b241(%v3693 : index)
^b240(%v3697: index):
%v3698 = arith.constant 0 : i32
%v3699 = arith.index_cast %v3698 : i32 to index
%v3700 = arith.index_cast %v3668 : i32 to index
%v3701 = arith.constant 1 : index
%v3702 = arith.constant -1 : index
%v3703 = arith.cmpi sle, %v3699, %v3700 : index
%v3704 = arith.select %v3703, %v3701, %v3702 : index
cf.br ^b242(%v3699 : index)
^b242(%v3705: index):
%v3706 = arith.cmpi slt, %v3705, %v3700 : index
%v3707 = arith.cmpi sgt, %v3705, %v3700 : index
%v3708 = arith.select %v3703, %v3706, %v3707 : i1
cf.cond_br %v3708, ^b243(%v3705 : index), ^b244(%v3705 : index)
^b243(%v3709: index):
%v3710 = arith.constant 0.0 : f64
%v3711 = arith.truncf %v3710 : f64 to f32
llvm.store %v3711, %v3618 : f32, !llvm.ptr
%v3712 = arith.constant 0 : i32
%v3713 = arith.index_cast %v3712 : i32 to index
%v3714 = arith.index_cast %v3662 : i32 to index
%v3715 = arith.constant 1 : index
%v3716 = arith.constant -1 : index
%v3717 = arith.cmpi sle, %v3713, %v3714 : index
%v3718 = arith.select %v3717, %v3715, %v3716 : index
cf.cond_br %v3717, ^b245, ^b246
^b245:
%v3719 = arith.constant 1 : index
cf.br ^b247(%v3713 : index)
^b247(%v3720: index):
%v3721 = arith.cmpi slt, %v3720, %v3714 : index
cf.cond_br %v3721, ^b248(%v3720 : index), ^b249(%v3720 : index)
^b248(%v3722: index):
%v3723 = llvm.load %v3618 : !llvm.ptr -> f32
%v3724 = llvm.load %v3608 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3725 = llvm.getelementptr %v3608[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3726 = llvm.load %v3725 : !llvm.ptr -> !llvm.ptr
%v3727 = arith.index_cast %v3722 : index to i32
%v3728 = arith.muli %v3727, %v3665 : i32
%v3729 = arith.index_cast %v3697 : index to i32
%v3730 = arith.addi %v3728, %v3729 : i32
%v3731 = arith.extsi %v3730 : i32 to i64
%v3732 = llvm.getelementptr %v3726[%v3731] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3733 = llvm.load %v3732 : !llvm.ptr -> f32
%v3734 = llvm.load %v3612 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3735 = llvm.getelementptr %v3612[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3736 = llvm.load %v3735 : !llvm.ptr -> !llvm.ptr
%v3737 = arith.index_cast %v3722 : index to i32
%v3738 = arith.muli %v3737, %v3668 : i32
%v3739 = arith.index_cast %v3709 : index to i32
%v3740 = arith.addi %v3738, %v3739 : i32
%v3741 = arith.extsi %v3740 : i32 to i64
%v3742 = llvm.getelementptr %v3736[%v3741] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3743 = llvm.load %v3742 : !llvm.ptr -> f32
%v3744 = llvm.intr.fmuladd(%v3733, %v3743, %v3723) : (f32, f32, f32) -> f32
llvm.store %v3744, %v3618 : f32, !llvm.ptr
%v3745 = arith.addi %v3722, %v3719 : index
cf.br ^b247(%v3745 : index)
^b246:
%v3746 = arith.constant -1 : index
cf.br ^b250(%v3713 : index)
^b250(%v3747: index):
%v3748 = arith.cmpi sgt, %v3747, %v3714 : index
cf.cond_br %v3748, ^b251(%v3747 : index), ^b249(%v3747 : index)
^b251(%v3749: index):
%v3750 = llvm.load %v3618 : !llvm.ptr -> f32
%v3751 = llvm.load %v3608 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3752 = llvm.getelementptr %v3608[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3753 = llvm.load %v3752 : !llvm.ptr -> !llvm.ptr
%v3754 = arith.index_cast %v3749 : index to i32
%v3755 = arith.muli %v3754, %v3665 : i32
%v3756 = arith.index_cast %v3697 : index to i32
%v3757 = arith.addi %v3755, %v3756 : i32
%v3758 = arith.extsi %v3757 : i32 to i64
%v3759 = llvm.getelementptr %v3753[%v3758] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3760 = llvm.load %v3759 : !llvm.ptr -> f32
%v3761 = llvm.load %v3612 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3762 = llvm.getelementptr %v3612[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3763 = llvm.load %v3762 : !llvm.ptr -> !llvm.ptr
%v3764 = arith.index_cast %v3749 : index to i32
%v3765 = arith.muli %v3764, %v3668 : i32
%v3766 = arith.index_cast %v3709 : index to i32
%v3767 = arith.addi %v3765, %v3766 : i32
%v3768 = arith.extsi %v3767 : i32 to i64
%v3769 = llvm.getelementptr %v3763[%v3768] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3770 = llvm.load %v3769 : !llvm.ptr -> f32
%v3771 = llvm.intr.fmuladd(%v3760, %v3770, %v3750) : (f32, f32, f32) -> f32
llvm.store %v3771, %v3618 : f32, !llvm.ptr
%v3772 = arith.addi %v3749, %v3746 : index
cf.br ^b250(%v3772 : index)
^b249(%v3773: index):
%v3774 = llvm.load %v3618 : !llvm.ptr -> f32
%v3775 = llvm.load %v3616 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3776 = llvm.getelementptr %v3616[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3777 = llvm.load %v3776 : !llvm.ptr -> !llvm.ptr
%v3778 = arith.index_cast %v3697 : index to i32
%v3779 = arith.muli %v3778, %v3668 : i32
%v3780 = arith.index_cast %v3709 : index to i32
%v3781 = arith.addi %v3779, %v3780 : i32
%v3782 = arith.extsi %v3781 : i32 to i64
%v3783 = llvm.getelementptr %v3777[%v3782] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3774, %v3783 : f32, !llvm.ptr
%v3784 = arith.addi %v3709, %v3704 : index
cf.br ^b242(%v3784 : index)
^b244(%v3785: index):
%v3786 = arith.addi %v3697, %v3692 : index
cf.br ^b239(%v3786 : index)
^b241(%v3787: index):
%v3788 = llvm.load %v3616 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3789 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3790 = llvm.extractvalue %v3788[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3791 = llvm.insertvalue %v3790, %v3789[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3792 = llvm.extractvalue %v3788[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3793 = llvm.insertvalue %v3792, %v3791[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3794 = llvm.extractvalue %v3788[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3795 = llvm.insertvalue %v3794, %v3793[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3796 = llvm.extractvalue %v3788[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3797 = llvm.insertvalue %v3796, %v3795[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3798 = llvm.extractvalue %v3788[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3799 = llvm.insertvalue %v3798, %v3797[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3800 = llvm.extractvalue %v3788[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3801 = llvm.insertvalue %v3800, %v3799[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3801, %v3620 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3802 = llvm.load %v3620 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3802 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_transpose(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v3803 = llvm.mlir.constant(1 : i64) : i64
%v3804 = llvm.alloca %v3803 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3805 = llvm.mlir.constant(1 : i64) : i64
%v3806 = llvm.alloca %v3805 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3807 = llvm.mlir.constant(1 : i64) : i64
%v3808 = llvm.alloca %v3807 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3809 = llvm.mlir.constant(1 : i64) : i64
%v3810 = llvm.alloca %v3809 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3811 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3812 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3813 = llvm.insertvalue %v3812, %v3811[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3814 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3815 = llvm.insertvalue %v3814, %v3813[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3816 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3817 = llvm.insertvalue %v3816, %v3815[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3818 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3819 = llvm.insertvalue %v3818, %v3817[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3820 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3821 = llvm.insertvalue %v3820, %v3819[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3822 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3823 = llvm.insertvalue %v3822, %v3821[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3823, %v3804 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3824 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3825 = llvm.getelementptr %v3804[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3826 = llvm.load %v3825 : !llvm.ptr -> i32
%v3827 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3828 = llvm.getelementptr %v3804[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3829 = llvm.load %v3828 : !llvm.ptr -> i32
%v3830 = arith.constant 1 : i32
%v3831 = arith.constant 1 : i32
%v3832 = func.call @tensor_zeros(%v3826, %v3829, %v3830, %v3831) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3833 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3834 = llvm.extractvalue %v3832[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3835 = llvm.insertvalue %v3834, %v3833[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3836 = llvm.extractvalue %v3832[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3837 = llvm.insertvalue %v3836, %v3835[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3838 = llvm.extractvalue %v3832[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3839 = llvm.insertvalue %v3838, %v3837[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3840 = llvm.extractvalue %v3832[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3841 = llvm.insertvalue %v3840, %v3839[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3842 = llvm.extractvalue %v3832[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3843 = llvm.insertvalue %v3842, %v3841[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3844 = llvm.extractvalue %v3832[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3845 = llvm.insertvalue %v3844, %v3843[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3845, %v3806 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3846 = llvm.load %v3806 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3846, %v3808 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3847 = arith.constant 0 : i32
%v3848 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3849 = llvm.getelementptr %v3804[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3850 = llvm.load %v3849 : !llvm.ptr -> i32
%v3851 = arith.index_cast %v3847 : i32 to index
%v3852 = arith.index_cast %v3850 : i32 to index
%v3853 = arith.constant 1 : index
%v3854 = arith.constant -1 : index
%v3855 = arith.cmpi sle, %v3851, %v3852 : index
%v3856 = arith.select %v3855, %v3853, %v3854 : index
cf.br ^b252(%v3851 : index)
^b252(%v3857: index):
%v3858 = arith.cmpi slt, %v3857, %v3852 : index
%v3859 = arith.cmpi sgt, %v3857, %v3852 : index
%v3860 = arith.select %v3855, %v3858, %v3859 : i1
cf.cond_br %v3860, ^b253(%v3857 : index), ^b254(%v3857 : index)
^b253(%v3861: index):
%v3862 = arith.constant 0 : i32
%v3863 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3864 = llvm.getelementptr %v3804[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3865 = llvm.load %v3864 : !llvm.ptr -> i32
%v3866 = arith.index_cast %v3862 : i32 to index
%v3867 = arith.index_cast %v3865 : i32 to index
%v3868 = arith.constant 1 : index
%v3869 = arith.constant -1 : index
%v3870 = arith.cmpi sle, %v3866, %v3867 : index
%v3871 = arith.select %v3870, %v3868, %v3869 : index
cf.cond_br %v3870, ^b255, ^b256
^b255:
%v3872 = arith.constant 1 : index
cf.br ^b257(%v3866 : index)
^b257(%v3873: index):
%v3874 = arith.cmpi slt, %v3873, %v3867 : index
cf.cond_br %v3874, ^b258(%v3873 : index), ^b259(%v3873 : index)
^b258(%v3875: index):
%v3876 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3877 = llvm.getelementptr %v3804[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3878 = llvm.load %v3877 : !llvm.ptr -> !llvm.ptr
%v3879 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3880 = llvm.getelementptr %v3804[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3881 = llvm.load %v3880 : !llvm.ptr -> i32
%v3882 = arith.index_cast %v3861 : index to i32
%v3883 = arith.muli %v3882, %v3881 : i32
%v3884 = arith.index_cast %v3875 : index to i32
%v3885 = arith.addi %v3883, %v3884 : i32
%v3886 = arith.extsi %v3885 : i32 to i64
%v3887 = llvm.getelementptr %v3878[%v3886] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3888 = llvm.load %v3887 : !llvm.ptr -> f32
%v3889 = llvm.load %v3808 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3890 = llvm.getelementptr %v3808[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3891 = llvm.load %v3890 : !llvm.ptr -> !llvm.ptr
%v3892 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3893 = llvm.getelementptr %v3804[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3894 = llvm.load %v3893 : !llvm.ptr -> i32
%v3895 = arith.index_cast %v3875 : index to i32
%v3896 = arith.muli %v3895, %v3894 : i32
%v3897 = arith.index_cast %v3861 : index to i32
%v3898 = arith.addi %v3896, %v3897 : i32
%v3899 = arith.extsi %v3898 : i32 to i64
%v3900 = llvm.getelementptr %v3891[%v3899] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3888, %v3900 : f32, !llvm.ptr
%v3901 = arith.addi %v3875, %v3872 : index
cf.br ^b257(%v3901 : index)
^b256:
%v3902 = arith.constant -1 : index
cf.br ^b260(%v3866 : index)
^b260(%v3903: index):
%v3904 = arith.cmpi sgt, %v3903, %v3867 : index
cf.cond_br %v3904, ^b261(%v3903 : index), ^b259(%v3903 : index)
^b261(%v3905: index):
%v3906 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3907 = llvm.getelementptr %v3804[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3908 = llvm.load %v3907 : !llvm.ptr -> !llvm.ptr
%v3909 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3910 = llvm.getelementptr %v3804[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3911 = llvm.load %v3910 : !llvm.ptr -> i32
%v3912 = arith.index_cast %v3861 : index to i32
%v3913 = arith.muli %v3912, %v3911 : i32
%v3914 = arith.index_cast %v3905 : index to i32
%v3915 = arith.addi %v3913, %v3914 : i32
%v3916 = arith.extsi %v3915 : i32 to i64
%v3917 = llvm.getelementptr %v3908[%v3916] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3918 = llvm.load %v3917 : !llvm.ptr -> f32
%v3919 = llvm.load %v3808 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3920 = llvm.getelementptr %v3808[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3921 = llvm.load %v3920 : !llvm.ptr -> !llvm.ptr
%v3922 = llvm.load %v3804 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3923 = llvm.getelementptr %v3804[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3924 = llvm.load %v3923 : !llvm.ptr -> i32
%v3925 = arith.index_cast %v3905 : index to i32
%v3926 = arith.muli %v3925, %v3924 : i32
%v3927 = arith.index_cast %v3861 : index to i32
%v3928 = arith.addi %v3926, %v3927 : i32
%v3929 = arith.extsi %v3928 : i32 to i64
%v3930 = llvm.getelementptr %v3921[%v3929] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v3918, %v3930 : f32, !llvm.ptr
%v3931 = arith.addi %v3905, %v3902 : index
cf.br ^b260(%v3931 : index)
^b259(%v3932: index):
%v3933 = arith.addi %v3861, %v3856 : index
cf.br ^b252(%v3933 : index)
^b254(%v3934: index):
%v3935 = llvm.load %v3808 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3936 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3937 = llvm.extractvalue %v3935[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3938 = llvm.insertvalue %v3937, %v3936[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3939 = llvm.extractvalue %v3935[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3940 = llvm.insertvalue %v3939, %v3938[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3941 = llvm.extractvalue %v3935[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3942 = llvm.insertvalue %v3941, %v3940[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3943 = llvm.extractvalue %v3935[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3944 = llvm.insertvalue %v3943, %v3942[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3945 = llvm.extractvalue %v3935[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3946 = llvm.insertvalue %v3945, %v3944[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3947 = llvm.extractvalue %v3935[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3948 = llvm.insertvalue %v3947, %v3946[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3948, %v3810 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3949 = llvm.load %v3810 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v3949 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_sum(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v3950 = llvm.mlir.constant(1 : i64) : i64
%v3951 = llvm.alloca %v3950 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v3952 = llvm.mlir.constant(1 : i64) : i64
%v3953 = llvm.alloca %v3952 x f32 : (i64) -> !llvm.ptr
%v3954 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3955 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3956 = llvm.insertvalue %v3955, %v3954[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3957 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3958 = llvm.insertvalue %v3957, %v3956[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3959 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3960 = llvm.insertvalue %v3959, %v3958[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3961 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3962 = llvm.insertvalue %v3961, %v3960[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3963 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3964 = llvm.insertvalue %v3963, %v3962[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3965 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3966 = llvm.insertvalue %v3965, %v3964[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v3966, %v3951 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v3967 = arith.constant 0.0 : f64
%v3968 = arith.truncf %v3967 : f64 to f32
llvm.store %v3968, %v3953 : f32, !llvm.ptr
%v3969 = arith.constant 0 : i32
%v3970 = llvm.load %v3951 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3971 = llvm.getelementptr %v3951[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3972 = llvm.load %v3971 : !llvm.ptr -> i32
%v3973 = arith.index_cast %v3969 : i32 to index
%v3974 = arith.index_cast %v3972 : i32 to index
%v3975 = arith.constant 1 : index
%v3976 = arith.constant -1 : index
%v3977 = arith.cmpi sle, %v3973, %v3974 : index
%v3978 = arith.select %v3977, %v3975, %v3976 : index
cf.cond_br %v3977, ^b262, ^b263
^b262:
%v3979 = arith.constant 1 : index
cf.br ^b264(%v3973 : index)
^b264(%v3980: index):
%v3981 = arith.cmpi slt, %v3980, %v3974 : index
cf.cond_br %v3981, ^b265(%v3980 : index), ^b266(%v3980 : index)
^b265(%v3982: index):
%v3983 = llvm.load %v3953 : !llvm.ptr -> f32
%v3984 = llvm.load %v3951 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3985 = llvm.getelementptr %v3951[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3986 = llvm.load %v3985 : !llvm.ptr -> !llvm.ptr
%v3987 = arith.index_cast %v3982 : index to i64
%v3988 = llvm.getelementptr %v3986[%v3987] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v3989 = llvm.load %v3988 : !llvm.ptr -> f32
%v3990 = arith.addf %v3983, %v3989 : f32
llvm.store %v3990, %v3953 : f32, !llvm.ptr
%v3991 = arith.addi %v3982, %v3979 : index
cf.br ^b264(%v3991 : index)
^b263:
%v3992 = arith.constant -1 : index
cf.br ^b267(%v3973 : index)
^b267(%v3993: index):
%v3994 = arith.cmpi sgt, %v3993, %v3974 : index
cf.cond_br %v3994, ^b268(%v3993 : index), ^b266(%v3993 : index)
^b268(%v3995: index):
%v3996 = llvm.load %v3953 : !llvm.ptr -> f32
%v3997 = llvm.load %v3951 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3998 = llvm.getelementptr %v3951[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v3999 = llvm.load %v3998 : !llvm.ptr -> !llvm.ptr
%v4000 = arith.index_cast %v3995 : index to i64
%v4001 = llvm.getelementptr %v3999[%v4000] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4002 = llvm.load %v4001 : !llvm.ptr -> f32
%v4003 = arith.addf %v3996, %v4002 : f32
llvm.store %v4003, %v3953 : f32, !llvm.ptr
%v4004 = arith.addi %v3995, %v3992 : index
cf.br ^b267(%v4004 : index)
^b266(%v4005: index):
%v4006 = llvm.load %v3953 : !llvm.ptr -> f32
func.return %v4006 : f32
}
func.func @tensor_mean(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v4007 = llvm.mlir.constant(1 : i64) : i64
%v4008 = llvm.alloca %v4007 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4009 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4010 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4011 = llvm.insertvalue %v4010, %v4009[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4012 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4013 = llvm.insertvalue %v4012, %v4011[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4014 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4015 = llvm.insertvalue %v4014, %v4013[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4016 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4017 = llvm.insertvalue %v4016, %v4015[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4018 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4019 = llvm.insertvalue %v4018, %v4017[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4020 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4021 = llvm.insertvalue %v4020, %v4019[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4021, %v4008 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4022 = llvm.load %v4008 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4023 = func.call @tensor_sum(%v4022) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32
%v4024 = llvm.load %v4008 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4025 = llvm.getelementptr %v4008[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4026 = llvm.load %v4025 : !llvm.ptr -> i32
%v4027 = arith.sitofp %v4026 : i32 to f32
%v4028 = arith.divf %v4023, %v4027 : f32
func.return %v4028 : f32
}
func.func @tensor_max(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v4029 = llvm.mlir.constant(1 : i64) : i64
%v4030 = llvm.alloca %v4029 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4031 = llvm.mlir.constant(1 : i64) : i64
%v4032 = llvm.alloca %v4031 x f32 : (i64) -> !llvm.ptr
%v4033 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4034 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4035 = llvm.insertvalue %v4034, %v4033[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4036 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4037 = llvm.insertvalue %v4036, %v4035[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4038 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4039 = llvm.insertvalue %v4038, %v4037[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4040 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4041 = llvm.insertvalue %v4040, %v4039[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4042 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4043 = llvm.insertvalue %v4042, %v4041[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4044 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4045 = llvm.insertvalue %v4044, %v4043[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4045, %v4030 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4046 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4047 = llvm.getelementptr %v4030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4048 = llvm.load %v4047 : !llvm.ptr -> !llvm.ptr
%v4049 = arith.constant 0 : i32
%v4050 = arith.extsi %v4049 : i32 to i64
%v4051 = llvm.getelementptr %v4048[%v4050] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4052 = llvm.load %v4051 : !llvm.ptr -> f32
llvm.store %v4052, %v4032 : f32, !llvm.ptr
%v4053 = arith.constant 1 : i32
%v4054 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4055 = llvm.getelementptr %v4030[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4056 = llvm.load %v4055 : !llvm.ptr -> i32
%v4057 = arith.index_cast %v4053 : i32 to index
%v4058 = arith.index_cast %v4056 : i32 to index
%v4059 = arith.constant 1 : index
%v4060 = arith.constant -1 : index
%v4061 = arith.cmpi sle, %v4057, %v4058 : index
%v4062 = arith.select %v4061, %v4059, %v4060 : index
cf.cond_br %v4061, ^b269, ^b270
^b269:
%v4063 = arith.constant 1 : index
cf.br ^b271(%v4057 : index)
^b271(%v4064: index):
%v4065 = arith.cmpi slt, %v4064, %v4058 : index
cf.cond_br %v4065, ^b272(%v4064 : index), ^b273(%v4064 : index)
^b272(%v4066: index):
%v4067 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4068 = llvm.getelementptr %v4030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4069 = llvm.load %v4068 : !llvm.ptr -> !llvm.ptr
%v4070 = arith.index_cast %v4066 : index to i64
%v4071 = llvm.getelementptr %v4069[%v4070] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4072 = llvm.load %v4071 : !llvm.ptr -> f32
%v4073 = llvm.load %v4032 : !llvm.ptr -> f32
%v4074 = arith.cmpf ogt, %v4072, %v4073 : f32
cf.cond_br %v4074, ^b274, ^b275
^b274:
%v4075 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4076 = llvm.getelementptr %v4030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4077 = llvm.load %v4076 : !llvm.ptr -> !llvm.ptr
%v4078 = arith.index_cast %v4066 : index to i64
%v4079 = llvm.getelementptr %v4077[%v4078] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4080 = llvm.load %v4079 : !llvm.ptr -> f32
llvm.store %v4080, %v4032 : f32, !llvm.ptr
cf.br ^b276
^b275:
cf.br ^b276
^b276:
%v4081 = arith.addi %v4066, %v4063 : index
cf.br ^b271(%v4081 : index)
^b270:
%v4082 = arith.constant -1 : index
cf.br ^b277(%v4057 : index)
^b277(%v4083: index):
%v4084 = arith.cmpi sgt, %v4083, %v4058 : index
cf.cond_br %v4084, ^b278(%v4083 : index), ^b273(%v4083 : index)
^b278(%v4085: index):
%v4086 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4087 = llvm.getelementptr %v4030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4088 = llvm.load %v4087 : !llvm.ptr -> !llvm.ptr
%v4089 = arith.index_cast %v4085 : index to i64
%v4090 = llvm.getelementptr %v4088[%v4089] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4091 = llvm.load %v4090 : !llvm.ptr -> f32
%v4092 = llvm.load %v4032 : !llvm.ptr -> f32
%v4093 = arith.cmpf ogt, %v4091, %v4092 : f32
cf.cond_br %v4093, ^b279, ^b280
^b279:
%v4094 = llvm.load %v4030 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4095 = llvm.getelementptr %v4030[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4096 = llvm.load %v4095 : !llvm.ptr -> !llvm.ptr
%v4097 = arith.index_cast %v4085 : index to i64
%v4098 = llvm.getelementptr %v4096[%v4097] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4099 = llvm.load %v4098 : !llvm.ptr -> f32
llvm.store %v4099, %v4032 : f32, !llvm.ptr
cf.br ^b281
^b280:
cf.br ^b281
^b281:
%v4100 = arith.addi %v4085, %v4082 : index
cf.br ^b277(%v4100 : index)
^b273(%v4101: index):
%v4102 = llvm.load %v4032 : !llvm.ptr -> f32
func.return %v4102 : f32
}
func.func @tensor_min(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32 {
%v4103 = llvm.mlir.constant(1 : i64) : i64
%v4104 = llvm.alloca %v4103 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4105 = llvm.mlir.constant(1 : i64) : i64
%v4106 = llvm.alloca %v4105 x f32 : (i64) -> !llvm.ptr
%v4107 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4108 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4109 = llvm.insertvalue %v4108, %v4107[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4110 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4111 = llvm.insertvalue %v4110, %v4109[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4112 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4113 = llvm.insertvalue %v4112, %v4111[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4114 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4115 = llvm.insertvalue %v4114, %v4113[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4116 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4117 = llvm.insertvalue %v4116, %v4115[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4118 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4119 = llvm.insertvalue %v4118, %v4117[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4119, %v4104 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4120 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4121 = llvm.getelementptr %v4104[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4122 = llvm.load %v4121 : !llvm.ptr -> !llvm.ptr
%v4123 = arith.constant 0 : i32
%v4124 = arith.extsi %v4123 : i32 to i64
%v4125 = llvm.getelementptr %v4122[%v4124] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4126 = llvm.load %v4125 : !llvm.ptr -> f32
llvm.store %v4126, %v4106 : f32, !llvm.ptr
%v4127 = arith.constant 1 : i32
%v4128 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4129 = llvm.getelementptr %v4104[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4130 = llvm.load %v4129 : !llvm.ptr -> i32
%v4131 = arith.index_cast %v4127 : i32 to index
%v4132 = arith.index_cast %v4130 : i32 to index
%v4133 = arith.constant 1 : index
%v4134 = arith.constant -1 : index
%v4135 = arith.cmpi sle, %v4131, %v4132 : index
%v4136 = arith.select %v4135, %v4133, %v4134 : index
cf.cond_br %v4135, ^b282, ^b283
^b282:
%v4137 = arith.constant 1 : index
cf.br ^b284(%v4131 : index)
^b284(%v4138: index):
%v4139 = arith.cmpi slt, %v4138, %v4132 : index
cf.cond_br %v4139, ^b285(%v4138 : index), ^b286(%v4138 : index)
^b285(%v4140: index):
%v4141 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4142 = llvm.getelementptr %v4104[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4143 = llvm.load %v4142 : !llvm.ptr -> !llvm.ptr
%v4144 = arith.index_cast %v4140 : index to i64
%v4145 = llvm.getelementptr %v4143[%v4144] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4146 = llvm.load %v4145 : !llvm.ptr -> f32
%v4147 = llvm.load %v4106 : !llvm.ptr -> f32
%v4148 = arith.cmpf olt, %v4146, %v4147 : f32
cf.cond_br %v4148, ^b287, ^b288
^b287:
%v4149 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4150 = llvm.getelementptr %v4104[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4151 = llvm.load %v4150 : !llvm.ptr -> !llvm.ptr
%v4152 = arith.index_cast %v4140 : index to i64
%v4153 = llvm.getelementptr %v4151[%v4152] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4154 = llvm.load %v4153 : !llvm.ptr -> f32
llvm.store %v4154, %v4106 : f32, !llvm.ptr
cf.br ^b289
^b288:
cf.br ^b289
^b289:
%v4155 = arith.addi %v4140, %v4137 : index
cf.br ^b284(%v4155 : index)
^b283:
%v4156 = arith.constant -1 : index
cf.br ^b290(%v4131 : index)
^b290(%v4157: index):
%v4158 = arith.cmpi sgt, %v4157, %v4132 : index
cf.cond_br %v4158, ^b291(%v4157 : index), ^b286(%v4157 : index)
^b291(%v4159: index):
%v4160 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4161 = llvm.getelementptr %v4104[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4162 = llvm.load %v4161 : !llvm.ptr -> !llvm.ptr
%v4163 = arith.index_cast %v4159 : index to i64
%v4164 = llvm.getelementptr %v4162[%v4163] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4165 = llvm.load %v4164 : !llvm.ptr -> f32
%v4166 = llvm.load %v4106 : !llvm.ptr -> f32
%v4167 = arith.cmpf olt, %v4165, %v4166 : f32
cf.cond_br %v4167, ^b292, ^b293
^b292:
%v4168 = llvm.load %v4104 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4169 = llvm.getelementptr %v4104[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4170 = llvm.load %v4169 : !llvm.ptr -> !llvm.ptr
%v4171 = arith.index_cast %v4159 : index to i64
%v4172 = llvm.getelementptr %v4170[%v4171] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4173 = llvm.load %v4172 : !llvm.ptr -> f32
llvm.store %v4173, %v4106 : f32, !llvm.ptr
cf.br ^b294
^b293:
cf.br ^b294
^b294:
%v4174 = arith.addi %v4159, %v4156 : index
cf.br ^b290(%v4174 : index)
^b286(%v4175: index):
%v4176 = llvm.load %v4106 : !llvm.ptr -> f32
func.return %v4176 : f32
}
func.func @tensor_argmax(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> i32 {
%v4177 = llvm.mlir.constant(1 : i64) : i64
%v4178 = llvm.alloca %v4177 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4179 = llvm.mlir.constant(1 : i64) : i64
%v4180 = llvm.alloca %v4179 x i32 : (i64) -> !llvm.ptr
%v4181 = llvm.mlir.constant(1 : i64) : i64
%v4182 = llvm.alloca %v4181 x f32 : (i64) -> !llvm.ptr
%v4183 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4184 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4185 = llvm.insertvalue %v4184, %v4183[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4186 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4187 = llvm.insertvalue %v4186, %v4185[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4188 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4189 = llvm.insertvalue %v4188, %v4187[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4190 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4191 = llvm.insertvalue %v4190, %v4189[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4192 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4193 = llvm.insertvalue %v4192, %v4191[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4194 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4195 = llvm.insertvalue %v4194, %v4193[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4195, %v4178 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4196 = arith.constant 0 : i32
llvm.store %v4196, %v4180 : i32, !llvm.ptr
%v4197 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4198 = llvm.getelementptr %v4178[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4199 = llvm.load %v4198 : !llvm.ptr -> !llvm.ptr
%v4200 = arith.constant 0 : i32
%v4201 = arith.extsi %v4200 : i32 to i64
%v4202 = llvm.getelementptr %v4199[%v4201] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4203 = llvm.load %v4202 : !llvm.ptr -> f32
llvm.store %v4203, %v4182 : f32, !llvm.ptr
%v4204 = arith.constant 1 : i32
%v4205 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4206 = llvm.getelementptr %v4178[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4207 = llvm.load %v4206 : !llvm.ptr -> i32
%v4208 = arith.index_cast %v4204 : i32 to index
%v4209 = arith.index_cast %v4207 : i32 to index
%v4210 = arith.constant 1 : index
%v4211 = arith.constant -1 : index
%v4212 = arith.cmpi sle, %v4208, %v4209 : index
%v4213 = arith.select %v4212, %v4210, %v4211 : index
cf.cond_br %v4212, ^b295, ^b296
^b295:
%v4214 = arith.constant 1 : index
cf.br ^b297(%v4208 : index)
^b297(%v4215: index):
%v4216 = arith.cmpi slt, %v4215, %v4209 : index
cf.cond_br %v4216, ^b298(%v4215 : index), ^b299(%v4215 : index)
^b298(%v4217: index):
%v4218 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4219 = llvm.getelementptr %v4178[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4220 = llvm.load %v4219 : !llvm.ptr -> !llvm.ptr
%v4221 = arith.index_cast %v4217 : index to i64
%v4222 = llvm.getelementptr %v4220[%v4221] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4223 = llvm.load %v4222 : !llvm.ptr -> f32
%v4224 = llvm.load %v4182 : !llvm.ptr -> f32
%v4225 = arith.cmpf ogt, %v4223, %v4224 : f32
cf.cond_br %v4225, ^b300, ^b301
^b300:
%v4226 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4227 = llvm.getelementptr %v4178[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4228 = llvm.load %v4227 : !llvm.ptr -> !llvm.ptr
%v4229 = arith.index_cast %v4217 : index to i64
%v4230 = llvm.getelementptr %v4228[%v4229] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4231 = llvm.load %v4230 : !llvm.ptr -> f32
llvm.store %v4231, %v4182 : f32, !llvm.ptr
%v4232 = arith.index_cast %v4217 : index to i32
llvm.store %v4232, %v4180 : i32, !llvm.ptr
cf.br ^b302
^b301:
cf.br ^b302
^b302:
%v4233 = arith.addi %v4217, %v4214 : index
cf.br ^b297(%v4233 : index)
^b296:
%v4234 = arith.constant -1 : index
cf.br ^b303(%v4208 : index)
^b303(%v4235: index):
%v4236 = arith.cmpi sgt, %v4235, %v4209 : index
cf.cond_br %v4236, ^b304(%v4235 : index), ^b299(%v4235 : index)
^b304(%v4237: index):
%v4238 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4239 = llvm.getelementptr %v4178[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4240 = llvm.load %v4239 : !llvm.ptr -> !llvm.ptr
%v4241 = arith.index_cast %v4237 : index to i64
%v4242 = llvm.getelementptr %v4240[%v4241] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4243 = llvm.load %v4242 : !llvm.ptr -> f32
%v4244 = llvm.load %v4182 : !llvm.ptr -> f32
%v4245 = arith.cmpf ogt, %v4243, %v4244 : f32
cf.cond_br %v4245, ^b305, ^b306
^b305:
%v4246 = llvm.load %v4178 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4247 = llvm.getelementptr %v4178[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4248 = llvm.load %v4247 : !llvm.ptr -> !llvm.ptr
%v4249 = arith.index_cast %v4237 : index to i64
%v4250 = llvm.getelementptr %v4248[%v4249] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4251 = llvm.load %v4250 : !llvm.ptr -> f32
llvm.store %v4251, %v4182 : f32, !llvm.ptr
%v4252 = arith.index_cast %v4237 : index to i32
llvm.store %v4252, %v4180 : i32, !llvm.ptr
cf.br ^b307
^b306:
cf.br ^b307
^b307:
%v4253 = arith.addi %v4237, %v4234 : index
cf.br ^b303(%v4253 : index)
^b299(%v4254: index):
%v4255 = llvm.load %v4180 : !llvm.ptr -> i32
func.return %v4255 : i32
}
func.func @tensor_copy(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> {
%v4256 = llvm.mlir.constant(1 : i64) : i64
%v4257 = llvm.alloca %v4256 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4258 = llvm.mlir.constant(1 : i64) : i64
%v4259 = llvm.alloca %v4258 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4260 = llvm.mlir.constant(1 : i64) : i64
%v4261 = llvm.alloca %v4260 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4262 = llvm.mlir.constant(1 : i64) : i64
%v4263 = llvm.alloca %v4262 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4264 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4265 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4266 = llvm.insertvalue %v4265, %v4264[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4267 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4268 = llvm.insertvalue %v4267, %v4266[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4269 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4270 = llvm.insertvalue %v4269, %v4268[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4271 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4272 = llvm.insertvalue %v4271, %v4270[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4273 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4274 = llvm.insertvalue %v4273, %v4272[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4275 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4276 = llvm.insertvalue %v4275, %v4274[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4276, %v4257 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4277 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4278 = llvm.getelementptr %v4257[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4279 = llvm.load %v4278 : !llvm.ptr -> i32
%v4280 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4281 = llvm.getelementptr %v4257[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4282 = llvm.load %v4281 : !llvm.ptr -> i32
%v4283 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4284 = llvm.getelementptr %v4257[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4285 = llvm.load %v4284 : !llvm.ptr -> i32
%v4286 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4287 = llvm.getelementptr %v4257[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4288 = llvm.load %v4287 : !llvm.ptr -> i32
%v4289 = func.call @tensor_zeros(%v4279, %v4282, %v4285, %v4288) : (i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4290 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4291 = llvm.extractvalue %v4289[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4292 = llvm.insertvalue %v4291, %v4290[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4293 = llvm.extractvalue %v4289[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4294 = llvm.insertvalue %v4293, %v4292[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4295 = llvm.extractvalue %v4289[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4296 = llvm.insertvalue %v4295, %v4294[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4297 = llvm.extractvalue %v4289[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4298 = llvm.insertvalue %v4297, %v4296[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4299 = llvm.extractvalue %v4289[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4300 = llvm.insertvalue %v4299, %v4298[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4301 = llvm.extractvalue %v4289[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4302 = llvm.insertvalue %v4301, %v4300[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4302, %v4259 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4303 = llvm.load %v4259 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4303, %v4261 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4304 = arith.constant 0 : i32
%v4305 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4306 = llvm.getelementptr %v4257[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4307 = llvm.load %v4306 : !llvm.ptr -> i32
%v4308 = arith.index_cast %v4304 : i32 to index
%v4309 = arith.index_cast %v4307 : i32 to index
%v4310 = arith.constant 1 : index
%v4311 = arith.constant -1 : index
%v4312 = arith.cmpi sle, %v4308, %v4309 : index
%v4313 = arith.select %v4312, %v4310, %v4311 : index
cf.cond_br %v4312, ^b308, ^b309
^b308:
%v4314 = arith.constant 1 : index
cf.br ^b310(%v4308 : index)
^b310(%v4315: index):
%v4316 = arith.cmpi slt, %v4315, %v4309 : index
cf.cond_br %v4316, ^b311(%v4315 : index), ^b312(%v4315 : index)
^b311(%v4317: index):
%v4318 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4319 = llvm.getelementptr %v4257[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4320 = llvm.load %v4319 : !llvm.ptr -> !llvm.ptr
%v4321 = arith.index_cast %v4317 : index to i64
%v4322 = llvm.getelementptr %v4320[%v4321] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4323 = llvm.load %v4322 : !llvm.ptr -> f32
%v4324 = llvm.load %v4261 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4325 = llvm.getelementptr %v4261[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4326 = llvm.load %v4325 : !llvm.ptr -> !llvm.ptr
%v4327 = arith.index_cast %v4317 : index to i64
%v4328 = llvm.getelementptr %v4326[%v4327] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v4323, %v4328 : f32, !llvm.ptr
%v4329 = arith.addi %v4317, %v4314 : index
cf.br ^b310(%v4329 : index)
^b309:
%v4330 = arith.constant -1 : index
cf.br ^b313(%v4308 : index)
^b313(%v4331: index):
%v4332 = arith.cmpi sgt, %v4331, %v4309 : index
cf.cond_br %v4332, ^b314(%v4331 : index), ^b312(%v4331 : index)
^b314(%v4333: index):
%v4334 = llvm.load %v4257 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4335 = llvm.getelementptr %v4257[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4336 = llvm.load %v4335 : !llvm.ptr -> !llvm.ptr
%v4337 = arith.index_cast %v4333 : index to i64
%v4338 = llvm.getelementptr %v4336[%v4337] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4339 = llvm.load %v4338 : !llvm.ptr -> f32
%v4340 = llvm.load %v4261 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4341 = llvm.getelementptr %v4261[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4342 = llvm.load %v4341 : !llvm.ptr -> !llvm.ptr
%v4343 = arith.index_cast %v4333 : index to i64
%v4344 = llvm.getelementptr %v4342[%v4343] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v4339, %v4344 : f32, !llvm.ptr
%v4345 = arith.addi %v4333, %v4330 : index
cf.br ^b313(%v4345 : index)
^b312(%v4346: index):
%v4347 = llvm.load %v4261 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4348 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4349 = llvm.extractvalue %v4347[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4350 = llvm.insertvalue %v4349, %v4348[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4351 = llvm.extractvalue %v4347[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4352 = llvm.insertvalue %v4351, %v4350[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4353 = llvm.extractvalue %v4347[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4354 = llvm.insertvalue %v4353, %v4352[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4355 = llvm.extractvalue %v4347[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4356 = llvm.insertvalue %v4355, %v4354[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4357 = llvm.extractvalue %v4347[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4358 = llvm.insertvalue %v4357, %v4356[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4359 = llvm.extractvalue %v4347[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4360 = llvm.insertvalue %v4359, %v4358[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4360, %v4263 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4361 = llvm.load %v4263 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.return %v4361 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
}
func.func @tensor_print(%arg0: !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> () {
%v4362 = llvm.mlir.constant(1 : i64) : i64
%v4363 = llvm.alloca %v4362 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4364 = llvm.mlir.constant(1 : i64) : i64
%v4365 = llvm.alloca %v4364 x i32 : (i64) -> !llvm.ptr
%v4366 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4367 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4368 = llvm.insertvalue %v4367, %v4366[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4369 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4370 = llvm.insertvalue %v4369, %v4368[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4371 = llvm.extractvalue %arg0[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4372 = llvm.insertvalue %v4371, %v4370[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4373 = llvm.extractvalue %arg0[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4374 = llvm.insertvalue %v4373, %v4372[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4375 = llvm.extractvalue %arg0[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4376 = llvm.insertvalue %v4375, %v4374[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4377 = llvm.extractvalue %arg0[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4378 = llvm.insertvalue %v4377, %v4376[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4378, %v4363 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4379 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v4380 = llvm.call @printf(%v4379) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4381 = arith.constant 0 : i32
%v4382 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4383 = llvm.getelementptr %v4363[0, 2] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4384 = llvm.load %v4383 : !llvm.ptr -> i32
%v4385 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4386 = llvm.call @printf(%v4385, %v4384) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4387 = arith.constant 0 : i32
%v4388 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4389 = llvm.call @printf(%v4388) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4390 = arith.constant 0 : i32
%v4391 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4392 = llvm.getelementptr %v4363[0, 3] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4393 = llvm.load %v4392 : !llvm.ptr -> i32
%v4394 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4395 = llvm.call @printf(%v4394, %v4393) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4396 = arith.constant 0 : i32
%v4397 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4398 = llvm.call @printf(%v4397) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4399 = arith.constant 0 : i32
%v4400 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4401 = llvm.getelementptr %v4363[0, 4] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4402 = llvm.load %v4401 : !llvm.ptr -> i32
%v4403 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4404 = llvm.call @printf(%v4403, %v4402) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4405 = arith.constant 0 : i32
%v4406 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4407 = llvm.call @printf(%v4406) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4408 = arith.constant 0 : i32
%v4409 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4410 = llvm.getelementptr %v4363[0, 5] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4411 = llvm.load %v4410 : !llvm.ptr -> i32
%v4412 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v4413 = llvm.call @printf(%v4412, %v4411) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v4414 = arith.constant 0 : i32
%v4415 = llvm.mlir.addressof @str_18 : !llvm.ptr
%v4416 = llvm.call @printf(%v4415) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4417 = arith.constant 0 : i32
%v4418 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4419 = llvm.getelementptr %v4363[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4420 = llvm.load %v4419 : !llvm.ptr -> i32
llvm.store %v4420, %v4365 : i32, !llvm.ptr
%v4421 = llvm.load %v4365 : !llvm.ptr -> i32
%v4422 = arith.constant 10 : i32
%v4423 = arith.cmpi sgt, %v4421, %v4422 : i32
cf.cond_br %v4423, ^b315, ^b316
^b315:
%v4424 = arith.constant 10 : i32
llvm.store %v4424, %v4365 : i32, !llvm.ptr
cf.br ^b317
^b316:
cf.br ^b317
^b317:
%v4425 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v4426 = llvm.call @printf(%v4425) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4427 = arith.constant 0 : i32
%v4428 = arith.constant 0 : i32
%v4429 = llvm.load %v4365 : !llvm.ptr -> i32
%v4430 = arith.index_cast %v4428 : i32 to index
%v4431 = arith.index_cast %v4429 : i32 to index
%v4432 = arith.constant 1 : index
%v4433 = arith.constant -1 : index
%v4434 = arith.cmpi sle, %v4430, %v4431 : index
%v4435 = arith.select %v4434, %v4432, %v4433 : index
cf.cond_br %v4434, ^b318, ^b319
^b318:
%v4436 = arith.constant 1 : index
cf.br ^b320(%v4430 : index)
^b320(%v4437: index):
%v4438 = arith.cmpi slt, %v4437, %v4431 : index
cf.cond_br %v4438, ^b321(%v4437 : index), ^b322(%v4437 : index)
^b321(%v4439: index):
%v4440 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4441 = llvm.getelementptr %v4363[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4442 = llvm.load %v4441 : !llvm.ptr -> !llvm.ptr
%v4443 = arith.index_cast %v4439 : index to i64
%v4444 = llvm.getelementptr %v4442[%v4443] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4445 = llvm.load %v4444 : !llvm.ptr -> f32
%v4446 = arith.extf %v4445 : f32 to f64
%v4447 = llvm.mlir.addressof @str_20 : !llvm.ptr
%v4448 = llvm.call @printf(%v4447, %v4446) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4449 = arith.constant 0 : i32
%v4450 = llvm.load %v4365 : !llvm.ptr -> i32
%v4451 = arith.constant 1 : i32
%v4452 = arith.subi %v4450, %v4451 : i32
%v4453 = arith.index_cast %v4439 : index to i32
%v4454 = arith.cmpi slt, %v4453, %v4452 : i32
cf.cond_br %v4454, ^b323, ^b324
^b323:
%v4455 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4456 = llvm.call @printf(%v4455) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4457 = arith.constant 0 : i32
cf.br ^b325
^b324:
cf.br ^b325
^b325:
%v4458 = arith.addi %v4439, %v4436 : index
cf.br ^b320(%v4458 : index)
^b319:
%v4459 = arith.constant -1 : index
cf.br ^b326(%v4430 : index)
^b326(%v4460: index):
%v4461 = arith.cmpi sgt, %v4460, %v4431 : index
cf.cond_br %v4461, ^b327(%v4460 : index), ^b322(%v4460 : index)
^b327(%v4462: index):
%v4463 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4464 = llvm.getelementptr %v4363[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4465 = llvm.load %v4464 : !llvm.ptr -> !llvm.ptr
%v4466 = arith.index_cast %v4462 : index to i64
%v4467 = llvm.getelementptr %v4465[%v4466] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v4468 = llvm.load %v4467 : !llvm.ptr -> f32
%v4469 = arith.extf %v4468 : f32 to f64
%v4470 = llvm.mlir.addressof @str_20 : !llvm.ptr
%v4471 = llvm.call @printf(%v4470, %v4469) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4472 = arith.constant 0 : i32
%v4473 = llvm.load %v4365 : !llvm.ptr -> i32
%v4474 = arith.constant 1 : i32
%v4475 = arith.subi %v4473, %v4474 : i32
%v4476 = arith.index_cast %v4462 : index to i32
%v4477 = arith.cmpi slt, %v4476, %v4475 : i32
cf.cond_br %v4477, ^b328, ^b329
^b328:
%v4478 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v4479 = llvm.call @printf(%v4478) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4480 = arith.constant 0 : i32
cf.br ^b330
^b329:
cf.br ^b330
^b330:
%v4481 = arith.addi %v4462, %v4459 : index
cf.br ^b326(%v4481 : index)
^b322(%v4482: index):
%v4483 = llvm.load %v4363 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4484 = llvm.getelementptr %v4363[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4485 = llvm.load %v4484 : !llvm.ptr -> i32
%v4486 = arith.constant 10 : i32
%v4487 = arith.cmpi sgt, %v4485, %v4486 : i32
cf.cond_br %v4487, ^b331, ^b332
^b331:
%v4488 = llvm.mlir.addressof @str_21 : !llvm.ptr
%v4489 = llvm.call @printf(%v4488) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4490 = arith.constant 0 : i32
cf.br ^b333
^b332:
cf.br ^b333
^b333:
%v4491 = llvm.mlir.addressof @str_22 : !llvm.ptr
%v4492 = llvm.call @printf(%v4491) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4493 = arith.constant 0 : i32
func.return
}
func.func @bench_matmul(%arg0: i32, %arg1: i32, %arg2: i32) -> f32 {
%v4494 = llvm.mlir.constant(1 : i64) : i64
%v4495 = llvm.alloca %v4494 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4496 = llvm.mlir.constant(1 : i64) : i64
%v4497 = llvm.alloca %v4496 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4498 = llvm.mlir.constant(1 : i64) : i64
%v4499 = llvm.alloca %v4498 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4500 = llvm.mlir.constant(1 : i64) : i64
%v4501 = llvm.alloca %v4500 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4502 = llvm.mlir.constant(1 : i64) : i64
%v4503 = llvm.alloca %v4502 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4504 = llvm.mlir.constant(1 : i64) : i64
%v4505 = llvm.alloca %v4504 x !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)> : (i64) -> !llvm.ptr
%v4506 = arith.constant 1 : i32
%v4507 = arith.constant 1 : i32
%v4508 = arith.constant 42 : i32
%v4509 = func.call @tensor_rand(%arg0, %arg1, %v4506, %v4507, %v4508) : (i32, i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4510 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4511 = llvm.extractvalue %v4509[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4512 = llvm.insertvalue %v4511, %v4510[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4513 = llvm.extractvalue %v4509[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4514 = llvm.insertvalue %v4513, %v4512[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4515 = llvm.extractvalue %v4509[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4516 = llvm.insertvalue %v4515, %v4514[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4517 = llvm.extractvalue %v4509[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4518 = llvm.insertvalue %v4517, %v4516[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4519 = llvm.extractvalue %v4509[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4520 = llvm.insertvalue %v4519, %v4518[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4521 = llvm.extractvalue %v4509[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4522 = llvm.insertvalue %v4521, %v4520[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4522, %v4495 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4523 = llvm.load %v4495 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4523, %v4497 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4524 = arith.constant 1 : i32
%v4525 = arith.constant 1 : i32
%v4526 = arith.constant 99 : i32
%v4527 = func.call @tensor_rand(%arg1, %arg2, %v4524, %v4525, %v4526) : (i32, i32, i32, i32, i32) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4528 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4529 = llvm.extractvalue %v4527[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4530 = llvm.insertvalue %v4529, %v4528[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4531 = llvm.extractvalue %v4527[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4532 = llvm.insertvalue %v4531, %v4530[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4533 = llvm.extractvalue %v4527[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4534 = llvm.insertvalue %v4533, %v4532[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4535 = llvm.extractvalue %v4527[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4536 = llvm.insertvalue %v4535, %v4534[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4537 = llvm.extractvalue %v4527[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4538 = llvm.insertvalue %v4537, %v4536[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4539 = llvm.extractvalue %v4527[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4540 = llvm.insertvalue %v4539, %v4538[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4540, %v4499 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4541 = llvm.load %v4499 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4541, %v4501 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4542 = llvm.load %v4497 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4543 = llvm.load %v4501 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4544 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4545 = llvm.extractvalue %v4543[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4546 = llvm.insertvalue %v4545, %v4544[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4547 = llvm.extractvalue %v4543[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4548 = llvm.insertvalue %v4547, %v4546[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4549 = llvm.extractvalue %v4543[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4550 = llvm.insertvalue %v4549, %v4548[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4551 = llvm.extractvalue %v4543[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4552 = llvm.insertvalue %v4551, %v4550[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4553 = llvm.extractvalue %v4543[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4554 = llvm.insertvalue %v4553, %v4552[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4555 = llvm.extractvalue %v4543[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4556 = llvm.insertvalue %v4555, %v4554[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4557 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4558 = llvm.extractvalue %v4542[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4559 = llvm.insertvalue %v4558, %v4557[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4560 = llvm.extractvalue %v4542[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4561 = llvm.insertvalue %v4560, %v4559[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4562 = llvm.extractvalue %v4542[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4563 = llvm.insertvalue %v4562, %v4561[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4564 = llvm.extractvalue %v4542[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4565 = llvm.insertvalue %v4564, %v4563[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4566 = llvm.extractvalue %v4542[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4567 = llvm.insertvalue %v4566, %v4565[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4568 = llvm.extractvalue %v4542[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4569 = llvm.insertvalue %v4568, %v4567[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4570 = func.call @tensor_matmul(%v4569, %v4556) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4571 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4572 = llvm.extractvalue %v4570[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4573 = llvm.insertvalue %v4572, %v4571[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4574 = llvm.extractvalue %v4570[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4575 = llvm.insertvalue %v4574, %v4573[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4576 = llvm.extractvalue %v4570[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4577 = llvm.insertvalue %v4576, %v4575[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4578 = llvm.extractvalue %v4570[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4579 = llvm.insertvalue %v4578, %v4577[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4579, %v4503 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4580 = llvm.load %v4503 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4581 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4582 = llvm.extractvalue %v4569[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4583 = llvm.insertvalue %v4582, %v4581[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4584 = llvm.extractvalue %v4569[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4585 = llvm.insertvalue %v4584, %v4583[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4586 = llvm.extractvalue %v4569[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4587 = llvm.insertvalue %v4586, %v4585[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4588 = llvm.extractvalue %v4569[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4589 = llvm.insertvalue %v4588, %v4587[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4590 = llvm.extractvalue %v4569[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4591 = llvm.insertvalue %v4590, %v4589[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4592 = llvm.extractvalue %v4569[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4593 = llvm.insertvalue %v4592, %v4591[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4593, %v4497 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4594 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4595 = llvm.extractvalue %v4556[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4596 = llvm.insertvalue %v4595, %v4594[0] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4597 = llvm.extractvalue %v4556[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4598 = llvm.insertvalue %v4597, %v4596[1] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4599 = llvm.extractvalue %v4556[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4600 = llvm.insertvalue %v4599, %v4598[2] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4601 = llvm.extractvalue %v4556[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4602 = llvm.insertvalue %v4601, %v4600[3] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4603 = llvm.extractvalue %v4556[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4604 = llvm.insertvalue %v4603, %v4602[4] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4605 = llvm.extractvalue %v4556[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4606 = llvm.insertvalue %v4605, %v4604[5] : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
llvm.store %v4606, %v4501 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
llvm.store %v4580, %v4505 : !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>, !llvm.ptr
%v4607 = llvm.load %v4505 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
%v4608 = func.call @tensor_sum(%v4607) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> f32
%v4609 = llvm.load %v4497 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4609) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
%v4610 = llvm.load %v4501 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4610) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
%v4611 = llvm.load %v4505 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>
func.call @tensor_free(%v4611) : (!llvm.struct<(!llvm.ptr, i32, i32, i32, i32, i32)>) -> ()
func.return %v4608 : f32
}
func.func @main() -> i32 {
%v4612 = llvm.mlir.addressof @str_23 : !llvm.ptr
%v4613 = llvm.call @printf(%v4612) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4614 = arith.constant 0 : i32
%v4615 = llvm.mlir.addressof @str_24 : !llvm.ptr
%v4616 = llvm.call @printf(%v4615) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4617 = arith.constant 0 : i32
%v4618 = arith.constant 64 : i32
%v4619 = arith.constant 64 : i32
%v4620 = arith.constant 64 : i32
%v4621 = func.call @bench_matmul(%v4618, %v4619, %v4620) : (i32, i32, i32) -> f32
%v4622 = arith.constant 128 : i32
%v4623 = arith.constant 128 : i32
%v4624 = arith.constant 128 : i32
%v4625 = func.call @bench_matmul(%v4622, %v4623, %v4624) : (i32, i32, i32) -> f32
%v4626 = llvm.mlir.addressof @str_25 : !llvm.ptr
%v4627 = llvm.call @printf(%v4626) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4628 = arith.constant 0 : i32
%v4629 = arith.extf %v4621 : f32 to f64
%v4630 = llvm.mlir.addressof @str_26 : !llvm.ptr
%v4631 = llvm.call @printf(%v4630, %v4629) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4632 = arith.constant 0 : i32
%v4633 = llvm.mlir.addressof @str_27 : !llvm.ptr
%v4634 = llvm.call @printf(%v4633) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4635 = arith.constant 0 : i32
%v4636 = arith.extf %v4625 : f32 to f64
%v4637 = llvm.mlir.addressof @str_26 : !llvm.ptr
%v4638 = llvm.call @printf(%v4637, %v4636) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v4639 = arith.constant 0 : i32
%v4640 = llvm.mlir.addressof @str_28 : !llvm.ptr
%v4641 = llvm.call @printf(%v4640) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v4642 = arith.constant 0 : i32
%v4643 = arith.constant 0 : i32
func.return %v4643 : i32
}
}
