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
%v27 = arith.cmpi sle, %v25, %v26 : index
cf.cond_br %v27, ^b4, ^b5
^b4:
%v28 = arith.constant 1 : index
cf.br ^b6(%v25 : index)
^b6(%v29: index):
%v30 = arith.cmpi slt, %v29, %v26 : index
cf.cond_br %v30, ^b7(%v29 : index), ^b8(%v29 : index)
^b7(%v31: index):
%v32 = arith.index_cast %v31 : index to i64
%v33 = llvm.getelementptr %arg1[%v32] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v34 = llvm.load %v33 : !llvm.ptr -> f32
%v35 = arith.index_cast %v31 : index to i64
%v36 = llvm.getelementptr %arg2[%v35] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v37 = llvm.load %v36 : !llvm.ptr -> f32
%v38 = arith.addf %v34, %v37 : f32
%v39 = arith.index_cast %v31 : index to i64
%v40 = llvm.getelementptr %arg0[%v39] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v38, %v40 : f32, !llvm.ptr
%v41 = arith.addi %v31, %v28 : index
cf.br ^b6(%v41 : index)
^b5:
%v42 = arith.constant -1 : index
cf.br ^b9(%v25 : index)
^b9(%v43: index):
%v44 = arith.cmpi sgt, %v43, %v26 : index
cf.cond_br %v44, ^b10(%v43 : index), ^b8(%v43 : index)
^b10(%v45: index):
%v46 = arith.index_cast %v45 : index to i64
%v47 = llvm.getelementptr %arg1[%v46] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v48 = llvm.load %v47 : !llvm.ptr -> f32
%v49 = arith.index_cast %v45 : index to i64
%v50 = llvm.getelementptr %arg2[%v49] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v51 = llvm.load %v50 : !llvm.ptr -> f32
%v52 = arith.addf %v48, %v51 : f32
%v53 = arith.index_cast %v45 : index to i64
%v54 = llvm.getelementptr %arg0[%v53] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v52, %v54 : f32, !llvm.ptr
%v55 = arith.addi %v45, %v42 : index
cf.br ^b9(%v55 : index)
^b8(%v56: index):
func.return
}
func.func @main() -> i32 {
%v57 = llvm.mlir.constant(1 : i64) : i64
%v58 = llvm.alloca %v57 x !llvm.array<3 x !llvm.struct<(i32, f32)>> : (i64) -> !llvm.ptr
%v59 = llvm.mlir.constant(1 : i64) : i64
%v60 = llvm.alloca %v59 x !llvm.ptr : (i64) -> !llvm.ptr
%v61 = llvm.mlir.constant(1 : i64) : i64
%v62 = llvm.alloca %v61 x !llvm.struct<(i32, f32)> : (i64) -> !llvm.ptr
%v63 = llvm.mlir.constant(1 : i64) : i64
%v64 = llvm.alloca %v63 x !llvm.struct<(!llvm.array<4 x i32>, i32)> : (i64) -> !llvm.ptr
%v65 = llvm.mlir.constant(1 : i64) : i64
%v66 = llvm.alloca %v65 x i32 : (i64) -> !llvm.ptr
%v67 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v68 = arith.constant 1 : i32
%v69 = llvm.insertvalue %v68, %v67[0] : !llvm.struct<(i32, f32)>
%v70 = arith.constant 1.0 : f64
%v71 = arith.truncf %v70 : f64 to f32
%v72 = llvm.insertvalue %v71, %v69[1] : !llvm.struct<(i32, f32)>
%v73 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v74 = arith.constant 2 : i32
%v75 = llvm.insertvalue %v74, %v73[0] : !llvm.struct<(i32, f32)>
%v76 = arith.constant 2.0 : f64
%v77 = arith.truncf %v76 : f64 to f32
%v78 = llvm.insertvalue %v77, %v75[1] : !llvm.struct<(i32, f32)>
%v79 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v80 = arith.constant 3 : i32
%v81 = llvm.insertvalue %v80, %v79[0] : !llvm.struct<(i32, f32)>
%v82 = arith.constant 3.0 : f64
%v83 = arith.truncf %v82 : f64 to f32
%v84 = llvm.insertvalue %v83, %v81[1] : !llvm.struct<(i32, f32)>
%v85 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v85) : (i64) -> ()
%v86 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v86, %v58 : !llvm.array<3 x !llvm.struct<(i32, f32)>>, !llvm.ptr
%v87 = llvm.mlir.constant(0 : i64) : i64
%v88 = llvm.getelementptr %v58[0, %v87] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v72, %v88 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v89 = llvm.mlir.constant(1 : i64) : i64
%v90 = llvm.getelementptr %v58[0, %v89] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v78, %v90 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v91 = llvm.mlir.constant(2 : i64) : i64
%v92 = llvm.getelementptr %v58[0, %v91] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v84, %v92 : !llvm.struct<(i32, f32)>, !llvm.ptr
llvm.store %v58, %v60 : !llvm.ptr, !llvm.ptr
%v93 = arith.constant 20 : i32
%v94 = llvm.load %v60 : !llvm.ptr -> !llvm.ptr
%v95 = arith.constant 1 : i32
%v96 = arith.extsi %v95 : i32 to i64
%v97 = llvm.getelementptr %v94[0, %v96] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v98 = llvm.getelementptr %v97[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
llvm.store %v93, %v98 : i32, !llvm.ptr
%v99 = llvm.load %v60 : !llvm.ptr -> !llvm.ptr
%v100 = arith.constant 2 : i32
%v101 = arith.extsi %v100 : i32 to i64
%v102 = llvm.getelementptr %v99[0, %v101] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v103 = llvm.load %v102 : !llvm.ptr -> !llvm.struct<(i32, f32)>
llvm.store %v103, %v62 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v104 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v105 = llvm.mlir.zero : !llvm.array<4 x i32>
%v106 = arith.constant 1 : i32
%v107 = llvm.insertvalue %v106, %v105[0] : !llvm.array<4 x i32>
%v108 = arith.constant 2 : i32
%v109 = llvm.insertvalue %v108, %v107[1] : !llvm.array<4 x i32>
%v110 = arith.constant 3 : i32
%v111 = llvm.insertvalue %v110, %v109[2] : !llvm.array<4 x i32>
%v112 = arith.constant 4 : i32
%v113 = llvm.insertvalue %v112, %v111[3] : !llvm.array<4 x i32>
%v114 = llvm.insertvalue %v113, %v104[0] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v115 = arith.constant 4 : i32
%v116 = llvm.insertvalue %v115, %v114[1] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
llvm.store %v116, %v64 : !llvm.struct<(!llvm.array<4 x i32>, i32)>, !llvm.ptr
%v117 = llvm.load %v60 : !llvm.ptr -> !llvm.ptr
%v118 = func.call @sum(%v117) : (!llvm.ptr) -> i32
%v119 = llvm.load %v62 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v120 = llvm.getelementptr %v62[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v121 = llvm.load %v120 : !llvm.ptr -> i32
%v122 = arith.addi %v118, %v121 : i32
%v123 = llvm.load %v64 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v124 = llvm.getelementptr %v64[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v125 = arith.constant 3 : i32
%v126 = arith.extsi %v125 : i32 to i64
%v127 = llvm.getelementptr %v124[0, %v126] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v128 = llvm.load %v127 : !llvm.ptr -> i32
%v129 = arith.addi %v122, %v128 : i32
%v130 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v131 = llvm.call @printf(%v130, %v129) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v132 = arith.constant 0 : i32
%v133 = memref.alloca() : memref<8xi32>
%v134 = arith.constant 0 : i32
%v135 = arith.constant 8 : i32
%v136 = arith.index_cast %v134 : i32 to index
%v137 = arith.index_cast %v135 : i32 to index
%v138 = arith.constant 1 : index
cf.br ^b11(%v136 : index)
^b11(%v139: index):
%v140 = arith.cmpi slt, %v139, %v137 : index
cf.cond_br %v140, ^b12(%v139 : index), ^b13(%v139 : index)
^b12(%v141: index):
%v142 = arith.constant 2 : i32
%v143 = arith.index_cast %v141 : index to i32
%v144 = arith.muli %v143, %v142 : i32
memref.store %v144, %v133[%v141] : memref<8xi32>
%v145 = arith.addi %v141, %v138 : index
cf.br ^b11(%v145 : index)
^b13(%v146: index):
%v147 = arith.constant 0 : i32
llvm.store %v147, %v66 : i32, !llvm.ptr
%v148 = arith.constant 0 : i32
%v149 = arith.constant 8 : i32
%v150 = arith.index_cast %v148 : i32 to index
%v151 = arith.index_cast %v149 : i32 to index
%v152 = arith.constant 1 : index
cf.br ^b14(%v150 : index)
^b14(%v153: index):
%v154 = arith.cmpi slt, %v153, %v151 : index
cf.cond_br %v154, ^b15(%v153 : index), ^b16(%v153 : index)
^b15(%v155: index):
%v156 = llvm.load %v66 : !llvm.ptr -> i32
%v157 = memref.load %v133[%v155] : memref<8xi32>
%v158 = arith.addi %v156, %v157 : i32
llvm.store %v158, %v66 : i32, !llvm.ptr
%v159 = arith.addi %v155, %v152 : index
cf.br ^b14(%v159 : index)
^b16(%v160: index):
%v161 = llvm.load %v66 : !llvm.ptr -> i32
%v162 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v163 = llvm.call @printf(%v162, %v161) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v164 = arith.constant 0 : i32
%v165 = arith.constant 16 : i32
%v166 = arith.extsi %v165 : i32 to i64
%v167 = func.call @flow_mem_malloc(%v166) : (i64) -> !llvm.ptr
%v168 = arith.constant 16 : i32
%v169 = arith.extsi %v168 : i32 to i64
%v170 = func.call @flow_mem_malloc(%v169) : (i64) -> !llvm.ptr
%v171 = arith.constant 16 : i32
%v172 = arith.extsi %v171 : i32 to i64
%v173 = func.call @flow_mem_malloc(%v172) : (i64) -> !llvm.ptr
%v174 = arith.constant 0 : i32
%v175 = arith.constant 4 : i32
%v176 = arith.index_cast %v174 : i32 to index
%v177 = arith.index_cast %v175 : i32 to index
%v178 = arith.constant 1 : index
cf.br ^b17(%v176 : index)
^b17(%v179: index):
%v180 = arith.cmpi slt, %v179, %v177 : index
cf.cond_br %v180, ^b18(%v179 : index), ^b19(%v179 : index)
^b18(%v181: index):
%v182 = arith.constant 1.5 : f64
%v183 = arith.truncf %v182 : f64 to f32
%v184 = arith.index_cast %v181 : index to i64
%v185 = llvm.getelementptr %v170[%v184] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v183, %v185 : f32, !llvm.ptr
%v186 = arith.constant 2.0 : f64
%v187 = arith.truncf %v186 : f64 to f32
%v188 = arith.index_cast %v181 : index to i64
%v189 = llvm.getelementptr %v173[%v188] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v187, %v189 : f32, !llvm.ptr
%v190 = arith.addi %v181, %v178 : index
cf.br ^b17(%v190 : index)
^b19(%v191: index):
%v192 = arith.constant 4 : i32
func.call @add4(%v167, %v170, %v173, %v192) : (!llvm.ptr, !llvm.ptr, !llvm.ptr, i32) -> ()
%v193 = arith.constant 3 : i32
%v194 = arith.extsi %v193 : i32 to i64
%v195 = llvm.getelementptr %v167[%v194] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v196 = llvm.load %v195 : !llvm.ptr -> f32
%v197 = arith.extf %v196 : f32 to f64
%v198 = llvm.mlir.addressof @str_13 : !llvm.ptr
%v199 = llvm.call @printf(%v198, %v197) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v200 = arith.constant 0 : i32
%v201 = arith.constant 0 : i32
func.return %v201 : i32
}
}
