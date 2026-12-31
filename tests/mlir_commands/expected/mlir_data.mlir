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
%v35 = arith.constant 1 : index
%v36 = arith.constant -1 : index
%v37 = arith.cmpi sle, %v33, %v34 : index
%v38 = arith.select %v37, %v35, %v36 : index
cf.cond_br %v37, ^b4, ^b5
^b4:
%v39 = arith.constant 1 : index
cf.br ^b6(%v33 : index)
^b6(%v40: index):
%v41 = arith.cmpi slt, %v40, %v34 : index
cf.cond_br %v41, ^b7(%v40 : index), ^b8(%v40 : index)
^b7(%v42: index):
%v43 = arith.index_cast %v42 : index to i64
%v44 = llvm.getelementptr %arg1[%v43] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v45 = llvm.load %v44 : !llvm.ptr -> f32
%v46 = arith.index_cast %v42 : index to i64
%v47 = llvm.getelementptr %arg2[%v46] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v48 = llvm.load %v47 : !llvm.ptr -> f32
%v49 = arith.addf %v45, %v48 : f32
%v50 = arith.index_cast %v42 : index to i64
%v51 = llvm.getelementptr %arg0[%v50] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v49, %v51 : f32, !llvm.ptr
%v52 = arith.addi %v42, %v39 : index
cf.br ^b6(%v52 : index)
^b5:
%v53 = arith.constant -1 : index
cf.br ^b9(%v33 : index)
^b9(%v54: index):
%v55 = arith.cmpi sgt, %v54, %v34 : index
cf.cond_br %v55, ^b10(%v54 : index), ^b8(%v54 : index)
^b10(%v56: index):
%v57 = arith.index_cast %v56 : index to i64
%v58 = llvm.getelementptr %arg1[%v57] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v59 = llvm.load %v58 : !llvm.ptr -> f32
%v60 = arith.index_cast %v56 : index to i64
%v61 = llvm.getelementptr %arg2[%v60] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v62 = llvm.load %v61 : !llvm.ptr -> f32
%v63 = arith.addf %v59, %v62 : f32
%v64 = arith.index_cast %v56 : index to i64
%v65 = llvm.getelementptr %arg0[%v64] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v63, %v65 : f32, !llvm.ptr
%v66 = arith.addi %v56, %v53 : index
cf.br ^b9(%v66 : index)
^b8(%v67: index):
func.return
}
func.func @main() -> i32 {
%v68 = llvm.mlir.constant(1 : i64) : i64
%v69 = llvm.alloca %v68 x !llvm.array<3 x !llvm.struct<(i32, f32)>> : (i64) -> !llvm.ptr
%v70 = llvm.mlir.constant(1 : i64) : i64
%v71 = llvm.alloca %v70 x !llvm.ptr : (i64) -> !llvm.ptr
%v72 = llvm.mlir.constant(1 : i64) : i64
%v73 = llvm.alloca %v72 x !llvm.struct<(i32, f32)> : (i64) -> !llvm.ptr
%v74 = llvm.mlir.constant(1 : i64) : i64
%v75 = llvm.alloca %v74 x !llvm.struct<(!llvm.array<4 x i32>, i32)> : (i64) -> !llvm.ptr
%v76 = llvm.mlir.constant(1 : i64) : i64
%v77 = llvm.alloca %v76 x i32 : (i64) -> !llvm.ptr
%v78 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v79 = arith.constant 1 : i32
%v80 = llvm.insertvalue %v79, %v78[0] : !llvm.struct<(i32, f32)>
%v81 = arith.constant 1.0 : f64
%v82 = arith.truncf %v81 : f64 to f32
%v83 = llvm.insertvalue %v82, %v80[1] : !llvm.struct<(i32, f32)>
%v84 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v85 = arith.constant 2 : i32
%v86 = llvm.insertvalue %v85, %v84[0] : !llvm.struct<(i32, f32)>
%v87 = arith.constant 2.0 : f64
%v88 = arith.truncf %v87 : f64 to f32
%v89 = llvm.insertvalue %v88, %v86[1] : !llvm.struct<(i32, f32)>
%v90 = llvm.mlir.undef : !llvm.struct<(i32, f32)>
%v91 = arith.constant 3 : i32
%v92 = llvm.insertvalue %v91, %v90[0] : !llvm.struct<(i32, f32)>
%v93 = arith.constant 3.0 : f64
%v94 = arith.truncf %v93 : f64 to f32
%v95 = llvm.insertvalue %v94, %v92[1] : !llvm.struct<(i32, f32)>
%v96 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v96) : (i64) -> ()
%v97 = llvm.mlir.zero : !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v97, %v69 : !llvm.array<3 x !llvm.struct<(i32, f32)>>, !llvm.ptr
%v98 = llvm.mlir.constant(0 : i64) : i64
%v99 = llvm.getelementptr %v69[0, %v98] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v83, %v99 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v100 = llvm.mlir.constant(1 : i64) : i64
%v101 = llvm.getelementptr %v69[0, %v100] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v89, %v101 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v102 = llvm.mlir.constant(2 : i64) : i64
%v103 = llvm.getelementptr %v69[0, %v102] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
llvm.store %v95, %v103 : !llvm.struct<(i32, f32)>, !llvm.ptr
llvm.store %v69, %v71 : !llvm.ptr, !llvm.ptr
%v104 = arith.constant 20 : i32
%v105 = llvm.load %v71 : !llvm.ptr -> !llvm.ptr
%v106 = arith.constant 1 : i32
%v107 = arith.constant 3 : i32
%v108 = arith.cmpi uge, %v106, %v107 : i32
scf.if %v108 {
%v109 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v109) : (!llvm.ptr) -> ()
}
%v110 = arith.extsi %v106 : i32 to i64
%v111 = llvm.getelementptr %v105[0, %v110] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v112 = llvm.getelementptr %v111[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
llvm.store %v104, %v112 : i32, !llvm.ptr
%v113 = llvm.load %v71 : !llvm.ptr -> !llvm.ptr
%v114 = arith.constant 2 : i32
%v115 = arith.constant 3 : i32
%v116 = arith.cmpi uge, %v114, %v115 : i32
scf.if %v116 {
%v117 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v117) : (!llvm.ptr) -> ()
}
%v118 = arith.extsi %v114 : i32 to i64
%v119 = llvm.getelementptr %v113[0, %v118] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v120 = llvm.load %v119 : !llvm.ptr -> !llvm.struct<(i32, f32)>
llvm.store %v120, %v73 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v121 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v122 = llvm.mlir.zero : !llvm.array<4 x i32>
%v123 = arith.constant 1 : i32
%v124 = llvm.insertvalue %v123, %v122[0] : !llvm.array<4 x i32>
%v125 = arith.constant 2 : i32
%v126 = llvm.insertvalue %v125, %v124[1] : !llvm.array<4 x i32>
%v127 = arith.constant 3 : i32
%v128 = llvm.insertvalue %v127, %v126[2] : !llvm.array<4 x i32>
%v129 = arith.constant 4 : i32
%v130 = llvm.insertvalue %v129, %v128[3] : !llvm.array<4 x i32>
%v131 = llvm.insertvalue %v130, %v121[0] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v132 = arith.constant 4 : i32
%v133 = llvm.insertvalue %v132, %v131[1] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
llvm.store %v133, %v75 : !llvm.struct<(!llvm.array<4 x i32>, i32)>, !llvm.ptr
%v134 = llvm.load %v71 : !llvm.ptr -> !llvm.ptr
%v135 = func.call @sum(%v134) : (!llvm.ptr) -> i32
%v136 = llvm.load %v73 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v137 = llvm.getelementptr %v73[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v138 = llvm.load %v137 : !llvm.ptr -> i32
%v139 = arith.addi %v135, %v138 : i32
%v140 = llvm.load %v75 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v141 = llvm.getelementptr %v75[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v142 = arith.constant 3 : i32
%v143 = arith.constant 4 : i32
%v144 = arith.cmpi uge, %v142, %v143 : i32
scf.if %v144 {
%v145 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v145) : (!llvm.ptr) -> ()
}
%v146 = arith.extsi %v142 : i32 to i64
%v147 = llvm.getelementptr %v141[0, %v146] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v148 = llvm.load %v147 : !llvm.ptr -> i32
%v149 = arith.addi %v139, %v148 : i32
%v150 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v151 = llvm.call @printf(%v150, %v149) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v152 = arith.constant 0 : i32
%v153 = memref.alloca() : memref<8xi32>
%v154 = arith.constant 0 : i32
%v155 = arith.constant 8 : i32
%v156 = arith.index_cast %v154 : i32 to index
%v157 = arith.index_cast %v155 : i32 to index
%v158 = arith.constant 1 : index
cf.br ^b11(%v156 : index)
^b11(%v159: index):
%v160 = arith.cmpi slt, %v159, %v157 : index
cf.cond_br %v160, ^b12(%v159 : index), ^b13(%v159 : index)
^b12(%v161: index):
%v162 = arith.constant 2 : i32
%v163 = arith.index_cast %v161 : index to i32
%v164 = arith.muli %v163, %v162 : i32
%v165 = arith.index_cast %v161 : index to i32
%v166 = arith.constant 8 : i32
%v167 = arith.cmpi uge, %v165, %v166 : i32
scf.if %v167 {
%v168 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v168) : (!llvm.ptr) -> ()
}
memref.store %v164, %v153[%v161] : memref<8xi32>
%v169 = arith.addi %v161, %v158 : index
cf.br ^b11(%v169 : index)
^b13(%v170: index):
%v171 = arith.constant 0 : i32
llvm.store %v171, %v77 : i32, !llvm.ptr
%v172 = arith.constant 0 : i32
%v173 = arith.constant 8 : i32
%v174 = arith.index_cast %v172 : i32 to index
%v175 = arith.index_cast %v173 : i32 to index
%v176 = arith.constant 1 : index
cf.br ^b14(%v174 : index)
^b14(%v177: index):
%v178 = arith.cmpi slt, %v177, %v175 : index
cf.cond_br %v178, ^b15(%v177 : index), ^b16(%v177 : index)
^b15(%v179: index):
%v180 = llvm.load %v77 : !llvm.ptr -> i32
%v181 = arith.index_cast %v179 : index to i32
%v182 = arith.constant 8 : i32
%v183 = arith.cmpi uge, %v181, %v182 : i32
scf.if %v183 {
%v184 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v184) : (!llvm.ptr) -> ()
}
%v185 = memref.load %v153[%v179] : memref<8xi32>
%v186 = arith.addi %v180, %v185 : i32
llvm.store %v186, %v77 : i32, !llvm.ptr
%v187 = arith.addi %v179, %v176 : index
cf.br ^b14(%v187 : index)
^b16(%v188: index):
%v189 = llvm.load %v77 : !llvm.ptr -> i32
%v190 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v191 = llvm.call @printf(%v190, %v189) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v192 = arith.constant 0 : i32
%v193 = arith.constant 16 : i32
%v194 = arith.extsi %v193 : i32 to i64
%v195 = func.call @flow_mem_malloc(%v194) : (i64) -> !llvm.ptr
%v196 = arith.constant 16 : i32
%v197 = arith.extsi %v196 : i32 to i64
%v198 = func.call @flow_mem_malloc(%v197) : (i64) -> !llvm.ptr
%v199 = arith.constant 16 : i32
%v200 = arith.extsi %v199 : i32 to i64
%v201 = func.call @flow_mem_malloc(%v200) : (i64) -> !llvm.ptr
%v202 = arith.constant 0 : i32
%v203 = arith.constant 4 : i32
%v204 = arith.index_cast %v202 : i32 to index
%v205 = arith.index_cast %v203 : i32 to index
%v206 = arith.constant 1 : index
cf.br ^b17(%v204 : index)
^b17(%v207: index):
%v208 = arith.cmpi slt, %v207, %v205 : index
cf.cond_br %v208, ^b18(%v207 : index), ^b19(%v207 : index)
^b18(%v209: index):
%v210 = arith.constant 1.5 : f64
%v211 = arith.truncf %v210 : f64 to f32
%v212 = arith.index_cast %v209 : index to i64
%v213 = llvm.getelementptr %v198[%v212] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v211, %v213 : f32, !llvm.ptr
%v214 = arith.constant 2.0 : f64
%v215 = arith.truncf %v214 : f64 to f32
%v216 = arith.index_cast %v209 : index to i64
%v217 = llvm.getelementptr %v201[%v216] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v215, %v217 : f32, !llvm.ptr
%v218 = arith.addi %v209, %v206 : index
cf.br ^b17(%v218 : index)
^b19(%v219: index):
%v220 = arith.constant 4 : i32
func.call @add4(%v195, %v198, %v201, %v220) : (!llvm.ptr, !llvm.ptr, !llvm.ptr, i32) -> ()
%v221 = arith.constant 3 : i32
%v222 = arith.extsi %v221 : i32 to i64
%v223 = llvm.getelementptr %v195[%v222] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v224 = llvm.load %v223 : !llvm.ptr -> f32
%v225 = arith.extf %v224 : f32 to f64
%v226 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v227 = llvm.call @printf(%v226, %v225) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v228 = arith.constant 0 : i32
%v229 = arith.constant 0 : i32
func.return %v229 : i32
}
}
