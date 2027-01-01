module {
func.func private @malloc(i64) -> !llvm.ptr
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @free(!llvm.ptr) -> ()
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
%name = llvm.mlir.addressof @str_6 : !llvm.ptr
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
%hdr = llvm.mlir.addressof @str_7 : !llvm.ptr
%h = llvm.call @printf(%hdr) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%g_flow_mem_alloc_count = llvm.mlir.addressof @flow_mem_alloc_count : !llvm.ptr
%v_flow_mem_alloc_count = llvm.load %g_flow_mem_alloc_count : !llvm.ptr -> i64
%f_flow_mem_alloc_count = llvm.mlir.addressof @str_8 : !llvm.ptr
%w_flow_mem_alloc_count = llvm.call @printf(%f_flow_mem_alloc_count, %v_flow_mem_alloc_count) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_alloc_bytes = llvm.mlir.addressof @flow_mem_alloc_bytes : !llvm.ptr
%v_flow_mem_alloc_bytes = llvm.load %g_flow_mem_alloc_bytes : !llvm.ptr -> i64
%f_flow_mem_alloc_bytes = llvm.mlir.addressof @str_9 : !llvm.ptr
%w_flow_mem_alloc_bytes = llvm.call @printf(%f_flow_mem_alloc_bytes, %v_flow_mem_alloc_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_peak_live = llvm.mlir.addressof @flow_mem_peak_live : !llvm.ptr
%v_flow_mem_peak_live = llvm.load %g_flow_mem_peak_live : !llvm.ptr -> i64
%f_flow_mem_peak_live = llvm.mlir.addressof @str_10 : !llvm.ptr
%w_flow_mem_peak_live = llvm.call @printf(%f_flow_mem_peak_live, %v_flow_mem_peak_live) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_temp_bytes = llvm.mlir.addressof @flow_mem_temp_bytes : !llvm.ptr
%v_flow_mem_temp_bytes = llvm.load %g_flow_mem_temp_bytes : !llvm.ptr -> i64
%f_flow_mem_temp_bytes = llvm.mlir.addressof @str_11 : !llvm.ptr
%w_flow_mem_temp_bytes = llvm.call @printf(%f_flow_mem_temp_bytes, %v_flow_mem_temp_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_copy_bytes = llvm.mlir.addressof @flow_mem_copy_bytes : !llvm.ptr
%v_flow_mem_copy_bytes = llvm.load %g_flow_mem_copy_bytes : !llvm.ptr -> i64
%f_flow_mem_copy_bytes = llvm.mlir.addressof @str_12 : !llvm.ptr
%w_flow_mem_copy_bytes = llvm.call @printf(%f_flow_mem_copy_bytes, %v_flow_mem_copy_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_stack_bytes = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%v_flow_mem_stack_bytes = llvm.load %g_flow_mem_stack_bytes : !llvm.ptr -> i64
%f_flow_mem_stack_bytes = llvm.mlir.addressof @str_13 : !llvm.ptr
%w_flow_mem_stack_bytes = llvm.call @printf(%f_flow_mem_stack_bytes, %v_flow_mem_stack_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_arena_bytes = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%v_flow_mem_arena_bytes = llvm.load %g_flow_mem_arena_bytes : !llvm.ptr -> i64
%f_flow_mem_arena_bytes = llvm.mlir.addressof @str_14 : !llvm.ptr
%w_flow_mem_arena_bytes = llvm.call @printf(%f_flow_mem_arena_bytes, %v_flow_mem_arena_bytes) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%sp = llvm.mlir.addressof @flow_mem_stack_bytes : !llvm.ptr
%sv = llvm.load %sp : !llvm.ptr -> i64
%ap = llvm.mlir.addressof @flow_mem_arena_bytes : !llvm.ptr
%av = llvm.load %ap : !llvm.ptr -> i64
%promo = arith.addi %sv, %av : i64
%pf = llvm.mlir.addressof @str_15 : !llvm.ptr
%ph = llvm.call @printf(%pf, %promo) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_map_overflow = llvm.mlir.addressof @flow_mem_map_overflow : !llvm.ptr
%v_flow_mem_map_overflow = llvm.load %g_flow_mem_map_overflow : !llvm.ptr -> i64
%f_flow_mem_map_overflow = llvm.mlir.addressof @str_16 : !llvm.ptr
%w_flow_mem_map_overflow = llvm.call @printf(%f_flow_mem_map_overflow, %v_flow_mem_map_overflow) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%g_flow_mem_site_concat = llvm.mlir.addressof @flow_mem_site_concat : !llvm.ptr
%v_flow_mem_site_concat = llvm.load %g_flow_mem_site_concat : !llvm.ptr -> i64
%f_flow_mem_site_concat = llvm.mlir.addressof @str_17 : !llvm.ptr
%w_flow_mem_site_concat = llvm.call @printf(%f_flow_mem_site_concat, %v_flow_mem_site_concat) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
scf.yield
}
func.return
}
llvm.func @printf(!llvm.ptr, ...) -> i32
llvm.mlir.global internal constant @str_0("(%f + %f j)\0A\00") {addr_space = 0 : i32} : !llvm.array<13 x i8>
llvm.mlir.global internal constant @str_1("(%f + %f j)\00") {addr_space = 0 : i32} : !llvm.array<12 x i8>
llvm.mlir.global internal constant @str_2(" \00") {addr_space = 0 : i32} : !llvm.array<2 x i8>
llvm.mlir.global internal constant @str_3("parts %f %f abs %f\0A\00") {addr_space = 0 : i32} : !llvm.array<20 x i8>
llvm.mlir.global internal constant @str_4("compare ok\0A\00") {addr_space = 0 : i32} : !llvm.array<12 x i8>
llvm.mlir.global internal constant @str_5("phasor %f %f tag %d\0A\00") {addr_space = 0 : i32} : !llvm.array<21 x i8>
llvm.mlir.global internal constant @str_6("FLOW_MEM_PROFILE\00") {addr_space = 0 : i32} : !llvm.array<17 x i8>
llvm.mlir.global internal constant @str_7("\0A=== Flow memory profile (#740) ===\0A\00") {addr_space = 0 : i32} : !llvm.array<37 x i8>
llvm.mlir.global internal constant @str_8("allocations: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_9("heap_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_10("peak_live_heap: %lld\0A\00") {addr_space = 0 : i32} : !llvm.array<22 x i8>
llvm.mlir.global internal constant @str_11("temp_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<18 x i8>
llvm.mlir.global internal constant @str_12("copies: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<14 x i8>
llvm.mlir.global internal constant @str_13("stack_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_14("arena_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
llvm.mlir.global internal constant @str_15("promotion_bytes: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<23 x i8>
llvm.mlir.global internal constant @str_16("live_map_overflow: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<25 x i8>
llvm.mlir.global internal constant @str_17("site_concat: %llu\0A\00") {addr_space = 0 : i32} : !llvm.array<19 x i8>
// Struct: Phasor
// Fields:
//   z: !llvm.struct<(f64, f64)>
//   tag: i32
func.func @rotate(%arg0: !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, %arg1: !llvm.struct<(f64, f64)>) -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v5 = llvm.mlir.constant(1 : i64) : i64
%v6 = llvm.alloca %v5 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v7 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v8 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v9 = llvm.insertvalue %v8, %v7[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v10 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v11 = llvm.insertvalue %v10, %v9[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v11, %v2 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v12 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v13 = llvm.extractvalue %arg1[0] : !llvm.struct<(f64, f64)>
%v14 = llvm.insertvalue %v13, %v12[0] : !llvm.struct<(f64, f64)>
%v15 = llvm.extractvalue %arg1[1] : !llvm.struct<(f64, f64)>
%v16 = llvm.insertvalue %v15, %v14[1] : !llvm.struct<(f64, f64)>
llvm.store %v16, %v4 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v17 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v18 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v19 = llvm.getelementptr %v2[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v20 = llvm.load %v19 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v21 = llvm.load %v4 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v22 = llvm.extractvalue %v20[0] : !llvm.struct<(f64, f64)>
%v23 = llvm.extractvalue %v20[1] : !llvm.struct<(f64, f64)>
%v24 = llvm.extractvalue %v21[0] : !llvm.struct<(f64, f64)>
%v25 = llvm.extractvalue %v21[1] : !llvm.struct<(f64, f64)>
%v26 = arith.mulf %v22, %v24 : f64
%v27 = arith.mulf %v23, %v25 : f64
%v28 = arith.mulf %v22, %v25 : f64
%v29 = arith.mulf %v23, %v24 : f64
%v30 = arith.subf %v26, %v27 : f64
%v31 = arith.addf %v28, %v29 : f64
%v32 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v33 = llvm.insertvalue %v30, %v32[0] : !llvm.struct<(f64, f64)>
%v34 = llvm.insertvalue %v31, %v33[1] : !llvm.struct<(f64, f64)>
%v35 = llvm.insertvalue %v34, %v17[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v36 = llvm.load %v2 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v37 = llvm.getelementptr %v2[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v38 = llvm.load %v37 : !llvm.ptr -> i32
%v39 = arith.constant 1 : i32
%v40 = arith.addi %v38, %v39 : i32
%v41 = llvm.insertvalue %v40, %v35[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v42 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v43 = llvm.extractvalue %v41[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v44 = llvm.insertvalue %v43, %v42[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v45 = llvm.extractvalue %v41[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v46 = llvm.insertvalue %v45, %v44[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v46, %v6 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v47 = llvm.load %v6 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
func.return %v47 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
}
func.func @sum(%arg0: !llvm.ptr, %arg1: i32) -> !llvm.struct<(f32, f32)> {
%v48 = llvm.mlir.constant(1 : i64) : i64
%v49 = llvm.alloca %v48 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v50 = llvm.mlir.constant(1 : i64) : i64
%v51 = llvm.alloca %v50 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v52 = arith.constant 0.0 : f64
%v53 = arith.constant 0.0 : f64
%v54 = arith.truncf %v52 : f64 to f32
%v55 = arith.truncf %v53 : f64 to f32
%v56 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v57 = llvm.insertvalue %v54, %v56[0] : !llvm.struct<(f32, f32)>
%v58 = llvm.insertvalue %v55, %v57[1] : !llvm.struct<(f32, f32)>
llvm.store %v58, %v49 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v59 = arith.constant 0 : i32
%v60 = arith.index_cast %v59 : i32 to index
%v61 = arith.index_cast %arg1 : i32 to index
%v62 = arith.cmpi sle, %v60, %v61 : index
cf.cond_br %v62, ^b1, ^b2
^b1:
%v63 = arith.constant 1 : index
cf.br ^b3(%v60 : index)
^b3(%v64: index):
%v65 = arith.cmpi slt, %v64, %v61 : index
cf.cond_br %v65, ^b4(%v64 : index), ^b5(%v64 : index)
^b4(%v66: index):
%v67 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v68 = arith.index_cast %v66 : index to i64
%v69 = llvm.getelementptr %arg0[%v68] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
%v70 = llvm.load %v69 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v71 = llvm.extractvalue %v67[0] : !llvm.struct<(f32, f32)>
%v72 = llvm.extractvalue %v67[1] : !llvm.struct<(f32, f32)>
%v73 = llvm.extractvalue %v70[0] : !llvm.struct<(f32, f32)>
%v74 = llvm.extractvalue %v70[1] : !llvm.struct<(f32, f32)>
%v75 = arith.addf %v71, %v73 : f32
%v76 = arith.addf %v72, %v74 : f32
%v77 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v78 = llvm.insertvalue %v75, %v77[0] : !llvm.struct<(f32, f32)>
%v79 = llvm.insertvalue %v76, %v78[1] : !llvm.struct<(f32, f32)>
llvm.store %v79, %v49 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v80 = arith.addi %v66, %v63 : index
cf.br ^b3(%v80 : index)
^b2:
%v81 = arith.constant -1 : index
cf.br ^b6(%v60 : index)
^b6(%v82: index):
%v83 = arith.cmpi sgt, %v82, %v61 : index
cf.cond_br %v83, ^b7(%v82 : index), ^b5(%v82 : index)
^b7(%v84: index):
%v85 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v86 = arith.index_cast %v84 : index to i64
%v87 = llvm.getelementptr %arg0[%v86] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
%v88 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v89 = llvm.extractvalue %v85[0] : !llvm.struct<(f32, f32)>
%v90 = llvm.extractvalue %v85[1] : !llvm.struct<(f32, f32)>
%v91 = llvm.extractvalue %v88[0] : !llvm.struct<(f32, f32)>
%v92 = llvm.extractvalue %v88[1] : !llvm.struct<(f32, f32)>
%v93 = arith.addf %v89, %v91 : f32
%v94 = arith.addf %v90, %v92 : f32
%v95 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v96 = llvm.insertvalue %v93, %v95[0] : !llvm.struct<(f32, f32)>
%v97 = llvm.insertvalue %v94, %v96[1] : !llvm.struct<(f32, f32)>
llvm.store %v97, %v49 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v98 = arith.addi %v84, %v81 : index
cf.br ^b6(%v98 : index)
^b5(%v99: index):
%v100 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v101 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v102 = llvm.extractvalue %v100[0] : !llvm.struct<(f32, f32)>
%v103 = llvm.insertvalue %v102, %v101[0] : !llvm.struct<(f32, f32)>
%v104 = llvm.extractvalue %v100[1] : !llvm.struct<(f32, f32)>
%v105 = llvm.insertvalue %v104, %v103[1] : !llvm.struct<(f32, f32)>
llvm.store %v105, %v51 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v106 = llvm.load %v51 : !llvm.ptr -> !llvm.struct<(f32, f32)>
func.return %v106 : !llvm.struct<(f32, f32)>
}
func.func @main() -> i32 {
%v107 = llvm.mlir.constant(1 : i64) : i64
%v108 = llvm.alloca %v107 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v109 = llvm.mlir.constant(1 : i64) : i64
%v110 = llvm.alloca %v109 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v111 = llvm.mlir.constant(1 : i64) : i64
%v112 = llvm.alloca %v111 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v113 = llvm.mlir.constant(1 : i64) : i64
%v114 = llvm.alloca %v113 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v115 = llvm.mlir.constant(1 : i64) : i64
%v116 = llvm.alloca %v115 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v117 = llvm.mlir.constant(1 : i64) : i64
%v118 = llvm.alloca %v117 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v119 = llvm.mlir.constant(1 : i64) : i64
%v120 = llvm.alloca %v119 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v121 = llvm.mlir.constant(1 : i64) : i64
%v122 = llvm.alloca %v121 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v123 = llvm.mlir.constant(1 : i64) : i64
%v124 = llvm.alloca %v123 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v125 = llvm.mlir.constant(1 : i64) : i64
%v126 = llvm.alloca %v125 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v127 = llvm.mlir.constant(1 : i64) : i64
%v128 = llvm.alloca %v127 x !llvm.array<3 x !llvm.struct<(f32, f32)>> : (i64) -> !llvm.ptr
%v129 = llvm.mlir.constant(1 : i64) : i64
%v130 = llvm.alloca %v129 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v131 = llvm.mlir.constant(1 : i64) : i64
%v132 = llvm.alloca %v131 x !llvm.array<2 x !llvm.struct<(f32, f32)>> : (i64) -> !llvm.ptr
%v133 = llvm.mlir.constant(1 : i64) : i64
%v134 = llvm.alloca %v133 x !llvm.ptr : (i64) -> !llvm.ptr
%v135 = arith.constant 3.0 : f64
%v136 = arith.constant 4.0 : f64
%v137 = arith.truncf %v135 : f64 to f32
%v138 = arith.truncf %v136 : f64 to f32
%v139 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v140 = llvm.insertvalue %v137, %v139[0] : !llvm.struct<(f32, f32)>
%v141 = llvm.insertvalue %v138, %v140[1] : !llvm.struct<(f32, f32)>
llvm.store %v141, %v108 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v142 = arith.constant 1.0 : f64
%v143 = arith.constant 2.0 : f64
%v144 = arith.truncf %v142 : f64 to f32
%v145 = arith.truncf %v143 : f64 to f32
%v146 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v147 = llvm.insertvalue %v144, %v146[0] : !llvm.struct<(f32, f32)>
%v148 = llvm.insertvalue %v145, %v147[1] : !llvm.struct<(f32, f32)>
llvm.store %v148, %v110 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v149 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v150 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v151 = llvm.extractvalue %v149[0] : !llvm.struct<(f32, f32)>
%v152 = llvm.extractvalue %v149[1] : !llvm.struct<(f32, f32)>
%v153 = llvm.extractvalue %v150[0] : !llvm.struct<(f32, f32)>
%v154 = llvm.extractvalue %v150[1] : !llvm.struct<(f32, f32)>
%v155 = arith.addf %v151, %v153 : f32
%v156 = arith.addf %v152, %v154 : f32
%v157 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v158 = llvm.insertvalue %v155, %v157[0] : !llvm.struct<(f32, f32)>
%v159 = llvm.insertvalue %v156, %v158[1] : !llvm.struct<(f32, f32)>
%v160 = llvm.extractvalue %v159[0] : !llvm.struct<(f32, f32)>
%v161 = arith.extf %v160 : f32 to f64
%v162 = llvm.extractvalue %v159[1] : !llvm.struct<(f32, f32)>
%v163 = arith.extf %v162 : f32 to f64
%v164 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v165 = llvm.call @printf(%v164, %v161, %v163) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v166 = arith.constant 0 : i32
%v167 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v168 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v169 = llvm.extractvalue %v167[0] : !llvm.struct<(f32, f32)>
%v170 = llvm.extractvalue %v167[1] : !llvm.struct<(f32, f32)>
%v171 = llvm.extractvalue %v168[0] : !llvm.struct<(f32, f32)>
%v172 = llvm.extractvalue %v168[1] : !llvm.struct<(f32, f32)>
%v173 = arith.subf %v169, %v171 : f32
%v174 = arith.subf %v170, %v172 : f32
%v175 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v176 = llvm.insertvalue %v173, %v175[0] : !llvm.struct<(f32, f32)>
%v177 = llvm.insertvalue %v174, %v176[1] : !llvm.struct<(f32, f32)>
%v178 = llvm.extractvalue %v177[0] : !llvm.struct<(f32, f32)>
%v179 = arith.extf %v178 : f32 to f64
%v180 = llvm.extractvalue %v177[1] : !llvm.struct<(f32, f32)>
%v181 = arith.extf %v180 : f32 to f64
%v182 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v183 = llvm.call @printf(%v182, %v179, %v181) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v184 = arith.constant 0 : i32
%v185 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v186 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v187 = llvm.extractvalue %v185[0] : !llvm.struct<(f32, f32)>
%v188 = llvm.extractvalue %v185[1] : !llvm.struct<(f32, f32)>
%v189 = llvm.extractvalue %v186[0] : !llvm.struct<(f32, f32)>
%v190 = llvm.extractvalue %v186[1] : !llvm.struct<(f32, f32)>
%v191 = arith.mulf %v187, %v189 : f32
%v192 = arith.mulf %v188, %v190 : f32
%v193 = arith.mulf %v187, %v190 : f32
%v194 = arith.mulf %v188, %v189 : f32
%v195 = arith.subf %v191, %v192 : f32
%v196 = arith.addf %v193, %v194 : f32
%v197 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v198 = llvm.insertvalue %v195, %v197[0] : !llvm.struct<(f32, f32)>
%v199 = llvm.insertvalue %v196, %v198[1] : !llvm.struct<(f32, f32)>
%v200 = llvm.extractvalue %v199[0] : !llvm.struct<(f32, f32)>
%v201 = arith.extf %v200 : f32 to f64
%v202 = llvm.extractvalue %v199[1] : !llvm.struct<(f32, f32)>
%v203 = arith.extf %v202 : f32 to f64
%v204 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v205 = llvm.call @printf(%v204, %v201, %v203) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v206 = arith.constant 0 : i32
%v207 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v208 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v209 = llvm.extractvalue %v207[0] : !llvm.struct<(f32, f32)>
%v210 = llvm.extractvalue %v207[1] : !llvm.struct<(f32, f32)>
%v211 = llvm.extractvalue %v208[0] : !llvm.struct<(f32, f32)>
%v212 = llvm.extractvalue %v208[1] : !llvm.struct<(f32, f32)>
%v213 = arith.mulf %v211, %v211 : f32
%v214 = arith.mulf %v212, %v212 : f32
%v215 = arith.addf %v213, %v214 : f32
%v216 = arith.mulf %v209, %v211 : f32
%v217 = arith.mulf %v210, %v212 : f32
%v218 = arith.mulf %v210, %v211 : f32
%v219 = arith.mulf %v209, %v212 : f32
%v220 = arith.addf %v216, %v217 : f32
%v221 = arith.subf %v218, %v219 : f32
%v222 = arith.divf %v220, %v215 : f32
%v223 = arith.divf %v221, %v215 : f32
%v224 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v225 = llvm.insertvalue %v222, %v224[0] : !llvm.struct<(f32, f32)>
%v226 = llvm.insertvalue %v223, %v225[1] : !llvm.struct<(f32, f32)>
%v227 = llvm.extractvalue %v226[0] : !llvm.struct<(f32, f32)>
%v228 = arith.extf %v227 : f32 to f64
%v229 = llvm.extractvalue %v226[1] : !llvm.struct<(f32, f32)>
%v230 = arith.extf %v229 : f32 to f64
%v231 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v232 = llvm.call @printf(%v231, %v228, %v230) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v233 = arith.constant 0 : i32
%v234 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v235 = llvm.extractvalue %v234[0] : !llvm.struct<(f32, f32)>
%v236 = arith.negf %v235 : f32
%v237 = llvm.extractvalue %v234[1] : !llvm.struct<(f32, f32)>
%v238 = arith.negf %v237 : f32
%v239 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v240 = llvm.insertvalue %v236, %v239[0] : !llvm.struct<(f32, f32)>
%v241 = llvm.insertvalue %v238, %v240[1] : !llvm.struct<(f32, f32)>
%v242 = llvm.extractvalue %v241[0] : !llvm.struct<(f32, f32)>
%v243 = arith.extf %v242 : f32 to f64
%v244 = llvm.extractvalue %v241[1] : !llvm.struct<(f32, f32)>
%v245 = arith.extf %v244 : f32 to f64
%v246 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v247 = llvm.call @printf(%v246, %v243, %v245) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v248 = arith.constant 0 : i32
%v249 = arith.constant 2.0 : f64
%v250 = arith.truncf %v249 : f64 to f32
%v251 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v252 = llvm.extractvalue %v251[0] : !llvm.struct<(f32, f32)>
%v253 = llvm.extractvalue %v251[1] : !llvm.struct<(f32, f32)>
%v254 = arith.mulf %v252, %v250 : f32
%v255 = arith.mulf %v253, %v250 : f32
%v256 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v257 = llvm.insertvalue %v254, %v256[0] : !llvm.struct<(f32, f32)>
%v258 = llvm.insertvalue %v255, %v257[1] : !llvm.struct<(f32, f32)>
llvm.store %v258, %v112 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v259 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v260 = llvm.extractvalue %v259[0] : !llvm.struct<(f32, f32)>
%v261 = llvm.extractvalue %v259[1] : !llvm.struct<(f32, f32)>
%v262 = arith.divf %v260, %v250 : f32
%v263 = arith.divf %v261, %v250 : f32
%v264 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v265 = llvm.insertvalue %v262, %v264[0] : !llvm.struct<(f32, f32)>
%v266 = llvm.insertvalue %v263, %v265[1] : !llvm.struct<(f32, f32)>
llvm.store %v266, %v114 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v267 = arith.constant 0.0 : f32
%v268 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v269 = llvm.insertvalue %v250, %v268[0] : !llvm.struct<(f32, f32)>
%v270 = llvm.insertvalue %v267, %v269[1] : !llvm.struct<(f32, f32)>
%v271 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v272 = llvm.extractvalue %v270[0] : !llvm.struct<(f32, f32)>
%v273 = llvm.extractvalue %v270[1] : !llvm.struct<(f32, f32)>
%v274 = llvm.extractvalue %v271[0] : !llvm.struct<(f32, f32)>
%v275 = llvm.extractvalue %v271[1] : !llvm.struct<(f32, f32)>
%v276 = arith.mulf %v272, %v274 : f32
%v277 = arith.mulf %v273, %v275 : f32
%v278 = arith.mulf %v272, %v275 : f32
%v279 = arith.mulf %v273, %v274 : f32
%v280 = arith.subf %v276, %v277 : f32
%v281 = arith.addf %v278, %v279 : f32
%v282 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v283 = llvm.insertvalue %v280, %v282[0] : !llvm.struct<(f32, f32)>
%v284 = llvm.insertvalue %v281, %v283[1] : !llvm.struct<(f32, f32)>
llvm.store %v284, %v116 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v285 = llvm.load %v112 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v286 = llvm.extractvalue %v285[0] : !llvm.struct<(f32, f32)>
%v287 = arith.extf %v286 : f32 to f64
%v288 = llvm.extractvalue %v285[1] : !llvm.struct<(f32, f32)>
%v289 = arith.extf %v288 : f32 to f64
%v290 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v291 = llvm.call @printf(%v290, %v287, %v289) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v292 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v293 = llvm.call @printf(%v292) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v294 = llvm.load %v114 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v295 = llvm.extractvalue %v294[0] : !llvm.struct<(f32, f32)>
%v296 = arith.extf %v295 : f32 to f64
%v297 = llvm.extractvalue %v294[1] : !llvm.struct<(f32, f32)>
%v298 = arith.extf %v297 : f32 to f64
%v299 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v300 = llvm.call @printf(%v299, %v296, %v298) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v301 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v302 = llvm.call @printf(%v301) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v303 = llvm.load %v116 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v304 = llvm.extractvalue %v303[0] : !llvm.struct<(f32, f32)>
%v305 = arith.extf %v304 : f32 to f64
%v306 = llvm.extractvalue %v303[1] : !llvm.struct<(f32, f32)>
%v307 = arith.extf %v306 : f32 to f64
%v308 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v309 = llvm.call @printf(%v308, %v305, %v307) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v310 = arith.constant 0 : i32
%v311 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v312 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v313 = llvm.extractvalue %v312[0] : !llvm.struct<(f32, f32)>
%v314 = llvm.extractvalue %v312[1] : !llvm.struct<(f32, f32)>
%v315 = arith.extf %v313 : f32 to f64
%v316 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v317 = llvm.extractvalue %v316[0] : !llvm.struct<(f32, f32)>
%v318 = llvm.extractvalue %v316[1] : !llvm.struct<(f32, f32)>
%v319 = arith.extf %v318 : f32 to f64
%v320 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v321 = llvm.extractvalue %v320[0] : !llvm.struct<(f32, f32)>
%v322 = llvm.extractvalue %v320[1] : !llvm.struct<(f32, f32)>
%v323 = arith.extf %v321 : f32 to f64
%v324 = arith.extf %v322 : f32 to f64
%v325 = arith.mulf %v323, %v323 : f64
%v326 = arith.mulf %v324, %v324 : f64
%v327 = arith.addf %v325, %v326 : f64
%v328 = math.sqrt %v327 : f64
%v329 = arith.truncf %v328 : f64 to f32
%v330 = arith.extf %v329 : f32 to f64
%v331 = llvm.call @printf(%v311, %v315, %v319, %v330) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64, f64) -> i32
%v332 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v333 = llvm.extractvalue %v332[0] : !llvm.struct<(f32, f32)>
%v334 = llvm.extractvalue %v332[1] : !llvm.struct<(f32, f32)>
%v335 = arith.negf %v334 : f32
%v336 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v337 = llvm.insertvalue %v333, %v336[0] : !llvm.struct<(f32, f32)>
%v338 = llvm.insertvalue %v335, %v337[1] : !llvm.struct<(f32, f32)>
%v339 = llvm.extractvalue %v338[0] : !llvm.struct<(f32, f32)>
%v340 = arith.extf %v339 : f32 to f64
%v341 = llvm.extractvalue %v338[1] : !llvm.struct<(f32, f32)>
%v342 = arith.extf %v341 : f32 to f64
%v343 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v344 = llvm.call @printf(%v343, %v340, %v342) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v345 = arith.constant 0 : i32
%v346 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v347 = arith.constant 3.0 : f64
%v348 = arith.constant 4.0 : f64
%v349 = arith.truncf %v347 : f64 to f32
%v350 = arith.truncf %v348 : f64 to f32
%v351 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v352 = llvm.insertvalue %v349, %v351[0] : !llvm.struct<(f32, f32)>
%v353 = llvm.insertvalue %v350, %v352[1] : !llvm.struct<(f32, f32)>
%v354 = llvm.extractvalue %v346[0] : !llvm.struct<(f32, f32)>
%v355 = llvm.extractvalue %v346[1] : !llvm.struct<(f32, f32)>
%v356 = llvm.extractvalue %v353[0] : !llvm.struct<(f32, f32)>
%v357 = llvm.extractvalue %v353[1] : !llvm.struct<(f32, f32)>
%v358 = arith.cmpf oeq, %v354, %v356 : f32
%v359 = arith.cmpf oeq, %v355, %v357 : f32
%v360 = arith.andi %v358, %v359 : i1
%v361 = scf.if %v360 -> (i1) {
%v362 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v363 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v364 = llvm.extractvalue %v362[0] : !llvm.struct<(f32, f32)>
%v365 = llvm.extractvalue %v362[1] : !llvm.struct<(f32, f32)>
%v366 = llvm.extractvalue %v363[0] : !llvm.struct<(f32, f32)>
%v367 = llvm.extractvalue %v363[1] : !llvm.struct<(f32, f32)>
%v368 = arith.cmpf une, %v364, %v366 : f32
%v369 = arith.cmpf une, %v365, %v367 : f32
%v370 = arith.ori %v368, %v369 : i1
scf.yield %v370 : i1
} else {
%v371 = arith.constant false
scf.yield %v371 : i1
}
cf.cond_br %v361, ^b8, ^b9
^b8:
%v372 = llvm.mlir.addressof @str_4 : !llvm.ptr
%v373 = llvm.call @printf(%v372) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
cf.br ^b10
^b9:
cf.br ^b10
^b10:
%v374 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v375 = llvm.extractvalue %v374[0] : !llvm.struct<(f32, f32)>
%v376 = llvm.extractvalue %v374[1] : !llvm.struct<(f32, f32)>
%v377 = arith.extf %v375 : f32 to f64
%v378 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v379 = llvm.extractvalue %v378[0] : !llvm.struct<(f32, f32)>
%v380 = llvm.extractvalue %v378[1] : !llvm.struct<(f32, f32)>
%v381 = arith.extf %v380 : f32 to f64
%v382 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v383 = llvm.insertvalue %v377, %v382[0] : !llvm.struct<(f64, f64)>
%v384 = llvm.insertvalue %v381, %v383[1] : !llvm.struct<(f64, f64)>
llvm.store %v384, %v118 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v385 = arith.constant 0.0 : f64
%v386 = arith.constant 0.0 : f64
%v387 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v388 = llvm.insertvalue %v385, %v387[0] : !llvm.struct<(f64, f64)>
%v389 = llvm.insertvalue %v386, %v388[1] : !llvm.struct<(f64, f64)>
%v390 = llvm.extractvalue %v389[0] : !llvm.struct<(f64, f64)>
%v391 = llvm.extractvalue %v389[1] : !llvm.struct<(f64, f64)>
%v392 = math.exp %v390 : f64
%v393 = math.cos %v391 : f64
%v394 = math.sin %v391 : f64
%v395 = arith.mulf %v392, %v393 : f64
%v396 = arith.mulf %v392, %v394 : f64
%v397 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v398 = llvm.insertvalue %v395, %v397[0] : !llvm.struct<(f64, f64)>
%v399 = llvm.insertvalue %v396, %v398[1] : !llvm.struct<(f64, f64)>
llvm.store %v399, %v120 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v400 = llvm.load %v118 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v401 = llvm.load %v120 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v402 = llvm.extractvalue %v400[0] : !llvm.struct<(f64, f64)>
%v403 = llvm.extractvalue %v400[1] : !llvm.struct<(f64, f64)>
%v404 = llvm.extractvalue %v401[0] : !llvm.struct<(f64, f64)>
%v405 = llvm.extractvalue %v401[1] : !llvm.struct<(f64, f64)>
%v406 = arith.mulf %v402, %v404 : f64
%v407 = arith.mulf %v403, %v405 : f64
%v408 = arith.mulf %v402, %v405 : f64
%v409 = arith.mulf %v403, %v404 : f64
%v410 = arith.subf %v406, %v407 : f64
%v411 = arith.addf %v408, %v409 : f64
%v412 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v413 = llvm.insertvalue %v410, %v412[0] : !llvm.struct<(f64, f64)>
%v414 = llvm.insertvalue %v411, %v413[1] : !llvm.struct<(f64, f64)>
%v415 = llvm.extractvalue %v414[0] : !llvm.struct<(f64, f64)>
%v416 = llvm.extractvalue %v414[1] : !llvm.struct<(f64, f64)>
%v417 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v418 = llvm.call @printf(%v417, %v415, %v416) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v419 = arith.constant 0 : i32
%v420 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v421 = llvm.extractvalue %v420[0] : !llvm.struct<(f32, f32)>
%v422 = arith.extf %v421 : f32 to f64
%v423 = llvm.extractvalue %v420[1] : !llvm.struct<(f32, f32)>
%v424 = arith.extf %v423 : f32 to f64
%v425 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v426 = llvm.insertvalue %v422, %v425[0] : !llvm.struct<(f64, f64)>
%v427 = llvm.insertvalue %v424, %v426[1] : !llvm.struct<(f64, f64)>
llvm.store %v427, %v122 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v428 = llvm.load %v122 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v429 = llvm.extractvalue %v428[0] : !llvm.struct<(f64, f64)>
%v430 = llvm.extractvalue %v428[1] : !llvm.struct<(f64, f64)>
%v431 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v432 = llvm.call @printf(%v431, %v429, %v430) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v433 = arith.constant 0 : i32
%v434 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v435 = arith.constant 1.0 : f64
%v436 = arith.constant 0.0 : f64
%v437 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v438 = llvm.insertvalue %v435, %v437[0] : !llvm.struct<(f64, f64)>
%v439 = llvm.insertvalue %v436, %v438[1] : !llvm.struct<(f64, f64)>
%v440 = llvm.insertvalue %v439, %v434[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v441 = arith.constant 0 : i32
%v442 = llvm.insertvalue %v441, %v440[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v443 = arith.constant 0.0 : f64
%v444 = arith.constant 1.0 : f64
%v445 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v446 = llvm.insertvalue %v443, %v445[0] : !llvm.struct<(f64, f64)>
%v447 = llvm.insertvalue %v444, %v446[1] : !llvm.struct<(f64, f64)>
%v448 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v449 = llvm.extractvalue %v442[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v450 = llvm.insertvalue %v449, %v448[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v451 = llvm.extractvalue %v442[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v452 = llvm.insertvalue %v451, %v450[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v453 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v454 = llvm.extractvalue %v447[0] : !llvm.struct<(f64, f64)>
%v455 = llvm.insertvalue %v454, %v453[0] : !llvm.struct<(f64, f64)>
%v456 = llvm.extractvalue %v447[1] : !llvm.struct<(f64, f64)>
%v457 = llvm.insertvalue %v456, %v455[1] : !llvm.struct<(f64, f64)>
%v458 = func.call @rotate(%v452, %v457) : (!llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.struct<(f64, f64)>) -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v459 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v460 = llvm.extractvalue %v458[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v461 = llvm.insertvalue %v460, %v459[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v462 = llvm.extractvalue %v458[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v463 = llvm.insertvalue %v462, %v461[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v463, %v124 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v464 = llvm.load %v124 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v464, %v126 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v465 = llvm.mlir.addressof @str_5 : !llvm.ptr
%v466 = llvm.load %v126 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v467 = llvm.getelementptr %v126[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v468 = llvm.load %v467 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v469 = llvm.extractvalue %v468[0] : !llvm.struct<(f64, f64)>
%v470 = llvm.extractvalue %v468[1] : !llvm.struct<(f64, f64)>
%v471 = llvm.load %v126 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v472 = llvm.getelementptr %v126[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v473 = llvm.load %v472 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v474 = llvm.extractvalue %v473[0] : !llvm.struct<(f64, f64)>
%v475 = llvm.extractvalue %v473[1] : !llvm.struct<(f64, f64)>
%v476 = llvm.load %v126 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v477 = llvm.getelementptr %v126[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v478 = llvm.load %v477 : !llvm.ptr -> i32
%v479 = llvm.call @printf(%v465, %v469, %v475, %v478) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64, i32) -> i32
%v480 = arith.constant 1.0 : f64
%v481 = arith.constant 1.0 : f64
%v482 = arith.truncf %v480 : f64 to f32
%v483 = arith.truncf %v481 : f64 to f32
%v484 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v485 = llvm.insertvalue %v482, %v484[0] : !llvm.struct<(f32, f32)>
%v486 = llvm.insertvalue %v483, %v485[1] : !llvm.struct<(f32, f32)>
%v487 = arith.constant 2.0 : f64
%v488 = arith.constant 1.0 : f64
%v489 = arith.negf %v488 : f64
%v490 = arith.truncf %v487 : f64 to f32
%v491 = arith.truncf %v489 : f64 to f32
%v492 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v493 = llvm.insertvalue %v490, %v492[0] : !llvm.struct<(f32, f32)>
%v494 = llvm.insertvalue %v491, %v493[1] : !llvm.struct<(f32, f32)>
%v495 = arith.constant 0.5 : f64
%v496 = arith.constant 0.25 : f64
%v497 = arith.truncf %v495 : f64 to f32
%v498 = arith.truncf %v496 : f64 to f32
%v499 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v500 = llvm.insertvalue %v497, %v499[0] : !llvm.struct<(f32, f32)>
%v501 = llvm.insertvalue %v498, %v500[1] : !llvm.struct<(f32, f32)>
%v502 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v502) : (i64) -> ()
%v503 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v503, %v128 : !llvm.array<3 x !llvm.struct<(f32, f32)>>, !llvm.ptr
%v504 = llvm.mlir.constant(0 : i64) : i64
%v505 = llvm.getelementptr %v128[0, %v504] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v486, %v505 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v506 = llvm.mlir.constant(1 : i64) : i64
%v507 = llvm.getelementptr %v128[0, %v506] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v494, %v507 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v508 = llvm.mlir.constant(2 : i64) : i64
%v509 = llvm.getelementptr %v128[0, %v508] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v501, %v509 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v510 = arith.constant 3 : i32
%v511 = func.call @sum(%v128, %v510) : (!llvm.ptr, i32) -> !llvm.struct<(f32, f32)>
%v512 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v513 = llvm.extractvalue %v511[0] : !llvm.struct<(f32, f32)>
%v514 = llvm.insertvalue %v513, %v512[0] : !llvm.struct<(f32, f32)>
%v515 = llvm.extractvalue %v511[1] : !llvm.struct<(f32, f32)>
%v516 = llvm.insertvalue %v515, %v514[1] : !llvm.struct<(f32, f32)>
llvm.store %v516, %v130 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v517 = llvm.load %v130 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v518 = llvm.extractvalue %v517[0] : !llvm.struct<(f32, f32)>
%v519 = arith.extf %v518 : f32 to f64
%v520 = llvm.extractvalue %v517[1] : !llvm.struct<(f32, f32)>
%v521 = arith.extf %v520 : f32 to f64
%v522 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v523 = llvm.call @printf(%v522, %v519, %v521) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v524 = arith.constant 0 : i32
%v525 = llvm.load %v108 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v526 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v527 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v527) : (i64) -> ()
%v528 = llvm.mlir.zero : !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v528, %v132 : !llvm.array<2 x !llvm.struct<(f32, f32)>>, !llvm.ptr
%v529 = llvm.mlir.constant(0 : i64) : i64
%v530 = llvm.getelementptr %v132[0, %v529] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v525, %v530 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v531 = llvm.mlir.constant(1 : i64) : i64
%v532 = llvm.getelementptr %v132[0, %v531] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v526, %v532 : !llvm.struct<(f32, f32)>, !llvm.ptr
llvm.store %v132, %v134 : !llvm.ptr, !llvm.ptr
%v533 = llvm.load %v110 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v534 = arith.constant 0.0 : f64
%v535 = arith.constant 1.0 : f64
%v536 = arith.truncf %v534 : f64 to f32
%v537 = arith.truncf %v535 : f64 to f32
%v538 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v539 = llvm.insertvalue %v536, %v538[0] : !llvm.struct<(f32, f32)>
%v540 = llvm.insertvalue %v537, %v539[1] : !llvm.struct<(f32, f32)>
%v541 = llvm.extractvalue %v533[0] : !llvm.struct<(f32, f32)>
%v542 = llvm.extractvalue %v533[1] : !llvm.struct<(f32, f32)>
%v543 = llvm.extractvalue %v540[0] : !llvm.struct<(f32, f32)>
%v544 = llvm.extractvalue %v540[1] : !llvm.struct<(f32, f32)>
%v545 = arith.mulf %v541, %v543 : f32
%v546 = arith.mulf %v542, %v544 : f32
%v547 = arith.mulf %v541, %v544 : f32
%v548 = arith.mulf %v542, %v543 : f32
%v549 = arith.subf %v545, %v546 : f32
%v550 = arith.addf %v547, %v548 : f32
%v551 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v552 = llvm.insertvalue %v549, %v551[0] : !llvm.struct<(f32, f32)>
%v553 = llvm.insertvalue %v550, %v552[1] : !llvm.struct<(f32, f32)>
%v554 = llvm.load %v134 : !llvm.ptr -> !llvm.ptr
%v555 = arith.constant 1 : i32
%v556 = arith.extsi %v555 : i32 to i64
%v557 = llvm.getelementptr %v554[0, %v556] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v553, %v557 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v558 = llvm.load %v134 : !llvm.ptr -> !llvm.ptr
%v559 = arith.constant 0 : i32
%v560 = arith.extsi %v559 : i32 to i64
%v561 = llvm.getelementptr %v558[0, %v560] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
%v562 = llvm.load %v561 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v563 = llvm.extractvalue %v562[0] : !llvm.struct<(f32, f32)>
%v564 = arith.extf %v563 : f32 to f64
%v565 = llvm.extractvalue %v562[1] : !llvm.struct<(f32, f32)>
%v566 = arith.extf %v565 : f32 to f64
%v567 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v568 = llvm.call @printf(%v567, %v564, %v566) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v569 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v570 = llvm.call @printf(%v569) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v571 = llvm.load %v134 : !llvm.ptr -> !llvm.ptr
%v572 = arith.constant 1 : i32
%v573 = arith.extsi %v572 : i32 to i64
%v574 = llvm.getelementptr %v571[0, %v573] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
%v575 = llvm.load %v574 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v576 = llvm.extractvalue %v575[0] : !llvm.struct<(f32, f32)>
%v577 = arith.extf %v576 : f32 to f64
%v578 = llvm.extractvalue %v575[1] : !llvm.struct<(f32, f32)>
%v579 = arith.extf %v578 : f32 to f64
%v580 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v581 = llvm.call @printf(%v580, %v577, %v579) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v582 = arith.constant 0 : i32
%v583 = arith.constant 0 : i32
func.return %v583 : i32
}
}
