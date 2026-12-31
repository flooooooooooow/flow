module {
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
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
llvm.mlir.global internal constant @str_12("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_13("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_14("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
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
%v22 = llvm.extractvalue %v20[0] : !llvm.struct<(!llvm.ptr, i64)>
%v23 = arith.extsi %v21 : i32 to i64
%v24 = llvm.getelementptr %v22[%v23] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v25 = llvm.load %v24 : !llvm.ptr -> f64
%v26 = arith.addf %v19, %v25 : f64
llvm.store %v26, %v4 : f64, !llvm.ptr
%v27 = llvm.load %v6 : !llvm.ptr -> i32
%v28 = arith.constant 1 : i32
%v29 = arith.addi %v27, %v28 : i32
llvm.store %v29, %v6 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v30 = llvm.load %v4 : !llvm.ptr -> f64
func.return %v30 : f64
}
func.func @fill(%arg0: !llvm.struct<(!llvm.ptr, i64)>, %arg1: f64) -> () {
%v31 = llvm.mlir.constant(1 : i64) : i64
%v32 = llvm.alloca %v31 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v33 = llvm.mlir.constant(1 : i64) : i64
%v34 = llvm.alloca %v33 x i64 : (i64) -> !llvm.ptr
%v35 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v36 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v37 = llvm.insertvalue %v36, %v35[0] : !llvm.struct<(!llvm.ptr, i64)>
%v38 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v39 = llvm.insertvalue %v38, %v37[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v39, %v32 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v40 = arith.constant 0 : i32
%v41 = arith.extsi %v40 : i32 to i64
llvm.store %v41, %v34 : i64, !llvm.ptr
cf.br ^b4
^b4:
%v42 = llvm.load %v34 : !llvm.ptr -> i64
%v43 = llvm.load %v32 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v44 = llvm.extractvalue %v43[1] : !llvm.struct<(!llvm.ptr, i64)>
%v45 = arith.cmpi slt, %v42, %v44 : i64
cf.cond_br %v45, ^b5, ^b6
^b5:
%v46 = llvm.load %v32 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v47 = llvm.load %v34 : !llvm.ptr -> i64
%v48 = llvm.extractvalue %v46[0] : !llvm.struct<(!llvm.ptr, i64)>
%v49 = llvm.getelementptr %v48[%v47] : (!llvm.ptr, i64) -> !llvm.ptr, f64
llvm.store %arg1, %v49 : f64, !llvm.ptr
%v50 = llvm.load %v34 : !llvm.ptr -> i64
%v51 = arith.constant 1 : i32
%v52 = arith.extsi %v51 : i32 to i64
%v53 = arith.addi %v50, %v52 : i64
llvm.store %v53, %v34 : i64, !llvm.ptr
cf.br ^b4
^b6:
func.return
}
func.func @make(%arg0: i32) -> !llvm.struct<(!llvm.ptr, i64)> {
%v54 = llvm.mlir.constant(1 : i64) : i64
%v55 = llvm.alloca %v54 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v56 = arith.extsi %arg0 : i32 to i64
%v57 = arith.constant 8 : i32
%v58 = arith.extsi %v57 : i32 to i64
%v59 = arith.muli %v56, %v58 : i64
%v60 = func.call @flow_mem_malloc(%v59) : (i64) -> !llvm.ptr
%v61 = arith.constant 0 : i32
%v62 = arith.extsi %v61 : i32 to i64
%v63 = arith.extsi %arg0 : i32 to i64
%v64 = llvm.getelementptr %v60[%v62] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v65 = arith.subi %v63, %v62 : i64
%v66 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v67 = llvm.insertvalue %v64, %v66[0] : !llvm.struct<(!llvm.ptr, i64)>
%v68 = llvm.insertvalue %v65, %v67[1] : !llvm.struct<(!llvm.ptr, i64)>
%v69 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v70 = llvm.extractvalue %v68[0] : !llvm.struct<(!llvm.ptr, i64)>
%v71 = llvm.insertvalue %v70, %v69[0] : !llvm.struct<(!llvm.ptr, i64)>
%v72 = llvm.extractvalue %v68[1] : !llvm.struct<(!llvm.ptr, i64)>
%v73 = llvm.insertvalue %v72, %v71[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v73, %v55 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v74 = llvm.load %v55 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
func.return %v74 : !llvm.struct<(!llvm.ptr, i64)>
}
func.func @first4(%arg0: !llvm.struct<(!llvm.ptr, i64)>) -> i32 {
%v75 = llvm.mlir.constant(1 : i64) : i64
%v76 = llvm.alloca %v75 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v77 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v78 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v79 = llvm.insertvalue %v78, %v77[0] : !llvm.struct<(!llvm.ptr, i64)>
%v80 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v81 = llvm.insertvalue %v80, %v79[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v81, %v76 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v82 = llvm.load %v76 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v83 = arith.constant 0 : i32
%v84 = llvm.extractvalue %v82[0] : !llvm.struct<(!llvm.ptr, i64)>
%v85 = arith.extsi %v83 : i32 to i64
%v86 = llvm.getelementptr %v84[%v85] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v87 = llvm.load %v86 : !llvm.ptr -> i32
%v88 = llvm.load %v76 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v89 = arith.constant 3 : i32
%v90 = llvm.extractvalue %v88[0] : !llvm.struct<(!llvm.ptr, i64)>
%v91 = arith.extsi %v89 : i32 to i64
%v92 = llvm.getelementptr %v90[%v91] : (!llvm.ptr, i64) -> !llvm.ptr, i32
%v93 = llvm.load %v92 : !llvm.ptr -> i32
%v94 = arith.addi %v87, %v93 : i32
func.return %v94 : i32
}
func.func @scale(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32, %arg3: f32) -> () {
// flow: vectorized elementwise f32 loop (VF=4)
%v95 = arith.constant 0 : i32
%v96 = arith.index_cast %v95 : i32 to index
%v97 = arith.index_cast %arg2 : i32 to index
%v98 = arith.constant 1 : index
%v99 = arith.constant 4 : index
%v100 = arith.subi %v97, %v96 : index
%v101 = arith.remsi %v100, %v99 : index
%v102 = arith.subi %v100, %v101 : index
%v103 = arith.addi %v96, %v102 : index
scf.for %v104 = %v96 to %v103 step %v99 {
%v105 = arith.constant 0.0 : f32
%v106 = vector.transfer_read %arg1[%v104], %v105 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v107 = arith.negf %v106 : vector<4xf32>
%v108 = vector.broadcast %arg3 : f32 to vector<4xf32>
%v109 = arith.mulf %v107, %v108 : vector<4xf32>
%v110 = arith.constant 2.0 : f32
%v111 = vector.broadcast %v110 : f32 to vector<4xf32>
%v112 = arith.addf %v109, %v111 : vector<4xf32>
%v113 = arith.constant 0.0 : f32
%v114 = vector.transfer_read %arg0[%v104], %v113 {in_bounds = [true]} : memref<?xf32>, vector<4xf32>
%v115 = arith.constant 4.0 : f32
%v116 = vector.broadcast %v115 : f32 to vector<4xf32>
%v117 = arith.divf %v114, %v116 : vector<4xf32>
%v118 = arith.subf %v112, %v117 : vector<4xf32>
vector.transfer_write %v118, %arg0[%v104] {in_bounds = [true]} : vector<4xf32>, memref<?xf32>
}
scf.for %v119 = %v103 to %v97 step %v98 {
%v120 = memref.load %arg1[%v119] : memref<?xf32>
%v121 = arith.negf %v120 : f32
%v122 = arith.mulf %v121, %arg3 : f32
%v123 = arith.constant 2.0 : f64
%v124 = arith.extf %v122 : f32 to f64
%v125 = arith.addf %v124, %v123 : f64
%v126 = memref.load %arg0[%v119] : memref<?xf32>
%v127 = arith.constant 4.0 : f64
%v128 = arith.extf %v126 : f32 to f64
%v129 = arith.divf %v128, %v127 : f64
%v130 = arith.subf %v125, %v129 : f64
%v131 = arith.truncf %v130 : f64 to f32
memref.store %v131, %arg0[%v119] : memref<?xf32>
}
func.return
}
func.func @dot(%arg0: memref<?xf32>, %arg1: memref<?xf32>, %arg2: i32) -> f32 {
%v132 = llvm.mlir.constant(1 : i64) : i64
%v133 = llvm.alloca %v132 x f32 : (i64) -> !llvm.ptr
%v134 = arith.constant 0.0 : f64
%v135 = arith.truncf %v134 : f64 to f32
llvm.store %v135, %v133 : f32, !llvm.ptr
%v136 = arith.constant 0 : i32
%v137 = arith.index_cast %v136 : i32 to index
%v138 = arith.index_cast %arg2 : i32 to index
%v139 = arith.constant 1 : index
%v140 = arith.constant -1 : index
%v141 = arith.cmpi sle, %v137, %v138 : index
%v142 = arith.select %v141, %v139, %v140 : index
cf.cond_br %v141, ^b7, ^b8
^b7:
%v143 = arith.constant 1 : index
cf.br ^b9(%v137 : index)
^b9(%v144: index):
%v145 = arith.cmpi slt, %v144, %v138 : index
cf.cond_br %v145, ^b10(%v144 : index), ^b11(%v144 : index)
^b10(%v146: index):
%v147 = llvm.load %v133 : !llvm.ptr -> f32
%v148 = memref.load %arg0[%v146] : memref<?xf32>
%v149 = memref.load %arg1[%v146] : memref<?xf32>
%v150 = llvm.intr.fmuladd(%v148, %v149, %v147) : (f32, f32, f32) -> f32
llvm.store %v150, %v133 : f32, !llvm.ptr
%v151 = arith.addi %v146, %v143 : index
cf.br ^b9(%v151 : index)
^b8:
%v152 = arith.constant -1 : index
cf.br ^b12(%v137 : index)
^b12(%v153: index):
%v154 = arith.cmpi sgt, %v153, %v138 : index
cf.cond_br %v154, ^b13(%v153 : index), ^b11(%v153 : index)
^b13(%v155: index):
%v156 = llvm.load %v133 : !llvm.ptr -> f32
%v157 = memref.load %arg0[%v155] : memref<?xf32>
%v158 = memref.load %arg1[%v155] : memref<?xf32>
%v159 = llvm.intr.fmuladd(%v157, %v158, %v156) : (f32, f32, f32) -> f32
llvm.store %v159, %v133 : f32, !llvm.ptr
%v160 = arith.addi %v155, %v152 : index
cf.br ^b12(%v160 : index)
^b11(%v161: index):
%v162 = llvm.load %v133 : !llvm.ptr -> f32
func.return %v162 : f32
}
func.func @main() -> i32 {
%v163 = llvm.mlir.constant(1 : i64) : i64
%v164 = llvm.alloca %v163 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v165 = llvm.mlir.constant(1 : i64) : i64
%v166 = llvm.alloca %v165 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v167 = llvm.mlir.constant(1 : i64) : i64
%v168 = llvm.alloca %v167 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v169 = llvm.mlir.constant(1 : i64) : i64
%v170 = llvm.alloca %v169 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v171 = llvm.mlir.constant(1 : i64) : i64
%v172 = llvm.alloca %v171 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v173 = llvm.mlir.constant(1 : i64) : i64
%v174 = llvm.alloca %v173 x !llvm.array<4 x i32> : (i64) -> !llvm.ptr
%v175 = llvm.mlir.constant(1 : i64) : i64
%v176 = llvm.alloca %v175 x !llvm.array<3 x i32> : (i64) -> !llvm.ptr
%v177 = llvm.mlir.constant(1 : i64) : i64
%v178 = llvm.alloca %v177 x i32 : (i64) -> !llvm.ptr
%v179 = arith.constant 4 : i32
%v180 = func.call @make(%v179) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v181 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v182 = llvm.extractvalue %v180[0] : !llvm.struct<(!llvm.ptr, i64)>
%v183 = llvm.insertvalue %v182, %v181[0] : !llvm.struct<(!llvm.ptr, i64)>
%v184 = llvm.extractvalue %v180[1] : !llvm.struct<(!llvm.ptr, i64)>
%v185 = llvm.insertvalue %v184, %v183[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v185, %v164 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v186 = llvm.load %v164 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v186, %v166 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v187 = llvm.load %v166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v188 = arith.constant 2.5 : f64
func.call @fill(%v187, %v188) : (!llvm.struct<(!llvm.ptr, i64)>, f64) -> ()
%v189 = llvm.load %v166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v190 = llvm.extractvalue %v189[0] : !llvm.struct<(!llvm.ptr, i64)>
%v191 = arith.constant 1 : i32
%v192 = arith.constant 3 : i32
%v193 = arith.extsi %v191 : i32 to i64
%v194 = arith.extsi %v192 : i32 to i64
%v195 = llvm.getelementptr %v190[%v193] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v196 = arith.subi %v194, %v193 : i64
%v197 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v198 = llvm.insertvalue %v195, %v197[0] : !llvm.struct<(!llvm.ptr, i64)>
%v199 = llvm.insertvalue %v196, %v198[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v199, %v168 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v200 = arith.constant 2 : i32
%v201 = func.call @make(%v200) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v202 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v203 = llvm.extractvalue %v201[0] : !llvm.struct<(!llvm.ptr, i64)>
%v204 = llvm.insertvalue %v203, %v202[0] : !llvm.struct<(!llvm.ptr, i64)>
%v205 = llvm.extractvalue %v201[1] : !llvm.struct<(!llvm.ptr, i64)>
%v206 = llvm.insertvalue %v205, %v204[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v206, %v170 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v207 = llvm.load %v170 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v207, %v172 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v208 = llvm.load %v166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v208, %v172 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v209 = llvm.load %v168 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v210 = func.call @total(%v209) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v211 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v212 = llvm.call @printf(%v211, %v210) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v213 = arith.constant 0 : i32
%v214 = llvm.load %v172 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v215 = llvm.extractvalue %v214[1] : !llvm.struct<(!llvm.ptr, i64)>
%v216 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v217 = llvm.call @printf(%v216, %v215) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v218 = arith.constant 0 : i32
%v219 = llvm.load %v166 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v220 = llvm.extractvalue %v219[0] : !llvm.struct<(!llvm.ptr, i64)>
%v221 = arith.constant 0 : i32
%v222 = arith.constant 2 : i32
%v223 = arith.extsi %v221 : i32 to i64
%v224 = arith.extsi %v222 : i32 to i64
%v225 = llvm.getelementptr %v220[%v223] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v226 = arith.subi %v224, %v223 : i64
%v227 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v228 = llvm.insertvalue %v225, %v227[0] : !llvm.struct<(!llvm.ptr, i64)>
%v229 = llvm.insertvalue %v226, %v228[1] : !llvm.struct<(!llvm.ptr, i64)>
%v230 = func.call @total(%v229) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v231 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v232 = llvm.call @printf(%v231, %v230) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v233 = arith.constant 0 : i32
%v234 = arith.constant 7 : i32
%v235 = arith.constant 0 : index
%v236 = arith.constant 4 : index
%v237 = arith.constant 1 : index
%v238 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v238) : (i64) -> ()
scf.for %v239 = %v235 to %v236 step %v237 {
%v240 = arith.index_cast %v239 : index to i64
%v241 = llvm.getelementptr %v174[0, %v240] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v234, %v241 : i32, !llvm.ptr
}
%v242 = arith.constant 2 : i32
%v243 = arith.extsi %v242 : i32 to i64
%v244 = llvm.getelementptr %v174[0, %v243] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v245 = llvm.load %v244 : !llvm.ptr -> i32
%v246 = arith.constant 7 : i32
%v247 = arith.constant 0 : index
%v248 = arith.constant 4 : index
%v249 = arith.constant 1 : index
%v250 = memref.alloca() : memref<4xi32>
scf.for %v251 = %v247 to %v248 step %v249 {
memref.store %v246, %v250[%v251] : memref<4xi32>
}
%v252 = memref.extract_aligned_pointer_as_index %v250 : memref<4xi32> -> index
%v253 = arith.index_cast %v252 : index to i64
%v254 = llvm.inttoptr %v253 : i64 to !llvm.ptr
%v255 = arith.constant 0 : index
%v256 = memref.dim %v250, %v255 : memref<4xi32>
%v257 = arith.index_cast %v256 : index to i64
%v258 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v259 = llvm.insertvalue %v254, %v258[0] : !llvm.struct<(!llvm.ptr, i64)>
%v260 = llvm.insertvalue %v257, %v259[1] : !llvm.struct<(!llvm.ptr, i64)>
%v261 = func.call @first4(%v260) : (!llvm.struct<(!llvm.ptr, i64)>) -> i32
%v262 = arith.addi %v245, %v261 : i32
%v263 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v264 = llvm.call @printf(%v263, %v262) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v265 = arith.constant 0 : i32
%v266 = arith.constant 8 : i32
%v267 = arith.index_cast %v266 : i32 to index
%v268 = memref.alloc(%v267) : memref<?xf32>
%v269 = arith.constant 0.0 : f32
%v270 = arith.constant 0 : index
%v271 = arith.constant 1 : index
scf.for %v272 = %v270 to %v267 step %v271 {
memref.store %v269, %v268[%v272] : memref<?xf32>
}
%v273 = arith.constant 8 : i32
%v274 = arith.index_cast %v273 : i32 to index
%v275 = memref.alloc(%v274) : memref<?xf32>
%v276 = arith.constant 0.0 : f32
%v277 = arith.constant 0 : index
%v278 = arith.constant 1 : index
scf.for %v279 = %v277 to %v274 step %v278 {
memref.store %v276, %v275[%v279] : memref<?xf32>
}
%v280 = arith.constant 0 : i32
%v281 = arith.constant 8 : i32
%v282 = arith.index_cast %v280 : i32 to index
%v283 = arith.index_cast %v281 : i32 to index
%v284 = arith.constant 1 : index
cf.br ^b14(%v282 : index)
^b14(%v285: index):
%v286 = arith.cmpi slt, %v285, %v283 : index
cf.cond_br %v286, ^b15(%v285 : index), ^b16(%v285 : index)
^b15(%v287: index):
%v288 = arith.constant 1.5 : f64
%v289 = arith.truncf %v288 : f64 to f32
memref.store %v289, %v275[%v287] : memref<?xf32>
%v290 = arith.constant 2.0 : f64
%v291 = arith.truncf %v290 : f64 to f32
memref.store %v291, %v268[%v287] : memref<?xf32>
%v292 = arith.addi %v287, %v284 : index
cf.br ^b14(%v292 : index)
^b16(%v293: index):
%v294 = arith.constant 8 : i32
%v295 = arith.constant 0.5 : f64
%v296 = arith.truncf %v295 : f64 to f32
func.call @scale(%v268, %v275, %v294, %v296) : (memref<?xf32>, memref<?xf32>, i32, f32) -> ()
%v297 = arith.constant 3 : i32
%v298 = arith.index_cast %v297 : i32 to index
%v299 = memref.load %v268[%v298] : memref<?xf32>
%v300 = arith.extf %v299 : f32 to f64
%v301 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v302 = llvm.call @printf(%v301, %v300) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v303 = arith.constant 0 : i32
%v304 = arith.constant 1.0 : f64
%v305 = arith.constant 2.0 : f64
%v306 = arith.constant 3.0 : f64
%v307 = arith.truncf %v304 : f64 to f32
%v308 = arith.truncf %v305 : f64 to f32
%v309 = arith.truncf %v306 : f64 to f32
%v310 = memref.alloca() : memref<3xf32>
%v311 = arith.constant 0 : index
memref.store %v307, %v310[%v311] : memref<3xf32>
%v312 = arith.constant 1 : index
memref.store %v308, %v310[%v312] : memref<3xf32>
%v313 = arith.constant 2 : index
memref.store %v309, %v310[%v313] : memref<3xf32>
%v314 = arith.constant 4.0 : f64
%v315 = arith.constant 5.0 : f64
%v316 = arith.constant 6.0 : f64
%v317 = arith.truncf %v314 : f64 to f32
%v318 = arith.truncf %v315 : f64 to f32
%v319 = arith.truncf %v316 : f64 to f32
%v320 = memref.alloca() : memref<3xf32>
%v321 = arith.constant 0 : index
memref.store %v317, %v320[%v321] : memref<3xf32>
%v322 = arith.constant 1 : index
memref.store %v318, %v320[%v322] : memref<3xf32>
%v323 = arith.constant 2 : index
memref.store %v319, %v320[%v323] : memref<3xf32>
%v324 = arith.constant 3 : i32
%v325 = memref.cast %v310 : memref<3xf32> to memref<?xf32>
%v326 = memref.cast %v320 : memref<3xf32> to memref<?xf32>
%v327 = func.call @dot(%v325, %v326, %v324) : (memref<?xf32>, memref<?xf32>, i32) -> f32
%v328 = arith.extf %v327 : f32 to f64
%v329 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v330 = llvm.call @printf(%v329, %v328) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v331 = arith.constant 0 : i32
%v332 = arith.constant 1 : i32
%v333 = arith.constant 2 : i32
%v334 = arith.constant 3 : i32
%v335 = arith.constant 12 : i64
func.call @flow_mem_note_stack(%v335) : (i64) -> ()
%v336 = llvm.mlir.zero : !llvm.array<3 x i32>
llvm.store %v336, %v176 : !llvm.array<3 x i32>, !llvm.ptr
%v337 = llvm.mlir.constant(0 : i64) : i64
%v338 = llvm.getelementptr %v176[0, %v337] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v332, %v338 : i32, !llvm.ptr
%v339 = llvm.mlir.constant(1 : i64) : i64
%v340 = llvm.getelementptr %v176[0, %v339] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v333, %v340 : i32, !llvm.ptr
%v341 = llvm.mlir.constant(2 : i64) : i64
%v342 = llvm.getelementptr %v176[0, %v341] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v334, %v342 : i32, !llvm.ptr
%v343 = arith.constant 0 : i32
llvm.store %v343, %v178 : i32, !llvm.ptr
%v344 = arith.constant 0 : i32
%v345 = arith.extsi %v344 : i32 to i64
%v346 = llvm.getelementptr %v176[0, %v345] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v347 = llvm.load %v346 : !llvm.ptr -> i32
%v348 = arith.constant 1 : i32
%v349 = arith.cmpi eq, %v347, %v348 : i32
%v350 = arith.constant 1 : i32
%v351 = arith.extsi %v350 : i32 to i64
%v352 = llvm.getelementptr %v176[0, %v351] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v353 = llvm.load %v352 : !llvm.ptr -> i32
%v354 = arith.constant 2 : i32
%v355 = arith.extsi %v354 : i32 to i64
%v356 = llvm.getelementptr %v176[0, %v355] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v357 = llvm.load %v356 : !llvm.ptr -> i32
cf.cond_br %v349, ^b17, ^b18
^b17:
%v358 = arith.addi %v353, %v357 : i32
llvm.store %v358, %v178 : i32, !llvm.ptr
cf.br ^b19
^b18:
%v359 = arith.constant 99 : i32
llvm.store %v359, %v178 : i32, !llvm.ptr
cf.br ^b19
^b19:
%v360 = llvm.load %v178 : !llvm.ptr -> i32
%v361 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v362 = llvm.call @printf(%v361, %v360) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v363 = arith.constant 0 : i32
%v364 = llvm.mlir.addressof @K : !llvm.ptr
%v365 = llvm.load %v364 : !llvm.ptr -> i32
%v366 = llvm.mlir.addressof @MASK : !llvm.ptr
%v367 = llvm.load %v366 : !llvm.ptr -> i32
%v368 = arith.addi %v365, %v367 : i32
%v369 = llvm.mlir.addressof @counter : !llvm.ptr
%v370 = llvm.load %v369 : !llvm.ptr -> i32
%v371 = arith.addi %v368, %v370 : i32
%v372 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v373 = llvm.call @printf(%v372, %v371) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v374 = arith.constant 0 : i32
%v375 = llvm.mlir.addressof @NEG : !llvm.ptr
%v376 = llvm.load %v375 : !llvm.ptr -> i64
%v377 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v378 = llvm.call @printf(%v377, %v376) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v379 = arith.constant 0 : i32
%v380 = arith.constant 1.5 : f64
%v381 = arith.constant 2.0 : f64
%v382 = arith.mulf %v380, %v381 : f64
%v383 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v384 = llvm.call @printf(%v383, %v382) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v385 = arith.constant 0 : i32
%v386 = arith.constant 0 : i32
func.return %v386 : i32
}
}
