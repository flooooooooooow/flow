module {
func.func private @strlen(!llvm.ptr) -> i64
func.func private @memcpy(!llvm.ptr, !llvm.ptr, i64) -> !llvm.ptr
func.func private @write(i32, !llvm.ptr, i64) -> i64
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
llvm.mlir.global internal constant @str_16("%f\0A\00") {addr_space = 0 : i32} : !llvm.array<4 x i8>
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
%v13 = arith.index_cast %v11 : index to i32
%v14 = arith.constant 3 : i32
%v15 = arith.cmpi uge, %v13, %v14 : i32
scf.if %v15 {
%v16 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v16) : (!llvm.ptr) -> ()
}
%v17 = arith.index_cast %v11 : index to i64
%v18 = llvm.getelementptr %arg0[0, %v17] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v19 = llvm.load %v18 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v20 = arith.index_cast %v11 : index to i32
%v21 = arith.constant 3 : i32
%v22 = arith.cmpi uge, %v20, %v21 : i32
scf.if %v22 {
%v23 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v23) : (!llvm.ptr) -> ()
}
%v24 = arith.index_cast %v11 : index to i64
%v25 = llvm.getelementptr %arg0[0, %v24] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v26 = llvm.getelementptr %v25[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v27 = llvm.load %v26 : !llvm.ptr -> i32
%v28 = arith.addi %v12, %v27 : i32
llvm.store %v28, %v2 : i32, !llvm.ptr
%v29 = arith.addi %v11, %v8 : index
cf.br ^b1(%v29 : index)
^b3(%v30: index):
%v31 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v31 : i32
}
func.func @add4(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: !llvm.ptr, %arg3: i32) -> () {
%v32 = arith.constant 0 : i32
%v33 = arith.index_cast %v32 : i32 to index
%v34 = arith.index_cast %arg3 : i32 to index
%v35 = arith.cmpi sle, %v33, %v34 : index
cf.cond_br %v35, ^b4, ^b5
^b4:
%v36 = arith.constant 1 : index
cf.br ^b6(%v33 : index)
^b6(%v37: index):
%v38 = arith.cmpi slt, %v37, %v34 : index
cf.cond_br %v38, ^b7(%v37 : index), ^b8(%v37 : index)
^b7(%v39: index):
%v40 = arith.index_cast %v39 : index to i64
%v41 = llvm.getelementptr %arg1[%v40] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v42 = llvm.load %v41 : !llvm.ptr -> f32
%v43 = arith.index_cast %v39 : index to i64
%v44 = llvm.getelementptr %arg2[%v43] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v45 = llvm.load %v44 : !llvm.ptr -> f32
%v46 = arith.addf %v42, %v45 : f32
%v47 = arith.index_cast %v39 : index to i64
%v48 = llvm.getelementptr %arg0[%v47] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v46, %v48 : f32, !llvm.ptr
%v49 = arith.addi %v39, %v36 : index
cf.br ^b6(%v49 : index)
^b5:
%v50 = arith.constant -1 : index
cf.br ^b9(%v33 : index)
^b9(%v51: index):
%v52 = arith.cmpi sgt, %v51, %v34 : index
cf.cond_br %v52, ^b10(%v51 : index), ^b8(%v51 : index)
^b10(%v53: index):
%v54 = arith.index_cast %v53 : index to i64
%v55 = llvm.getelementptr %arg1[%v54] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v56 = llvm.load %v55 : !llvm.ptr -> f32
%v57 = arith.index_cast %v53 : index to i64
%v58 = llvm.getelementptr %arg2[%v57] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v59 = llvm.load %v58 : !llvm.ptr -> f32
%v60 = arith.addf %v56, %v59 : f32
%v61 = arith.index_cast %v53 : index to i64
%v62 = llvm.getelementptr %arg0[%v61] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v60, %v62 : f32, !llvm.ptr
%v63 = arith.addi %v53, %v50 : index
cf.br ^b9(%v63 : index)
^b8(%v64: index):
func.return
}
func.func @main() -> i32 {
%v65 = llvm.mlir.constant(1 : i64) : i64
%v66 = llvm.alloca %v65 x !llvm.array<3 x !llvm.struct<(i32, f32)>> : (i64) -> !llvm.ptr
%v67 = llvm.mlir.constant(1 : i64) : i64
%v68 = llvm.alloca %v67 x !llvm.ptr : (i64) -> !llvm.ptr
%v69 = llvm.mlir.constant(1 : i64) : i64
%v70 = llvm.alloca %v69 x !llvm.struct<(i32, f32)> : (i64) -> !llvm.ptr
%v71 = llvm.mlir.constant(1 : i64) : i64
%v72 = llvm.alloca %v71 x !llvm.struct<(!llvm.array<4 x i32>, i32)> : (i64) -> !llvm.ptr
%v73 = llvm.mlir.constant(1 : i64) : i64
%v74 = llvm.alloca %v73 x i32 : (i64) -> !llvm.ptr
%v75 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v76 = arith.constant 1 : i32
%v77 = llvm.insertvalue %v76, %v75[0] : !llvm.struct<(i32, f32)>
%v78 = arith.constant 1.0 : f64
%v79 = arith.truncf %v78 : f64 to f32
%v80 = llvm.insertvalue %v79, %v77[1] : !llvm.struct<(i32, f32)>
%v81 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v82 = arith.constant 2 : i32
%v83 = llvm.insertvalue %v82, %v81[0] : !llvm.struct<(i32, f32)>
%v84 = arith.constant 2.0 : f64
%v85 = arith.truncf %v84 : f64 to f32
%v86 = llvm.insertvalue %v85, %v83[1] : !llvm.struct<(i32, f32)>
%v87 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v88 = arith.constant 3 : i32
%v89 = llvm.insertvalue %v88, %v87[0] : !llvm.struct<(i32, f32)>
%v90 = arith.constant 3.0 : f64
%v91 = arith.truncf %v90 : f64 to f32
%v92 = llvm.insertvalue %v91, %v89[1] : !llvm.struct<(i32, f32)>
%v93 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v93) : (i64) -> ()
%v94 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v94, %v66 : !llvm.array<3 x !llvm.struct<(i32, f32)>>, !llvm.ptr
%v95 = llvm.mlir.constant(0 : i64) : i64
%v96 = llvm.getelementptr %v66[0, %v95] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v80, %v96 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v97 = llvm.mlir.constant(1 : i64) : i64
%v98 = llvm.getelementptr %v66[0, %v97] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v86, %v98 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v99 = llvm.mlir.constant(2 : i64) : i64
%v100 = llvm.getelementptr %v66[0, %v99] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v92, %v100 : !llvm.struct<(i32, f32)>, !llvm.ptr
llvm.store %v66, %v68 : !llvm.ptr, !llvm.ptr
%v101 = arith.constant 20 : i32
%v102 = llvm.load %v68 : !llvm.ptr -> !llvm.ptr
%v103 = arith.constant 1 : i32
%v104 = arith.constant 3 : i32
%v105 = arith.cmpi uge, %v103, %v104 : i32
scf.if %v105 {
%v106 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v106) : (!llvm.ptr) -> ()
}
%v107 = arith.extsi %v103 : i32 to i64
%v108 = llvm.getelementptr %v102[0, %v107] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v109 = llvm.getelementptr %v108[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
llvm.store %v101, %v109 : i32, !llvm.ptr
%v110 = llvm.load %v68 : !llvm.ptr -> !llvm.ptr
%v111 = arith.constant 2 : i32
%v112 = arith.constant 3 : i32
%v113 = arith.cmpi uge, %v111, %v112 : i32
scf.if %v113 {
%v114 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v114) : (!llvm.ptr) -> ()
}
%v115 = arith.extsi %v111 : i32 to i64
%v116 = llvm.getelementptr %v110[0, %v115] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v117 = llvm.load %v116 : !llvm.ptr -> !llvm.struct<(i32, f32)>
llvm.store %v117, %v70 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v118 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v119 = llvm.mlir.zero : !llvm.array<4 x i32>
%v120 = arith.constant 1 : i32
%v121 = llvm.insertvalue %v120, %v119[0] : !llvm.array<4 x i32>
%v122 = arith.constant 2 : i32
%v123 = llvm.insertvalue %v122, %v121[1] : !llvm.array<4 x i32>
%v124 = arith.constant 3 : i32
%v125 = llvm.insertvalue %v124, %v123[2] : !llvm.array<4 x i32>
%v126 = arith.constant 4 : i32
%v127 = llvm.insertvalue %v126, %v125[3] : !llvm.array<4 x i32>
%v128 = llvm.insertvalue %v127, %v118[0] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v129 = arith.constant 4 : i32
%v130 = llvm.insertvalue %v129, %v128[1] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
llvm.store %v130, %v72 : !llvm.struct<(!llvm.array<4 x i32>, i32)>, !llvm.ptr
%v131 = llvm.load %v68 : !llvm.ptr -> !llvm.ptr
%v132 = func.call @sum(%v131) : (!llvm.ptr) -> i32
%v133 = llvm.load %v70 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v134 = llvm.getelementptr %v70[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v135 = llvm.load %v134 : !llvm.ptr -> i32
%v136 = arith.addi %v132, %v135 : i32
%v137 = llvm.load %v72 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v138 = llvm.getelementptr %v72[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v139 = arith.constant 3 : i32
%v140 = arith.constant 4 : i32
%v141 = arith.cmpi uge, %v139, %v140 : i32
scf.if %v141 {
%v142 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v142) : (!llvm.ptr) -> ()
}
%v143 = arith.extsi %v139 : i32 to i64
%v144 = llvm.getelementptr %v138[0, %v143] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v145 = llvm.load %v144 : !llvm.ptr -> i32
%v146 = arith.addi %v136, %v145 : i32
%v147 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v148 = llvm.call @printf(%v147, %v146) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v149 = arith.constant 0 : i32
%v150 = memref.alloca() : memref<8xi32>
%v151 = arith.constant 0 : i32
%v152 = arith.constant 8 : i32
%v153 = arith.index_cast %v151 : i32 to index
%v154 = arith.index_cast %v152 : i32 to index
%v155 = arith.constant 1 : index
cf.br ^b11(%v153 : index)
^b11(%v156: index):
%v157 = arith.cmpi slt, %v156, %v154 : index
cf.cond_br %v157, ^b12(%v156 : index), ^b13(%v156 : index)
^b12(%v158: index):
%v159 = arith.constant 2 : i32
%v160 = arith.index_cast %v158 : index to i32
%v161 = arith.muli %v160, %v159 : i32
%v162 = arith.index_cast %v158 : index to i32
%v163 = arith.constant 8 : i32
%v164 = arith.cmpi uge, %v162, %v163 : i32
scf.if %v164 {
%v165 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v165) : (!llvm.ptr) -> ()
}
memref.store %v161, %v150[%v158] : memref<8xi32>
%v166 = arith.addi %v158, %v155 : index
cf.br ^b11(%v166 : index)
^b13(%v167: index):
%v168 = arith.constant 0 : i32
llvm.store %v168, %v74 : i32, !llvm.ptr
%v169 = arith.constant 0 : i32
%v170 = arith.constant 8 : i32
%v171 = arith.index_cast %v169 : i32 to index
%v172 = arith.index_cast %v170 : i32 to index
%v173 = arith.constant 1 : index
cf.br ^b14(%v171 : index)
^b14(%v174: index):
%v175 = arith.cmpi slt, %v174, %v172 : index
cf.cond_br %v175, ^b15(%v174 : index), ^b16(%v174 : index)
^b15(%v176: index):
%v177 = llvm.load %v74 : !llvm.ptr -> i32
%v178 = arith.index_cast %v176 : index to i32
%v179 = arith.constant 8 : i32
%v180 = arith.cmpi uge, %v178, %v179 : i32
scf.if %v180 {
%v181 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v181) : (!llvm.ptr) -> ()
}
%v182 = memref.load %v150[%v176] : memref<8xi32>
%v183 = arith.addi %v177, %v182 : i32
llvm.store %v183, %v74 : i32, !llvm.ptr
%v184 = arith.addi %v176, %v173 : index
cf.br ^b14(%v184 : index)
^b16(%v185: index):
%v186 = llvm.load %v74 : !llvm.ptr -> i32
%v187 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v188 = llvm.call @printf(%v187, %v186) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v189 = arith.constant 0 : i32
%v190 = arith.constant 16 : i32
%v191 = arith.extsi %v190 : i32 to i64
%v192 = func.call @flow_mem_malloc(%v191) : (i64) -> !llvm.ptr
%v193 = arith.constant 16 : i32
%v194 = arith.extsi %v193 : i32 to i64
%v195 = func.call @flow_mem_malloc(%v194) : (i64) -> !llvm.ptr
%v196 = arith.constant 16 : i32
%v197 = arith.extsi %v196 : i32 to i64
%v198 = func.call @flow_mem_malloc(%v197) : (i64) -> !llvm.ptr
%v199 = arith.constant 0 : i32
%v200 = arith.constant 4 : i32
%v201 = arith.index_cast %v199 : i32 to index
%v202 = arith.index_cast %v200 : i32 to index
%v203 = arith.constant 1 : index
cf.br ^b17(%v201 : index)
^b17(%v204: index):
%v205 = arith.cmpi slt, %v204, %v202 : index
cf.cond_br %v205, ^b18(%v204 : index), ^b19(%v204 : index)
^b18(%v206: index):
%v207 = arith.constant 1.5 : f64
%v208 = arith.truncf %v207 : f64 to f32
%v209 = arith.index_cast %v206 : index to i64
%v210 = llvm.getelementptr %v195[%v209] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v208, %v210 : f32, !llvm.ptr
%v211 = arith.constant 2.0 : f64
%v212 = arith.truncf %v211 : f64 to f32
%v213 = arith.index_cast %v206 : index to i64
%v214 = llvm.getelementptr %v198[%v213] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v212, %v214 : f32, !llvm.ptr
%v215 = arith.addi %v206, %v203 : index
cf.br ^b17(%v215 : index)
^b19(%v216: index):
%v217 = arith.constant 4 : i32
func.call @add4(%v192, %v195, %v198, %v217) : (!llvm.ptr, !llvm.ptr, !llvm.ptr, i32) -> ()
%v218 = arith.constant 3 : i32
%v219 = arith.extsi %v218 : i32 to i64
%v220 = llvm.getelementptr %v192[%v219] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v221 = llvm.load %v220 : !llvm.ptr -> f32
%v222 = arith.extf %v221 : f32 to f64
%v223 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v224 = llvm.call @printf(%v223, %v222) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v225 = arith.constant 0 : i32
%v226 = arith.constant 0 : i32
func.return %v226 : i32
}
}
