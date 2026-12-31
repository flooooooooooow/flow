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
llvm.mlir.global internal constant @str_12("%.1f %.1f\0A\00") {addr_space = 0 : i32} : !llvm.array<11 x i8>
func.func @put(%arg0: !llvm.ptr, %arg1: f64) -> () {
%v1 = arith.constant 0 : i32
%v2 = arith.extsi %v1 : i32 to i64
%v3 = llvm.getelementptr %arg0[%v2] : (!llvm.ptr, i64) -> !llvm.ptr, f64
llvm.store %arg1, %v3 : f64, !llvm.ptr
func.return
}
func.func @via_index(%arg0: !llvm.struct<(!llvm.ptr, i64)>, %arg1: i32) -> () {
%v4 = llvm.mlir.constant(1 : i64) : i64
%v5 = llvm.alloca %v4 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v6 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v7 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v8 = llvm.insertvalue %v7, %v6[0] : !llvm.struct<(!llvm.ptr, i64)>
%v9 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v10 = llvm.insertvalue %v9, %v8[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v10, %v5 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v11 = arith.constant 0 : i32
%v12 = arith.index_cast %v11 : i32 to index
%v13 = arith.index_cast %arg1 : i32 to index
%v14 = arith.constant 1 : index
%v15 = arith.constant -1 : index
%v16 = arith.cmpi sle, %v12, %v13 : index
%v17 = arith.select %v16, %v14, %v15 : index
cf.cond_br %v16, ^b1, ^b2
^b1:
%v18 = arith.constant 1 : index
cf.br ^b3(%v12 : index)
^b3(%v19: index):
%v20 = arith.cmpi slt, %v19, %v13 : index
cf.cond_br %v20, ^b4(%v19 : index), ^b5(%v19 : index)
^b4(%v21: index):
%v22 = llvm.load %v5 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v23 = llvm.extractvalue %v22[0] : !llvm.struct<(!llvm.ptr, i64)>
%v24 = arith.index_cast %v21 : index to i64
%v25 = llvm.getelementptr %v23[%v24] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v26 = arith.index_cast %v21 : index to i64
%v27 = arith.sitofp %v26 : i64 to f64
%v28 = arith.constant 0.5 : f64
%v29 = arith.addf %v27, %v28 : f64
func.call @put(%v25, %v29) : (!llvm.ptr, f64) -> ()
%v30 = arith.addi %v21, %v18 : index
cf.br ^b3(%v30 : index)
^b2:
%v31 = arith.constant -1 : index
cf.br ^b6(%v12 : index)
^b6(%v32: index):
%v33 = arith.cmpi sgt, %v32, %v13 : index
cf.cond_br %v33, ^b7(%v32 : index), ^b5(%v32 : index)
^b7(%v34: index):
%v35 = llvm.load %v5 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v36 = llvm.extractvalue %v35[0] : !llvm.struct<(!llvm.ptr, i64)>
%v37 = arith.index_cast %v34 : index to i64
%v38 = llvm.getelementptr %v36[%v37] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v39 = arith.index_cast %v34 : index to i64
%v40 = arith.sitofp %v39 : i64 to f64
%v41 = arith.constant 0.5 : f64
%v42 = arith.addf %v40, %v41 : f64
func.call @put(%v38, %v42) : (!llvm.ptr, f64) -> ()
%v43 = arith.addi %v34, %v31 : index
cf.br ^b6(%v43 : index)
^b5(%v44: index):
func.return
}
func.func @via_data(%arg0: !llvm.struct<(!llvm.ptr, i64)>, %arg1: i32) -> () {
%v45 = llvm.mlir.constant(1 : i64) : i64
%v46 = llvm.alloca %v45 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v47 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v48 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v49 = llvm.insertvalue %v48, %v47[0] : !llvm.struct<(!llvm.ptr, i64)>
%v50 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v51 = llvm.insertvalue %v50, %v49[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v51, %v46 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v52 = arith.constant 0 : i32
%v53 = arith.index_cast %v52 : i32 to index
%v54 = arith.index_cast %arg1 : i32 to index
%v55 = arith.constant 1 : index
%v56 = arith.constant -1 : index
%v57 = arith.cmpi sle, %v53, %v54 : index
%v58 = arith.select %v57, %v55, %v56 : index
cf.cond_br %v57, ^b8, ^b9
^b8:
%v59 = arith.constant 1 : index
cf.br ^b10(%v53 : index)
^b10(%v60: index):
%v61 = arith.cmpi slt, %v60, %v54 : index
cf.cond_br %v61, ^b11(%v60 : index), ^b12(%v60 : index)
^b11(%v62: index):
%v63 = llvm.load %v46 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v64 = llvm.extractvalue %v63[0] : !llvm.struct<(!llvm.ptr, i64)>
%v65 = arith.index_cast %v62 : index to i64
%v66 = llvm.getelementptr %v64[%v65] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v67 = arith.index_cast %v62 : index to i64
%v68 = arith.sitofp %v67 : i64 to f64
%v69 = arith.constant 2.0 : f64
%v70 = arith.mulf %v68, %v69 : f64
func.call @put(%v66, %v70) : (!llvm.ptr, f64) -> ()
%v71 = arith.addi %v62, %v59 : index
cf.br ^b10(%v71 : index)
^b9:
%v72 = arith.constant -1 : index
cf.br ^b13(%v53 : index)
^b13(%v73: index):
%v74 = arith.cmpi sgt, %v73, %v54 : index
cf.cond_br %v74, ^b14(%v73 : index), ^b12(%v73 : index)
^b14(%v75: index):
%v76 = llvm.load %v46 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v77 = llvm.extractvalue %v76[0] : !llvm.struct<(!llvm.ptr, i64)>
%v78 = arith.index_cast %v75 : index to i64
%v79 = llvm.getelementptr %v77[%v78] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v80 = arith.index_cast %v75 : index to i64
%v81 = arith.sitofp %v80 : i64 to f64
%v82 = arith.constant 2.0 : f64
%v83 = arith.mulf %v81, %v82 : f64
func.call @put(%v79, %v83) : (!llvm.ptr, f64) -> ()
%v84 = arith.addi %v75, %v72 : index
cf.br ^b13(%v84 : index)
^b12(%v85: index):
func.return
}
func.func @main() -> i32 {
%v86 = llvm.mlir.constant(1 : i64) : i64
%v87 = llvm.alloca %v86 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v88 = arith.constant 32 : i32
%v89 = arith.extsi %v88 : i32 to i64
%v90 = func.call @flow_mem_malloc(%v89) : (i64) -> !llvm.ptr
%v91 = arith.constant 0 : i32
%v92 = arith.constant 4 : i32
%v93 = arith.extsi %v91 : i32 to i64
%v94 = arith.extsi %v92 : i32 to i64
%v95 = llvm.getelementptr %v90[%v93] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v96 = arith.subi %v94, %v93 : i64
%v97 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v98 = llvm.insertvalue %v95, %v97[0] : !llvm.struct<(!llvm.ptr, i64)>
%v99 = llvm.insertvalue %v96, %v98[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v99, %v87 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v100 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v101 = arith.constant 4 : i32
func.call @via_index(%v100, %v101) : (!llvm.struct<(!llvm.ptr, i64)>, i32) -> ()
%v102 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v103 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v104 = arith.constant 0 : i32
%v105 = llvm.extractvalue %v103[0] : !llvm.struct<(!llvm.ptr, i64)>
%v106 = arith.extsi %v104 : i32 to i64
%v107 = llvm.getelementptr %v105[%v106] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v108 = llvm.load %v107 : !llvm.ptr -> f64
%v109 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v110 = arith.constant 3 : i32
%v111 = llvm.extractvalue %v109[0] : !llvm.struct<(!llvm.ptr, i64)>
%v112 = arith.extsi %v110 : i32 to i64
%v113 = llvm.getelementptr %v111[%v112] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v114 = llvm.load %v113 : !llvm.ptr -> f64
%v115 = llvm.call @printf(%v102, %v108, %v114) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v116 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v117 = arith.constant 4 : i32
func.call @via_data(%v116, %v117) : (!llvm.struct<(!llvm.ptr, i64)>, i32) -> ()
%v118 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v119 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v120 = arith.constant 1 : i32
%v121 = llvm.extractvalue %v119[0] : !llvm.struct<(!llvm.ptr, i64)>
%v122 = arith.extsi %v120 : i32 to i64
%v123 = llvm.getelementptr %v121[%v122] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v124 = llvm.load %v123 : !llvm.ptr -> f64
%v125 = llvm.load %v87 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v126 = arith.constant 3 : i32
%v127 = llvm.extractvalue %v125[0] : !llvm.struct<(!llvm.ptr, i64)>
%v128 = arith.extsi %v126 : i32 to i64
%v129 = llvm.getelementptr %v127[%v128] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v130 = llvm.load %v129 : !llvm.ptr -> f64
%v131 = llvm.call @printf(%v118, %v124, %v130) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v132 = arith.constant 0 : i32
func.return %v132 : i32
}
}
