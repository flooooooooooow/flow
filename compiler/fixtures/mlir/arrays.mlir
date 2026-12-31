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
%v26 = arith.constant 1 : index
%v27 = arith.constant -1 : index
%v28 = arith.cmpi sle, %v24, %v25 : index
%v29 = arith.select %v28, %v26, %v27 : index
cf.cond_br %v28, ^b4, ^b5
^b4:
%v30 = arith.constant 1 : index
cf.br ^b6(%v24 : index)
^b6(%v31: index):
%v32 = arith.cmpi slt, %v31, %v25 : index
cf.cond_br %v32, ^b7(%v31 : index), ^b8(%v31 : index)
^b7(%v33: index):
%v34 = llvm.load %v21 : !llvm.ptr -> f64
%v35 = arith.index_cast %v33 : index to i64
%v36 = llvm.getelementptr %arg0[%v35] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v37 = llvm.load %v36 : !llvm.ptr -> f64
%v38 = llvm.intr.fmuladd(%v37, %arg2, %v34) : (f64, f64, f64) -> f64
llvm.store %v38, %v21 : f64, !llvm.ptr
%v39 = arith.addi %v33, %v30 : index
cf.br ^b6(%v39 : index)
^b5:
%v40 = arith.constant -1 : index
cf.br ^b9(%v24 : index)
^b9(%v41: index):
%v42 = arith.cmpi sgt, %v41, %v25 : index
cf.cond_br %v42, ^b10(%v41 : index), ^b8(%v41 : index)
^b10(%v43: index):
%v44 = llvm.load %v21 : !llvm.ptr -> f64
%v45 = arith.index_cast %v43 : index to i64
%v46 = llvm.getelementptr %arg0[%v45] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v47 = llvm.load %v46 : !llvm.ptr -> f64
%v48 = llvm.intr.fmuladd(%v47, %arg2, %v44) : (f64, f64, f64) -> f64
llvm.store %v48, %v21 : f64, !llvm.ptr
%v49 = arith.addi %v43, %v40 : index
cf.br ^b9(%v49 : index)
^b8(%v50: index):
%v51 = llvm.load %v21 : !llvm.ptr -> f64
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
%v80 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v81 = llvm.call @printf(%v80, %v79) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v82 = arith.constant 0 : i32
%v83 = arith.constant 40 : i32
%v84 = arith.constant 2 : i32
%v85 = arith.extsi %v84 : i32 to i64
%v86 = llvm.getelementptr %v53[0, %v85] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v83, %v86 : i32, !llvm.ptr
%v87 = arith.constant 4 : i32
%v88 = arith.extsi %v87 : i32 to i64
%v89 = llvm.getelementptr %v53[0, %v88] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v90 = llvm.load %v89 : !llvm.ptr -> i32
%v91 = arith.constant 100 : i32
%v92 = arith.addi %v90, %v91 : i32
%v93 = arith.extsi %v87 : i32 to i64
%v94 = llvm.getelementptr %v53[0, %v93] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v92, %v94 : i32, !llvm.ptr
%v95 = func.call @total(%v53) : (!llvm.ptr) -> i32
%v96 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v97 = llvm.call @printf(%v96, %v95) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v98 = arith.constant 0 : i32
%v99 = arith.constant 2 : i32
%v100 = arith.extsi %v99 : i32 to i64
%v101 = llvm.getelementptr %v53[0, %v100] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v102 = llvm.load %v101 : !llvm.ptr -> i32
%v103 = arith.constant 4 : i32
%v104 = arith.extsi %v103 : i32 to i64
%v105 = llvm.getelementptr %v53[0, %v104] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v106 = llvm.load %v105 : !llvm.ptr -> i32
%v107 = arith.addi %v102, %v106 : i32
%v108 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v109 = llvm.call @printf(%v108, %v107) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v110 = arith.constant 0 : i32
%v111 = arith.constant 1 : i32
%v112 = arith.constant 2 : i32
%v113 = arith.constant 3 : i32
%v114 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v114) : (i64) -> ()
%v115 = llvm.mlir.zero : !llvm.array<3 x i64>
llvm.store %v115, %v55 : !llvm.array<3 x i64>, !llvm.ptr
%v116 = arith.extsi %v111 : i32 to i64
%v117 = arith.extsi %v112 : i32 to i64
%v118 = arith.extsi %v113 : i32 to i64
%v119 = llvm.mlir.constant(0 : i64) : i64
%v120 = llvm.getelementptr %v55[0, %v119] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v116, %v120 : i64, !llvm.ptr
%v121 = llvm.mlir.constant(1 : i64) : i64
%v122 = llvm.getelementptr %v55[0, %v121] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v117, %v122 : i64, !llvm.ptr
%v123 = llvm.mlir.constant(2 : i64) : i64
%v124 = llvm.getelementptr %v55[0, %v123] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v118, %v124 : i64, !llvm.ptr
%v125 = arith.constant 0 : i32
%v126 = arith.extsi %v125 : i32 to i64
llvm.store %v126, %v57 : i64, !llvm.ptr
%v127 = arith.constant 0 : i32
%v128 = arith.constant 3 : i32
%v129 = arith.index_cast %v127 : i32 to index
%v130 = arith.index_cast %v128 : i32 to index
%v131 = arith.constant 1 : index
cf.br ^b11(%v129 : index)
^b11(%v132: index):
%v133 = arith.cmpi slt, %v132, %v130 : index
cf.cond_br %v133, ^b12(%v132 : index), ^b13(%v132 : index)
^b12(%v134: index):
%v135 = llvm.load %v57 : !llvm.ptr -> i64
%v136 = arith.index_cast %v134 : index to i64
%v137 = llvm.getelementptr %v55[0, %v136] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
%v138 = llvm.load %v137 : !llvm.ptr -> i64
%v139 = arith.constant 1000000 : i32
%v140 = arith.extsi %v139 : i32 to i64
%v141 = arith.muli %v138, %v140 : i64
%v142 = arith.addi %v135, %v141 : i64
llvm.store %v142, %v57 : i64, !llvm.ptr
%v143 = arith.addi %v134, %v131 : index
cf.br ^b11(%v143 : index)
^b13(%v144: index):
%v145 = llvm.load %v57 : !llvm.ptr -> i64
%v146 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v147 = llvm.call @printf(%v146, %v145) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v148 = arith.constant 0 : i32
%v149 = arith.constant 0.5 : f64
%v150 = arith.constant 1.5 : f64
%v151 = arith.constant 2.5 : f64
%v152 = arith.constant 3.5 : f64
%v153 = arith.constant 32 : i64
func.call @flow_mem_note_stack(%v153) : (i64) -> ()
%v154 = llvm.mlir.zero : !llvm.array<4 x f64>
llvm.store %v154, %v59 : !llvm.array<4 x f64>, !llvm.ptr
%v155 = llvm.mlir.constant(0 : i64) : i64
%v156 = llvm.getelementptr %v59[0, %v155] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v149, %v156 : f64, !llvm.ptr
%v157 = llvm.mlir.constant(1 : i64) : i64
%v158 = llvm.getelementptr %v59[0, %v157] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v150, %v158 : f64, !llvm.ptr
%v159 = llvm.mlir.constant(2 : i64) : i64
%v160 = llvm.getelementptr %v59[0, %v159] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v151, %v160 : f64, !llvm.ptr
%v161 = llvm.mlir.constant(3 : i64) : i64
%v162 = llvm.getelementptr %v59[0, %v161] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v152, %v162 : f64, !llvm.ptr
%v163 = arith.constant 4 : i32
%v164 = arith.constant 2.0 : f64
%v165 = func.call @scale(%v59, %v163, %v164) : (!llvm.ptr, i32, f64) -> f64
%v166 = llvm.mlir.addressof @str_14 : !llvm.ptr
%v167 = llvm.call @printf(%v166, %v165) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v168 = arith.constant 0 : i32
%v169 = arith.constant 1 : i1
%v170 = arith.constant 0 : i1
%v171 = arith.constant 2 : i64
func.call @flow_mem_note_stack(%v171) : (i64) -> ()
%v172 = llvm.mlir.zero : !llvm.array<2 x i1>
llvm.store %v172, %v61 : !llvm.array<2 x i1>, !llvm.ptr
%v173 = llvm.mlir.constant(0 : i64) : i64
%v174 = llvm.getelementptr %v61[0, %v173] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v169, %v174 : i1, !llvm.ptr
%v175 = llvm.mlir.constant(1 : i64) : i64
%v176 = llvm.getelementptr %v61[0, %v175] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v170, %v176 : i1, !llvm.ptr
%v177 = arith.constant 0 : i32
%v178 = arith.extsi %v177 : i32 to i64
%v179 = llvm.getelementptr %v61[0, %v178] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
%v180 = llvm.load %v179 : !llvm.ptr -> i1
cf.cond_br %v180, ^b14, ^b15
^b14:
%v181 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v182 = llvm.call @printf(%v181) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v183 = arith.constant 0 : i32
cf.br ^b16
^b15:
cf.br ^b16
^b16:
%v184 = arith.constant 0 : i32
func.return %v184 : i32
}
}
