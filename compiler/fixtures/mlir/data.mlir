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
llvm.mlir.global internal constant @str_12("%d\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
llvm.mlir.global internal constant @str_13("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
// Struct: P
// Fields:
//   x: i32
//   y: f32
// Struct: Box
// Fields:
//   vals: memref<4xi32>
//   n: i32
func.func @sum(%arg0: !llvm.ptr) -> i32 {
%v1 = llvm.mlir.constant(1 : i64) : i64
%v2 = llvm.alloca %v1 x i32 : (i64) -> !llvm.ptr
%v3 = arith.constant 0 : i32
llvm.store %v3, %v2 : i32, !llvm.ptr
%v4 = arith.constant 0 : i32
%v5 = arith.constant 3 : i32
%v6 = arith.index_cast %v4 : i32 to index
%v7 = arith.index_cast %v5 : i32 to index
%v8 = arith.constant 1 : index
cf.br ^b1(%v6 : index)
^b1(%v9: index):
%v10 = arith.cmpi slt, %v9, %v7 : index
cf.cond_br %v10, ^b2(%v9 : index), ^b3(%v9 : index)
^b2(%v11: index):
%v12 = llvm.load %v2 : !llvm.ptr -> i32
%v13 = arith.index_cast %v11 : index to i64
%v14 = llvm.getelementptr %arg0[0, %v13] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v15 = llvm.load %v14 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v16 = arith.index_cast %v11 : index to i64
%v17 = llvm.getelementptr %arg0[0, %v16] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v18 = llvm.getelementptr %v17[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v19 = llvm.load %v18 : !llvm.ptr -> i32
%v20 = arith.addi %v12, %v19 : i32
llvm.store %v20, %v2 : i32, !llvm.ptr
%v21 = arith.addi %v11, %v8 : index
cf.br ^b1(%v21 : index)
^b3(%v22: index):
%v23 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v23 : i32
}
func.func @add4(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: !llvm.ptr, %arg3: i32) -> () {
%v24 = arith.constant 0 : i32
%v25 = arith.index_cast %v24 : i32 to index
%v26 = arith.index_cast %arg3 : i32 to index
%v27 = arith.constant 1 : index
%v28 = arith.constant -1 : index
%v29 = arith.cmpi sle, %v25, %v26 : index
%v30 = arith.select %v29, %v27, %v28 : index
cf.cond_br %v29, ^b4, ^b5
^b4:
%v31 = arith.constant 1 : index
cf.br ^b6(%v25 : index)
^b6(%v32: index):
%v33 = arith.cmpi slt, %v32, %v26 : index
cf.cond_br %v33, ^b7(%v32 : index), ^b8(%v32 : index)
^b7(%v34: index):
%v35 = arith.index_cast %v34 : index to i64
%v36 = llvm.getelementptr %arg1[%v35] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v37 = llvm.load %v36 : !llvm.ptr -> f32
%v38 = arith.index_cast %v34 : index to i64
%v39 = llvm.getelementptr %arg2[%v38] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v40 = llvm.load %v39 : !llvm.ptr -> f32
%v41 = arith.addf %v37, %v40 : f32
%v42 = arith.index_cast %v34 : index to i64
%v43 = llvm.getelementptr %arg0[%v42] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v41, %v43 : f32, !llvm.ptr
%v44 = arith.addi %v34, %v31 : index
cf.br ^b6(%v44 : index)
^b5:
%v45 = arith.constant -1 : index
cf.br ^b9(%v25 : index)
^b9(%v46: index):
%v47 = arith.cmpi sgt, %v46, %v26 : index
cf.cond_br %v47, ^b10(%v46 : index), ^b8(%v46 : index)
^b10(%v48: index):
%v49 = arith.index_cast %v48 : index to i64
%v50 = llvm.getelementptr %arg1[%v49] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v51 = llvm.load %v50 : !llvm.ptr -> f32
%v52 = arith.index_cast %v48 : index to i64
%v53 = llvm.getelementptr %arg2[%v52] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v54 = llvm.load %v53 : !llvm.ptr -> f32
%v55 = arith.addf %v51, %v54 : f32
%v56 = arith.index_cast %v48 : index to i64
%v57 = llvm.getelementptr %arg0[%v56] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v55, %v57 : f32, !llvm.ptr
%v58 = arith.addi %v48, %v45 : index
cf.br ^b9(%v58 : index)
^b8(%v59: index):
func.return
}
func.func @main() -> i32 {
%v60 = llvm.mlir.constant(1 : i64) : i64
%v61 = llvm.alloca %v60 x !llvm.array<3 x !llvm.struct<(i32, f32)>> : (i64) -> !llvm.ptr
%v62 = llvm.mlir.constant(1 : i64) : i64
%v63 = llvm.alloca %v62 x !llvm.ptr : (i64) -> !llvm.ptr
%v64 = llvm.mlir.constant(1 : i64) : i64
%v65 = llvm.alloca %v64 x !llvm.struct<(i32, f32)> : (i64) -> !llvm.ptr
%v66 = llvm.mlir.constant(1 : i64) : i64
%v67 = llvm.alloca %v66 x !llvm.struct<(!llvm.array<4 x i32>, i32)> : (i64) -> !llvm.ptr
%v68 = llvm.mlir.constant(1 : i64) : i64
%v69 = llvm.alloca %v68 x i32 : (i64) -> !llvm.ptr
%v70 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v71 = arith.constant 1 : i32
%v72 = llvm.insertvalue %v71, %v70[0] : !llvm.struct<(i32, f32)>
%v73 = arith.constant 1.0 : f64
%v74 = arith.truncf %v73 : f64 to f32
%v75 = llvm.insertvalue %v74, %v72[1] : !llvm.struct<(i32, f32)>
%v76 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v77 = arith.constant 2 : i32
%v78 = llvm.insertvalue %v77, %v76[0] : !llvm.struct<(i32, f32)>
%v79 = arith.constant 2.0 : f64
%v80 = arith.truncf %v79 : f64 to f32
%v81 = llvm.insertvalue %v80, %v78[1] : !llvm.struct<(i32, f32)>
%v82 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v83 = arith.constant 3 : i32
%v84 = llvm.insertvalue %v83, %v82[0] : !llvm.struct<(i32, f32)>
%v85 = arith.constant 3.0 : f64
%v86 = arith.truncf %v85 : f64 to f32
%v87 = llvm.insertvalue %v86, %v84[1] : !llvm.struct<(i32, f32)>
%v88 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v88) : (i64) -> ()
%v89 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v89, %v61 : !llvm.array<3 x !llvm.struct<(i32, f32)>>, !llvm.ptr
%v90 = llvm.mlir.constant(0 : i64) : i64
%v91 = llvm.getelementptr %v61[0, %v90] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v75, %v91 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v92 = llvm.mlir.constant(1 : i64) : i64
%v93 = llvm.getelementptr %v61[0, %v92] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v81, %v93 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v94 = llvm.mlir.constant(2 : i64) : i64
%v95 = llvm.getelementptr %v61[0, %v94] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v87, %v95 : !llvm.struct<(i32, f32)>, !llvm.ptr
llvm.store %v61, %v63 : !llvm.ptr, !llvm.ptr
%v96 = arith.constant 20 : i32
%v97 = llvm.load %v63 : !llvm.ptr -> !llvm.ptr
%v98 = arith.constant 1 : i32
%v99 = arith.extsi %v98 : i32 to i64
%v100 = llvm.getelementptr %v97[0, %v99] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v101 = llvm.getelementptr %v100[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
llvm.store %v96, %v101 : i32, !llvm.ptr
%v102 = llvm.load %v63 : !llvm.ptr -> !llvm.ptr
%v103 = arith.constant 2 : i32
%v104 = arith.extsi %v103 : i32 to i64
%v105 = llvm.getelementptr %v102[0, %v104] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v106 = llvm.load %v105 : !llvm.ptr -> !llvm.struct<(i32, f32)>
llvm.store %v106, %v65 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v107 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v108 = llvm.mlir.zero : !llvm.array<4 x i32>
%v109 = arith.constant 1 : i32
%v110 = llvm.insertvalue %v109, %v108[0] : !llvm.array<4 x i32>
%v111 = arith.constant 2 : i32
%v112 = llvm.insertvalue %v111, %v110[1] : !llvm.array<4 x i32>
%v113 = arith.constant 3 : i32
%v114 = llvm.insertvalue %v113, %v112[2] : !llvm.array<4 x i32>
%v115 = arith.constant 4 : i32
%v116 = llvm.insertvalue %v115, %v114[3] : !llvm.array<4 x i32>
%v117 = llvm.insertvalue %v116, %v107[0] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v118 = arith.constant 4 : i32
%v119 = llvm.insertvalue %v118, %v117[1] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
llvm.store %v119, %v67 : !llvm.struct<(!llvm.array<4 x i32>, i32)>, !llvm.ptr
%v120 = llvm.load %v63 : !llvm.ptr -> !llvm.ptr
%v121 = func.call @sum(%v120) : (!llvm.ptr) -> i32
%v122 = llvm.load %v65 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v123 = llvm.getelementptr %v65[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v124 = llvm.load %v123 : !llvm.ptr -> i32
%v125 = arith.addi %v121, %v124 : i32
%v126 = llvm.load %v67 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v127 = llvm.getelementptr %v67[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v128 = arith.constant 3 : i32
%v129 = arith.extsi %v128 : i32 to i64
%v130 = llvm.getelementptr %v127[0, %v129] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v131 = llvm.load %v130 : !llvm.ptr -> i32
%v132 = arith.addi %v125, %v131 : i32
%v133 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v134 = llvm.call @printf(%v133, %v132) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v135 = arith.constant 0 : i32
%v136 = memref.alloca() : memref<8xi32>
%v137 = arith.constant 0 : i32
%v138 = arith.constant 8 : i32
%v139 = arith.index_cast %v137 : i32 to index
%v140 = arith.index_cast %v138 : i32 to index
%v141 = arith.constant 1 : index
cf.br ^b11(%v139 : index)
^b11(%v142: index):
%v143 = arith.cmpi slt, %v142, %v140 : index
cf.cond_br %v143, ^b12(%v142 : index), ^b13(%v142 : index)
^b12(%v144: index):
%v145 = arith.constant 2 : i32
%v146 = arith.index_cast %v144 : index to i32
%v147 = arith.muli %v146, %v145 : i32
memref.store %v147, %v136[%v144] : memref<8xi32>
%v148 = arith.addi %v144, %v141 : index
cf.br ^b11(%v148 : index)
^b13(%v149: index):
%v150 = arith.constant 0 : i32
llvm.store %v150, %v69 : i32, !llvm.ptr
%v151 = arith.constant 0 : i32
%v152 = arith.constant 8 : i32
%v153 = arith.index_cast %v151 : i32 to index
%v154 = arith.index_cast %v152 : i32 to index
%v155 = arith.constant 1 : index
cf.br ^b14(%v153 : index)
^b14(%v156: index):
%v157 = arith.cmpi slt, %v156, %v154 : index
cf.cond_br %v157, ^b15(%v156 : index), ^b16(%v156 : index)
^b15(%v158: index):
%v159 = llvm.load %v69 : !llvm.ptr -> i32
%v160 = memref.load %v136[%v158] : memref<8xi32>
%v161 = arith.addi %v159, %v160 : i32
llvm.store %v161, %v69 : i32, !llvm.ptr
%v162 = arith.addi %v158, %v155 : index
cf.br ^b14(%v162 : index)
^b16(%v163: index):
%v164 = llvm.load %v69 : !llvm.ptr -> i32
%v165 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v166 = llvm.call @printf(%v165, %v164) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v167 = arith.constant 0 : i32
%v168 = arith.constant 16 : i32
%v169 = arith.extsi %v168 : i32 to i64
%v170 = func.call @flow_mem_malloc(%v169) : (i64) -> !llvm.ptr
%v171 = arith.constant 16 : i32
%v172 = arith.extsi %v171 : i32 to i64
%v173 = func.call @flow_mem_malloc(%v172) : (i64) -> !llvm.ptr
%v174 = arith.constant 16 : i32
%v175 = arith.extsi %v174 : i32 to i64
%v176 = func.call @flow_mem_malloc(%v175) : (i64) -> !llvm.ptr
%v177 = arith.constant 0 : i32
%v178 = arith.constant 4 : i32
%v179 = arith.index_cast %v177 : i32 to index
%v180 = arith.index_cast %v178 : i32 to index
%v181 = arith.constant 1 : index
cf.br ^b17(%v179 : index)
^b17(%v182: index):
%v183 = arith.cmpi slt, %v182, %v180 : index
cf.cond_br %v183, ^b18(%v182 : index), ^b19(%v182 : index)
^b18(%v184: index):
%v185 = arith.constant 1.5 : f64
%v186 = arith.truncf %v185 : f64 to f32
%v187 = arith.index_cast %v184 : index to i64
%v188 = llvm.getelementptr %v173[%v187] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v186, %v188 : f32, !llvm.ptr
%v189 = arith.constant 2.0 : f64
%v190 = arith.truncf %v189 : f64 to f32
%v191 = arith.index_cast %v184 : index to i64
%v192 = llvm.getelementptr %v176[%v191] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v190, %v192 : f32, !llvm.ptr
%v193 = arith.addi %v184, %v181 : index
cf.br ^b17(%v193 : index)
^b19(%v194: index):
%v195 = arith.constant 4 : i32
func.call @add4(%v170, %v173, %v176, %v195) : (!llvm.ptr, !llvm.ptr, !llvm.ptr, i32) -> ()
%v196 = arith.constant 3 : i32
%v197 = arith.extsi %v196 : i32 to i64
%v198 = llvm.getelementptr %v170[%v197] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v199 = llvm.load %v198 : !llvm.ptr -> f32
%v200 = arith.extf %v199 : f32 to f64
%v201 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v202 = llvm.call @printf(%v201, %v200) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v203 = arith.constant 0 : i32
%v204 = arith.constant 0 : i32
func.return %v204 : i32
}
}
