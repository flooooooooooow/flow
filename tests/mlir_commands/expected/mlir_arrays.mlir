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
cf.cond_br %v31, ^b4, ^b5
^b4:
%v33 = arith.constant 1 : index
cf.br ^b6(%v27 : index)
^b6(%v34: index):
%v35 = arith.cmpi slt, %v34, %v28 : index
cf.cond_br %v35, ^b7(%v34 : index), ^b8(%v34 : index)
^b7(%v36: index):
%v37 = llvm.load %v24 : !llvm.ptr -> f64
%v38 = arith.index_cast %v36 : index to i64
%v39 = llvm.getelementptr %arg0[%v38] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v40 = llvm.load %v39 : !llvm.ptr -> f64
%v41 = llvm.intr.fmuladd(%v40, %arg2, %v37) : (f64, f64, f64) -> f64
llvm.store %v41, %v24 : f64, !llvm.ptr
%v42 = arith.addi %v36, %v33 : index
cf.br ^b6(%v42 : index)
^b5:
%v43 = arith.constant -1 : index
cf.br ^b9(%v27 : index)
^b9(%v44: index):
%v45 = arith.cmpi sgt, %v44, %v28 : index
cf.cond_br %v45, ^b10(%v44 : index), ^b8(%v44 : index)
^b10(%v46: index):
%v47 = llvm.load %v24 : !llvm.ptr -> f64
%v48 = arith.index_cast %v46 : index to i64
%v49 = llvm.getelementptr %arg0[%v48] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v50 = llvm.load %v49 : !llvm.ptr -> f64
%v51 = llvm.intr.fmuladd(%v50, %arg2, %v47) : (f64, f64, f64) -> f64
llvm.store %v51, %v24 : f64, !llvm.ptr
%v52 = arith.addi %v46, %v43 : index
cf.br ^b9(%v52 : index)
^b8(%v53: index):
%v54 = llvm.load %v24 : !llvm.ptr -> f64
func.return %v54 : f64
}
func.func @main() -> i32 {
%v55 = llvm.mlir.constant(1 : i64) : i64
%v56 = llvm.alloca %v55 x !llvm.array<5 x i32> : (i64) -> !llvm.ptr
%v57 = llvm.mlir.constant(1 : i64) : i64
%v58 = llvm.alloca %v57 x !llvm.array<3 x i64> : (i64) -> !llvm.ptr
%v59 = llvm.mlir.constant(1 : i64) : i64
%v60 = llvm.alloca %v59 x i64 : (i64) -> !llvm.ptr
%v61 = llvm.mlir.constant(1 : i64) : i64
%v62 = llvm.alloca %v61 x !llvm.array<4 x f64> : (i64) -> !llvm.ptr
%v63 = llvm.mlir.constant(1 : i64) : i64
%v64 = llvm.alloca %v63 x !llvm.array<2 x i1> : (i64) -> !llvm.ptr
%v65 = arith.constant 3 : i32
%v66 = arith.constant 1 : i32
%v67 = arith.constant 4 : i32
%v68 = arith.constant 1 : i32
%v69 = arith.constant 5 : i32
%v70 = arith.constant 20 : i64
func.call @flow_mem_note_stack(%v70) : (i64) -> ()
%v71 = llvm.mlir.zero : !llvm.array<5 x i32>
llvm.store %v71, %v56 : !llvm.array<5 x i32>, !llvm.ptr
%v72 = llvm.mlir.constant(0 : i64) : i64
%v73 = llvm.getelementptr %v56[0, %v72] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v65, %v73 : i32, !llvm.ptr
%v74 = llvm.mlir.constant(1 : i64) : i64
%v75 = llvm.getelementptr %v56[0, %v74] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v66, %v75 : i32, !llvm.ptr
%v76 = llvm.mlir.constant(2 : i64) : i64
%v77 = llvm.getelementptr %v56[0, %v76] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v67, %v77 : i32, !llvm.ptr
%v78 = llvm.mlir.constant(3 : i64) : i64
%v79 = llvm.getelementptr %v56[0, %v78] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v68, %v79 : i32, !llvm.ptr
%v80 = llvm.mlir.constant(4 : i64) : i64
%v81 = llvm.getelementptr %v56[0, %v80] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v69, %v81 : i32, !llvm.ptr
%v82 = func.call @total(%v56) : (!llvm.ptr) -> i32
%v83 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v84 = llvm.call @printf(%v83, %v82) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v85 = arith.constant 0 : i32
%v86 = arith.constant 40 : i32
%v87 = arith.constant 2 : i32
%v88 = arith.constant 5 : i32
%v89 = arith.cmpi uge, %v87, %v88 : i32
scf.if %v89 {
%v90 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v90) : (!llvm.ptr) -> ()
}
%v91 = arith.extsi %v87 : i32 to i64
%v92 = llvm.getelementptr %v56[0, %v91] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v86, %v92 : i32, !llvm.ptr
%v93 = arith.constant 4 : i32
%v94 = arith.constant 5 : i32
%v95 = arith.cmpi uge, %v93, %v94 : i32
scf.if %v95 {
%v96 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v96) : (!llvm.ptr) -> ()
}
%v97 = arith.extsi %v93 : i32 to i64
%v98 = llvm.getelementptr %v56[0, %v97] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v99 = llvm.load %v98 : !llvm.ptr -> i32
%v100 = arith.constant 100 : i32
%v101 = arith.addi %v99, %v100 : i32
%v102 = arith.constant 5 : i32
%v103 = arith.cmpi uge, %v93, %v102 : i32
scf.if %v103 {
%v104 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v104) : (!llvm.ptr) -> ()
}
%v105 = arith.extsi %v93 : i32 to i64
%v106 = llvm.getelementptr %v56[0, %v105] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
llvm.store %v101, %v106 : i32, !llvm.ptr
%v107 = func.call @total(%v56) : (!llvm.ptr) -> i32
%v108 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v109 = llvm.call @printf(%v108, %v107) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v110 = arith.constant 0 : i32
%v111 = arith.constant 2 : i32
%v112 = arith.constant 5 : i32
%v113 = arith.cmpi uge, %v111, %v112 : i32
scf.if %v113 {
%v114 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v114) : (!llvm.ptr) -> ()
}
%v115 = arith.extsi %v111 : i32 to i64
%v116 = llvm.getelementptr %v56[0, %v115] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v117 = llvm.load %v116 : !llvm.ptr -> i32
%v118 = arith.constant 4 : i32
%v119 = arith.constant 5 : i32
%v120 = arith.cmpi uge, %v118, %v119 : i32
scf.if %v120 {
%v121 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v121) : (!llvm.ptr) -> ()
}
%v122 = arith.extsi %v118 : i32 to i64
%v123 = llvm.getelementptr %v56[0, %v122] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<5 x i32>
%v124 = llvm.load %v123 : !llvm.ptr -> i32
%v125 = arith.addi %v117, %v124 : i32
%v126 = llvm.mlir.addressof @str_15 : !llvm.ptr
%v127 = llvm.call @printf(%v126, %v125) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
%v128 = arith.constant 0 : i32
%v129 = arith.constant 1 : i32
%v130 = arith.constant 2 : i32
%v131 = arith.constant 3 : i32
%v132 = arith.constant 24 : i64
func.call @flow_mem_note_stack(%v132) : (i64) -> ()
%v133 = llvm.mlir.zero : !llvm.array<3 x i64>
llvm.store %v133, %v58 : !llvm.array<3 x i64>, !llvm.ptr
%v134 = arith.extsi %v129 : i32 to i64
%v135 = arith.extsi %v130 : i32 to i64
%v136 = arith.extsi %v131 : i32 to i64
%v137 = llvm.mlir.constant(0 : i64) : i64
%v138 = llvm.getelementptr %v58[0, %v137] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v134, %v138 : i64, !llvm.ptr
%v139 = llvm.mlir.constant(1 : i64) : i64
%v140 = llvm.getelementptr %v58[0, %v139] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v135, %v140 : i64, !llvm.ptr
%v141 = llvm.mlir.constant(2 : i64) : i64
%v142 = llvm.getelementptr %v58[0, %v141] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
llvm.store %v136, %v142 : i64, !llvm.ptr
%v143 = arith.constant 0 : i32
%v144 = arith.extsi %v143 : i32 to i64
llvm.store %v144, %v60 : i64, !llvm.ptr
%v145 = arith.constant 0 : i32
%v146 = arith.constant 3 : i32
%v147 = arith.index_cast %v145 : i32 to index
%v148 = arith.index_cast %v146 : i32 to index
%v149 = arith.constant 1 : index
cf.br ^b11(%v147 : index)
^b11(%v150: index):
%v151 = arith.cmpi slt, %v150, %v148 : index
cf.cond_br %v151, ^b12(%v150 : index), ^b13(%v150 : index)
^b12(%v152: index):
%v153 = llvm.load %v60 : !llvm.ptr -> i64
%v154 = arith.index_cast %v152 : index to i32
%v155 = arith.constant 3 : i32
%v156 = arith.cmpi uge, %v154, %v155 : i32
scf.if %v156 {
%v157 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v157) : (!llvm.ptr) -> ()
}
%v158 = arith.index_cast %v152 : index to i64
%v159 = llvm.getelementptr %v58[0, %v158] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<3 x i64>
%v160 = llvm.load %v159 : !llvm.ptr -> i64
%v161 = arith.constant 1000000 : i32
%v162 = arith.extsi %v161 : i32 to i64
%v163 = arith.muli %v160, %v162 : i64
%v164 = arith.addi %v153, %v163 : i64
llvm.store %v164, %v60 : i64, !llvm.ptr
%v165 = arith.addi %v152, %v149 : index
cf.br ^b11(%v165 : index)
^b13(%v166: index):
%v167 = llvm.load %v60 : !llvm.ptr -> i64
%v168 = llvm.mlir.addressof @str_16 : !llvm.ptr
%v169 = llvm.call @printf(%v168, %v167) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i64) -> i32
%v170 = arith.constant 0 : i32
%v171 = arith.constant 0.5 : f64
%v172 = arith.constant 1.5 : f64
%v173 = arith.constant 2.5 : f64
%v174 = arith.constant 3.5 : f64
%v175 = arith.constant 32 : i64
func.call @flow_mem_note_stack(%v175) : (i64) -> ()
%v176 = llvm.mlir.zero : !llvm.array<4 x f64>
llvm.store %v176, %v62 : !llvm.array<4 x f64>, !llvm.ptr
%v177 = llvm.mlir.constant(0 : i64) : i64
%v178 = llvm.getelementptr %v62[0, %v177] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v171, %v178 : f64, !llvm.ptr
%v179 = llvm.mlir.constant(1 : i64) : i64
%v180 = llvm.getelementptr %v62[0, %v179] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v172, %v180 : f64, !llvm.ptr
%v181 = llvm.mlir.constant(2 : i64) : i64
%v182 = llvm.getelementptr %v62[0, %v181] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v173, %v182 : f64, !llvm.ptr
%v183 = llvm.mlir.constant(3 : i64) : i64
%v184 = llvm.getelementptr %v62[0, %v183] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<4 x f64>
llvm.store %v174, %v184 : f64, !llvm.ptr
%v185 = arith.constant 4 : i32
%v186 = arith.constant 2.0 : f64
%v187 = func.call @scale(%v62, %v185, %v186) : (!llvm.ptr, i32, f64) -> f64
%v188 = llvm.mlir.addressof @str_17 : !llvm.ptr
%v189 = llvm.call @printf(%v188, %v187) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64) -> i32
%v190 = arith.constant 0 : i32
%v191 = arith.constant 1 : i1
%v192 = arith.constant 0 : i1
%v193 = arith.constant 2 : i64
func.call @flow_mem_note_stack(%v193) : (i64) -> ()
%v194 = llvm.mlir.zero : !llvm.array<2 x i1>
llvm.store %v194, %v64 : !llvm.array<2 x i1>, !llvm.ptr
%v195 = llvm.mlir.constant(0 : i64) : i64
%v196 = llvm.getelementptr %v64[0, %v195] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v191, %v196 : i1, !llvm.ptr
%v197 = llvm.mlir.constant(1 : i64) : i64
%v198 = llvm.getelementptr %v64[0, %v197] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
llvm.store %v192, %v198 : i1, !llvm.ptr
%v199 = arith.constant 0 : i32
%v200 = arith.constant 2 : i32
%v201 = arith.cmpi uge, %v199, %v200 : i32
scf.if %v201 {
%v202 = llvm.mlir.addressof @str_2 : !llvm.ptr
func.call @__flow_fault(%v202) : (!llvm.ptr) -> ()
}
%v203 = arith.extsi %v199 : i32 to i64
%v204 = llvm.getelementptr %v64[0, %v203] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i1>
%v205 = llvm.load %v204 : !llvm.ptr -> i1
cf.cond_br %v205, ^b14, ^b15
^b14:
%v206 = llvm.mlir.addressof @str_18 : !llvm.ptr
%v207 = llvm.call @printf(%v206) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr) -> i32
%v208 = arith.constant 0 : i32
cf.br ^b16
^b15:
cf.br ^b16
^b16:
%v209 = arith.constant 0 : i32
func.return %v209 : i32
}
}
