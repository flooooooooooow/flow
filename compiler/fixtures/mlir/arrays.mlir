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
llvm.mlir.global internal constant @str_12("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_13("%lld\0A\00") {addr_space = 0 : i32} : !llvm.array<6 x i8>
llvm.mlir.global internal constant @str_14("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_15("first\0A\00") {addr_space = 0 : i32} : !llvm.array<7 x i8>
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
%v12 = arith.extsi %v11 : i32 to i64
%v13 = llvm.getelementptr %arg0[0, %v12] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v14 = llvm.load %v13 : !llvm.ptr -> i32
%v15 = arith.addi %v10, %v14 : i32
llvm.store %v15, %v2 : i32, !llvm.ptr
%v16 = llvm.load %v4 : !llvm.ptr -> i32
%v17 = arith.constant 1 : i32
%v18 = arith.addi %v16, %v17 : i32
llvm.store %v18, %v4 : i32, !llvm.ptr
cf.br ^b1
^b3:
%v19 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v19 : i32
}
func.func @scale(%arg0: !llvm.ptr, %arg1: i32, %arg2: f64) -> f64 {
%v20 = llvm.mlir.constant(1 : i64) : i64
%v21 = llvm.alloca %v20 x f64 : (i64) -> !llvm.ptr
%v22 = arith.constant 0.0 : f64
llvm.store %v22, %v21 : f64, !llvm.ptr
%v23 = arith.constant 0 : i32
%v24 = arith.index_cast %v23 : i32 to index
%v25 = arith.index_cast %arg1 : i32 to index
%v26 = arith.cmpi sle, %v24, %v25 : index
cf.cond_br %v26, ^b4, ^b5
^b4:
%v27 = arith.constant 1 : index
cf.br ^b6(%v24 : index)
^b6(%v28: index):
%v29 = arith.cmpi slt, %v28, %v25 : index
cf.cond_br %v29, ^b7(%v28 : index), ^b8(%v28 : index)
^b7(%v30: index):
%v31 = llvm.load %v21 : !llvm.ptr -> f64
%v32 = arith.index_cast %v30 : index to i64
%v33 = llvm.getelementptr %arg0[%v32] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v34 = llvm.load %v33 : !llvm.ptr -> f64
%v35 = llvm.intr.fmuladd(%v34, %arg2, %v31) : (f64, f64, f64) -> f64
llvm.store %v35, %v21 : f64, !llvm.ptr
%v36 = arith.addi %v30, %v27 : index
cf.br ^b6(%v36 : index)
^b5:
%v37 = arith.constant -1 : index
cf.br ^b9(%v24 : index)
^b9(%v38: index):
%v39 = arith.cmpi sgt, %v38, %v25 : index
cf.cond_br %v39, ^b10(%v38 : index), ^b8(%v38 : index)
^b10(%v40: index):
%v41 = llvm.load %v21 : !llvm.ptr -> f64
%v42 = arith.index_cast %v40 : index to i64
%v43 = llvm.getelementptr %arg0[%v42] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v44 = llvm.load %v43 : !llvm.ptr -> f64
%v45 = llvm.intr.fmuladd(%v44, %arg2, %v41) : (f64, f64, f64) -> f64
llvm.store %v45, %v21 : f64, !llvm.ptr
%v46 = arith.addi %v40, %v37 : index
cf.br ^b9(%v46 : index)
^b8(%v47: index):
%v48 = llvm.load %v21 : !llvm.ptr -> f64
func.return %v48 : f64
}
func.func @main() -> i32 {
%v49 = llvm.mlir.constant(1 : i64) : i64
%v50 = llvm.alloca %v49 x !llvm.array<5 x i32> : (i64) -> !llvm.ptr
%v51 = llvm.mlir.constant(1 : i64) : i64
%v52 = llvm.alloca %v51 x !llvm.array<3 x i64> : (i64) -> !llvm.ptr
%v53 = llvm.mlir.constant(1 : i64) : i64
%v54 = llvm.alloca %v53 x i64 : (i64) -> !llvm.ptr
%v55 = llvm.mlir.constant(1 : i64) : i64
%v56 = llvm.alloca %v55 x !llvm.array<4 x f64> : (i64) -> !llvm.ptr
%v57 = llvm.mlir.constant(1 : i64) : i64
%v58 = llvm.alloca %v57 x !llvm.array<2 x i1> : (i64) -> !llvm.ptr
%v59 = arith.constant 3 : i32
%v60 = arith.constant 1 : i32
%v61 = arith.constant 4 : i32
%v62 = arith.constant 1 : i32
%v63 = arith.constant 5 : i32
%v64 = arith.constant 20 : i64
func.call @flow_mem_note_stack(%v64) : (i64) -> ()
%v65 = llvm.mlir.zero : !llvm.array<5 x i32>
llvm.store %v65, %v50 : !llvm.array<5 x i32>, !llvm.ptr
%v66 = llvm.mlir.constant(0 : i64) : i64
%v67 = llvm.getelementptr %v50[0, %v66] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v59, %v67 : i32, !llvm.ptr
%v68 = llvm.mlir.constant(1 : i64) : i64
%v69 = llvm.getelementptr %v50[0, %v68] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v60, %v69 : i32, !llvm.ptr
%v70 = llvm.mlir.constant(2 : i64) : i64
%v71 = llvm.getelementptr %v50[0, %v70] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v61, %v71 : i32, !llvm.ptr
%v72 = llvm.mlir.constant(3 : i64) : i64
%v73 = llvm.getelementptr %v50[0, %v72] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v62, %v73 : i32, !llvm.ptr
%v74 = llvm.mlir.constant(4 : i64) : i64
%v75 = llvm.getelementptr %v50[0, %v74] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v63, %v75 : i32, !llvm.ptr
%v76 = func.call @total(%v50) : (!llvm.ptr) -> i32
%v77 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v78 = llvm.call @printf(%v77, %v76) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v79 = arith.constant 0 : i32
%v80 = arith.constant 40 : i32
%v81 = arith.constant 2 : i32
%v82 = arith.extsi %v81 : i32 to i64
%v83 = llvm.getelementptr %v50[0, %v82] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v80, %v83 : i32, !llvm.ptr
%v84 = arith.constant 4 : i32
%v85 = arith.extsi %v84 : i32 to i64
%v86 = llvm.getelementptr %v50[0, %v85] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v87 = llvm.load %v86 : !llvm.ptr -> i32
%v88 = arith.constant 100 : i32
%v89 = arith.addi %v87, %v88 : i32
%v90 = arith.extsi %v84 : i32 to i64
%v91 = llvm.getelementptr %v50[0, %v90] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v89, %v91 : i32, !llvm.ptr
%v92 = func.call @total(%v50) : (!llvm.ptr) -> i32
%v93 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v94 = llvm.call @printf(%v93, %v92) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v95 = arith.constant 0 : i32
%v96 = arith.constant 2 : i32
%v97 = arith.extsi %v96 : i32 to i64
%v98 = llvm.getelementptr %v50[0, %v97] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v99 = llvm.load %v98 : !llvm.ptr -> i32
%v100 = arith.constant 4 : i32
%v101 = arith.extsi %v100 : i32 to i64
%v102 = llvm.getelementptr %v50[0, %v101] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v103 = llvm.load %v102 : !llvm.ptr -> i32
%v104 = arith.addi %v99, %v103 : i32
%v105 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v106 = llvm.call @printf(%v105, %v104) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v107 = arith.constant 0 : i32
%v108 = arith.constant 1 : i32
%v109 = arith.constant 2 : i32
%v110 = arith.constant 3 : i32
%v111 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v111) : (i64) -> ()
%v112 = llvm.mlir.zero : !llvm.array<3 x i64>
llvm.store %v112, %v52 : !llvm.array<3 x i64>, !llvm.ptr
%v113 = arith.extsi %v108 : i32 to i64
%v114 = arith.extsi %v109 : i32 to i64
%v115 = arith.extsi %v110 : i32 to i64
%v116 = llvm.mlir.constant(0 : i64) : i64
%v117 = llvm.getelementptr %v52[0, %v116] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v113, %v117 : i64, !llvm.ptr
%v118 = llvm.mlir.constant(1 : i64) : i64
%v119 = llvm.getelementptr %v52[0, %v118] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v114, %v119 : i64, !llvm.ptr
%v120 = llvm.mlir.constant(2 : i64) : i64
%v121 = llvm.getelementptr %v52[0, %v120] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v115, %v121 : i64, !llvm.ptr
%v122 = arith.constant 0 : i32
%v123 = arith.extsi %v122 : i32 to i64
llvm.store %v123, %v54 : i64, !llvm.ptr
%v124 = arith.constant 0 : i32
%v125 = arith.constant 3 : i32
%v126 = arith.index_cast %v124 : i32 to index
%v127 = arith.index_cast %v125 : i32 to index
%v128 = arith.constant 1 : index
cf.br ^b11(%v126 : index)
^b11(%v129: index):
%v130 = arith.cmpi slt, %v129, %v127 : index
cf.cond_br %v130, ^b12(%v129 : index), ^b13(%v129 : index)
^b12(%v131: index):
%v132 = llvm.load %v54 : !llvm.ptr -> i64
%v133 = arith.index_cast %v131 : index to i64
%v134 = llvm.getelementptr %v52[0, %v133] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
%v135 = llvm.load %v134 : !llvm.ptr -> i64
%v136 = arith.constant 1000000 : i32
%v137 = arith.extsi %v136 : i32 to i64
%v138 = arith.muli %v135, %v137 : i64
%v139 = arith.addi %v132, %v138 : i64
llvm.store %v139, %v54 : i64, !llvm.ptr
%v140 = arith.addi %v131, %v128 : index
cf.br ^b11(%v140 : index)
^b13(%v141: index):
%v142 = llvm.load %v54 : !llvm.ptr -> i64
%v143 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v144 = llvm.call @printf(%v143, %v142) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v145 = arith.constant 0 : i32
%v146 = arith.constant 0.5 : f64
%v147 = arith.constant 1.5 : f64
%v148 = arith.constant 2.5 : f64
%v149 = arith.constant 3.5 : f64
%v150 = arith.constant 32 : i64
func.call @flow_mem_note_stack(%v150) : (i64) -> ()
%v151 = llvm.mlir.zero : !llvm.array<4 x f64>
llvm.store %v151, %v56 : !llvm.array<4 x f64>, !llvm.ptr
%v152 = llvm.mlir.constant(0 : i64) : i64
%v153 = llvm.getelementptr %v56[0, %v152] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v146, %v153 : f64, !llvm.ptr
%v154 = llvm.mlir.constant(1 : i64) : i64
%v155 = llvm.getelementptr %v56[0, %v154] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v147, %v155 : f64, !llvm.ptr
%v156 = llvm.mlir.constant(2 : i64) : i64
%v157 = llvm.getelementptr %v56[0, %v156] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v148, %v157 : f64, !llvm.ptr
%v158 = llvm.mlir.constant(3 : i64) : i64
%v159 = llvm.getelementptr %v56[0, %v158] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v149, %v159 : f64, !llvm.ptr
%v160 = arith.constant 4 : i32
%v161 = arith.constant 2.0 : f64
%v162 = func.call @scale(%v56, %v160, %v161) : (!llvm.ptr, i32, f64) -> f64
%v163 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v164 = llvm.call @printf(%v163, %v162) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v165 = arith.constant 0 : i32
%v166 = arith.constant 1 : i1
%v167 = arith.constant 0 : i1
%v168 = arith.constant 2 : i64
func.call @flow_mem_note_stack(%v168) : (i64) -> ()
%v169 = llvm.mlir.zero : !llvm.array<2 x i1>
llvm.store %v169, %v58 : !llvm.array<2 x i1>, !llvm.ptr
%v170 = llvm.mlir.constant(0 : i64) : i64
%v171 = llvm.getelementptr %v58[0, %v170] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v166, %v171 : i1, !llvm.ptr
%v172 = llvm.mlir.constant(1 : i64) : i64
%v173 = llvm.getelementptr %v58[0, %v172] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v167, %v173 : i1, !llvm.ptr
%v174 = arith.constant 0 : i32
%v175 = arith.extsi %v174 : i32 to i64
%v176 = llvm.getelementptr %v58[0, %v175] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
%v177 = llvm.load %v176 : !llvm.ptr -> i1
cf.cond_br %v177, ^b14, ^b15
^b14:
%v178 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v179 = llvm.call @printf(%v178) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v180 = arith.constant 0 : i32
cf.br ^b16
^b15:
cf.br ^b16
^b16:
%v181 = arith.constant 0 : i32
func.return %v181 : i32
}
}
