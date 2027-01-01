module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @malloc(i64) -> !llvm.ptr
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @write(i32, !llvm.ptr, i64) -> i64
func.func private @abort() -> ()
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
llvm.mlir.global internal constant @str_2("array index out of bounds\00") {addr_space = 0 : i32} : !llvm.array<26 x i8>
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
llvm.mlir.global internal constant @str_15("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_16("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_17("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_18("first\0A\00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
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
func.func @total(%arg0: !llvm.ptr) -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x i32 : (i64) -> !llvm.ptr
%v3 = llvm.mlir.constant(1 : i64) : i64
%v4 = llvm.alloca %v3 x i32 : (i64) -> !llvm.ptr
%v5 = arith.constant 0 : i32
llvm.store %v5, %v2 : i32, !llvm.ptr
%v6 = arith.constant 0 : i32
llvm.store %v6, %v4 : i32, !llvm.ptr
cf.br ^b1
^b1:
%v7 = llvm.load %v4 : !llvm.ptr -> i32
%v8 = arith.constant 5 : i32
%v9 = arith.cmpi slt, %v7, %v8 : i32
cf.cond_br %v9, ^b2, ^b3
^b2:
%v10 = llvm.load %v2 : !llvm.ptr -> i32
%v11 = llvm.load %v4 : !llvm.ptr -> i32
%v12 = arith.constant 5 : i32
%v13 = arith.cmpi uge, %v11, %v12 : i32
scf.if %v13 {
%v14 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v14) : (!llvm.ptr) -> ()
}
%v15 = arith.extsi %v11 : i32 to i64
%v16 = llvm.getelementptr %arg0[0, %v15] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v17 = llvm.load %v16 : !llvm.ptr -> i32
%v18 = arith.addi %v10, %v17 : i32
llvm.store %v18, %v2 : i32, !llvm.ptr
%v19 = llvm.load %v4 : !llvm.ptr -> i32
%v20 = arith.constant 1 : i32
%v21 = arith.addi %v19, %v20 : i32
llvm.store %v21, %v4 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v22 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v22 : i32
}
func.func @scale(%arg0: !llvm.ptr, %arg1: i32, %arg2: f64) -> f64 {
%v23 = llvm.mlir.constant(1 : i64) : i64
%v24 = llvm.alloca %v23 x f64 : (i64) -> !llvm.ptr
%v25 = arith.constant 0.0 : f64
llvm.store %v25, %v24 : f64, !llvm.ptr
%v26 = arith.constant 0 : i32
%v27 = arith.index_cast %v26 : i32 to index
%v28 = arith.index_cast %arg1 : i32 to index
%v29 = arith.cmpi sle, %v27, %v28 : index
cf.cond_br %v29, ^b4, ^b5
^b4:
%v30 = arith.constant 1 : index
cf.br ^b6(%v27 : index)
^b6(%v31: index):
%v32 = arith.cmpi slt, %v31, %v28 : index
cf.cond_br %v32, ^b7(%v31 : index), ^b8(%v31 : index)
^b7(%v33: index):
%v34 = llvm.load %v24 : !llvm.ptr -> f64
%v35 = arith.index_cast %v33 : index to i64
%v36 = llvm.getelementptr %arg0[%v35] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v37 = llvm.load %v36 : !llvm.ptr -> f64
%v38 = llvm.intr.fmuladd(%v37, %arg2, %v34) : (f64, f64, f64) -> f64
llvm.store %v38, %v24 : f64, !llvm.ptr
%v39 = arith.addi %v33, %v30 : index
cf.br ^b6(%v39 : index)
^b5:
%v40 = arith.constant -1 : index
cf.br ^b9(%v27 : index)
^b9(%v41: index):
%v42 = arith.cmpi sgt, %v41, %v28 : index
cf.cond_br %v42, ^b10(%v41 : index), ^b8(%v41 : index)
^b10(%v43: index):
%v44 = llvm.load %v24 : !llvm.ptr -> f64
%v45 = arith.index_cast %v43 : index to i64
%v46 = llvm.getelementptr %arg0[%v45] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v47 = llvm.load %v46 : !llvm.ptr -> f64
%v48 = llvm.intr.fmuladd(%v47, %arg2, %v44) : (f64, f64, f64) -> f64
llvm.store %v48, %v24 : f64, !llvm.ptr
%v49 = arith.addi %v43, %v40 : index
cf.br ^b9(%v49 : index)
^b8(%v50: index):
%v51 = llvm.load %v24 : !llvm.ptr -> f64
func.return %v51 : f64
}
func.func @main() -> i32 {
%v52 = llvm.mlir.constant(1 : i64) : i64
%v53 = llvm.alloca %v52 x !llvm.array<5 x i32> : (i64) -> !llvm.ptr
%v54 = llvm.mlir.constant(1 : i64) : i64
%v55 = llvm.alloca %v54 x !llvm.array<3 x i64> : (i64) -> !llvm.ptr
%v56 = llvm.mlir.constant(1 : i64) : i64
%v57 = llvm.alloca %v56 x i64 : (i64) -> !llvm.ptr
%v58 = llvm.mlir.constant(1 : i64) : i64
%v59 = llvm.alloca %v58 x !llvm.array<4 x f64> : (i64) -> !llvm.ptr
%v60 = llvm.mlir.constant(1 : i64) : i64
%v61 = llvm.alloca %v60 x !llvm.array<2 x i1> : (i64) -> !llvm.ptr
%v62 = arith.constant 3 : i32
%v63 = arith.constant 1 : i32
%v64 = arith.constant 4 : i32
%v65 = arith.constant 1 : i32
%v66 = arith.constant 5 : i32
%v67 = arith.constant 20 : i64
func.call @flow_mem_note_stack(%v67) : (i64) -> ()
%v68 = llvm.mlir.zero : !llvm.array<5 x i32>
llvm.store %v68, %v53 : !llvm.array<5 x i32>, !llvm.ptr
%v69 = llvm.mlir.constant(0 : i64) : i64
%v70 = llvm.getelementptr %v53[0, %v69] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v62, %v70 : i32, !llvm.ptr
%v71 = llvm.mlir.constant(1 : i64) : i64
%v72 = llvm.getelementptr %v53[0, %v71] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v63, %v72 : i32, !llvm.ptr
%v73 = llvm.mlir.constant(2 : i64) : i64
%v74 = llvm.getelementptr %v53[0, %v73] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v64, %v74 : i32, !llvm.ptr
%v75 = llvm.mlir.constant(3 : i64) : i64
%v76 = llvm.getelementptr %v53[0, %v75] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v65, %v76 : i32, !llvm.ptr
%v77 = llvm.mlir.constant(4 : i64) : i64
%v78 = llvm.getelementptr %v53[0, %v77] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v66, %v78 : i32, !llvm.ptr
%v79 = func.call @total(%v53) : (!llvm.ptr) -> i32
%v80 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v81 = llvm.call @printf(%v80, %v79) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v82 = arith.constant 0 : i32
%v83 = arith.constant 40 : i32
%v84 = arith.constant 2 : i32
%v85 = arith.constant 5 : i32
%v86 = arith.cmpi uge, %v84, %v85 : i32
scf.if %v86 {
%v87 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v87) : (!llvm.ptr) -> ()
}
%v88 = arith.extsi %v84 : i32 to i64
%v89 = llvm.getelementptr %v53[0, %v88] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v83, %v89 : i32, !llvm.ptr
%v90 = arith.constant 4 : i32
%v91 = arith.constant 5 : i32
%v92 = arith.cmpi uge, %v90, %v91 : i32
scf.if %v92 {
%v93 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v93) : (!llvm.ptr) -> ()
}
%v94 = arith.extsi %v90 : i32 to i64
%v95 = llvm.getelementptr %v53[0, %v94] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v96 = llvm.load %v95 : !llvm.ptr -> i32
%v97 = arith.constant 100 : i32
%v98 = arith.addi %v96, %v97 : i32
%v99 = arith.constant 5 : i32
%v100 = arith.cmpi uge, %v90, %v99 : i32
scf.if %v100 {
%v101 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v101) : (!llvm.ptr) -> ()
}
%v102 = arith.extsi %v90 : i32 to i64
%v103 = llvm.getelementptr %v53[0, %v102] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v98, %v103 : i32, !llvm.ptr
%v104 = func.call @total(%v53) : (!llvm.ptr) -> i32
%v105 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v106 = llvm.call @printf(%v105, %v104) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v107 = arith.constant 0 : i32
%v108 = arith.constant 2 : i32
%v109 = arith.constant 5 : i32
%v110 = arith.cmpi uge, %v108, %v109 : i32
scf.if %v110 {
%v111 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v111) : (!llvm.ptr) -> ()
}
%v112 = arith.extsi %v108 : i32 to i64
%v113 = llvm.getelementptr %v53[0, %v112] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v114 = llvm.load %v113 : !llvm.ptr -> i32
%v115 = arith.constant 4 : i32
%v116 = arith.constant 5 : i32
%v117 = arith.cmpi uge, %v115, %v116 : i32
scf.if %v117 {
%v118 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v118) : (!llvm.ptr) -> ()
}
%v119 = arith.extsi %v115 : i32 to i64
%v120 = llvm.getelementptr %v53[0, %v119] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v121 = llvm.load %v120 : !llvm.ptr -> i32
%v122 = arith.addi %v114, %v121 : i32
%v123 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v124 = llvm.call @printf(%v123, %v122) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v125 = arith.constant 0 : i32
%v126 = arith.constant 1 : i32
%v127 = arith.constant 2 : i32
%v128 = arith.constant 3 : i32
%v129 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v129) : (i64) -> ()
%v130 = llvm.mlir.zero : !llvm.array<3 x i64>
llvm.store %v130, %v55 : !llvm.array<3 x i64>, !llvm.ptr
%v131 = arith.extsi %v126 : i32 to i64
%v132 = arith.extsi %v127 : i32 to i64
%v133 = arith.extsi %v128 : i32 to i64
%v134 = llvm.mlir.constant(0 : i64) : i64
%v135 = llvm.getelementptr %v55[0, %v134] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v131, %v135 : i64, !llvm.ptr
%v136 = llvm.mlir.constant(1 : i64) : i64
%v137 = llvm.getelementptr %v55[0, %v136] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v132, %v137 : i64, !llvm.ptr
%v138 = llvm.mlir.constant(2 : i64) : i64
%v139 = llvm.getelementptr %v55[0, %v138] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v133, %v139 : i64, !llvm.ptr
%v140 = arith.constant 0 : i32
%v141 = arith.extsi %v140 : i32 to i64
llvm.store %v141, %v57 : i64, !llvm.ptr
%v142 = arith.constant 0 : i32
%v143 = arith.constant 3 : i32
%v144 = arith.index_cast %v142 : i32 to index
%v145 = arith.index_cast %v143 : i32 to index
%v146 = arith.constant 1 : index
cf.br ^b11(%v144 : index)
^b11(%v147: index):
%v148 = arith.cmpi slt, %v147, %v145 : index
cf.cond_br %v148, ^b12(%v147 : index), ^b13(%v147 : index)
^b12(%v149: index):
%v150 = llvm.load %v57 : !llvm.ptr -> i64
%v151 = arith.index_cast %v149 : index to i32
%v152 = arith.constant 3 : i32
%v153 = arith.cmpi uge, %v151, %v152 : i32
scf.if %v153 {
%v154 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v154) : (!llvm.ptr) -> ()
}
%v155 = arith.index_cast %v149 : index to i64
%v156 = llvm.getelementptr %v55[0, %v155] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
%v157 = llvm.load %v156 : !llvm.ptr -> i64
%v158 = arith.constant 1000000 : i32
%v159 = arith.extsi %v158 : i32 to i64
%v160 = arith.muli %v157, %v159 : i64
%v161 = arith.addi %v150, %v160 : i64
llvm.store %v161, %v57 : i64, !llvm.ptr
%v162 = arith.addi %v149, %v146 : index
cf.br ^b11(%v162 : index)
^b13(%v163: index):
%v164 = llvm.load %v57 : !llvm.ptr -> i64
%v165 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v166 = llvm.call @printf(%v165, %v164) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v167 = arith.constant 0 : i32
%v168 = arith.constant 0.5 : f64
%v169 = arith.constant 1.5 : f64
%v170 = arith.constant 2.5 : f64
%v171 = arith.constant 3.5 : f64
%v172 = arith.constant 32 : i64
func.call @flow_mem_note_stack(%v172) : (i64) -> ()
%v173 = llvm.mlir.zero : !llvm.array<4 x f64>
llvm.store %v173, %v59 : !llvm.array<4 x f64>, !llvm.ptr
%v174 = llvm.mlir.constant(0 : i64) : i64
%v175 = llvm.getelementptr %v59[0, %v174] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v168, %v175 : f64, !llvm.ptr
%v176 = llvm.mlir.constant(1 : i64) : i64
%v177 = llvm.getelementptr %v59[0, %v176] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v169, %v177 : f64, !llvm.ptr
%v178 = llvm.mlir.constant(2 : i64) : i64
%v179 = llvm.getelementptr %v59[0, %v178] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v170, %v179 : f64, !llvm.ptr
%v180 = llvm.mlir.constant(3 : i64) : i64
%v181 = llvm.getelementptr %v59[0, %v180] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v171, %v181 : f64, !llvm.ptr
%v182 = arith.constant 4 : i32
%v183 = arith.constant 2.0 : f64
%v184 = func.call @scale(%v59, %v182, %v183) : (!llvm.ptr, i32, f64) -> f64
%v185 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v186 = llvm.call @printf(%v185, %v184) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v187 = arith.constant 0 : i32
%v188 = arith.constant 1 : i1
%v189 = arith.constant 0 : i1
%v190 = arith.constant 2 : i64
func.call @flow_mem_note_stack(%v190) : (i64) -> ()
%v191 = llvm.mlir.zero : !llvm.array<2 x i1>
llvm.store %v191, %v61 : !llvm.array<2 x i1>, !llvm.ptr
%v192 = llvm.mlir.constant(0 : i64) : i64
%v193 = llvm.getelementptr %v61[0, %v192] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v188, %v193 : i1, !llvm.ptr
%v194 = llvm.mlir.constant(1 : i64) : i64
%v195 = llvm.getelementptr %v61[0, %v194] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v189, %v195 : i1, !llvm.ptr
%v196 = arith.constant 0 : i32
%v197 = arith.constant 2 : i32
%v198 = arith.cmpi uge, %v196, %v197 : i32
scf.if %v198 {
%v199 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v199) : (!llvm.ptr) -> ()
}
%v200 = arith.extsi %v196 : i32 to i64
%v201 = llvm.getelementptr %v61[0, %v200] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
%v202 = llvm.load %v201 : !llvm.ptr -> i1
cf.cond_br %v202, ^b14, ^b15
^b14:
%v203 = llvm.mlir.addressof @str_18 : !llvm.ptr
%v204 = llvm.call @printf(%v203) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v205 = arith.constant 0 : i32
cf.br ^b16
^b15:
cf.br ^b16
^b16:
%v206 = arith.constant 0 : i32
func.return %v206 : i32
}
}
