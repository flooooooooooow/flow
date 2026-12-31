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
%v9 = arith.constant -1 : index
%v10 = arith.cmpi sle, %v6, %v7 : index
%v11 = arith.select %v10, %v8, %v9 : index
cf.br ^b1(%v6 : index)
^b1(%v12: index):
%v13 = arith.cmpi slt, %v12, %v7 : index
%v14 = arith.cmpi sgt, %v12, %v7 : index
%v15 = arith.select %v10, %v13, %v14 : i1
cf.cond_br %v15, ^b2(%v12 : index), ^b3(%v12 : index)
^b2(%v16: index):
%v17 = llvm.load %v2 : !llvm.ptr -> i32
%v18 = arith.index_cast %v16 : index to i32
%v19 = arith.constant 3 : i32
%v20 = arith.cmpi uge, %v18, %v19 : i32
scf.if %v20 {
%v21 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v21) : (!llvm.ptr) -> ()
}
%v22 = arith.index_cast %v16 : index to i64
%v23 = llvm.getelementptr %arg0[0, %v22] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v24 = llvm.load %v23 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v25 = arith.index_cast %v16 : index to i32
%v26 = arith.constant 3 : i32
%v27 = arith.cmpi uge, %v25, %v26 : i32
scf.if %v27 {
%v28 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v28) : (!llvm.ptr) -> ()
}
%v29 = arith.index_cast %v16 : index to i64
%v30 = llvm.getelementptr %arg0[0, %v29] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v31 = llvm.getelementptr %v30[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v32 = llvm.load %v31 : !llvm.ptr -> i32
%v33 = arith.addi %v17, %v32 : i32
llvm.store %v33, %v2 : i32, !llvm.ptr
%v34 = arith.addi %v16, %v11 : index
cf.br ^b1(%v34 : index)
^b3(%v35: index):
%v36 = llvm.load %v2 : !llvm.ptr -> i32
func.return %v36 : i32
}
func.func @add4(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: !llvm.ptr, %arg3: i32) -> () {
%v37 = arith.constant 0 : i32
%v38 = arith.index_cast %v37 : i32 to index
%v39 = arith.index_cast %arg3 : i32 to index
%v40 = arith.constant 1 : index
%v41 = arith.constant -1 : index
%v42 = arith.cmpi sle, %v38, %v39 : index
%v43 = arith.select %v42, %v40, %v41 : index
cf.br ^b4(%v38 : index)
^b4(%v44: index):
%v45 = arith.cmpi slt, %v44, %v39 : index
%v46 = arith.cmpi sgt, %v44, %v39 : index
%v47 = arith.select %v42, %v45, %v46 : i1
cf.cond_br %v47, ^b5(%v44 : index), ^b6(%v44 : index)
^b5(%v48: index):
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
%v58 = arith.addi %v48, %v43 : index
cf.br ^b4(%v58 : index)
^b6(%v59: index):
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
%v99 = arith.constant 3 : i32
%v100 = arith.cmpi uge, %v98, %v99 : i32
scf.if %v100 {
%v101 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v101) : (!llvm.ptr) -> ()
}
%v102 = arith.extsi %v98 : i32 to i64
%v103 = llvm.getelementptr %v97[0, %v102] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v104 = llvm.getelementptr %v103[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
llvm.store %v96, %v104 : i32, !llvm.ptr
%v105 = llvm.load %v63 : !llvm.ptr -> !llvm.ptr
%v106 = arith.constant 2 : i32
%v107 = arith.constant 3 : i32
%v108 = arith.cmpi uge, %v106, %v107 : i32
scf.if %v108 {
%v109 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v109) : (!llvm.ptr) -> ()
}
%v110 = arith.extsi %v106 : i32 to i64
%v111 = llvm.getelementptr %v105[0, %v110] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x !llvm.struct<(i32, f32)>>
%v112 = llvm.load %v111 : !llvm.ptr -> !llvm.struct<(i32, f32)>
llvm.store %v112, %v65 : !llvm.struct<(i32, f32)>, !llvm.ptr
%v113 = llvm.mlir.undef : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v114 = llvm.mlir.zero : !llvm.array<4 x i32>
%v115 = arith.constant 1 : i32
%v116 = llvm.insertvalue %v115, %v114[0] : !llvm.array<4 x i32>
%v117 = arith.constant 2 : i32
%v118 = llvm.insertvalue %v117, %v116[1] : !llvm.array<4 x i32>
%v119 = arith.constant 3 : i32
%v120 = llvm.insertvalue %v119, %v118[2] : !llvm.array<4 x i32>
%v121 = arith.constant 4 : i32
%v122 = llvm.insertvalue %v121, %v120[3] : !llvm.array<4 x i32>
%v123 = llvm.insertvalue %v122, %v113[0] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v124 = arith.constant 4 : i32
%v125 = llvm.insertvalue %v124, %v123[1] : !llvm.struct<(!llvm.array<4 x i32>, i32)>
llvm.store %v125, %v67 : !llvm.struct<(!llvm.array<4 x i32>, i32)>, !llvm.ptr
%v126 = llvm.load %v63 : !llvm.ptr -> !llvm.ptr
%v127 = func.call @sum(%v126) : (!llvm.ptr) -> i32
%v128 = llvm.load %v65 : !llvm.ptr -> !llvm.struct<(i32, f32)>
%v129 = llvm.getelementptr %v65[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(i32, f32)>
%v130 = llvm.load %v129 : !llvm.ptr -> i32
%v131 = arith.addi %v127, %v130 : i32
%v132 = llvm.load %v67 : !llvm.ptr -> !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v133 = llvm.getelementptr %v67[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.struct<(!llvm.array<4 x i32>, i32)>
%v134 = arith.constant 3 : i32
%v135 = arith.constant 4 : i32
%v136 = arith.cmpi uge, %v134, %v135 : i32
scf.if %v136 {
%v137 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v137) : (!llvm.ptr) -> ()
}
%v138 = arith.extsi %v134 : i32 to i64
%v139 = llvm.getelementptr %v133[0, %v138] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x i32>
%v140 = llvm.load %v139 : !llvm.ptr -> i32
%v141 = arith.addi %v131, %v140 : i32
%v142 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v143 = llvm.call @printf(%v142, %v141) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v144 = arith.constant 0 : i32
%v145 = memref.alloca() : memref<8xi32>
%v146 = arith.constant 0 : i32
%v147 = arith.constant 8 : i32
%v148 = arith.index_cast %v146 : i32 to index
%v149 = arith.index_cast %v147 : i32 to index
%v150 = arith.constant 1 : index
%v151 = arith.constant -1 : index
%v152 = arith.cmpi sle, %v148, %v149 : index
%v153 = arith.select %v152, %v150, %v151 : index
cf.br ^b7(%v148 : index)
^b7(%v154: index):
%v155 = arith.cmpi slt, %v154, %v149 : index
%v156 = arith.cmpi sgt, %v154, %v149 : index
%v157 = arith.select %v152, %v155, %v156 : i1
cf.cond_br %v157, ^b8(%v154 : index), ^b9(%v154 : index)
^b8(%v158: index):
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
memref.store %v161, %v145[%v158] : memref<8xi32>
%v166 = arith.addi %v158, %v153 : index
cf.br ^b7(%v166 : index)
^b9(%v167: index):
%v168 = arith.constant 0 : i32
llvm.store %v168, %v69 : i32, !llvm.ptr
%v169 = arith.constant 0 : i32
%v170 = arith.constant 8 : i32
%v171 = arith.index_cast %v169 : i32 to index
%v172 = arith.index_cast %v170 : i32 to index
%v173 = arith.constant 1 : index
%v174 = arith.constant -1 : index
%v175 = arith.cmpi sle, %v171, %v172 : index
%v176 = arith.select %v175, %v173, %v174 : index
cf.br ^b10(%v171 : index)
^b10(%v177: index):
%v178 = arith.cmpi slt, %v177, %v172 : index
%v179 = arith.cmpi sgt, %v177, %v172 : index
%v180 = arith.select %v175, %v178, %v179 : i1
cf.cond_br %v180, ^b11(%v177 : index), ^b12(%v177 : index)
^b11(%v181: index):
%v182 = llvm.load %v69 : !llvm.ptr -> i32
%v183 = arith.index_cast %v181 : index to i32
%v184 = arith.constant 8 : i32
%v185 = arith.cmpi uge, %v183, %v184 : i32
scf.if %v185 {
%v186 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v186) : (!llvm.ptr) -> ()
}
%v187 = memref.load %v145[%v181] : memref<8xi32>
%v188 = arith.addi %v182, %v187 : i32
llvm.store %v188, %v69 : i32, !llvm.ptr
%v189 = arith.addi %v181, %v176 : index
cf.br ^b10(%v189 : index)
^b12(%v190: index):
%v191 = llvm.load %v69 : !llvm.ptr -> i32
%v192 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v193 = llvm.call @printf(%v192, %v191) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v194 = arith.constant 0 : i32
%v195 = arith.constant 16 : i32
%v196 = arith.extsi %v195 : i32 to i64
%v197 = func.call @flow_mem_malloc(%v196) : (i64) -> !llvm.ptr
%v198 = arith.constant 16 : i32
%v199 = arith.extsi %v198 : i32 to i64
%v200 = func.call @flow_mem_malloc(%v199) : (i64) -> !llvm.ptr
%v201 = arith.constant 16 : i32
%v202 = arith.extsi %v201 : i32 to i64
%v203 = func.call @flow_mem_malloc(%v202) : (i64) -> !llvm.ptr
%v204 = arith.constant 0 : i32
%v205 = arith.constant 4 : i32
%v206 = arith.index_cast %v204 : i32 to index
%v207 = arith.index_cast %v205 : i32 to index
%v208 = arith.constant 1 : index
%v209 = arith.constant -1 : index
%v210 = arith.cmpi sle, %v206, %v207 : index
%v211 = arith.select %v210, %v208, %v209 : index
cf.br ^b13(%v206 : index)
^b13(%v212: index):
%v213 = arith.cmpi slt, %v212, %v207 : index
%v214 = arith.cmpi sgt, %v212, %v207 : index
%v215 = arith.select %v210, %v213, %v214 : i1
cf.cond_br %v215, ^b14(%v212 : index), ^b15(%v212 : index)
^b14(%v216: index):
%v217 = arith.constant 1.5 : f64
%v218 = arith.truncf %v217 : f64 to f32
%v219 = arith.index_cast %v216 : index to i64
%v220 = llvm.getelementptr %v200[%v219] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v218, %v220 : f32, !llvm.ptr
%v221 = arith.constant 2.0 : f64
%v222 = arith.truncf %v221 : f64 to f32
%v223 = arith.index_cast %v216 : index to i64
%v224 = llvm.getelementptr %v203[%v223] : (!llvm.ptr, i64) -> !llvm.ptr, f32
llvm.store %v222, %v224 : f32, !llvm.ptr
%v225 = arith.addi %v216, %v211 : index
cf.br ^b13(%v225 : index)
^b15(%v226: index):
%v227 = arith.constant 4 : i32
func.call @add4(%v197, %v200, %v203, %v227) : (!llvm.ptr, !llvm.ptr, !llvm.ptr, i32) -> ()
%v228 = arith.constant 3 : i32
%v229 = arith.extsi %v228 : i32 to i64
%v230 = llvm.getelementptr %v197[%v229] : (!llvm.ptr, i64) -> !llvm.ptr, f32
%v231 = llvm.load %v230 : !llvm.ptr -> f32
%v232 = arith.extf %v231 : f32 to f64
%v233 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v234 = llvm.call @printf(%v233, %v232) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v235 = arith.constant 0 : i32
%v236 = arith.constant 0 : i32
func.return %v236 : i32
}
}
