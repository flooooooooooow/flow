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
%v29 = arith.constant 1 : index
%v30 = arith.constant -1 : index
%v31 = arith.cmpi sle, %v27, %v28 : index
%v32 = arith.select %v31, %v29, %v30 : index
cf.br ^b4(%v27 : index)
^b4(%v33: index):
%v34 = arith.cmpi slt, %v33, %v28 : index
%v35 = arith.cmpi sgt, %v33, %v28 : index
%v36 = arith.select %v31, %v34, %v35 : i1
cf.cond_br %v36, ^b5(%v33 : index), ^b6(%v33 : index)
^b5(%v37: index):
%v38 = llvm.load %v24 : !llvm.ptr -> f64
%v39 = arith.index_cast %v37 : index to i64
%v40 = llvm.getelementptr %arg0[%v39] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v41 = llvm.load %v40 : !llvm.ptr -> f64
%v42 = llvm.intr.fmuladd(%v41, %arg2, %v38) : (f64, f64, f64) -> f64
llvm.store %v42, %v24 : f64, !llvm.ptr
%v43 = arith.addi %v37, %v32 : index
cf.br ^b4(%v43 : index)
^b6(%v44: index):
%v45 = llvm.load %v24 : !llvm.ptr -> f64
func.return %v45 : f64
}
func.func @main() -> i32 {
%v46 = llvm.mlir.constant(1 : i64) : i64
%v47 = llvm.alloca %v46 x !llvm.array<5 x i32> : (i64) -> !llvm.ptr
%v48 = llvm.mlir.constant(1 : i64) : i64
%v49 = llvm.alloca %v48 x !llvm.array<3 x i64> : (i64) -> !llvm.ptr
%v50 = llvm.mlir.constant(1 : i64) : i64
%v51 = llvm.alloca %v50 x i64 : (i64) -> !llvm.ptr
%v52 = llvm.mlir.constant(1 : i64) : i64
%v53 = llvm.alloca %v52 x !llvm.array<4 x f64> : (i64) -> !llvm.ptr
%v54 = llvm.mlir.constant(1 : i64) : i64
%v55 = llvm.alloca %v54 x !llvm.array<2 x i1> : (i64) -> !llvm.ptr
%v56 = arith.constant 3 : i32
%v57 = arith.constant 1 : i32
%v58 = arith.constant 4 : i32
%v59 = arith.constant 1 : i32
%v60 = arith.constant 5 : i32
%v61 = arith.constant 20 : i64
func.call @flow_mem_note_stack(%v61) : (i64) -> ()
%v62 = llvm.mlir.zero : !llvm.array<5 x i32>
llvm.store %v62, %v47 : !llvm.array<5 x i32>, !llvm.ptr
%v63 = llvm.mlir.constant(0 : i64) : i64
%v64 = llvm.getelementptr %v47[0, %v63] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v56, %v64 : i32, !llvm.ptr
%v65 = llvm.mlir.constant(1 : i64) : i64
%v66 = llvm.getelementptr %v47[0, %v65] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v57, %v66 : i32, !llvm.ptr
%v67 = llvm.mlir.constant(2 : i64) : i64
%v68 = llvm.getelementptr %v47[0, %v67] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v58, %v68 : i32, !llvm.ptr
%v69 = llvm.mlir.constant(3 : i64) : i64
%v70 = llvm.getelementptr %v47[0, %v69] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v59, %v70 : i32, !llvm.ptr
%v71 = llvm.mlir.constant(4 : i64) : i64
%v72 = llvm.getelementptr %v47[0, %v71] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v60, %v72 : i32, !llvm.ptr
%v73 = func.call @total(%v47) : (!llvm.ptr) -> i32
%v74 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v75 = llvm.call @printf(%v74, %v73) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v76 = arith.constant 0 : i32
%v77 = arith.constant 40 : i32
%v78 = arith.constant 2 : i32
%v79 = arith.constant 5 : i32
%v80 = arith.cmpi uge, %v78, %v79 : i32
scf.if %v80 {
%v81 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v81) : (!llvm.ptr) -> ()
}
%v82 = arith.extsi %v78 : i32 to i64
%v83 = llvm.getelementptr %v47[0, %v82] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v77, %v83 : i32, !llvm.ptr
%v84 = arith.constant 4 : i32
%v85 = arith.constant 5 : i32
%v86 = arith.cmpi uge, %v84, %v85 : i32
scf.if %v86 {
%v87 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v87) : (!llvm.ptr) -> ()
}
%v88 = arith.extsi %v84 : i32 to i64
%v89 = llvm.getelementptr %v47[0, %v88] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v90 = llvm.load %v89 : !llvm.ptr -> i32
%v91 = arith.constant 100 : i32
%v92 = arith.addi %v90, %v91 : i32
%v93 = arith.constant 5 : i32
%v94 = arith.cmpi uge, %v84, %v93 : i32
scf.if %v94 {
%v95 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v95) : (!llvm.ptr) -> ()
}
%v96 = arith.extsi %v84 : i32 to i64
%v97 = llvm.getelementptr %v47[0, %v96] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v92, %v97 : i32, !llvm.ptr
%v98 = func.call @total(%v47) : (!llvm.ptr) -> i32
%v99 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v100 = llvm.call @printf(%v99, %v98) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v101 = arith.constant 0 : i32
%v102 = arith.constant 2 : i32
%v103 = arith.constant 5 : i32
%v104 = arith.cmpi uge, %v102, %v103 : i32
scf.if %v104 {
%v105 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v105) : (!llvm.ptr) -> ()
}
%v106 = arith.extsi %v102 : i32 to i64
%v107 = llvm.getelementptr %v47[0, %v106] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v108 = llvm.load %v107 : !llvm.ptr -> i32
%v109 = arith.constant 4 : i32
%v110 = arith.constant 5 : i32
%v111 = arith.cmpi uge, %v109, %v110 : i32
scf.if %v111 {
%v112 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v112) : (!llvm.ptr) -> ()
}
%v113 = arith.extsi %v109 : i32 to i64
%v114 = llvm.getelementptr %v47[0, %v113] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v115 = llvm.load %v114 : !llvm.ptr -> i32
%v116 = arith.addi %v108, %v115 : i32
%v117 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v118 = llvm.call @printf(%v117, %v116) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v119 = arith.constant 0 : i32
%v120 = arith.constant 1 : i32
%v121 = arith.constant 2 : i32
%v122 = arith.constant 3 : i32
%v123 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v123) : (i64) -> ()
%v124 = llvm.mlir.zero : !llvm.array<3 x i64>
llvm.store %v124, %v49 : !llvm.array<3 x i64>, !llvm.ptr
%v125 = arith.extsi %v120 : i32 to i64
%v126 = arith.extsi %v121 : i32 to i64
%v127 = arith.extsi %v122 : i32 to i64
%v128 = llvm.mlir.constant(0 : i64) : i64
%v129 = llvm.getelementptr %v49[0, %v128] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v125, %v129 : i64, !llvm.ptr
%v130 = llvm.mlir.constant(1 : i64) : i64
%v131 = llvm.getelementptr %v49[0, %v130] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v126, %v131 : i64, !llvm.ptr
%v132 = llvm.mlir.constant(2 : i64) : i64
%v133 = llvm.getelementptr %v49[0, %v132] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v127, %v133 : i64, !llvm.ptr
%v134 = arith.constant 0 : i32
%v135 = arith.extsi %v134 : i32 to i64
llvm.store %v135, %v51 : i64, !llvm.ptr
%v136 = arith.constant 0 : i32
%v137 = arith.constant 3 : i32
%v138 = arith.index_cast %v136 : i32 to index
%v139 = arith.index_cast %v137 : i32 to index
%v140 = arith.constant 1 : index
%v141 = arith.constant -1 : index
%v142 = arith.cmpi sle, %v138, %v139 : index
%v143 = arith.select %v142, %v140, %v141 : index
cf.br ^b7(%v138 : index)
^b7(%v144: index):
%v145 = arith.cmpi slt, %v144, %v139 : index
%v146 = arith.cmpi sgt, %v144, %v139 : index
%v147 = arith.select %v142, %v145, %v146 : i1
cf.cond_br %v147, ^b8(%v144 : index), ^b9(%v144 : index)
^b8(%v148: index):
%v149 = llvm.load %v51 : !llvm.ptr -> i64
%v150 = arith.index_cast %v148 : index to i32
%v151 = arith.constant 3 : i32
%v152 = arith.cmpi uge, %v150, %v151 : i32
scf.if %v152 {
%v153 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v153) : (!llvm.ptr) -> ()
}
%v154 = arith.index_cast %v148 : index to i64
%v155 = llvm.getelementptr %v49[0, %v154] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
%v156 = llvm.load %v155 : !llvm.ptr -> i64
%v157 = arith.constant 1000000 : i32
%v158 = arith.extsi %v157 : i32 to i64
%v159 = arith.muli %v156, %v158 : i64
%v160 = arith.addi %v149, %v159 : i64
llvm.store %v160, %v51 : i64, !llvm.ptr
%v161 = arith.addi %v148, %v143 : index
cf.br ^b7(%v161 : index)
^b9(%v162: index):
%v163 = llvm.load %v51 : !llvm.ptr -> i64
%v164 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v165 = llvm.call @printf(%v164, %v163) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v166 = arith.constant 0 : i32
%v167 = arith.constant 0.5 : f64
%v168 = arith.constant 1.5 : f64
%v169 = arith.constant 2.5 : f64
%v170 = arith.constant 3.5 : f64
%v171 = arith.constant 32 : i64
func.call @flow_mem_note_stack(%v171) : (i64) -> ()
%v172 = llvm.mlir.zero : !llvm.array<4 x f64>
llvm.store %v172, %v53 : !llvm.array<4 x f64>, !llvm.ptr
%v173 = llvm.mlir.constant(0 : i64) : i64
%v174 = llvm.getelementptr %v53[0, %v173] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v167, %v174 : f64, !llvm.ptr
%v175 = llvm.mlir.constant(1 : i64) : i64
%v176 = llvm.getelementptr %v53[0, %v175] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v168, %v176 : f64, !llvm.ptr
%v177 = llvm.mlir.constant(2 : i64) : i64
%v178 = llvm.getelementptr %v53[0, %v177] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v169, %v178 : f64, !llvm.ptr
%v179 = llvm.mlir.constant(3 : i64) : i64
%v180 = llvm.getelementptr %v53[0, %v179] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v170, %v180 : f64, !llvm.ptr
%v181 = arith.constant 4 : i32
%v182 = arith.constant 2.0 : f64
%v183 = func.call @scale(%v53, %v181, %v182) : (!llvm.ptr, i32, f64) -> f64
%v184 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v185 = llvm.call @printf(%v184, %v183) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v186 = arith.constant 0 : i32
%v187 = arith.constant 1 : i1
%v188 = arith.constant 0 : i1
%v189 = arith.constant 2 : i64
func.call @flow_mem_note_stack(%v189) : (i64) -> ()
%v190 = llvm.mlir.zero : !llvm.array<2 x i1>
llvm.store %v190, %v55 : !llvm.array<2 x i1>, !llvm.ptr
%v191 = llvm.mlir.constant(0 : i64) : i64
%v192 = llvm.getelementptr %v55[0, %v191] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v187, %v192 : i1, !llvm.ptr
%v193 = llvm.mlir.constant(1 : i64) : i64
%v194 = llvm.getelementptr %v55[0, %v193] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v188, %v194 : i1, !llvm.ptr
%v195 = arith.constant 0 : i32
%v196 = arith.constant 2 : i32
%v197 = arith.cmpi uge, %v195, %v196 : i32
scf.if %v197 {
%v198 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v198) : (!llvm.ptr) -> ()
}
%v199 = arith.extsi %v195 : i32 to i64
%v200 = llvm.getelementptr %v55[0, %v199] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
%v201 = llvm.load %v200 : !llvm.ptr -> i1
cf.cond_br %v201, ^b10, ^b11
^b10:
%v202 = llvm.mlir.addressof @str_18 : !llvm.ptr
%v203 = llvm.call @printf(%v202) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v204 = arith.constant 0 : i32
cf.br ^b12
^b11:
cf.br ^b12
^b12:
%v205 = arith.constant 0 : i32
func.return %v205 : i32
}
}
