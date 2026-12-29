module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @fflush(!llvm.ptr) -> i32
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
%every = llvm.mlir.zero : !llvm.ptr
%fl = func.call @fflush(%every) : (!llvm.ptr) -> i32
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
%v52 = llvm.extractvalue %v50[0] : !llvm.struct<(!llvm.ptr, i64)>
%v53 = llvm.getelementptr %v52[%v51] : (!llvm.ptr, i64) -> !llvm.ptr, f64
llvm.store %arg1, %v53 : f64, !llvm.ptr
%v54 = llvm.load %v38 : !llvm.ptr -> i64
%v55 = arith.constant 1 : i32
%v56 = arith.extsi %v55 : i32 to i64
%v57 = arith.addi %v54, %v56 : i64
llvm.store %v57, %v38 : i64, !llvm.ptr
cf.br ^b4
^b6:
func.return
}
func.func @make(%arg0: i32) -> !llvm.struct<(!llvm.ptr, i64)> {
%v58 = llvm.mlir.constant(1 : i64) : i64
%v59 = llvm.alloca %v58 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v60 = arith.extsi %arg0 : i32 to i64
%v61 = arith.constant 8 : i32
%v62 = arith.extsi %v61 : i32 to i64
%v63 = arith.muli %v60, %v62 : i64
%v64 = func.call @flow_mem_malloc(%v63) : (i64) -> !llvm.ptr
%v65 = arith.constant 0 : i32
%v66 = arith.extsi %v65 : i32 to i64
%v67 = arith.extsi %arg0 : i32 to i64
%v68 = llvm.getelementptr %v64[%v66] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v69 = arith.subi %v67, %v66 : i64
%v70 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v71 = llvm.insertvalue %v68, %v70[0] : !llvm.struct<(!llvm.ptr, i64)>
%v72 = llvm.insertvalue %v69, %v71[1] : !llvm.struct<(!llvm.ptr, i64)>
%v73 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v74 = llvm.extractvalue %v72[0] : !llvm.struct<(!llvm.ptr, i64)>
%v75 = llvm.insertvalue %v74, %v73[0] : !llvm.struct<(!llvm.ptr, i64)>
%v76 = llvm.extractvalue %v72[1] : !llvm.struct<(!llvm.ptr, i64)>
%v77 = llvm.insertvalue %v76, %v75[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v77, %v59 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v78 = llvm.load %v59 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
func.return %v78 : !llvm.struct<(!llvm.ptr, i64)>
}
func.func @first4(%arg0: !llvm.struct<(!llvm.ptr, i64)>) -> i32 {
%v79 = llvm.mlir.constant(1 : i64) : i64
%v80 = llvm.alloca %v79 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v81 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v82 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v83 = llvm.insertvalue %v82, %v81[0] : !llvm.struct<(!llvm.ptr, i64)>
%v84 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v85 = llvm.insertvalue %v84, %v83[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v85, %v80 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v86 = llvm.load %v80 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v87 = arith.constant 0 : i32
%v88 = llvm.extractvalue %v86[1] : !llvm.struct<(!llvm.ptr, i64)>
%v89 = arith.extsi %v87 : i32 to i64
%v90 = arith.cmpi uge, %v89, %v88 : i64
scf.if %v90 {
%v91 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v91) : (!llvm.ptr) -> ()
}
%v92 = llvm.extractvalue %v86[0] : !llvm.struct<(!llvm.ptr, i64)>
%v93 = arith.extsi %v87 : i32 to i64
%v94 = llvm.getelementptr %v92[%v93] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v95 = llvm.load %v94 : !llvm.ptr -> i32
%v96 = llvm.load %v80 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v97 = arith.constant 3 : i32
%v98 = llvm.extractvalue %v96[1] : !llvm.struct<(!llvm.ptr, i64)>
%v99 = arith.extsi %v97 : i32 to i64
%v100 = arith.cmpi uge, %v99, %v98 : i64
scf.if %v100 {
%v101 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v101) : (!llvm.ptr) -> ()
}
%v102 = llvm.extractvalue %v96[0] : !llvm.struct<(!llvm.ptr, i64)>
%v103 = arith.extsi %v97 : i32 to i64
%v104 = llvm.getelementptr %v102[%v103] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v105 = llvm.load %v104 : !llvm.ptr -> i32
%v106 = arith.addi %v95, %v105 : i32
func.return %v106 : i32
}
func.func @scale(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32, %arg3: f32) -> () {
// flow: vectorized elementwise f32 loop (VF=4)
%v107 = arith.constant 0 : i32
%v108 = arith.index_cast %v107 : i32 to index
%v109 = arith.index_cast %arg2 : i32 to index
%v110 = arith.constant 1 : index
%v111 = arith.constant 4 : index
%v112 = arith.subi %v109, %v108 : index
%v113 = arith.remsi %v112, %v111 : index
%v114 = arith.subi %v112, %v113 : index
%v115 = arith.addi %v108, %v114 : index
scf.for %v116 = %v108 to %v115 step %v111 {
%v117 = arith.constant 0.0 : f32
%v118 = vector.transfer_read %arg1[%v116], %v117 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v119 = arith.negf %v118 : vector<4xf32>
%v120 = vector.broadcast %arg3 : f32 to vector<4xf32>
%v121 = arith.mulf %v119, %v120 : vector<4xf32>
%v122 = arith.constant 2.0 : f32
%v123 = vector.broadcast %v122 : f32 to vector<4xf32>
%v124 = arith.addf %v121, %v123 : vector<4xf32>
%v125 = arith.constant 0.0 : f32
%v126 = vector.transfer_read %arg0[%v116], %v125 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v127 = arith.constant 4.0 : f32
%v128 = vector.broadcast %v127 : f32 to vector<4xf32>
%v129 = arith.divf %v126, %v128 : vector<4xf32>
%v130 = arith.subf %v124, %v129 : vector<4xf32>
vector.transfer_write %v130, %arg0[%v116] {in_bounds = [true]} : vector<4xf32>, memref<?xf32>
}
scf.for %v131 = %v115 to %v109 step %v110 {
%v132 = memref.load %arg1[%v131] : memref<?xf32>
%v133 = arith.negf %v132 : f32
%v134 = arith.mulf %v133, %arg3 : f32
%v135 = arith.constant 2.0 : f64
%v136 = arith.extf %v134 : f32 to f64
%v137 = arith.addf %v136, %v135 : f64
%v138 = memref.load %arg0[%v131] : memref<?xf32>
%v139 = arith.constant 4.0 : f64
%v140 = arith.extf %v138 : f32 to f64
%v141 = arith.divf %v140, %v139 : f64
%v142 = arith.subf %v137, %v141 : f64
%v143 = arith.truncf %v142 : f64 to f32
memref.store %v143, %arg0[%v131] : memref<?xf32>
}
func.return
}
func.func @dot(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32) -> f32 {
%v144 = llvm.mlir.constant(1 : i64) : i64
%v145 = llvm.alloca %v144 x f32 : (i64) -> !llvm.ptr
%v146 = arith.constant 0.0 : f64
%v147 = arith.truncf %v146 : f64 to f32
llvm.store %v147, %v145 : f32, !llvm.ptr
%v148 = arith.constant 0 : i32
%v149 = arith.index_cast %v148 : i32 to index
%v150 = arith.index_cast %arg2 : i32 to index
%v151 = arith.constant 1 : index
%v152 = arith.constant -1 : index
%v153 = arith.cmpi sle, %v149, %v150 : index
%v154 = arith.select %v153, %v151, %v152 : index
cf.br ^b7(%v149 : index)
^b7(%v155: index):
%v156 = arith.cmpi slt, %v155, %v150 : index
%v157 = arith.cmpi sgt, %v155, %v150 : index
%v158 = arith.select %v153, %v156, %v157 : i1
cf.cond_br %v158, ^b8(%v155 : index), ^b9(%v155 : index)
^b8(%v159: index):
%v160 = llvm.load %v145 : !llvm.ptr -> f32
%v161 = memref.load %arg0[%v159] : memref<?xf32>
%v162 = memref.load %arg1[%v159] : memref<?xf32>
%v163 = llvm.intr.fmuladd(%v161, %v162, %v160) : (f32, f32, f32) -> f32
llvm.store %v163, %v145 : f32, !llvm.ptr
%v164 = arith.addi %v159, %v154 : index
cf.br ^b7(%v164 : index)
^b9(%v165: index):
%v166 = llvm.load %v145 : !llvm.ptr -> f32
func.return %v166 : f32
}
func.func @main() -> i32 {
%v167 = llvm.mlir.constant(1 : i64) : i64
%v168 = llvm.alloca %v167 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v169 = llvm.mlir.constant(1 : i64) : i64
%v170 = llvm.alloca %v169 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v171 = llvm.mlir.constant(1 : i64) : i64
%v172 = llvm.alloca %v171 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v173 = llvm.mlir.constant(1 : i64) : i64
%v174 = llvm.alloca %v173 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v175 = llvm.mlir.constant(1 : i64) : i64
%v176 = llvm.alloca %v175 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v177 = llvm.mlir.constant(1 : i64) : i64
%v178 = llvm.alloca %v177 x !llvm.array<4 x i32> : (i64) -> !llvm.ptr
%v179 = llvm.mlir.constant(1 : i64) : i64
%v180 = llvm.alloca %v179 x !llvm.array<3 x i32> : (i64) -> !llvm.ptr
%v181 = llvm.mlir.constant(1 : i64) : i64
%v182 = llvm.alloca %v181 x i32 : (i64) -> !llvm.ptr
%v183 = arith.constant 4 : i32
%v184 = func.call @make(%v183) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v185 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v186 = llvm.extractvalue %v184[0] : !llvm.struct<(!llvm.ptr, i64)>
%v187 = llvm.insertvalue %v186, %v185[0] : !llvm.struct<(!llvm.ptr, i64)>
%v188 = llvm.extractvalue %v184[1] : !llvm.struct<(!llvm.ptr, i64)>
%v189 = llvm.insertvalue %v188, %v187[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v189, %v168 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v190 = llvm.load %v168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v190, %v170 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v191 = llvm.load %v170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v192 = arith.constant 2.5 : f64
func.call @fill(%v191, %v192) : (!llvm.struct<(!llvm.ptr, i64)>, f64) -> ()
%v193 = llvm.load %v170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v194 = llvm.extractvalue %v193[0] : !llvm.struct<(!llvm.ptr, i64)>
%v195 = arith.constant 1 : i32
%v196 = arith.extsi %v195 : i32 to i64
%v197 = arith.constant 3 : i32
%v198 = arith.extsi %v197 : i32 to i64
%v199 = llvm.extractvalue %v193[1] : !llvm.struct<(!llvm.ptr, i64)>
%v200 = arith.cmpi ugt, %v198, %v199 : i64
scf.if %v200 {
%v201 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v201) : (!llvm.ptr) -> ()
}
%v202 = arith.cmpi ugt, %v196, %v198 : i64
scf.if %v202 {
%v203 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v203) : (!llvm.ptr) -> ()
}
%v204 = llvm.getelementptr %v194[%v196] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v205 = arith.subi %v198, %v196 : i64
%v206 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v207 = llvm.insertvalue %v204, %v206[0] : !llvm.struct<(!llvm.ptr, i64)>
%v208 = llvm.insertvalue %v205, %v207[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v208, %v172 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v209 = arith.constant 2 : i32
%v210 = func.call @make(%v209) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v211 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v212 = llvm.extractvalue %v210[0] : !llvm.struct<(!llvm.ptr, i64)>
%v213 = llvm.insertvalue %v212, %v211[0] : !llvm.struct<(!llvm.ptr, i64)>
%v214 = llvm.extractvalue %v210[1] : !llvm.struct<(!llvm.ptr, i64)>
%v215 = llvm.insertvalue %v214, %v213[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v215, %v174 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v216 = llvm.load %v174 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v216, %v176 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v217 = llvm.load %v170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v217, %v176 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v218 = llvm.load %v172 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v219 = func.call @total(%v218) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v220 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v221 = llvm.call @printf(%v220, %v219) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v222 = arith.constant 0 : i32
%v223 = llvm.load %v176 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v224 = llvm.extractvalue %v223[1] : !llvm.struct<(!llvm.ptr, i64)>
%v225 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v226 = llvm.call @printf(%v225, %v224) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v227 = arith.constant 0 : i32
%v228 = llvm.load %v170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v229 = llvm.extractvalue %v228[0] : !llvm.struct<(!llvm.ptr, i64)>
%v230 = arith.constant 0 : i32
%v231 = arith.extsi %v230 : i32 to i64
%v232 = arith.constant 2 : i32
%v233 = arith.extsi %v232 : i32 to i64
%v234 = llvm.extractvalue %v228[1] : !llvm.struct<(!llvm.ptr, i64)>
%v235 = arith.cmpi ugt, %v233, %v234 : i64
scf.if %v235 {
%v236 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v236) : (!llvm.ptr) -> ()
}
%v237 = arith.cmpi ugt, %v231, %v233 : i64
scf.if %v237 {
%v238 = llvm.mlir.addressof @str_15 : !llvm.ptr
func.call @__flow_fault(%v238) : (!llvm.ptr) -> ()
}
%v239 = llvm.getelementptr %v229[%v231] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v240 = arith.subi %v233, %v231 : i64
%v241 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v242 = llvm.insertvalue %v239, %v241[0] : !llvm.struct<(!llvm.ptr, i64)>
%v243 = llvm.insertvalue %v240, %v242[1] : !llvm.struct<(!llvm.ptr, i64)>
%v244 = func.call @total(%v243) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v245 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v246 = llvm.call @printf(%v245, %v244) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v247 = arith.constant 0 : i32
%v248 = arith.constant 7 : i32
%v249 = arith.constant 0 : index
%v250 = arith.constant 4 : index
%v251 = arith.constant 1 : index
%v252 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v252) : (i64) -> ()
scf.for %v253 = %v249 to %v250 step %v251 {
%v254 = arith.index_cast %v253 : index to i64
%v255 = llvm.getelementptr %v178[0, %v254] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v248, %v255 : i32, !llvm.ptr
}
%v256 = arith.constant 2 : i32
%v257 = arith.constant 4 : i32
%v258 = arith.cmpi uge, %v256, %v257 : i32
scf.if %v258 {
%v259 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v259) : (!llvm.ptr) -> ()
}
%v260 = arith.extsi %v256 : i32 to i64
%v261 = llvm.getelementptr %v178[0, %v260] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v262 = llvm.load %v261 : !llvm.ptr -> i32
%v263 = arith.constant 7 : i32
%v264 = arith.constant 0 : index
%v265 = arith.constant 4 : index
%v266 = arith.constant 1 : index
%v267 = memref.alloca() : memref<4xi32>
scf.for %v268 = %v264 to %v265 step %v266 {
memref.store %v263, %v267[%v268] : memref<4xi32>
}
%v269 = memref.extract_aligned_pointer_as_index %v267 : memref<4xi32> -> index
%v270 = arith.index_cast %v269 : index to i64
%v271 = llvm.inttoptr %v270 : i64 to !llvm.ptr
%v272 = arith.constant 0 : index
%v273 = memref.dim %v267, %v272 : memref<4xi32>
%v274 = arith.index_cast %v273 : index to i64
%v275 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v276 = llvm.insertvalue %v271, %v275[0] : !llvm.struct<(!llvm.ptr, i64)>
%v277 = llvm.insertvalue %v274, %v276[1] : !llvm.struct<(!llvm.ptr, i64)>
%v278 = func.call @first4(%v277) : (!llvm.struct<(!llvm.ptr, i64)>) -> i32
%v279 = arith.addi %v262, %v278 : i32
%v280 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v281 = llvm.call @printf(%v280, %v279) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v282 = arith.constant 0 : i32
%v283 = arith.constant 8 : i32
%v284 = arith.index_cast %v283 : i32 to index
%v285 = memref.alloc(%v284) : memref<?xf32>
%v286 = arith.constant 0.0 : f32
%v287 = arith.constant 0 : index
%v288 = arith.constant 1 : index
scf.for %v289 = %v287 to %v284 step %v288 {
memref.store %v286, %v285[%v289] : memref<?xf32>
}
%v290 = arith.constant 8 : i32
%v291 = arith.index_cast %v290 : i32 to index
%v292 = memref.alloc(%v291) : memref<?xf32>
%v293 = arith.constant 0.0 : f32
%v294 = arith.constant 0 : index
%v295 = arith.constant 1 : index
scf.for %v296 = %v294 to %v291 step %v295 {
memref.store %v293, %v292[%v296] : memref<?xf32>
}
%v297 = arith.constant 0 : i32
%v298 = arith.constant 8 : i32
%v299 = arith.index_cast %v297 : i32 to index
%v300 = arith.index_cast %v298 : i32 to index
%v301 = arith.constant 1 : index
%v302 = arith.constant -1 : index
%v303 = arith.cmpi sle, %v299, %v300 : index
%v304 = arith.select %v303, %v301, %v302 : index
cf.br ^b10(%v299 : index)
^b10(%v305: index):
%v306 = arith.cmpi slt, %v305, %v300 : index
%v307 = arith.cmpi sgt, %v305, %v300 : index
%v308 = arith.select %v303, %v306, %v307 : i1
cf.cond_br %v308, ^b11(%v305 : index), ^b12(%v305 : index)
^b11(%v309: index):
%v310 = arith.constant 1.5 : f64
%v311 = arith.truncf %v310 : f64 to f32
memref.store %v311, %v292[%v309] : memref<?xf32>
%v312 = arith.constant 2.0 : f64
%v313 = arith.truncf %v312 : f64 to f32
memref.store %v313, %v285[%v309] : memref<?xf32>
%v314 = arith.addi %v309, %v304 : index
cf.br ^b10(%v314 : index)
^b12(%v315: index):
%v316 = arith.constant 8 : i32
%v317 = arith.constant 0.5 : f64
%v318 = arith.truncf %v317 : f64 to f32
func.call @scale(%v285, %v292, %v316, %v318) : (memref<?xf32>, memref<?xf32>, i32, f32) -> ()
%v319 = arith.constant 3 : i32
%v320 = arith.index_cast %v319 : i32 to index
%v321 = memref.load %v285[%v320] : memref<?xf32>
%v322 = arith.extf %v321 : f32 to f64
%v323 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v324 = llvm.call @printf(%v323, %v322) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v325 = arith.constant 0 : i32
%v326 = arith.constant 1.0 : f64
%v327 = arith.constant 2.0 : f64
%v328 = arith.constant 3.0 : f64
%v329 = arith.truncf %v326 : f64 to f32
%v330 = arith.truncf %v327 : f64 to f32
%v331 = arith.truncf %v328 : f64 to f32
%v332 = memref.alloca() : memref<3xf32>
%v333 = arith.constant 0 : index
memref.store %v329, %v332[%v333] : memref<3xf32>
%v334 = arith.constant 1 : index
memref.store %v330, %v332[%v334] : memref<3xf32>
%v335 = arith.constant 2 : index
memref.store %v331, %v332[%v335] : memref<3xf32>
%v336 = arith.constant 4.0 : f64
%v337 = arith.constant 5.0 : f64
%v338 = arith.constant 6.0 : f64
%v339 = arith.truncf %v336 : f64 to f32
%v340 = arith.truncf %v337 : f64 to f32
%v341 = arith.truncf %v338 : f64 to f32
%v342 = memref.alloca() : memref<3xf32>
%v343 = arith.constant 0 : index
memref.store %v339, %v342[%v343] : memref<3xf32>
%v344 = arith.constant 1 : index
memref.store %v340, %v342[%v344] : memref<3xf32>
%v345 = arith.constant 2 : index
memref.store %v341, %v342[%v345] : memref<3xf32>
%v346 = arith.constant 3 : i32
%v347 = memref.cast %v332 : memref<3xf32> to memref<?xf32>
%v348 = memref.cast %v342 : memref<3xf32> to memref<?xf32>
%v349 = func.call @dot(%v347, %v348, %v346) : (memref<?xf32>, memref<?xf32>, i32) -> f32
%v350 = arith.extf %v349 : f32 to f64
%v351 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v352 = llvm.call @printf(%v351, %v350) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v353 = arith.constant 0 : i32
%v354 = arith.constant 1 : i32
%v355 = arith.constant 2 : i32
%v356 = arith.constant 3 : i32
%v357 = arith.constant 12 : i64
func.call @flow_mem_note_stack(%v357) : (i64) -> ()
%v358 = llvm.mlir.zero : !llvm.array<3 x i32>
llvm.store %v358, %v180 : !llvm.array<3 x i32>, !llvm.ptr
%v359 = llvm.mlir.constant(0 : i64) : i64
%v360 = llvm.getelementptr %v180[0, %v359] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v354, %v360 : i32, !llvm.ptr
%v361 = llvm.mlir.constant(1 : i64) : i64
%v362 = llvm.getelementptr %v180[0, %v361] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v355, %v362 : i32, !llvm.ptr
%v363 = llvm.mlir.constant(2 : i64) : i64
%v364 = llvm.getelementptr %v180[0, %v363] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v356, %v364 : i32, !llvm.ptr
%v365 = arith.constant 0 : i32
llvm.store %v365, %v182 : i32, !llvm.ptr
%v366 = arith.constant 0 : i32
%v367 = arith.constant 3 : i32
%v368 = arith.cmpi uge, %v366, %v367 : i32
scf.if %v368 {
%v369 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v369) : (!llvm.ptr) -> ()
}
%v370 = arith.extsi %v366 : i32 to i64
%v371 = llvm.getelementptr %v180[0, %v370] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v372 = llvm.load %v371 : !llvm.ptr -> i32
%v373 = arith.constant 1 : i32
%v374 = arith.cmpi eq, %v372, %v373 : i32
%v375 = arith.constant 1 : i32
%v376 = arith.constant 3 : i32
%v377 = arith.cmpi uge, %v375, %v376 : i32
scf.if %v377 {
%v378 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v378) : (!llvm.ptr) -> ()
}
%v379 = arith.extsi %v375 : i32 to i64
%v380 = llvm.getelementptr %v180[0, %v379] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v381 = llvm.load %v380 : !llvm.ptr -> i32
%v382 = arith.constant 2 : i32
%v383 = arith.constant 3 : i32
%v384 = arith.cmpi uge, %v382, %v383 : i32
scf.if %v384 {
%v385 = llvm.mlir.addressof @str_18 : !llvm.ptr
func.call @__flow_fault(%v385) : (!llvm.ptr) -> ()
}
%v386 = arith.extsi %v382 : i32 to i64
%v387 = llvm.getelementptr %v180[0, %v386] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v388 = llvm.load %v387 : !llvm.ptr -> i32
cf.cond_br %v374, ^b13, ^b14
^b13:
%v389 = arith.addi %v381, %v388 : i32
llvm.store %v389, %v182 : i32, !llvm.ptr
cf.br ^b15
^b14:
%v390 = arith.constant 99 : i32
llvm.store %v390, %v182 : i32, !llvm.ptr
cf.br ^b15
^b15:
%v391 = llvm.load %v182 : !llvm.ptr -> i32
%v392 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v393 = llvm.call @printf(%v392, %v391) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v394 = arith.constant 0 : i32
%v395 = llvm.mlir.addressof @K : !llvm.ptr
%v396 = llvm.load %v395 : !llvm.ptr -> i32
%v397 = llvm.mlir.addressof @MASK : !llvm.ptr
%v398 = llvm.load %v397 : !llvm.ptr -> i32
%v399 = arith.addi %v396, %v398 : i32
%v400 = llvm.mlir.addressof @counter : !llvm.ptr
%v401 = llvm.load %v400 : !llvm.ptr -> i32
%v402 = arith.addi %v399, %v401 : i32
%v403 = llvm.mlir.addressof @str_19 : !llvm.ptr
%v404 = llvm.call @printf(%v403, %v402) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v405 = arith.constant 0 : i32
%v406 = llvm.mlir.addressof @NEG : !llvm.ptr
%v407 = llvm.load %v406 : !llvm.ptr -> i64
%v408 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v409 = llvm.call @printf(%v408, %v407) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v410 = arith.constant 0 : i32
%v411 = arith.constant 1.5 : f64
%v412 = arith.constant 2.0 : f64
%v413 = arith.mulf %v411, %v412 : f64
%v414 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v415 = llvm.call @printf(%v414, %v413) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v416 = arith.constant 0 : i32
%v417 = arith.constant 0 : i32
func.return %v417 : i32
}
}
