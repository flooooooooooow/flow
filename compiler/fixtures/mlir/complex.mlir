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
%v62 = arith.constant 1 : index
%v63 = arith.constant -1 : index
%v64 = arith.cmpi sle, %v60, %v61 : index
%v65 = arith.select %v64, %v62, %v63 : index
cf.cond_br %v64, ^b1, ^b2
^b1:
%v66 = arith.constant 1 : index
cf.br ^b3(%v60 : index)
^b3(%v67: index):
%v68 = arith.cmpi slt, %v67, %v61 : index
cf.cond_br %v68, ^b4(%v67 : index), ^b5(%v67 : index)
^b4(%v69: index):
%v70 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v71 = arith.index_cast %v69 : index to i64
%v72 = llvm.getelementptr %arg0[%v71] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
%v73 = llvm.load %v72 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v74 = llvm.extractvalue %v70[0] : !llvm.struct<(f32, f32)>
%v75 = llvm.extractvalue %v70[1] : !llvm.struct<(f32, f32)>
%v76 = llvm.extractvalue %v73[0] : !llvm.struct<(f32, f32)>
%v77 = llvm.extractvalue %v73[1] : !llvm.struct<(f32, f32)>
%v78 = arith.addf %v74, %v76 : f32
%v79 = arith.addf %v75, %v77 : f32
%v80 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v81 = llvm.insertvalue %v78, %v80[0] : !llvm.struct<(f32, f32)>
%v82 = llvm.insertvalue %v79, %v81[1] : !llvm.struct<(f32, f32)>
llvm.store %v82, %v49 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v83 = arith.addi %v69, %v66 : index
cf.br ^b3(%v83 : index)
^b2:
%v84 = arith.constant -1 : index
cf.br ^b6(%v60 : index)
^b6(%v85: index):
%v86 = arith.cmpi sgt, %v85, %v61 : index
cf.cond_br %v86, ^b7(%v85 : index), ^b5(%v85 : index)
^b7(%v87: index):
%v88 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v89 = arith.index_cast %v87 : index to i64
%v90 = llvm.getelementptr %arg0[%v89] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.struct<(f32, f32)>
%v91 = llvm.load %v90 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v92 = llvm.extractvalue %v88[0] : !llvm.struct<(f32, f32)>
%v93 = llvm.extractvalue %v88[1] : !llvm.struct<(f32, f32)>
%v94 = llvm.extractvalue %v91[0] : !llvm.struct<(f32, f32)>
%v95 = llvm.extractvalue %v91[1] : !llvm.struct<(f32, f32)>
%v96 = arith.addf %v92, %v94 : f32
%v97 = arith.addf %v93, %v95 : f32
%v98 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v99 = llvm.insertvalue %v96, %v98[0] : !llvm.struct<(f32, f32)>
%v100 = llvm.insertvalue %v97, %v99[1] : !llvm.struct<(f32, f32)>
llvm.store %v100, %v49 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v101 = arith.addi %v87, %v84 : index
cf.br ^b6(%v101 : index)
^b5(%v102: index):
%v103 = llvm.load %v49 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v104 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v105 = llvm.extractvalue %v103[0] : !llvm.struct<(f32, f32)>
%v106 = llvm.insertvalue %v105, %v104[0] : !llvm.struct<(f32, f32)>
%v107 = llvm.extractvalue %v103[1] : !llvm.struct<(f32, f32)>
%v108 = llvm.insertvalue %v107, %v106[1] : !llvm.struct<(f32, f32)>
llvm.store %v108, %v51 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v109 = llvm.load %v51 : !llvm.ptr -> !llvm.struct<(f32, f32)>
func.return %v109 : !llvm.struct<(f32, f32)>
}
func.func @main() -> i32 {
%v110 = llvm.mlir.constant(1 : i64) : i64
%v111 = llvm.alloca %v110 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v112 = llvm.mlir.constant(1 : i64) : i64
%v113 = llvm.alloca %v112 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v114 = llvm.mlir.constant(1 : i64) : i64
%v115 = llvm.alloca %v114 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v116 = llvm.mlir.constant(1 : i64) : i64
%v117 = llvm.alloca %v116 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v118 = llvm.mlir.constant(1 : i64) : i64
%v119 = llvm.alloca %v118 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v120 = llvm.mlir.constant(1 : i64) : i64
%v121 = llvm.alloca %v120 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v122 = llvm.mlir.constant(1 : i64) : i64
%v123 = llvm.alloca %v122 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v124 = llvm.mlir.constant(1 : i64) : i64
%v125 = llvm.alloca %v124 x !llvm.struct<(f64, f64)> : (i64) -> !llvm.ptr
%v126 = llvm.mlir.constant(1 : i64) : i64
%v127 = llvm.alloca %v126 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v128 = llvm.mlir.constant(1 : i64) : i64
%v129 = llvm.alloca %v128 x !llvm.struct<(!llvm.struct<(f64, f64)>, i32)> : (i64) -> !llvm.ptr
%v130 = llvm.mlir.constant(1 : i64) : i64
%v131 = llvm.alloca %v130 x !llvm.array<3 x !llvm.struct<(f32, f32)>> : (i64) -> !llvm.ptr
%v132 = llvm.mlir.constant(1 : i64) : i64
%v133 = llvm.alloca %v132 x !llvm.struct<(f32, f32)> : (i64) -> !llvm.ptr
%v134 = llvm.mlir.constant(1 : i64) : i64
%v135 = llvm.alloca %v134 x !llvm.array<2 x !llvm.struct<(f32, f32)>> : (i64) -> !llvm.ptr
%v136 = llvm.mlir.constant(1 : i64) : i64
%v137 = llvm.alloca %v136 x !llvm.ptr : (i64) -> !llvm.ptr
%v138 = arith.constant 3.0 : f64
%v139 = arith.constant 4.0 : f64
%v140 = arith.truncf %v138 : f64 to f32
%v141 = arith.truncf %v139 : f64 to f32
%v142 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v143 = llvm.insertvalue %v140, %v142[0] : !llvm.struct<(f32, f32)>
%v144 = llvm.insertvalue %v141, %v143[1] : !llvm.struct<(f32, f32)>
llvm.store %v144, %v111 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v145 = arith.constant 1.0 : f64
%v146 = arith.constant 2.0 : f64
%v147 = arith.truncf %v145 : f64 to f32
%v148 = arith.truncf %v146 : f64 to f32
%v149 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v150 = llvm.insertvalue %v147, %v149[0] : !llvm.struct<(f32, f32)>
%v151 = llvm.insertvalue %v148, %v150[1] : !llvm.struct<(f32, f32)>
llvm.store %v151, %v113 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v152 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v153 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v154 = llvm.extractvalue %v152[0] : !llvm.struct<(f32, f32)>
%v155 = llvm.extractvalue %v152[1] : !llvm.struct<(f32, f32)>
%v156 = llvm.extractvalue %v153[0] : !llvm.struct<(f32, f32)>
%v157 = llvm.extractvalue %v153[1] : !llvm.struct<(f32, f32)>
%v158 = arith.addf %v154, %v156 : f32
%v159 = arith.addf %v155, %v157 : f32
%v160 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v161 = llvm.insertvalue %v158, %v160[0] : !llvm.struct<(f32, f32)>
%v162 = llvm.insertvalue %v159, %v161[1] : !llvm.struct<(f32, f32)>
%v163 = llvm.extractvalue %v162[0] : !llvm.struct<(f32, f32)>
%v164 = arith.extf %v163 : f32 to f64
%v165 = llvm.extractvalue %v162[1] : !llvm.struct<(f32, f32)>
%v166 = arith.extf %v165 : f32 to f64
%v167 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v168 = llvm.call @printf(%v167, %v164, %v166) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v169 = arith.constant 0 : i32
%v170 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v171 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v172 = llvm.extractvalue %v170[0] : !llvm.struct<(f32, f32)>
%v173 = llvm.extractvalue %v170[1] : !llvm.struct<(f32, f32)>
%v174 = llvm.extractvalue %v171[0] : !llvm.struct<(f32, f32)>
%v175 = llvm.extractvalue %v171[1] : !llvm.struct<(f32, f32)>
%v176 = arith.subf %v172, %v174 : f32
%v177 = arith.subf %v173, %v175 : f32
%v178 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v179 = llvm.insertvalue %v176, %v178[0] : !llvm.struct<(f32, f32)>
%v180 = llvm.insertvalue %v177, %v179[1] : !llvm.struct<(f32, f32)>
%v181 = llvm.extractvalue %v180[0] : !llvm.struct<(f32, f32)>
%v182 = arith.extf %v181 : f32 to f64
%v183 = llvm.extractvalue %v180[1] : !llvm.struct<(f32, f32)>
%v184 = arith.extf %v183 : f32 to f64
%v185 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v186 = llvm.call @printf(%v185, %v182, %v184) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v187 = arith.constant 0 : i32
%v188 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v189 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v190 = llvm.extractvalue %v188[0] : !llvm.struct<(f32, f32)>
%v191 = llvm.extractvalue %v188[1] : !llvm.struct<(f32, f32)>
%v192 = llvm.extractvalue %v189[0] : !llvm.struct<(f32, f32)>
%v193 = llvm.extractvalue %v189[1] : !llvm.struct<(f32, f32)>
%v194 = arith.mulf %v190, %v192 : f32
%v195 = arith.mulf %v191, %v193 : f32
%v196 = arith.mulf %v190, %v193 : f32
%v197 = arith.mulf %v191, %v192 : f32
%v198 = arith.subf %v194, %v195 : f32
%v199 = arith.addf %v196, %v197 : f32
%v200 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v201 = llvm.insertvalue %v198, %v200[0] : !llvm.struct<(f32, f32)>
%v202 = llvm.insertvalue %v199, %v201[1] : !llvm.struct<(f32, f32)>
%v203 = llvm.extractvalue %v202[0] : !llvm.struct<(f32, f32)>
%v204 = arith.extf %v203 : f32 to f64
%v205 = llvm.extractvalue %v202[1] : !llvm.struct<(f32, f32)>
%v206 = arith.extf %v205 : f32 to f64
%v207 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v208 = llvm.call @printf(%v207, %v204, %v206) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v209 = arith.constant 0 : i32
%v210 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v211 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v212 = llvm.extractvalue %v210[0] : !llvm.struct<(f32, f32)>
%v213 = llvm.extractvalue %v210[1] : !llvm.struct<(f32, f32)>
%v214 = llvm.extractvalue %v211[0] : !llvm.struct<(f32, f32)>
%v215 = llvm.extractvalue %v211[1] : !llvm.struct<(f32, f32)>
%v216 = arith.mulf %v214, %v214 : f32
%v217 = arith.mulf %v215, %v215 : f32
%v218 = arith.addf %v216, %v217 : f32
%v219 = arith.mulf %v212, %v214 : f32
%v220 = arith.mulf %v213, %v215 : f32
%v221 = arith.mulf %v213, %v214 : f32
%v222 = arith.mulf %v212, %v215 : f32
%v223 = arith.addf %v219, %v220 : f32
%v224 = arith.subf %v221, %v222 : f32
%v225 = arith.divf %v223, %v218 : f32
%v226 = arith.divf %v224, %v218 : f32
%v227 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v228 = llvm.insertvalue %v225, %v227[0] : !llvm.struct<(f32, f32)>
%v229 = llvm.insertvalue %v226, %v228[1] : !llvm.struct<(f32, f32)>
%v230 = llvm.extractvalue %v229[0] : !llvm.struct<(f32, f32)>
%v231 = arith.extf %v230 : f32 to f64
%v232 = llvm.extractvalue %v229[1] : !llvm.struct<(f32, f32)>
%v233 = arith.extf %v232 : f32 to f64
%v234 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v235 = llvm.call @printf(%v234, %v231, %v233) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v236 = arith.constant 0 : i32
%v237 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v238 = llvm.extractvalue %v237[0] : !llvm.struct<(f32, f32)>
%v239 = arith.negf %v238 : f32
%v240 = llvm.extractvalue %v237[1] : !llvm.struct<(f32, f32)>
%v241 = arith.negf %v240 : f32
%v242 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v243 = llvm.insertvalue %v239, %v242[0] : !llvm.struct<(f32, f32)>
%v244 = llvm.insertvalue %v241, %v243[1] : !llvm.struct<(f32, f32)>
%v245 = llvm.extractvalue %v244[0] : !llvm.struct<(f32, f32)>
%v246 = arith.extf %v245 : f32 to f64
%v247 = llvm.extractvalue %v244[1] : !llvm.struct<(f32, f32)>
%v248 = arith.extf %v247 : f32 to f64
%v249 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v250 = llvm.call @printf(%v249, %v246, %v248) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v251 = arith.constant 0 : i32
%v252 = arith.constant 2.0 : f64
%v253 = arith.truncf %v252 : f64 to f32
%v254 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v255 = llvm.extractvalue %v254[0] : !llvm.struct<(f32, f32)>
%v256 = llvm.extractvalue %v254[1] : !llvm.struct<(f32, f32)>
%v257 = arith.mulf %v255, %v253 : f32
%v258 = arith.mulf %v256, %v253 : f32
%v259 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v260 = llvm.insertvalue %v257, %v259[0] : !llvm.struct<(f32, f32)>
%v261 = llvm.insertvalue %v258, %v260[1] : !llvm.struct<(f32, f32)>
llvm.store %v261, %v115 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v262 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v263 = llvm.extractvalue %v262[0] : !llvm.struct<(f32, f32)>
%v264 = llvm.extractvalue %v262[1] : !llvm.struct<(f32, f32)>
%v265 = arith.divf %v263, %v253 : f32
%v266 = arith.divf %v264, %v253 : f32
%v267 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v268 = llvm.insertvalue %v265, %v267[0] : !llvm.struct<(f32, f32)>
%v269 = llvm.insertvalue %v266, %v268[1] : !llvm.struct<(f32, f32)>
llvm.store %v269, %v117 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v270 = arith.constant 0.0 : f32
%v271 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v272 = llvm.insertvalue %v253, %v271[0] : !llvm.struct<(f32, f32)>
%v273 = llvm.insertvalue %v270, %v272[1] : !llvm.struct<(f32, f32)>
%v274 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v275 = llvm.extractvalue %v273[0] : !llvm.struct<(f32, f32)>
%v276 = llvm.extractvalue %v273[1] : !llvm.struct<(f32, f32)>
%v277 = llvm.extractvalue %v274[0] : !llvm.struct<(f32, f32)>
%v278 = llvm.extractvalue %v274[1] : !llvm.struct<(f32, f32)>
%v279 = arith.mulf %v275, %v277 : f32
%v280 = arith.mulf %v276, %v278 : f32
%v281 = arith.mulf %v275, %v278 : f32
%v282 = arith.mulf %v276, %v277 : f32
%v283 = arith.subf %v279, %v280 : f32
%v284 = arith.addf %v281, %v282 : f32
%v285 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v286 = llvm.insertvalue %v283, %v285[0] : !llvm.struct<(f32, f32)>
%v287 = llvm.insertvalue %v284, %v286[1] : !llvm.struct<(f32, f32)>
llvm.store %v287, %v119 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v288 = llvm.load %v115 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v289 = llvm.extractvalue %v288[0] : !llvm.struct<(f32, f32)>
%v290 = arith.extf %v289 : f32 to f64
%v291 = llvm.extractvalue %v288[1] : !llvm.struct<(f32, f32)>
%v292 = arith.extf %v291 : f32 to f64
%v293 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v294 = llvm.call @printf(%v293, %v290, %v292) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v295 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v296 = llvm.call @printf(%v295) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v297 = llvm.load %v117 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v298 = llvm.extractvalue %v297[0] : !llvm.struct<(f32, f32)>
%v299 = arith.extf %v298 : f32 to f64
%v300 = llvm.extractvalue %v297[1] : !llvm.struct<(f32, f32)>
%v301 = arith.extf %v300 : f32 to f64
%v302 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v303 = llvm.call @printf(%v302, %v299, %v301) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v304 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v305 = llvm.call @printf(%v304) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v306 = llvm.load %v119 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v307 = llvm.extractvalue %v306[0] : !llvm.struct<(f32, f32)>
%v308 = arith.extf %v307 : f32 to f64
%v309 = llvm.extractvalue %v306[1] : !llvm.struct<(f32, f32)>
%v310 = arith.extf %v309 : f32 to f64
%v311 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v312 = llvm.call @printf(%v311, %v308, %v310) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v313 = arith.constant 0 : i32
%v314 = llvm.mlir.addressof @str_3 : !llvm.ptr
%v315 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v316 = llvm.extractvalue %v315[0] : !llvm.struct<(f32, f32)>
%v317 = llvm.extractvalue %v315[1] : !llvm.struct<(f32, f32)>
%v318 = arith.extf %v316 : f32 to f64
%v319 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v320 = llvm.extractvalue %v319[0] : !llvm.struct<(f32, f32)>
%v321 = llvm.extractvalue %v319[1] : !llvm.struct<(f32, f32)>
%v322 = arith.extf %v321 : f32 to f64
%v323 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v324 = llvm.extractvalue %v323[0] : !llvm.struct<(f32, f32)>
%v325 = llvm.extractvalue %v323[1] : !llvm.struct<(f32, f32)>
%v326 = arith.extf %v324 : f32 to f64
%v327 = arith.extf %v325 : f32 to f64
%v328 = arith.mulf %v326, %v326 : f64
%v329 = arith.mulf %v327, %v327 : f64
%v330 = arith.addf %v328, %v329 : f64
%v331 = math.sqrt %v330 : f64
%v332 = arith.truncf %v331 : f64 to f32
%v333 = arith.extf %v332 : f32 to f64
%v334 = llvm.call @printf(%v314, %v318, %v322, %v333) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64, f64) -> i32
%v335 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v336 = llvm.extractvalue %v335[0] : !llvm.struct<(f32, f32)>
%v337 = llvm.extractvalue %v335[1] : !llvm.struct<(f32, f32)>
%v338 = arith.negf %v337 : f32
%v339 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v340 = llvm.insertvalue %v336, %v339[0] : !llvm.struct<(f32, f32)>
%v341 = llvm.insertvalue %v338, %v340[1] : !llvm.struct<(f32, f32)>
%v342 = llvm.extractvalue %v341[0] : !llvm.struct<(f32, f32)>
%v343 = arith.extf %v342 : f32 to f64
%v344 = llvm.extractvalue %v341[1] : !llvm.struct<(f32, f32)>
%v345 = arith.extf %v344 : f32 to f64
%v346 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v347 = llvm.call @printf(%v346, %v343, %v345) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v348 = arith.constant 0 : i32
%v349 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v350 = arith.constant 3.0 : f64
%v351 = arith.constant 4.0 : f64
%v352 = arith.truncf %v350 : f64 to f32
%v353 = arith.truncf %v351 : f64 to f32
%v354 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v355 = llvm.insertvalue %v352, %v354[0] : !llvm.struct<(f32, f32)>
%v356 = llvm.insertvalue %v353, %v355[1] : !llvm.struct<(f32, f32)>
%v357 = llvm.extractvalue %v349[0] : !llvm.struct<(f32, f32)>
%v358 = llvm.extractvalue %v349[1] : !llvm.struct<(f32, f32)>
%v359 = llvm.extractvalue %v356[0] : !llvm.struct<(f32, f32)>
%v360 = llvm.extractvalue %v356[1] : !llvm.struct<(f32, f32)>
%v361 = arith.cmpf oeq, %v357, %v359 : f32
%v362 = arith.cmpf oeq, %v358, %v360 : f32
%v363 = arith.andi %v361, %v362 : i1
%v364 = scf.if %v363 -> (i1) {
%v365 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v366 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v367 = llvm.extractvalue %v365[0] : !llvm.struct<(f32, f32)>
%v368 = llvm.extractvalue %v365[1] : !llvm.struct<(f32, f32)>
%v369 = llvm.extractvalue %v366[0] : !llvm.struct<(f32, f32)>
%v370 = llvm.extractvalue %v366[1] : !llvm.struct<(f32, f32)>
%v371 = arith.cmpf une, %v367, %v369 : f32
%v372 = arith.cmpf une, %v368, %v370 : f32
%v373 = arith.ori %v371, %v372 : i1
scf.yield %v373 : i1
} else {
%v374 = arith.constant false
scf.yield %v374 : i1
}
cf.cond_br %v364, ^b8, ^b9
^b8:
%v375 = llvm.mlir.addressof @str_4 : !llvm.ptr
%v376 = llvm.call @printf(%v375) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
cf.br ^b10
^b9:
cf.br ^b10
^b10:
%v377 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v378 = llvm.extractvalue %v377[0] : !llvm.struct<(f32, f32)>
%v379 = llvm.extractvalue %v377[1] : !llvm.struct<(f32, f32)>
%v380 = arith.extf %v378 : f32 to f64
%v381 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v382 = llvm.extractvalue %v381[0] : !llvm.struct<(f32, f32)>
%v383 = llvm.extractvalue %v381[1] : !llvm.struct<(f32, f32)>
%v384 = arith.extf %v383 : f32 to f64
%v385 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v386 = llvm.insertvalue %v380, %v385[0] : !llvm.struct<(f64, f64)>
%v387 = llvm.insertvalue %v384, %v386[1] : !llvm.struct<(f64, f64)>
llvm.store %v387, %v121 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v388 = arith.constant 0.0 : f64
%v389 = arith.constant 0.0 : f64
%v390 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v391 = llvm.insertvalue %v388, %v390[0] : !llvm.struct<(f64, f64)>
%v392 = llvm.insertvalue %v389, %v391[1] : !llvm.struct<(f64, f64)>
%v393 = llvm.extractvalue %v392[0] : !llvm.struct<(f64, f64)>
%v394 = llvm.extractvalue %v392[1] : !llvm.struct<(f64, f64)>
%v395 = math.exp %v393 : f64
%v396 = math.cos %v394 : f64
%v397 = math.sin %v394 : f64
%v398 = arith.mulf %v395, %v396 : f64
%v399 = arith.mulf %v395, %v397 : f64
%v400 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v401 = llvm.insertvalue %v398, %v400[0] : !llvm.struct<(f64, f64)>
%v402 = llvm.insertvalue %v399, %v401[1] : !llvm.struct<(f64, f64)>
llvm.store %v402, %v123 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v403 = llvm.load %v121 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v404 = llvm.load %v123 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v405 = llvm.extractvalue %v403[0] : !llvm.struct<(f64, f64)>
%v406 = llvm.extractvalue %v403[1] : !llvm.struct<(f64, f64)>
%v407 = llvm.extractvalue %v404[0] : !llvm.struct<(f64, f64)>
%v408 = llvm.extractvalue %v404[1] : !llvm.struct<(f64, f64)>
%v409 = arith.mulf %v405, %v407 : f64
%v410 = arith.mulf %v406, %v408 : f64
%v411 = arith.mulf %v405, %v408 : f64
%v412 = arith.mulf %v406, %v407 : f64
%v413 = arith.subf %v409, %v410 : f64
%v414 = arith.addf %v411, %v412 : f64
%v415 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v416 = llvm.insertvalue %v413, %v415[0] : !llvm.struct<(f64, f64)>
%v417 = llvm.insertvalue %v414, %v416[1] : !llvm.struct<(f64, f64)>
%v418 = llvm.extractvalue %v417[0] : !llvm.struct<(f64, f64)>
%v419 = llvm.extractvalue %v417[1] : !llvm.struct<(f64, f64)>
%v420 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v421 = llvm.call @printf(%v420, %v418, %v419) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v422 = arith.constant 0 : i32
%v423 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v424 = llvm.extractvalue %v423[0] : !llvm.struct<(f32, f32)>
%v425 = arith.extf %v424 : f32 to f64
%v426 = llvm.extractvalue %v423[1] : !llvm.struct<(f32, f32)>
%v427 = arith.extf %v426 : f32 to f64
%v428 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v429 = llvm.insertvalue %v425, %v428[0] : !llvm.struct<(f64, f64)>
%v430 = llvm.insertvalue %v427, %v429[1] : !llvm.struct<(f64, f64)>
llvm.store %v430, %v125 : !llvm.struct<(f64, f64)>, !llvm.ptr
%v431 = llvm.load %v125 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v432 = llvm.extractvalue %v431[0] : !llvm.struct<(f64, f64)>
%v433 = llvm.extractvalue %v431[1] : !llvm.struct<(f64, f64)>
%v434 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v435 = llvm.call @printf(%v434, %v432, %v433) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v436 = arith.constant 0 : i32
%v437 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v438 = arith.constant 1.0 : f64
%v439 = arith.constant 0.0 : f64
%v440 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v441 = llvm.insertvalue %v438, %v440[0] : !llvm.struct<(f64, f64)>
%v442 = llvm.insertvalue %v439, %v441[1] : !llvm.struct<(f64, f64)>
%v443 = llvm.insertvalue %v442, %v437[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v444 = arith.constant 0 : i32
%v445 = llvm.insertvalue %v444, %v443[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v446 = arith.constant 0.0 : f64
%v447 = arith.constant 1.0 : f64
%v448 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v449 = llvm.insertvalue %v446, %v448[0] : !llvm.struct<(f64, f64)>
%v450 = llvm.insertvalue %v447, %v449[1] : !llvm.struct<(f64, f64)>
%v451 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v452 = llvm.extractvalue %v445[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v453 = llvm.insertvalue %v452, %v451[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v454 = llvm.extractvalue %v445[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v455 = llvm.insertvalue %v454, %v453[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v456 = llvm.mlir.undef : !llvm.struct<(f64, f64)>
%v457 = llvm.extractvalue %v450[0] : !llvm.struct<(f64, f64)>
%v458 = llvm.insertvalue %v457, %v456[0] : !llvm.struct<(f64, f64)>
%v459 = llvm.extractvalue %v450[1] : !llvm.struct<(f64, f64)>
%v460 = llvm.insertvalue %v459, %v458[1] : !llvm.struct<(f64, f64)>
%v461 = func.call @rotate(%v455, %v460) : (!llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.struct<(f64, f64)>) -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v462 = llvm.mlir.undef : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v463 = llvm.extractvalue %v461[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v464 = llvm.insertvalue %v463, %v462[0] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v465 = llvm.extractvalue %v461[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v466 = llvm.insertvalue %v465, %v464[1] : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v466, %v127 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v467 = llvm.load %v127 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
llvm.store %v467, %v129 : !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>, !llvm.ptr
%v468 = llvm.mlir.addressof @str_5 : !llvm.ptr
%v469 = llvm.load %v129 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v470 = llvm.getelementptr %v129[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v471 = llvm.load %v470 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v472 = llvm.extractvalue %v471[0] : !llvm.struct<(f64, f64)>
%v473 = llvm.extractvalue %v471[1] : !llvm.struct<(f64, f64)>
%v474 = llvm.load %v129 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v475 = llvm.getelementptr %v129[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v476 = llvm.load %v475 : !llvm.ptr -> !llvm.struct<(f64, f64)>
%v477 = llvm.extractvalue %v476[0] : !llvm.struct<(f64, f64)>
%v478 = llvm.extractvalue %v476[1] : !llvm.struct<(f64, f64)>
%v479 = llvm.load %v129 : !llvm.ptr -> !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v480 = llvm.getelementptr %v129[0, 1] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.struct<(f64, f64)>, i32)>
%v481 = llvm.load %v480 : !llvm.ptr -> i32
%v482 = llvm.call @printf(%v468, %v472, %v478, %v481) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64, i32) -> i32
%v483 = arith.constant 1.0 : f64
%v484 = arith.constant 1.0 : f64
%v485 = arith.truncf %v483 : f64 to f32
%v486 = arith.truncf %v484 : f64 to f32
%v487 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v488 = llvm.insertvalue %v485, %v487[0] : !llvm.struct<(f32, f32)>
%v489 = llvm.insertvalue %v486, %v488[1] : !llvm.struct<(f32, f32)>
%v490 = arith.constant 2.0 : f64
%v491 = arith.constant 1.0 : f64
%v492 = arith.negf %v491 : f64
%v493 = arith.truncf %v490 : f64 to f32
%v494 = arith.truncf %v492 : f64 to f32
%v495 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v496 = llvm.insertvalue %v493, %v495[0] : !llvm.struct<(f32, f32)>
%v497 = llvm.insertvalue %v494, %v496[1] : !llvm.struct<(f32, f32)>
%v498 = arith.constant 0.5 : f64
%v499 = arith.constant 0.25 : f64
%v500 = arith.truncf %v498 : f64 to f32
%v501 = arith.truncf %v499 : f64 to f32
%v502 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v503 = llvm.insertvalue %v500, %v502[0] : !llvm.struct<(f32, f32)>
%v504 = llvm.insertvalue %v501, %v503[1] : !llvm.struct<(f32, f32)>
%v505 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v505) : (i64) -> ()
%v506 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v506, %v131 : !llvm.array<3 x !llvm.struct<(f32, f32)>>, !llvm.ptr
%v507 = llvm.mlir.constant(0 : i64) : i64
%v508 = llvm.getelementptr %v131[0, %v507] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v489, %v508 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v509 = llvm.mlir.constant(1 : i64) : i64
%v510 = llvm.getelementptr %v131[0, %v509] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v497, %v510 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v511 = llvm.mlir.constant(2 : i64) : i64
%v512 = llvm.getelementptr %v131[0, %v511] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(f32, f32)>>
llvm.store %v504, %v512 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v513 = arith.constant 3 : i32
%v514 = func.call @sum(%v131, %v513) : (!llvm.ptr, i32) -> !llvm.struct<(f32, f32)>
%v515 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v516 = llvm.extractvalue %v514[0] : !llvm.struct<(f32, f32)>
%v517 = llvm.insertvalue %v516, %v515[0] : !llvm.struct<(f32, f32)>
%v518 = llvm.extractvalue %v514[1] : !llvm.struct<(f32, f32)>
%v519 = llvm.insertvalue %v518, %v517[1] : !llvm.struct<(f32, f32)>
llvm.store %v519, %v133 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v520 = llvm.load %v133 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v521 = llvm.extractvalue %v520[0] : !llvm.struct<(f32, f32)>
%v522 = arith.extf %v521 : f32 to f64
%v523 = llvm.extractvalue %v520[1] : !llvm.struct<(f32, f32)>
%v524 = arith.extf %v523 : f32 to f64
%v525 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v526 = llvm.call @printf(%v525, %v522, %v524) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v527 = arith.constant 0 : i32
%v528 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v529 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v530 = arith.constant 16 : i64
func.call @flow_mem_note_stack(%v530) : (i64) -> ()
%v531 = llvm.mlir.zero : !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v531, %v135 : !llvm.array<2 x !llvm.struct<(f32, f32)>>, !llvm.ptr
%v532 = llvm.mlir.constant(0 : i64) : i64
%v533 = llvm.getelementptr %v135[0, %v532] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v528, %v533 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v534 = llvm.mlir.constant(1 : i64) : i64
%v535 = llvm.getelementptr %v135[0, %v534] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v529, %v535 : !llvm.struct<(f32, f32)>, !llvm.ptr
llvm.store %v135, %v137 : !llvm.ptr, !llvm.ptr
%v536 = llvm.load %v113 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v537 = arith.constant 0.0 : f64
%v538 = arith.constant 1.0 : f64
%v539 = arith.truncf %v537 : f64 to f32
%v540 = arith.truncf %v538 : f64 to f32
%v541 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v542 = llvm.insertvalue %v539, %v541[0] : !llvm.struct<(f32, f32)>
%v543 = llvm.insertvalue %v540, %v542[1] : !llvm.struct<(f32, f32)>
%v544 = llvm.extractvalue %v536[0] : !llvm.struct<(f32, f32)>
%v545 = llvm.extractvalue %v536[1] : !llvm.struct<(f32, f32)>
%v546 = llvm.extractvalue %v543[0] : !llvm.struct<(f32, f32)>
%v547 = llvm.extractvalue %v543[1] : !llvm.struct<(f32, f32)>
%v548 = arith.mulf %v544, %v546 : f32
%v549 = arith.mulf %v545, %v547 : f32
%v550 = arith.mulf %v544, %v547 : f32
%v551 = arith.mulf %v545, %v546 : f32
%v552 = arith.subf %v548, %v549 : f32
%v553 = arith.addf %v550, %v551 : f32
%v554 = llvm.mlir.undef : !llvm.struct<(f32, f32)>
%v555 = llvm.insertvalue %v552, %v554[0] : !llvm.struct<(f32, f32)>
%v556 = llvm.insertvalue %v553, %v555[1] : !llvm.struct<(f32, f32)>
%v557 = llvm.load %v137 : !llvm.ptr -> !llvm.ptr
%v558 = arith.constant 1 : i32
%v559 = arith.extsi %v558 : i32 to i64
%v560 = llvm.getelementptr %v557[0, %v559] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
llvm.store %v556, %v560 : !llvm.struct<(f32, f32)>, !llvm.ptr
%v561 = llvm.load %v137 : !llvm.ptr -> !llvm.ptr
%v562 = arith.constant 0 : i32
%v563 = arith.extsi %v562 : i32 to i64
%v564 = llvm.getelementptr %v561[0, %v563] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
%v565 = llvm.load %v564 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v566 = llvm.extractvalue %v565[0] : !llvm.struct<(f32, f32)>
%v567 = arith.extf %v566 : f32 to f64
%v568 = llvm.extractvalue %v565[1] : !llvm.struct<(f32, f32)>
%v569 = arith.extf %v568 : f32 to f64
%v570 = llvm.mlir.addressof @str_1 : !llvm.ptr
%v571 = llvm.call @printf(%v570, %v567, %v569) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v572 = llvm.mlir.addressof @str_2 : !llvm.ptr
%v573 = llvm.call @printf(%v572) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v574 = llvm.load %v137 : !llvm.ptr -> !llvm.ptr
%v575 = arith.constant 1 : i32
%v576 = arith.extsi %v575 : i32 to i64
%v577 = llvm.getelementptr %v574[0, %v576] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x !llvm.struct<(f32, f32)>>
%v578 = llvm.load %v577 : !llvm.ptr -> !llvm.struct<(f32, f32)>
%v579 = llvm.extractvalue %v578[0] : !llvm.struct<(f32, f32)>
%v580 = arith.extf %v579 : f32 to f64
%v581 = llvm.extractvalue %v578[1] : !llvm.struct<(f32, f32)>
%v582 = arith.extf %v581 : f32 to f64
%v583 = llvm.mlir.addressof @str_0 : !llvm.ptr
%v584 = llvm.call @printf(%v583, %v580, %v582) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v585 = arith.constant 0 : i32
%v586 = arith.constant 0 : i32
func.return %v586 : i32
}
}
