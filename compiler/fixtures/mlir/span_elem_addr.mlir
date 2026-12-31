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
%v14 = arith.cmpi sle, %v12, %v13 : index
cf.cond_br %v14, ^b1, ^b2
^b1:
%v15 = arith.constant 1 : index
cf.br ^b3(%v12 : index)
^b3(%v16: index):
%v17 = arith.cmpi slt, %v16, %v13 : index
cf.cond_br %v17, ^b4(%v16 : index), ^b5(%v16 : index)
^b4(%v18: index):
%v19 = llvm.load %v5 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v20 = llvm.extractvalue %v19[0] : !llvm.struct<(!llvm.ptr, i64)>
%v21 = arith.index_cast %v18 : index to i64
%v22 = llvm.getelementptr %v20[%v21] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v23 = arith.index_cast %v18 : index to i64
%v24 = arith.sitofp %v23 : i64 to f64
%v25 = arith.constant 0.5 : f64
%v26 = arith.addf %v24, %v25 : f64
func.call @put(%v22, %v26) : (!llvm.ptr, f64) -> ()
%v27 = arith.addi %v18, %v15 : index
cf.br ^b3(%v27 : index)
^b2:
%v28 = arith.constant -1 : index
cf.br ^b6(%v12 : index)
^b6(%v29: index):
%v30 = arith.cmpi sgt, %v29, %v13 : index
cf.cond_br %v30, ^b7(%v29 : index), ^b5(%v29 : index)
^b7(%v31: index):
%v32 = llvm.load %v5 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v33 = llvm.extractvalue %v32[0] : !llvm.struct<(!llvm.ptr, i64)>
%v34 = arith.index_cast %v31 : index to i64
%v35 = llvm.getelementptr %v33[%v34] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v36 = arith.index_cast %v31 : index to i64
%v37 = arith.sitofp %v36 : i64 to f64
%v38 = arith.constant 0.5 : f64
%v39 = arith.addf %v37, %v38 : f64
func.call @put(%v35, %v39) : (!llvm.ptr, f64) -> ()
%v40 = arith.addi %v31, %v28 : index
cf.br ^b6(%v40 : index)
^b5(%v41: index):
func.return
}
func.func @via_data(%arg0: !llvm.struct<(!llvm.ptr, i64)>, %arg1: i32) -> () {
%v42 = llvm.mlir.constant(1 : i64) : i64
%v43 = llvm.alloca %v42 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v44 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v45 = llvm.extractvalue %arg0[0] : !llvm.struct<(!llvm.ptr, i64)>
%v46 = llvm.insertvalue %v45, %v44[0] : !llvm.struct<(!llvm.ptr, i64)>
%v47 = llvm.extractvalue %arg0[1] : !llvm.struct<(!llvm.ptr, i64)>
%v48 = llvm.insertvalue %v47, %v46[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v48, %v43 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v49 = arith.constant 0 : i32
%v50 = arith.index_cast %v49 : i32 to index
%v51 = arith.index_cast %arg1 : i32 to index
%v52 = arith.cmpi sle, %v50, %v51 : index
cf.cond_br %v52, ^b8, ^b9
^b8:
%v53 = arith.constant 1 : index
cf.br ^b10(%v50 : index)
^b10(%v54: index):
%v55 = arith.cmpi slt, %v54, %v51 : index
cf.cond_br %v55, ^b11(%v54 : index), ^b12(%v54 : index)
^b11(%v56: index):
%v57 = llvm.load %v43 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v58 = llvm.extractvalue %v57[0] : !llvm.struct<(!llvm.ptr, i64)>
%v59 = arith.index_cast %v56 : index to i64
%v60 = llvm.getelementptr %v58[%v59] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v61 = arith.index_cast %v56 : index to i64
%v62 = arith.sitofp %v61 : i64 to f64
%v63 = arith.constant 2.0 : f64
%v64 = arith.mulf %v62, %v63 : f64
func.call @put(%v60, %v64) : (!llvm.ptr, f64) -> ()
%v65 = arith.addi %v56, %v53 : index
cf.br ^b10(%v65 : index)
^b9:
%v66 = arith.constant -1 : index
cf.br ^b13(%v50 : index)
^b13(%v67: index):
%v68 = arith.cmpi sgt, %v67, %v51 : index
cf.cond_br %v68, ^b14(%v67 : index), ^b12(%v67 : index)
^b14(%v69: index):
%v70 = llvm.load %v43 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v71 = llvm.extractvalue %v70[0] : !llvm.struct<(!llvm.ptr, i64)>
%v72 = arith.index_cast %v69 : index to i64
%v73 = llvm.getelementptr %v71[%v72] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v74 = arith.index_cast %v69 : index to i64
%v75 = arith.sitofp %v74 : i64 to f64
%v76 = arith.constant 2.0 : f64
%v77 = arith.mulf %v75, %v76 : f64
func.call @put(%v73, %v77) : (!llvm.ptr, f64) -> ()
%v78 = arith.addi %v69, %v66 : index
cf.br ^b13(%v78 : index)
^b12(%v79: index):
func.return
}
func.func @main() -> i32 {
%v80 = llvm.mlir.constant(1 : i64) : i64
%v81 = llvm.alloca %v80 x !llvm.struct<(!llvm.ptr, i64)> : (i64) -> !llvm.ptr
%v82 = arith.constant 32 : i32
%v83 = arith.extsi %v82 : i32 to i64
%v84 = func.call @flow_mem_malloc(%v83) : (i64) -> !llvm.ptr
%v85 = arith.constant 0 : i32
%v86 = arith.constant 4 : i32
%v87 = arith.extsi %v85 : i32 to i64
%v88 = arith.extsi %v86 : i32 to i64
%v89 = llvm.getelementptr %v84[%v87] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v90 = arith.subi %v88, %v87 : i64
%v91 = llvm.mlir.undef : !llvm.struct<(!llvm.ptr, i64)>
%v92 = llvm.insertvalue %v89, %v91[0] : !llvm.struct<(!llvm.ptr, i64)>
%v93 = llvm.insertvalue %v90, %v92[1] : !llvm.struct<(!llvm.ptr, i64)>
llvm.store %v93, %v81 : !llvm.struct<(!llvm.ptr, i64)>, !llvm.ptr
%v94 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v95 = arith.constant 4 : i32
func.call @via_index(%v94, %v95) : (!llvm.struct<(!llvm.ptr, i64)>, i32) -> ()
%v96 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v97 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v98 = arith.constant 0 : i32
%v99 = llvm.extractvalue %v97[0] : !llvm.struct<(!llvm.ptr, i64)>
%v100 = arith.extsi %v98 : i32 to i64
%v101 = llvm.getelementptr %v99[%v100] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v102 = llvm.load %v101 : !llvm.ptr -> f64
%v103 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v104 = arith.constant 3 : i32
%v105 = llvm.extractvalue %v103[0] : !llvm.struct<(!llvm.ptr, i64)>
%v106 = arith.extsi %v104 : i32 to i64
%v107 = llvm.getelementptr %v105[%v106] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v108 = llvm.load %v107 : !llvm.ptr -> f64
%v109 = llvm.call @printf(%v96, %v102, %v108) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v110 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v111 = arith.constant 4 : i32
func.call @via_data(%v110, %v111) : (!llvm.struct<(!llvm.ptr, i64)>, i32) -> ()
%v112 = llvm.mlir.addressof @str_12 : !llvm.ptr
%v113 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v114 = arith.constant 1 : i32
%v115 = llvm.extractvalue %v113[0] : !llvm.struct<(!llvm.ptr, i64)>
%v116 = arith.extsi %v114 : i32 to i64
%v117 = llvm.getelementptr %v115[%v116] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v118 = llvm.load %v117 : !llvm.ptr -> f64
%v119 = llvm.load %v81 : !llvm.ptr -> !llvm.struct<(!llvm.ptr, i64)>
%v120 = arith.constant 3 : i32
%v121 = llvm.extractvalue %v119[0] : !llvm.struct<(!llvm.ptr, i64)>
%v122 = arith.extsi %v120 : i32 to i64
%v123 = llvm.getelementptr %v121[%v122] : (!llvm.ptr, i64) -> !llvm.ptr, f64
%v124 = llvm.load %v123 : !llvm.ptr -> f64
%v125 = llvm.call @printf(%v112, %v118, %v124) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, f64, f64) -> i32
%v126 = arith.constant 0 : i32
func.return %v126 : i32
}
}
