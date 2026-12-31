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
cf.cond_br %v156, ^b7, ^b8
^b7:
%v158 = arith.constant 1 : index
cf.br ^b9(%v152 : index)
^b9(%v159: index):
%v160 = arith.cmpi slt, %v159, %v153 : index
cf.cond_br %v160, ^b10(%v159 : index), ^b11(%v159 : index)
^b10(%v161: index):
%v162 = llvm.load %v148 : !llvm.ptr -> f32
%v163 = memref.load %arg0[%v161] : memref<?xf32>
%v164 = memref.load %arg1[%v161] : memref<?xf32>
%v165 = llvm.intr.fmuladd(%v163, %v164, %v162) : (f32, f32, f32) -> f32
llvm.store %v165, %v148 : f32, !llvm.ptr
%v166 = arith.addi %v161, %v158 : index
cf.br ^b9(%v166 : index)
^b8:
%v167 = arith.constant -1 : index
cf.br ^b12(%v152 : index)
^b12(%v168: index):
%v169 = arith.cmpi sgt, %v168, %v153 : index
cf.cond_br %v169, ^b13(%v168 : index), ^b11(%v168 : index)
^b13(%v170: index):
%v171 = llvm.load %v148 : !llvm.ptr -> f32
%v172 = memref.load %arg0[%v170] : memref<?xf32>
%v173 = memref.load %arg1[%v170] : memref<?xf32>
%v174 = llvm.intr.fmuladd(%v172, %v173, %v171) : (f32, f32, f32) -> f32
llvm.store %v174, %v148 : f32, !llvm.ptr
%v175 = arith.addi %v170, %v167 : index
cf.br ^b12(%v175 : index)
^b11(%v176: index):
%v177 = llvm.load %v148 : !llvm.ptr -> f32
func.return %v177 : f32
}
func.func @main() -> i32 {
%v178 = llvm.mlir.constant(1 : i64) : i64
%v179 = llvm.alloca %v178 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v180 = llvm.mlir.constant(1 : i64) : i64
%v181 = llvm.alloca %v180 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v182 = llvm.mlir.constant(1 : i64) : i64
%v183 = llvm.alloca %v182 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v184 = llvm.mlir.constant(1 : i64) : i64
%v185 = llvm.alloca %v184 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v186 = llvm.mlir.constant(1 : i64) : i64
%v187 = llvm.alloca %v186 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v188 = llvm.mlir.constant(1 : i64) : i64
%v189 = llvm.alloca %v188 x !llvm.array<4 x i32> : (i64) -> !llvm.ptr
%v190 = llvm.mlir.constant(1 : i64) : i64
%v191 = llvm.alloca %v190 x !llvm.array<3 x i32> : (i64) -> !llvm.ptr
%v192 = llvm.mlir.constant(1 : i64) : i64
%v193 = llvm.alloca %v192 x i32 : (i64) -> !llvm.ptr
%v194 = arith.constant 4 : i32
%v195 = func.call @make(%v194) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v196 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v197 = llvm.extractvalue %v195[0] : !llvm.struct<(!llvm.ptr, i64)>
%v198 = llvm.insertvalue %v197, %v196[0] : !llvm.struct<(!llvm.ptr, i64)>
%v199 = llvm.extractvalue %v195[1] : !llvm.struct<(!llvm.ptr, i64)>
%v200 = llvm.insertvalue %v199, %v198[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v200, %v179 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v201 = llvm.load %v179 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v201, %v181 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v202 = llvm.load %v181 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v203 = arith.constant 2.5 : f64
func.call @fill(%v202, %v203) : (!llvm.struct<(!llvm.ptr, i64)>, f64) -> ()
%v204 = llvm.load %v181 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v205 = llvm.extractvalue %v204[0] : !llvm.struct<(!llvm.ptr, i64)>
%v206 = arith.constant 1 : i32
%v207 = arith.constant 3 : i32
%v208 = arith.extsi %v206 : i32 to i64
%v209 = arith.extsi %v207 : i32 to i64
%v210 = llvm.extractvalue %v204[1] : !llvm.struct<(!llvm.ptr, i64)>
%v211 = arith.cmpi ugt, %v209, %v210 : i64
scf.if %v211 {
%v212 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v212) : (!llvm.ptr) -> ()
}
%v213 = arith.cmpi ugt, %v208, %v209 : i64
scf.if %v213 {
%v214 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v214) : (!llvm.ptr) -> ()
}
%v215 = llvm.getelementptr %v205[%v208] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v216 = arith.subi %v209, %v208 : i64
%v217 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v218 = llvm.insertvalue %v215, %v217[0] : !llvm.struct<(!llvm.ptr, i64)>
%v219 = llvm.insertvalue %v216, %v218[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v219, %v183 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v220 = arith.constant 2 : i32
%v221 = func.call @make(%v220) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v222 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v223 = llvm.extractvalue %v221[0] : !llvm.struct<(!llvm.ptr, i64)>
%v224 = llvm.insertvalue %v223, %v222[0] : !llvm.struct<(!llvm.ptr, i64)>
%v225 = llvm.extractvalue %v221[1] : !llvm.struct<(!llvm.ptr, i64)>
%v226 = llvm.insertvalue %v225, %v224[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v226, %v185 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v227 = llvm.load %v185 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v227, %v187 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v228 = llvm.load %v181 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v228, %v187 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v229 = llvm.load %v183 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v230 = func.call @total(%v229) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v231 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v232 = llvm.call @printf(%v231, %v230) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v233 = arith.constant 0 : i32
%v234 = llvm.load %v187 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v235 = llvm.extractvalue %v234[1] : !llvm.struct<(!llvm.ptr, i64)>
%v236 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v237 = llvm.call @printf(%v236, %v235) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v238 = arith.constant 0 : i32
%v239 = llvm.load %v181 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v240 = llvm.extractvalue %v239[0] : !llvm.struct<(!llvm.ptr, i64)>
%v241 = arith.constant 0 : i32
%v242 = arith.constant 2 : i32
%v243 = arith.extsi %v241 : i32 to i64
%v244 = arith.extsi %v242 : i32 to i64
%v245 = llvm.extractvalue %v239[1] : !llvm.struct<(!llvm.ptr, i64)>
%v246 = arith.cmpi ugt, %v244, %v245 : i64
scf.if %v246 {
%v247 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v247) : (!llvm.ptr) -> ()
}
%v248 = arith.cmpi ugt, %v243, %v244 : i64
scf.if %v248 {
%v249 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v249) : (!llvm.ptr) -> ()
}
%v250 = llvm.getelementptr %v240[%v243] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v251 = arith.subi %v244, %v243 : i64
%v252 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v253 = llvm.insertvalue %v250, %v252[0] : !llvm.struct<(!llvm.ptr, i64)>
%v254 = llvm.insertvalue %v251, %v253[1] : !llvm.struct<(!llvm.ptr, i64)>
%v255 = func.call @total(%v254) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v256 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v257 = llvm.call @printf(%v256, %v255) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v258 = arith.constant 0 : i32
%v259 = arith.constant 7 : i32
%v260 = arith.constant 0 : index
%v261 = arith.constant 4 : index
%v262 = arith.constant 1 : index
%v263 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v263) : (i64) -> ()
scf.for %v264 = %v260 to %v261 step %v262 {
%v265 = arith.index_cast %v264 : index to i64
%v266 = llvm.getelementptr %v189[0, %v265] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v259, %v266 : i32, !llvm.ptr
}
%v267 = arith.constant 2 : i32
%v268 = arith.constant 4 : i32
%v269 = arith.cmpi uge, %v267, %v268 : i32
scf.if %v269 {
%v270 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v270) : (!llvm.ptr) -> ()
}
%v271 = arith.extsi %v267 : i32 to i64
%v272 = llvm.getelementptr %v189[0, %v271] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v273 = llvm.load %v272 : !llvm.ptr -> i32
%v274 = arith.constant 7 : i32
%v275 = arith.constant 0 : index
%v276 = arith.constant 4 : index
%v277 = arith.constant 1 : index
%v278 = memref.alloca() : memref<4xi32>
scf.for %v279 = %v275 to %v276 step %v277 {
memref.store %v274, %v278[%v279] : memref<4xi32>
}
%v280 = memref.extract_aligned_pointer_as_index %v278 : memref<4xi32> -> index
%v281 = arith.index_cast %v280 : index to i64
%v282 = llvm.inttoptr %v281 : i64 to !llvm.ptr
%v283 = arith.constant 0 : index
%v284 = memref.dim %v278, %v283 : memref<4xi32>
%v285 = arith.index_cast %v284 : index to i64
%v286 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v287 = llvm.insertvalue %v282, %v286[0] : !llvm.struct<(!llvm.ptr, i64)>
%v288 = llvm.insertvalue %v285, %v287[1] : !llvm.struct<(!llvm.ptr, i64)>
%v289 = func.call @first4(%v288) : (!llvm.struct<(!llvm.ptr, i64)>) -> i32
%v290 = arith.addi %v273, %v289 : i32
%v291 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v292 = llvm.call @printf(%v291, %v290) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v293 = arith.constant 0 : i32
%v294 = arith.constant 8 : i32
%v295 = arith.index_cast %v294 : i32 to index
%v296 = memref.alloc(%v295) : memref<?xf32>
%v297 = arith.constant 0.0 : f32
%v298 = arith.constant 0 : index
%v299 = arith.constant 1 : index
scf.for %v300 = %v298 to %v295 step %v299 {
memref.store %v297, %v296[%v300] : memref<?xf32>
}
%v301 = arith.constant 8 : i32
%v302 = arith.index_cast %v301 : i32 to index
%v303 = memref.alloc(%v302) : memref<?xf32>
%v304 = arith.constant 0.0 : f32
%v305 = arith.constant 0 : index
%v306 = arith.constant 1 : index
scf.for %v307 = %v305 to %v302 step %v306 {
memref.store %v304, %v303[%v307] : memref<?xf32>
}
%v308 = arith.constant 0 : i32
%v309 = arith.constant 8 : i32
%v310 = arith.index_cast %v308 : i32 to index
%v311 = arith.index_cast %v309 : i32 to index
%v312 = arith.constant 1 : index
cf.br ^b14(%v310 : index)
^b14(%v313: index):
%v314 = arith.cmpi slt, %v313, %v311 : index
cf.cond_br %v314, ^b15(%v313 : index), ^b16(%v313 : index)
^b15(%v315: index):
%v316 = arith.constant 1.5 : f64
%v317 = arith.truncf %v316 : f64 to f32
memref.store %v317, %v303[%v315] : memref<?xf32>
%v318 = arith.constant 2.0 : f64
%v319 = arith.truncf %v318 : f64 to f32
memref.store %v319, %v296[%v315] : memref<?xf32>
%v320 = arith.addi %v315, %v312 : index
cf.br ^b14(%v320 : index)
^b16(%v321: index):
%v322 = arith.constant 8 : i32
%v323 = arith.constant 0.5 : f64
%v324 = arith.truncf %v323 : f64 to f32
func.call @scale(%v296, %v303, %v322, %v324) : (memref<?xf32>, memref<?xf32>, i32, f32) -> ()
%v325 = arith.constant 3 : i32
%v326 = arith.index_cast %v325 : i32 to index
%v327 = memref.load %v296[%v326] : memref<?xf32>
%v328 = arith.extf %v327 : f32 to f64
%v329 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v330 = llvm.call @printf(%v329, %v328) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v331 = arith.constant 0 : i32
%v332 = arith.constant 1.0 : f64
%v333 = arith.constant 2.0 : f64
%v334 = arith.constant 3.0 : f64
%v335 = arith.truncf %v332 : f64 to f32
%v336 = arith.truncf %v333 : f64 to f32
%v337 = arith.truncf %v334 : f64 to f32
%v338 = memref.alloca() : memref<3xf32>
%v339 = arith.constant 0 : index
memref.store %v335, %v338[%v339] : memref<3xf32>
%v340 = arith.constant 1 : index
memref.store %v336, %v338[%v340] : memref<3xf32>
%v341 = arith.constant 2 : index
memref.store %v337, %v338[%v341] : memref<3xf32>
%v342 = arith.constant 4.0 : f64
%v343 = arith.constant 5.0 : f64
%v344 = arith.constant 6.0 : f64
%v345 = arith.truncf %v342 : f64 to f32
%v346 = arith.truncf %v343 : f64 to f32
%v347 = arith.truncf %v344 : f64 to f32
%v348 = memref.alloca() : memref<3xf32>
%v349 = arith.constant 0 : index
memref.store %v345, %v348[%v349] : memref<3xf32>
%v350 = arith.constant 1 : index
memref.store %v346, %v348[%v350] : memref<3xf32>
%v351 = arith.constant 2 : index
memref.store %v347, %v348[%v351] : memref<3xf32>
%v352 = arith.constant 3 : i32
%v353 = memref.cast %v338 : memref<3xf32> to memref<?xf32>
%v354 = memref.cast %v348 : memref<3xf32> to memref<?xf32>
%v355 = func.call @dot(%v353, %v354, %v352) : (memref<?xf32>, memref<?xf32>, i32) -> f32
%v356 = arith.extf %v355 : f32 to f64
%v357 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v358 = llvm.call @printf(%v357, %v356) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v359 = arith.constant 0 : i32
%v360 = arith.constant 1 : i32
%v361 = arith.constant 2 : i32
%v362 = arith.constant 3 : i32
%v363 = arith.constant 12 : i64
func.call @flow_mem_note_stack(%v363) : (i64) -> ()
%v364 = llvm.mlir.zero : !llvm.array<3 x i32>
llvm.store %v364, %v191 : !llvm.array<3 x i32>, !llvm.ptr
%v365 = llvm.mlir.constant(0 : i64) : i64
%v366 = llvm.getelementptr %v191[0, %v365] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v360, %v366 : i32, !llvm.ptr
%v367 = llvm.mlir.constant(1 : i64) : i64
%v368 = llvm.getelementptr %v191[0, %v367] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v361, %v368 : i32, !llvm.ptr
%v369 = llvm.mlir.constant(2 : i64) : i64
%v370 = llvm.getelementptr %v191[0, %v369] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v362, %v370 : i32, !llvm.ptr
%v371 = arith.constant 0 : i32
llvm.store %v371, %v193 : i32, !llvm.ptr
%v372 = arith.constant 0 : i32
%v373 = arith.constant 3 : i32
%v374 = arith.cmpi uge, %v372, %v373 : i32
scf.if %v374 {
%v375 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v375) : (!llvm.ptr) -> ()
}
%v376 = arith.extsi %v372 : i32 to i64
%v377 = llvm.getelementptr %v191[0, %v376] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v378 = llvm.load %v377 : !llvm.ptr -> i32
%v379 = arith.constant 1 : i32
%v380 = arith.cmpi eq, %v378, %v379 : i32
%v381 = arith.constant 1 : i32
%v382 = arith.constant 3 : i32
%v383 = arith.cmpi uge, %v381, %v382 : i32
scf.if %v383 {
%v384 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v384) : (!llvm.ptr) -> ()
}
%v385 = arith.extsi %v381 : i32 to i64
%v386 = llvm.getelementptr %v191[0, %v385] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v387 = llvm.load %v386 : !llvm.ptr -> i32
%v388 = arith.constant 2 : i32
%v389 = arith.constant 3 : i32
%v390 = arith.cmpi uge, %v388, %v389 : i32
scf.if %v390 {
%v391 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v391) : (!llvm.ptr) -> ()
}
%v392 = arith.extsi %v388 : i32 to i64
%v393 = llvm.getelementptr %v191[0, %v392] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v394 = llvm.load %v393 : !llvm.ptr -> i32
cf.cond_br %v380, ^b17, ^b18
^b17:
%v395 = arith.addi %v387, %v394 : i32
llvm.store %v395, %v193 : i32, !llvm.ptr
cf.br ^b19
^b18:
%v396 = arith.constant 99 : i32
llvm.store %v396, %v193 : i32, !llvm.ptr
cf.br ^b19
^b19:
%v397 = llvm.load %v193 : !llvm.ptr -> i32
%v398 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v399 = llvm.call @printf(%v398, %v397) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v400 = arith.constant 0 : i32
%v401 = llvm.mlir.addressof @K : !llvm.ptr
%v402 = llvm.load %v401 : !llvm.ptr -> i32
%v403 = llvm.mlir.addressof @MASK : !llvm.ptr
%v404 = llvm.load %v403 : !llvm.ptr -> i32
%v405 = arith.addi %v402, %v404 : i32
%v406 = llvm.mlir.addressof @counter : !llvm.ptr
%v407 = llvm.load %v406 : !llvm.ptr -> i32
%v408 = arith.addi %v405, %v407 : i32
%v409 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v410 = llvm.call @printf(%v409, %v408) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v411 = arith.constant 0 : i32
%v412 = llvm.mlir.addressof @NEG : !llvm.ptr
%v413 = llvm.load %v412 : !llvm.ptr -> i64
%v414 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v415 = llvm.call @printf(%v414, %v413) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v416 = arith.constant 0 : i32
%v417 = arith.constant 1.5 : f64
%v418 = arith.constant 2.0 : f64
%v419 = arith.mulf %v417, %v418 : f64
%v420 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v421 = llvm.call @printf(%v420, %v419) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v422 = arith.constant 0 : i32
%v423 = arith.constant 0 : i32
func.return %v423 : i32
}
}
