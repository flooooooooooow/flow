module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
func.func private @free(!llvm.ptr) -> ()
func.func private @malloc(i64) -> !llvm.ptr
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
%name = llvm.mlir.addressof @str_3 : !llvm.ptr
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
%hdr = llvm.mlir.addressof @str_4 : !llvm.ptr
%h = llvm.call @printf(%hdr) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%g_flow_mem_alloc_count = llvm.mlir.addressof @flow_mem_alloc_count : !llvm.ptr
%v_flow_mem_alloc_count = llvm.load %g_flow_mem_alloc_count : !llvm.ptr -> i64
%f_flow_mem_alloc_count = llvm.mlir.addressof @str_5 : !llvm.ptr
%w_flow_mem_alloc_count = llvm.call @printf(%f_flow_mem_alloc_count, %v_flow_mem_alloc_count) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_alloc_bytes = llvm.mlir.addressof @flow_mem_alloc_bytes : !llvm.ptr
%v_flow_mem_alloc_bytes = llvm.load %g_flow_mem_alloc_bytes : !llvm.ptr -> i64
%f_flow_mem_alloc_bytes = llvm.mlir.addressof @str_6 : !llvm.ptr
%w_flow_mem_alloc_bytes = llvm.call @printf(%f_flow_mem_alloc_bytes, %v_flow_mem_alloc_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_peak_live = llvm.mlir.addressof @flow_mem_peak_live : !llvm.ptr
%v_flow_mem_peak_live = llvm.load %g_flow_mem_peak_live : !llvm.ptr -> i64
%f_flow_mem_peak_live = llvm.mlir.addressof @str_7 : !llvm.ptr
%w_flow_mem_peak_live = llvm.call @printf(%f_flow_mem_peak_live, %v_flow_mem_peak_live) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_temp_bytes = llvm.mlir.addressof @flow_mem_temp_bytes : !llvm.ptr
%v_flow_mem_temp_bytes = llvm.load %g_flow_mem_temp_bytes : !llvm.ptr -> i64
%f_flow_mem_temp_bytes = llvm.mlir.addressof @str_8 : !llvm.ptr
%w_flow_mem_temp_bytes = llvm.call @printf(%f_flow_mem_temp_bytes, %v_flow_mem_temp_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_copy_bytes = llvm.mlir.addressof @flow_mem_copy_bytes : !llvm.ptr
%v_flow_mem_copy_bytes = llvm.load %g_flow_mem_copy_bytes : !llvm.ptr -> i64
%f_flow_mem_copy_bytes = llvm.mlir.addressof @str_9 : !llvm.ptr
%w_flow_mem_copy_bytes = llvm.call @printf(%f_flow_mem_copy_bytes, %v_flow_mem_copy_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_stack_bytes = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%v_flow_mem_stack_bytes = llvm.load %g_flow_mem_stack_bytes : !llvm.ptr -> i64
%f_flow_mem_stack_bytes = llvm.mlir.addressof @str_10 : !llvm.ptr
%w_flow_mem_stack_bytes = llvm.call @printf(%f_flow_mem_stack_bytes, %v_flow_mem_stack_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_arena_bytes = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%v_flow_mem_arena_bytes = llvm.load %g_flow_mem_arena_bytes : !llvm.ptr -> i64
%f_flow_mem_arena_bytes = llvm.mlir.addressof @str_11 : !llvm.ptr
%w_flow_mem_arena_bytes = llvm.call @printf(%f_flow_mem_arena_bytes, %v_flow_mem_arena_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%sp = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%sv = llvm.load %sp : !llvm.ptr -> i64
%ap = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%av = llvm.load %ap : !llvm.ptr -> i64
%promo = arith.addi %sv, %av : i64
%pf = llvm.mlir.addressof @str_12 : !llvm.ptr
%ph = llvm.call @printf(%pf, %promo) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_map_overflow = llvm.mlir.addressof @flow_mem_map_overflow : !llvm.ptr
%v_flow_mem_map_overflow = llvm.load %g_flow_mem_map_overflow : !llvm.ptr -> i64
%f_flow_mem_map_overflow = llvm.mlir.addressof @str_13 : !llvm.ptr
%w_flow_mem_map_overflow = llvm.call @printf(%f_flow_mem_map_overflow, %v_flow_mem_map_overflow) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_site_concat = llvm.mlir.addressof @flow_mem_site_concat : !llvm.ptr
%v_flow_mem_site_concat = llvm.load %g_flow_mem_site_concat : !llvm.ptr -> i64
%f_flow_mem_site_concat = llvm.mlir.addressof @str_14 : !llvm.ptr
%w_flow_mem_site_concat = llvm.call @printf(%f_flow_mem_site_concat, %v_flow_mem_site_concat) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
scf.yield
}
func.return
}
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("flow: \00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
llvm.mlir.global internal constant @str_1("\0A\00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_2("span index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<25 x i8>
llvm.mlir.global internal constant @str_3("FLOW_MEM_PROFILE\00") {addr_space = 0 : i32} : !llvm.array<17 x i8>
llvm.mlir.global internal constant @str_4("\0A=== Flow memory profile (#740) ===\0A\00") {addr_space = 0 : i32} : !llvm.array<37 x i8>
llvm.mlir.global internal constant @str_5("allocations: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_6("heap_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_7("peak_live_heap: %lld\0A\00") {addr_space = 0 : i32} : !llvm.array<22 x i8>
llvm.mlir.global internal constant @str_8("temp_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_9("copies: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<14 x i8>
llvm.mlir.global internal constant @str_10("stack_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_11("arena_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_12("promotion_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<23 x i8>
llvm.mlir.global internal constant @str_13("live_map_overflow: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<25 x i8>
llvm.mlir.global internal constant @str_14("site_concat: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_15("slice out of bounds\00") {addr_space = 0 : i32} : !llvm.array<20 x i8>
llvm.mlir.global internal constant @str_16("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_17("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_18("array index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<26 x i8>
llvm.mlir.global internal constant @str_19("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
func.func private @__flow_fault(%arg0: !llvm.ptr) {
%fd = arith.constant 2 : i32
%pre = llvm.mlir.addressof @str_0 : !llvm.ptr
%n6 = arith.constant 6 : i64
%w0 = func.call @write(%fd, %pre, %n6) : (i32, !llvm.ptr, i64) -> i64
%n = func.call @strlen(%arg0) : (!llvm.ptr) -> i64
%w1 = func.call @write(%fd, %arg0, %n) : (i32, !llvm.ptr, i64) -> i64
%nl = llvm.mlir.addressof @str_1 : !llvm.ptr
%n1 = arith.constant 1 : i64
%w2 = func.call @write(%fd, %nl, %n1) : (i32, !llvm.ptr, i64) -> i64
func.call @abort() : () -> ()
func.return
}
// Constant: K
llvm.mlir.global internal constant @K(3 : i32) : i32
// Constant: MASK
llvm.mlir.global internal constant @MASK(16 : i32) : i32
// Constant: NEG
llvm.mlir.global internal constant @NEG(-5 : i64) : i64
// Constant: ZERO_F
// Module static: counter
llvm.mlir.global internal @counter(42 : i32) : i32
func.func @total(%arg0: !llvm.struct<(!llvm.ptr, i64)>) -> f64 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x f64 : (i64) -> !llvm.ptr
%v5 = llvm.mlir.constant(1 : i64) : i64
%v6 = llvm.alloca %v5 x i32 : (i64) -> !llvm.ptr
%v7 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v8 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v9 = llvm.insertvalue %v8, %v7[0] : !llvm.struct<(!llvm.ptr, i64)>
%v10 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v11 = llvm.insertvalue %v10, %v9[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v11, %v2 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v12 = arith.constant 0.0 : f64
llvm.store %v12, %v4 : f64, !llvm.ptr
%v13 = arith.constant 0 : i32
llvm.store %v13, %v6 : i32, !llvm.ptr
cf.br ^b1
^b1:
%v14 = llvm.load %v6 : !llvm.ptr -> i32
%v15 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v16 = llvm.extractvalue %v15[1] : !llvm.struct<(!llvm.ptr, i64)>
%v17 = arith.extsi %v14 : i32 to i64
%v18 = arith.cmpi slt, %v17, %v16 : i64
cf.cond_br %v18, ^b2, ^b3
^b2:
%v19 = llvm.load %v4 : !llvm.ptr -> f64
%v20 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v21 = llvm.load %v6 : !llvm.ptr -> i32
%v22 = llvm.extractvalue %v20[1] : !llvm.struct<(!llvm.ptr, i64)>
%v23 = arith.extsi %v21 : i32 to i64
%v24 = arith.cmpi uge, %v23, %v22 : i64
scf.if %v24 {
%v25 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v25) : (!llvm.ptr) -> ()
}
%v26 = llvm.extractvalue %v20[0] : !llvm.struct<(!llvm.ptr, i64)>
%v27 = arith.extsi %v21 : i32 to i64
%v28 = llvm.getelementptr %v26[%v27] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v29 = llvm.load %v28 : !llvm.ptr -> f64
%v30 = arith.addf %v19, %v29 : f64
llvm.store %v30, %v4 : f64, !llvm.ptr
%v31 = llvm.load %v6 : !llvm.ptr -> i32
%v32 = arith.constant 1 : i32
%v33 = arith.addi %v31, %v32 : i32
llvm.store %v33, %v6 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v34 = llvm.load %v4 : !llvm.ptr -> f64
func.return %v34 : f64
}
func.func @fill(%arg0: !llvm.struct<(!llvm.ptr, i64)>, %arg1: f64) -> () {
%v35 = llvm.mlir.constant(1 : i64) : i64
%v36 = llvm.alloca %v35 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v37 = llvm.mlir.constant(1 : i64) : i64
%v38 = llvm.alloca %v37 x i64 : (i64) -> !llvm.ptr
%v39 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v40 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v41 = llvm.insertvalue %v40, %v39[0] : !llvm.struct<(!llvm.ptr, i64)>
%v42 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v43 = llvm.insertvalue %v42, %v41[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v43, %v36 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v44 = arith.constant 0 : i32
%v45 = arith.extsi %v44 : i32 to i64
llvm.store %v45, %v38 : i64, !llvm.ptr
cf.br ^b4
^b4:
%v46 = llvm.load %v38 : !llvm.ptr -> i64
%v47 = llvm.load %v36 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v48 = llvm.extractvalue %v47[1] : !llvm.struct<(!llvm.ptr, i64)>
%v49 = arith.cmpi slt, %v46, %v48 : i64
cf.cond_br %v49, ^b5, ^b6
^b5:
%v50 = llvm.load %v36 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v51 = llvm.load %v38 : !llvm.ptr -> i64
%v52 = llvm.extractvalue %v50[1] : !llvm.struct<(!llvm.ptr, i64)>
%v53 = arith.cmpi uge, %v51, %v52 : i64
scf.if %v53 {
%v54 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v54) : (!llvm.ptr) -> ()
}
%v55 = llvm.extractvalue %v50[0] : !llvm.struct<(!llvm.ptr, i64)>
%v56 = llvm.getelementptr %v55[%v51] : (!llvm.ptr, i64) -> !llvm.ptr, f64
llvm.store %arg1, %v56 : f64, !llvm.ptr
%v57 = llvm.load %v38 : !llvm.ptr -> i64
%v58 = arith.constant 1 : i32
%v59 = arith.extsi %v58 : i32 to i64
%v60 = arith.addi %v57, %v59 : i64
llvm.store %v60, %v38 : i64, !llvm.ptr
cf.br ^b4
^b6:
func.return
}
func.func @make(%arg0: i32) -> !llvm.struct<(!llvm.ptr, i64)> {
%v61 = llvm.mlir.constant(1 : i64) : i64
%v62 = llvm.alloca %v61 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v63 = arith.extsi %arg0 : i32 to i64
%v64 = arith.constant 8 : i32
%v65 = arith.extsi %v64 : i32 to i64
%v66 = arith.muli %v63, %v65 : i64
%v67 = func.call @flow_mem_malloc(%v66) : (i64) -> !llvm.ptr
%v68 = arith.constant 0 : i32
%v69 = arith.extsi %v68 : i32 to i64
%v70 = arith.extsi %arg0 : i32 to i64
%v71 = llvm.getelementptr %v67[%v69] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v72 = arith.subi %v70, %v69 : i64
%v73 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v74 = llvm.insertvalue %v71, %v73[0] : !llvm.struct<(!llvm.ptr, i64)>
%v75 = llvm.insertvalue %v72, %v74[1] : !llvm.struct<(!llvm.ptr, i64)>
%v76 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v77 = llvm.extractvalue %v75[0] : !llvm.struct<(!llvm.ptr, i64)>
%v78 = llvm.insertvalue %v77, %v76[0] : !llvm.struct<(!llvm.ptr, i64)>
%v79 = llvm.extractvalue %v75[1] : !llvm.struct<(!llvm.ptr, i64)>
%v80 = llvm.insertvalue %v79, %v78[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v80, %v62 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v81 = llvm.load %v62 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
func.return %v81 : !llvm.struct<(!llvm.ptr, i64)>
}
func.func @first4(%arg0: !llvm.struct<(!llvm.ptr, i64)>) -> i32 {
%v82 = llvm.mlir.constant(1 : i64) : i64
%v83 = llvm.alloca %v82 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v84 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v85 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v86 = llvm.insertvalue %v85, %v84[0] : !llvm.struct<(!llvm.ptr, i64)>
%v87 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v88 = llvm.insertvalue %v87, %v86[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v88, %v83 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v89 = llvm.load %v83 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v90 = arith.constant 0 : i32
%v91 = llvm.extractvalue %v89[1] : !llvm.struct<(!llvm.ptr, i64)>
%v92 = arith.extsi %v90 : i32 to i64
%v93 = arith.cmpi uge, %v92, %v91 : i64
scf.if %v93 {
%v94 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v94) : (!llvm.ptr) -> ()
}
%v95 = llvm.extractvalue %v89[0] : !llvm.struct<(!llvm.ptr, i64)>
%v96 = arith.extsi %v90 : i32 to i64
%v97 = llvm.getelementptr %v95[%v96] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v98 = llvm.load %v97 : !llvm.ptr -> i32
%v99 = llvm.load %v83 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v100 = arith.constant 3 : i32
%v101 = llvm.extractvalue %v99[1] : !llvm.struct<(!llvm.ptr, i64)>
%v102 = arith.extsi %v100 : i32 to i64
%v103 = arith.cmpi uge, %v102, %v101 : i64
scf.if %v103 {
%v104 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v104) : (!llvm.ptr) -> ()
}
%v105 = llvm.extractvalue %v99[0] : !llvm.struct<(!llvm.ptr, i64)>
%v106 = arith.extsi %v100 : i32 to i64
%v107 = llvm.getelementptr %v105[%v106] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v108 = llvm.load %v107 : !llvm.ptr -> i32
%v109 = arith.addi %v98, %v108 : i32
func.return %v109 : i32
}
func.func @scale(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32, %arg3: f32) -> () {
// flow: vectorized elementwise f32 loop (VF=4)
%v110 = arith.constant 0 : i32
%v111 = arith.index_cast %v110 : i32 to index
%v112 = arith.index_cast %arg2 : i32 to index
%v113 = arith.constant 1 : index
%v114 = arith.constant 4 : index
%v115 = arith.subi %v112, %v111 : index
%v116 = arith.remsi %v115, %v114 : index
%v117 = arith.subi %v115, %v116 : index
%v118 = arith.addi %v111, %v117 : index
scf.for %v119 = %v111 to %v118 step %v114 {
%v120 = arith.constant 0.0 : f32
%v121 = vector.transfer_read %arg1[%v119], %v120 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v122 = arith.negf %v121 : vector<4xf32>
%v123 = vector.broadcast %arg3 : f32 to vector<4xf32>
%v124 = arith.mulf %v122, %v123 : vector<4xf32>
%v125 = arith.constant 2.0 : f32
%v126 = vector.broadcast %v125 : f32 to vector<4xf32>
%v127 = arith.addf %v124, %v126 : vector<4xf32>
%v128 = arith.constant 0.0 : f32
%v129 = vector.transfer_read %arg0[%v119], %v128 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v130 = arith.constant 4.0 : f32
%v131 = vector.broadcast %v130 : f32 to vector<4xf32>
%v132 = arith.divf %v129, %v131 : vector<4xf32>
%v133 = arith.subf %v127, %v132 : vector<4xf32>
vector.transfer_write %v133, %arg0[%v119] {in_bounds = [true]} : vector<4xf32>, memref<?xf32>
}
scf.for %v134 = %v118 to %v112 step %v113 {
%v135 = memref.load %arg1[%v134] : memref<?xf32>
%v136 = arith.negf %v135 : f32
%v137 = arith.mulf %v136, %arg3 : f32
%v138 = arith.constant 2.0 : f64
%v139 = arith.extf %v137 : f32 to f64
%v140 = arith.addf %v139, %v138 : f64
%v141 = memref.load %arg0[%v134] : memref<?xf32>
%v142 = arith.constant 4.0 : f64
%v143 = arith.extf %v141 : f32 to f64
%v144 = arith.divf %v143, %v142 : f64
%v145 = arith.subf %v140, %v144 : f64
%v146 = arith.truncf %v145 : f64 to f32
memref.store %v146, %arg0[%v134] : memref<?xf32>
}
func.return
}
func.func @dot(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32) -> f32 {
%v147 = llvm.mlir.constant(1 : i64) : i64
%v148 = llvm.alloca %v147 x f32 : (i64) -> !llvm.ptr
%v149 = arith.constant 0.0 : f64
%v150 = arith.truncf %v149 : f64 to f32
llvm.store %v150, %v148 : f32, !llvm.ptr
%v151 = arith.constant 0 : i32
%v152 = arith.index_cast %v151 : i32 to index
%v153 = arith.index_cast %arg2 : i32 to index
%v154 = arith.constant 1 : index
%v155 = arith.constant -1 : index
%v156 = arith.cmpi sle, %v152, %v153 : index
%v157 = arith.select %v156, %v154, %v155 : index
cf.br ^b7(%v152 : index)
^b7(%v158: index):
%v159 = arith.cmpi slt, %v158, %v153 : index
%v160 = arith.cmpi sgt, %v158, %v153 : index
%v161 = arith.select %v156, %v159, %v160 : i1
cf.cond_br %v161, ^b8(%v158 : index), ^b9(%v158 : index)
^b8(%v162: index):
%v163 = llvm.load %v148 : !llvm.ptr -> f32
%v164 = memref.load %arg0[%v162] : memref<?xf32>
%v165 = memref.load %arg1[%v162] : memref<?xf32>
%v166 = llvm.intr.fmuladd(%v164, %v165, %v163) : (f32, f32, f32) -> f32
llvm.store %v166, %v148 : f32, !llvm.ptr
%v167 = arith.addi %v162, %v157 : index
cf.br ^b7(%v167 : index)
^b9(%v168: index):
%v169 = llvm.load %v148 : !llvm.ptr -> f32
func.return %v169 : f32
}
func.func @main() -> i32 {
%v170 = llvm.mlir.constant(1 : i64) : i64
%v171 = llvm.alloca %v170 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v172 = llvm.mlir.constant(1 : i64) : i64
%v173 = llvm.alloca %v172 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v174 = llvm.mlir.constant(1 : i64) : i64
%v175 = llvm.alloca %v174 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v176 = llvm.mlir.constant(1 : i64) : i64
%v177 = llvm.alloca %v176 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v178 = llvm.mlir.constant(1 : i64) : i64
%v179 = llvm.alloca %v178 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v180 = llvm.mlir.constant(1 : i64) : i64
%v181 = llvm.alloca %v180 x !llvm.array<4 x i32> : (i64) -> !llvm.ptr
%v182 = llvm.mlir.constant(1 : i64) : i64
%v183 = llvm.alloca %v182 x !llvm.array<3 x i32> : (i64) -> !llvm.ptr
%v184 = llvm.mlir.constant(1 : i64) : i64
%v185 = llvm.alloca %v184 x i32 : (i64) -> !llvm.ptr
%v186 = arith.constant 4 : i32
%v187 = func.call @make(%v186) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v188 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v189 = llvm.extractvalue %v187[0] : !llvm.struct<(!llvm.ptr, i64)>
%v190 = llvm.insertvalue %v189, %v188[0] : !llvm.struct<(!llvm.ptr, i64)>
%v191 = llvm.extractvalue %v187[1] : !llvm.struct<(!llvm.ptr, i64)>
%v192 = llvm.insertvalue %v191, %v190[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v192, %v171 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v193 = llvm.load %v171 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v193, %v173 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v194 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v195 = arith.constant 2.5 : f64
func.call @fill(%v194, %v195) : (!llvm.struct<(!llvm.ptr, i64)>, f64) -> ()
%v196 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v197 = llvm.extractvalue %v196[0] : !llvm.struct<(!llvm.ptr, i64)>
%v198 = arith.constant 1 : i32
%v199 = arith.constant 3 : i32
%v200 = arith.extsi %v198 : i32 to i64
%v201 = arith.extsi %v199 : i32 to i64
%v202 = llvm.extractvalue %v196[1] : !llvm.struct<(!llvm.ptr, i64)>
%v203 = arith.cmpi ugt, %v201, %v202 : i64
scf.if %v203 {
%v204 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v204) : (!llvm.ptr) -> ()
}
%v205 = arith.cmpi ugt, %v200, %v201 : i64
scf.if %v205 {
%v206 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v206) : (!llvm.ptr) -> ()
}
%v207 = llvm.getelementptr %v197[%v200] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v208 = arith.subi %v201, %v200 : i64
%v209 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v210 = llvm.insertvalue %v207, %v209[0] : !llvm.struct<(!llvm.ptr, i64)>
%v211 = llvm.insertvalue %v208, %v210[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v211, %v175 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v212 = arith.constant 2 : i32
%v213 = func.call @make(%v212) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v214 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v215 = llvm.extractvalue %v213[0] : !llvm.struct<(!llvm.ptr, i64)>
%v216 = llvm.insertvalue %v215, %v214[0] : !llvm.struct<(!llvm.ptr, i64)>
%v217 = llvm.extractvalue %v213[1] : !llvm.struct<(!llvm.ptr, i64)>
%v218 = llvm.insertvalue %v217, %v216[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v218, %v177 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v219 = llvm.load %v177 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v219, %v179 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v220 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v220, %v179 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v221 = llvm.load %v175 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v222 = func.call @total(%v221) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v223 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v224 = llvm.call @printf(%v223, %v222) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v225 = arith.constant 0 : i32
%v226 = llvm.load %v179 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v227 = llvm.extractvalue %v226[1] : !llvm.struct<(!llvm.ptr, i64)>
%v228 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v229 = llvm.call @printf(%v228, %v227) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v230 = arith.constant 0 : i32
%v231 = llvm.load %v173 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v232 = llvm.extractvalue %v231[0] : !llvm.struct<(!llvm.ptr, i64)>
%v233 = arith.constant 0 : i32
%v234 = arith.constant 2 : i32
%v235 = arith.extsi %v233 : i32 to i64
%v236 = arith.extsi %v234 : i32 to i64
%v237 = llvm.extractvalue %v231[1] : !llvm.struct<(!llvm.ptr, i64)>
%v238 = arith.cmpi ugt, %v236, %v237 : i64
scf.if %v238 {
%v239 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v239) : (!llvm.ptr) -> ()
}
%v240 = arith.cmpi ugt, %v235, %v236 : i64
scf.if %v240 {
%v241 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v241) : (!llvm.ptr) -> ()
}
%v242 = llvm.getelementptr %v232[%v235] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v243 = arith.subi %v236, %v235 : i64
%v244 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v245 = llvm.insertvalue %v242, %v244[0] : !llvm.struct<(!llvm.ptr, i64)>
%v246 = llvm.insertvalue %v243, %v245[1] : !llvm.struct<(!llvm.ptr, i64)>
%v247 = func.call @total(%v246) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v248 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v249 = llvm.call @printf(%v248, %v247) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v250 = arith.constant 0 : i32
%v251 = arith.constant 7 : i32
%v252 = arith.constant 0 : index
%v253 = arith.constant 4 : index
%v254 = arith.constant 1 : index
%v255 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v255) : (i64) -> ()
scf.for %v256 = %v252 to %v253 step %v254 {
%v257 = arith.index_cast %v256 : index to i64
%v258 = llvm.getelementptr %v181[0, %v257] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v251, %v258 : i32, !llvm.ptr
}
%v259 = arith.constant 2 : i32
%v260 = arith.constant 4 : i32
%v261 = arith.cmpi uge, %v259, %v260 : i32
scf.if %v261 {
%v262 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v262) : (!llvm.ptr) -> ()
}
%v263 = arith.extsi %v259 : i32 to i64
%v264 = llvm.getelementptr %v181[0, %v263] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v265 = llvm.load %v264 : !llvm.ptr -> i32
%v266 = arith.constant 7 : i32
%v267 = arith.constant 0 : index
%v268 = arith.constant 4 : index
%v269 = arith.constant 1 : index
%v270 = memref.alloca() : memref<4xi32>
scf.for %v271 = %v267 to %v268 step %v269 {
memref.store %v266, %v270[%v271] : memref<4xi32>
}
%v272 = memref.extract_aligned_pointer_as_index %v270 : memref<4xi32> -> index
%v273 = arith.index_cast %v272 : index to i64
%v274 = llvm.inttoptr %v273 : i64 to !llvm.ptr
%v275 = arith.constant 0 : index
%v276 = memref.dim %v270, %v275 : memref<4xi32>
%v277 = arith.index_cast %v276 : index to i64
%v278 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v279 = llvm.insertvalue %v274, %v278[0] : !llvm.struct<(!llvm.ptr, i64)>
%v280 = llvm.insertvalue %v277, %v279[1] : !llvm.struct<(!llvm.ptr, i64)>
%v281 = func.call @first4(%v280) : (!llvm.struct<(!llvm.ptr, i64)>) -> i32
%v282 = arith.addi %v265, %v281 : i32
%v283 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v284 = llvm.call @printf(%v283, %v282) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v285 = arith.constant 0 : i32
%v286 = arith.constant 8 : i32
%v287 = arith.index_cast %v286 : i32 to index
%v288 = memref.alloc(%v287) : memref<?xf32>
%v289 = arith.constant 0.0 : f32
%v290 = arith.constant 0 : index
%v291 = arith.constant 1 : index
scf.for %v292 = %v290 to %v287 step %v291 {
memref.store %v289, %v288[%v292] : memref<?xf32>
}
%v293 = arith.constant 8 : i32
%v294 = arith.index_cast %v293 : i32 to index
%v295 = memref.alloc(%v294) : memref<?xf32>
%v296 = arith.constant 0.0 : f32
%v297 = arith.constant 0 : index
%v298 = arith.constant 1 : index
scf.for %v299 = %v297 to %v294 step %v298 {
memref.store %v296, %v295[%v299] : memref<?xf32>
}
%v300 = arith.constant 0 : i32
%v301 = arith.constant 8 : i32
%v302 = arith.index_cast %v300 : i32 to index
%v303 = arith.index_cast %v301 : i32 to index
%v304 = arith.constant 1 : index
%v305 = arith.constant -1 : index
%v306 = arith.cmpi sle, %v302, %v303 : index
%v307 = arith.select %v306, %v304, %v305 : index
cf.br ^b10(%v302 : index)
^b10(%v308: index):
%v309 = arith.cmpi slt, %v308, %v303 : index
%v310 = arith.cmpi sgt, %v308, %v303 : index
%v311 = arith.select %v306, %v309, %v310 : i1
cf.cond_br %v311, ^b11(%v308 : index), ^b12(%v308 : index)
^b11(%v312: index):
%v313 = arith.constant 1.5 : f64
%v314 = arith.truncf %v313 : f64 to f32
memref.store %v314, %v295[%v312] : memref<?xf32>
%v315 = arith.constant 2.0 : f64
%v316 = arith.truncf %v315 : f64 to f32
memref.store %v316, %v288[%v312] : memref<?xf32>
%v317 = arith.addi %v312, %v307 : index
cf.br ^b10(%v317 : index)
^b12(%v318: index):
%v319 = arith.constant 8 : i32
%v320 = arith.constant 0.5 : f64
%v321 = arith.truncf %v320 : f64 to f32
func.call @scale(%v288, %v295, %v319, %v321) : (memref<?xf32>, memref<?xf32>, i32, f32) -> ()
%v322 = arith.constant 3 : i32
%v323 = arith.index_cast %v322 : i32 to index
%v324 = memref.load %v288[%v323] : memref<?xf32>
%v325 = arith.extf %v324 : f32 to f64
%v326 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v327 = llvm.call @printf(%v326, %v325) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v328 = arith.constant 0 : i32
%v329 = arith.constant 1.0 : f64
%v330 = arith.constant 2.0 : f64
%v331 = arith.constant 3.0 : f64
%v332 = arith.truncf %v329 : f64 to f32
%v333 = arith.truncf %v330 : f64 to f32
%v334 = arith.truncf %v331 : f64 to f32
%v335 = memref.alloca() : memref<3xf32>
%v336 = arith.constant 0 : index
memref.store %v332, %v335[%v336] : memref<3xf32>
%v337 = arith.constant 1 : index
memref.store %v333, %v335[%v337] : memref<3xf32>
%v338 = arith.constant 2 : index
memref.store %v334, %v335[%v338] : memref<3xf32>
%v339 = arith.constant 4.0 : f64
%v340 = arith.constant 5.0 : f64
%v341 = arith.constant 6.0 : f64
%v342 = arith.truncf %v339 : f64 to f32
%v343 = arith.truncf %v340 : f64 to f32
%v344 = arith.truncf %v341 : f64 to f32
%v345 = memref.alloca() : memref<3xf32>
%v346 = arith.constant 0 : index
memref.store %v342, %v345[%v346] : memref<3xf32>
%v347 = arith.constant 1 : index
memref.store %v343, %v345[%v347] : memref<3xf32>
%v348 = arith.constant 2 : index
memref.store %v344, %v345[%v348] : memref<3xf32>
%v349 = arith.constant 3 : i32
%v350 = memref.cast %v335 : memref<3xf32> to memref<?xf32>
%v351 = memref.cast %v345 : memref<3xf32> to memref<?xf32>
%v352 = func.call @dot(%v350, %v351, %v349) : (memref<?xf32>, memref<?xf32>, i32) -> f32
%v353 = arith.extf %v352 : f32 to f64
%v354 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v355 = llvm.call @printf(%v354, %v353) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v356 = arith.constant 0 : i32
%v357 = arith.constant 1 : i32
%v358 = arith.constant 2 : i32
%v359 = arith.constant 3 : i32
%v360 = arith.constant 12 : i64
func.call @flow_mem_note_stack(%v360) : (i64) -> ()
%v361 = llvm.mlir.zero : !llvm.array<3 x i32>
llvm.store %v361, %v183 : !llvm.array<3 x i32>, !llvm.ptr
%v362 = llvm.mlir.constant(0 : i64) : i64
%v363 = llvm.getelementptr %v183[0, %v362] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v357, %v363 : i32, !llvm.ptr
%v364 = llvm.mlir.constant(1 : i64) : i64
%v365 = llvm.getelementptr %v183[0, %v364] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v358, %v365 : i32, !llvm.ptr
%v366 = llvm.mlir.constant(2 : i64) : i64
%v367 = llvm.getelementptr %v183[0, %v366] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v359, %v367 : i32, !llvm.ptr
%v368 = arith.constant 0 : i32
llvm.store %v368, %v185 : i32, !llvm.ptr
%v369 = arith.constant 0 : i32
%v370 = arith.constant 3 : i32
%v371 = arith.cmpi uge, %v369, %v370 : i32
scf.if %v371 {
%v372 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v372) : (!llvm.ptr) -> ()
}
%v373 = arith.extsi %v369 : i32 to i64
%v374 = llvm.getelementptr %v183[0, %v373] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v375 = llvm.load %v374 : !llvm.ptr -> i32
%v376 = arith.constant 1 : i32
%v377 = arith.cmpi eq, %v375, %v376 : i32
%v378 = arith.constant 1 : i32
%v379 = arith.constant 3 : i32
%v380 = arith.cmpi uge, %v378, %v379 : i32
scf.if %v380 {
%v381 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v381) : (!llvm.ptr) -> ()
}
%v382 = arith.extsi %v378 : i32 to i64
%v383 = llvm.getelementptr %v183[0, %v382] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v384 = llvm.load %v383 : !llvm.ptr -> i32
%v385 = arith.constant 2 : i32
%v386 = arith.constant 3 : i32
%v387 = arith.cmpi uge, %v385, %v386 : i32
scf.if %v387 {
%v388 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v388) : (!llvm.ptr) -> ()
}
%v389 = arith.extsi %v385 : i32 to i64
%v390 = llvm.getelementptr %v183[0, %v389] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v391 = llvm.load %v390 : !llvm.ptr -> i32
cf.cond_br %v377, ^b13, ^b14
^b13:
%v392 = arith.addi %v384, %v391 : i32
llvm.store %v392, %v185 : i32, !llvm.ptr
cf.br ^b15
^b14:
%v393 = arith.constant 99 : i32
llvm.store %v393, %v185 : i32, !llvm.ptr
cf.br ^b15
^b15:
%v394 = llvm.load %v185 : !llvm.ptr -> i32
%v395 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v396 = llvm.call @printf(%v395, %v394) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v397 = arith.constant 0 : i32
%v398 = llvm.mlir.addressof @K : !llvm.ptr
%v399 = llvm.load %v398 : !llvm.ptr -> i32
%v400 = llvm.mlir.addressof @MASK : !llvm.ptr
%v401 = llvm.load %v400 : !llvm.ptr -> i32
%v402 = arith.addi %v399, %v401 : i32
%v403 = llvm.mlir.addressof @counter : !llvm.ptr
%v404 = llvm.load %v403 : !llvm.ptr -> i32
%v405 = arith.addi %v402, %v404 : i32
%v406 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v407 = llvm.call @printf(%v406, %v405) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v408 = arith.constant 0 : i32
%v409 = llvm.mlir.addressof @NEG : !llvm.ptr
%v410 = llvm.load %v409 : !llvm.ptr -> i64
%v411 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v412 = llvm.call @printf(%v411, %v410) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v413 = arith.constant 0 : i32
%v414 = arith.constant 1.5 : f64
%v415 = arith.constant 2.0 : f64
%v416 = arith.mulf %v414, %v415 : f64
%v417 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v418 = llvm.call @printf(%v417, %v416) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v419 = arith.constant 0 : i32
%v420 = arith.constant 0 : i32
func.return %v420 : i32
}
}
