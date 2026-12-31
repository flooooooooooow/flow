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
%v139 = arith.cmpi sle, %v137, %v138 : index
cf.cond_br %v139, ^b7, ^b8
^b7:
%v140 = arith.constant 1 : index
cf.br ^b9(%v137 : index)
^b9(%v141: index):
%v142 = arith.cmpi slt, %v141, %v138 : index
cf.cond_br %v142, ^b10(%v141 : index), ^b11(%v141 : index)
^b10(%v143: index):
%v144 = llvm.load %v133 : !llvm.ptr -> f32
%v145 = memref.load %arg0[%v143] : memref<?xf32>
%v146 = memref.load %arg1[%v143] : memref<?xf32>
%v147 = llvm.intr.fmuladd(%v145, %v146, %v144) : (f32, f32, f32) -> f32
llvm.store %v147, %v133 : f32, !llvm.ptr
%v148 = arith.addi %v143, %v140 : index
cf.br ^b9(%v148 : index)
^b8:
%v149 = arith.constant -1 : index
cf.br ^b12(%v137 : index)
^b12(%v150: index):
%v151 = arith.cmpi sgt, %v150, %v138 : index
cf.cond_br %v151, ^b13(%v150 : index), ^b11(%v150 : index)
^b13(%v152: index):
%v153 = llvm.load %v133 : !llvm.ptr -> f32
%v154 = memref.load %arg0[%v152] : memref<?xf32>
%v155 = memref.load %arg1[%v152] : memref<?xf32>
%v156 = llvm.intr.fmuladd(%v154, %v155, %v153) : (f32, f32, f32) -> f32
llvm.store %v156, %v133 : f32, !llvm.ptr
%v157 = arith.addi %v152, %v149 : index
cf.br ^b12(%v157 : index)
^b11(%v158: index):
%v159 = llvm.load %v133 : !llvm.ptr -> f32
func.return %v159 : f32
}
func.func @main() -> i32 {
%v160 = llvm.mlir.constant(1 : i64) : i64
%v161 = llvm.alloca %v160 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v162 = llvm.mlir.constant(1 : i64) : i64
%v163 = llvm.alloca %v162 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v164 = llvm.mlir.constant(1 : i64) : i64
%v165 = llvm.alloca %v164 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v166 = llvm.mlir.constant(1 : i64) : i64
%v167 = llvm.alloca %v166 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v168 = llvm.mlir.constant(1 : i64) : i64
%v169 = llvm.alloca %v168 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v170 = llvm.mlir.constant(1 : i64) : i64
%v171 = llvm.alloca %v170 x !llvm.array<4 x i32> : (i64) -> !llvm.ptr
%v172 = llvm.mlir.constant(1 : i64) : i64
%v173 = llvm.alloca %v172 x !llvm.array<3 x i32> : (i64) -> !llvm.ptr
%v174 = llvm.mlir.constant(1 : i64) : i64
%v175 = llvm.alloca %v174 x i32 : (i64) -> !llvm.ptr
%v176 = arith.constant 4 : i32
%v177 = func.call @make(%v176) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v178 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v179 = llvm.extractvalue %v177[0] : !llvm.struct<(!llvm.ptr, i64)>
%v180 = llvm.insertvalue %v179, %v178[0] : !llvm.struct<(!llvm.ptr, i64)>
%v181 = llvm.extractvalue %v177[1] : !llvm.struct<(!llvm.ptr, i64)>
%v182 = llvm.insertvalue %v181, %v180[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v182, %v161 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v183 = llvm.load %v161 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v183, %v163 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v184 = llvm.load %v163 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v185 = arith.constant 2.5 : f64
func.call @fill(%v184, %v185) : (!llvm.struct<(!llvm.ptr, i64)>, f64) -> ()
%v186 = llvm.load %v163 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v187 = llvm.extractvalue %v186[0] : !llvm.struct<(!llvm.ptr, i64)>
%v188 = arith.constant 1 : i32
%v189 = arith.constant 3 : i32
%v190 = arith.extsi %v188 : i32 to i64
%v191 = arith.extsi %v189 : i32 to i64
%v192 = llvm.getelementptr %v187[%v190] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v193 = arith.subi %v191, %v190 : i64
%v194 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v195 = llvm.insertvalue %v192, %v194[0] : !llvm.struct<(!llvm.ptr, i64)>
%v196 = llvm.insertvalue %v193, %v195[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v196, %v165 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v197 = arith.constant 2 : i32
%v198 = func.call @make(%v197) : (i32) -> !llvm.struct<(!llvm.ptr, i64)>
%v199 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v200 = llvm.extractvalue %v198[0] : !llvm.struct<(!llvm.ptr, i64)>
%v201 = llvm.insertvalue %v200, %v199[0] : !llvm.struct<(!llvm.ptr, i64)>
%v202 = llvm.extractvalue %v198[1] : !llvm.struct<(!llvm.ptr, i64)>
%v203 = llvm.insertvalue %v202, %v201[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v203, %v167 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v204 = llvm.load %v167 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v204, %v169 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v205 = llvm.load %v163 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v205, %v169 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v206 = llvm.load %v165 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v207 = func.call @total(%v206) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v208 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v209 = llvm.call @printf(%v208, %v207) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v210 = arith.constant 0 : i32
%v211 = llvm.load %v169 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v212 = llvm.extractvalue %v211[1] : !llvm.struct<(!llvm.ptr, i64)>
%v213 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v214 = llvm.call @printf(%v213, %v212) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v215 = arith.constant 0 : i32
%v216 = llvm.load %v163 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v217 = llvm.extractvalue %v216[0] : !llvm.struct<(!llvm.ptr, i64)>
%v218 = arith.constant 0 : i32
%v219 = arith.constant 2 : i32
%v220 = arith.extsi %v218 : i32 to i64
%v221 = arith.extsi %v219 : i32 to i64
%v222 = llvm.getelementptr %v217[%v220] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v223 = arith.subi %v221, %v220 : i64
%v224 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v225 = llvm.insertvalue %v222, %v224[0] : !llvm.struct<(!llvm.ptr, i64)>
%v226 = llvm.insertvalue %v223, %v225[1] : !llvm.struct<(!llvm.ptr, i64)>
%v227 = func.call @total(%v226) : (!llvm.struct<(!llvm.ptr, i64)>) -> f64
%v228 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v229 = llvm.call @printf(%v228, %v227) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v230 = arith.constant 0 : i32
%v231 = arith.constant 7 : i32
%v232 = arith.constant 0 : index
%v233 = arith.constant 4 : index
%v234 = arith.constant 1 : index
%v235 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v235) : (i64) -> ()
scf.for %v236 = %v232 to %v233 step %v234 {
%v237 = arith.index_cast %v236 : index to i64
%v238 = llvm.getelementptr %v171[0, %v237] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
llvm.store %v231, %v238 : i32, !llvm.ptr
}
%v239 = arith.constant 2 : i32
%v240 = arith.extsi %v239 : i32 to i64
%v241 = llvm.getelementptr %v171[0, %v240] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v242 = llvm.load %v241 : !llvm.ptr -> i32
%v243 = arith.constant 7 : i32
%v244 = arith.constant 0 : index
%v245 = arith.constant 4 : index
%v246 = arith.constant 1 : index
%v247 = memref.alloca() : memref<4xi32>
scf.for %v248 = %v244 to %v245 step %v246 {
memref.store %v243, %v247[%v248] : memref<4xi32>
}
%v249 = memref.extract_aligned_pointer_as_index %v247 : memref<4xi32> -> index
%v250 = arith.index_cast %v249 : index to i64
%v251 = llvm.inttoptr %v250 : i64 to !llvm.ptr
%v252 = arith.constant 0 : index
%v253 = memref.dim %v247, %v252 : memref<4xi32>
%v254 = arith.index_cast %v253 : index to i64
%v255 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v256 = llvm.insertvalue %v251, %v255[0] : !llvm.struct<(!llvm.ptr, i64)>
%v257 = llvm.insertvalue %v254, %v256[1] : !llvm.struct<(!llvm.ptr, i64)>
%v258 = func.call @first4(%v257) : (!llvm.struct<(!llvm.ptr, i64)>) -> i32
%v259 = arith.addi %v242, %v258 : i32
%v260 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v261 = llvm.call @printf(%v260, %v259) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v262 = arith.constant 0 : i32
%v263 = arith.constant 8 : i32
%v264 = arith.index_cast %v263 : i32 to index
%v265 = memref.alloc(%v264) : memref<?xf32>
%v266 = arith.constant 0.0 : f32
%v267 = arith.constant 0 : index
%v268 = arith.constant 1 : index
scf.for %v269 = %v267 to %v264 step %v268 {
memref.store %v266, %v265[%v269] : memref<?xf32>
}
%v270 = arith.constant 8 : i32
%v271 = arith.index_cast %v270 : i32 to index
%v272 = memref.alloc(%v271) : memref<?xf32>
%v273 = arith.constant 0.0 : f32
%v274 = arith.constant 0 : index
%v275 = arith.constant 1 : index
scf.for %v276 = %v274 to %v271 step %v275 {
memref.store %v273, %v272[%v276] : memref<?xf32>
}
%v277 = arith.constant 0 : i32
%v278 = arith.constant 8 : i32
%v279 = arith.index_cast %v277 : i32 to index
%v280 = arith.index_cast %v278 : i32 to index
%v281 = arith.constant 1 : index
cf.br ^b14(%v279 : index)
^b14(%v282: index):
%v283 = arith.cmpi slt, %v282, %v280 : index
cf.cond_br %v283, ^b15(%v282 : index), ^b16(%v282 : index)
^b15(%v284: index):
%v285 = arith.constant 1.5 : f64
%v286 = arith.truncf %v285 : f64 to f32
memref.store %v286, %v272[%v284] : memref<?xf32>
%v287 = arith.constant 2.0 : f64
%v288 = arith.truncf %v287 : f64 to f32
memref.store %v288, %v265[%v284] : memref<?xf32>
%v289 = arith.addi %v284, %v281 : index
cf.br ^b14(%v289 : index)
^b16(%v290: index):
%v291 = arith.constant 8 : i32
%v292 = arith.constant 0.5 : f64
%v293 = arith.truncf %v292 : f64 to f32
func.call @scale(%v265, %v272, %v291, %v293) : (memref<?xf32>, memref<?xf32>, i32, f32) -> ()
%v294 = arith.constant 3 : i32
%v295 = arith.index_cast %v294 : i32 to index
%v296 = memref.load %v265[%v295] : memref<?xf32>
%v297 = arith.extf %v296 : f32 to f64
%v298 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v299 = llvm.call @printf(%v298, %v297) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v300 = arith.constant 0 : i32
%v301 = arith.constant 1.0 : f64
%v302 = arith.constant 2.0 : f64
%v303 = arith.constant 3.0 : f64
%v304 = arith.truncf %v301 : f64 to f32
%v305 = arith.truncf %v302 : f64 to f32
%v306 = arith.truncf %v303 : f64 to f32
%v307 = memref.alloca() : memref<3xf32>
%v308 = arith.constant 0 : index
memref.store %v304, %v307[%v308] : memref<3xf32>
%v309 = arith.constant 1 : index
memref.store %v305, %v307[%v309] : memref<3xf32>
%v310 = arith.constant 2 : index
memref.store %v306, %v307[%v310] : memref<3xf32>
%v311 = arith.constant 4.0 : f64
%v312 = arith.constant 5.0 : f64
%v313 = arith.constant 6.0 : f64
%v314 = arith.truncf %v311 : f64 to f32
%v315 = arith.truncf %v312 : f64 to f32
%v316 = arith.truncf %v313 : f64 to f32
%v317 = memref.alloca() : memref<3xf32>
%v318 = arith.constant 0 : index
memref.store %v314, %v317[%v318] : memref<3xf32>
%v319 = arith.constant 1 : index
memref.store %v315, %v317[%v319] : memref<3xf32>
%v320 = arith.constant 2 : index
memref.store %v316, %v317[%v320] : memref<3xf32>
%v321 = arith.constant 3 : i32
%v322 = memref.cast %v307 : memref<3xf32> to memref<?xf32>
%v323 = memref.cast %v317 : memref<3xf32> to memref<?xf32>
%v324 = func.call @dot(%v322, %v323, %v321) : (memref<?xf32>, memref<?xf32>, i32) -> f32
%v325 = arith.extf %v324 : f32 to f64
%v326 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v327 = llvm.call @printf(%v326, %v325) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v328 = arith.constant 0 : i32
%v329 = arith.constant 1 : i32
%v330 = arith.constant 2 : i32
%v331 = arith.constant 3 : i32
%v332 = arith.constant 12 : i64
func.call @flow_mem_note_stack(%v332) : (i64) -> ()
%v333 = llvm.mlir.zero : !llvm.array<3 x i32>
llvm.store %v333, %v173 : !llvm.array<3 x i32>, !llvm.ptr
%v334 = llvm.mlir.constant(0 : i64) : i64
%v335 = llvm.getelementptr %v173[0, %v334] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v329, %v335 : i32, !llvm.ptr
%v336 = llvm.mlir.constant(1 : i64) : i64
%v337 = llvm.getelementptr %v173[0, %v336] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v330, %v337 : i32, !llvm.ptr
%v338 = llvm.mlir.constant(2 : i64) : i64
%v339 = llvm.getelementptr %v173[0, %v338] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
llvm.store %v331, %v339 : i32, !llvm.ptr
%v340 = arith.constant 0 : i32
llvm.store %v340, %v175 : i32, !llvm.ptr
%v341 = arith.constant 0 : i32
%v342 = arith.extsi %v341 : i32 to i64
%v343 = llvm.getelementptr %v173[0, %v342] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v344 = llvm.load %v343 : !llvm.ptr -> i32
%v345 = arith.constant 1 : i32
%v346 = arith.cmpi eq, %v344, %v345 : i32
%v347 = arith.constant 1 : i32
%v348 = arith.extsi %v347 : i32 to i64
%v349 = llvm.getelementptr %v173[0, %v348] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v350 = llvm.load %v349 : !llvm.ptr -> i32
%v351 = arith.constant 2 : i32
%v352 = arith.extsi %v351 : i32 to i64
%v353 = llvm.getelementptr %v173[0, %v352] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i32>
%v354 = llvm.load %v353 : !llvm.ptr -> i32
cf.cond_br %v346, ^b17, ^b18
^b17:
%v355 = arith.addi %v350, %v354 : i32
llvm.store %v355, %v175 : i32, !llvm.ptr
cf.br ^b19
^b18:
%v356 = arith.constant 99 : i32
llvm.store %v356, %v175 : i32, !llvm.ptr
cf.br ^b19
^b19:
%v357 = llvm.load %v175 : !llvm.ptr -> i32
%v358 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v359 = llvm.call @printf(%v358, %v357) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v360 = arith.constant 0 : i32
%v361 = llvm.mlir.addressof @K : !llvm.ptr
%v362 = llvm.load %v361 : !llvm.ptr -> i32
%v363 = llvm.mlir.addressof @MASK : !llvm.ptr
%v364 = llvm.load %v363 : !llvm.ptr -> i32
%v365 = arith.addi %v362, %v364 : i32
%v366 = llvm.mlir.addressof @counter : !llvm.ptr
%v367 = llvm.load %v366 : !llvm.ptr -> i32
%v368 = arith.addi %v365, %v367 : i32
%v369 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v370 = llvm.call @printf(%v369, %v368) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v371 = arith.constant 0 : i32
%v372 = llvm.mlir.addressof @NEG : !llvm.ptr
%v373 = llvm.load %v372 : !llvm.ptr -> i64
%v374 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v375 = llvm.call @printf(%v374, %v373) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v376 = arith.constant 0 : i32
%v377 = arith.constant 1.5 : f64
%v378 = arith.constant 2.0 : f64
%v379 = arith.mulf %v377, %v378 : f64
%v380 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v381 = llvm.call @printf(%v380, %v379) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v382 = arith.constant 0 : i32
%v383 = arith.constant 0 : i32
func.return %v383 : i32
}
}
