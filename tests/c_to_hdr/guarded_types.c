typedef struct Gen {
  int32_t n;
} Gen;

#ifndef FLOWC_fn_ptr_Gen__i32
#define FLOWC_fn_ptr_Gen__i32
typedef struct { int32_t (*fn)(void*, Gen*); void* env; } fn_ptr_Gen__i32;
#endif
#ifndef FLOWC_SPAN_uint8_t
#define FLOWC_SPAN_uint8_t
typedef struct { uint8_t* data; int32_t len; } flowc_span_uint8_t;
#endif
#ifndef FLOWC_SORT
#define FLOWC_SORT
#endif
int32_t run(Gen* g, fn_ptr_Gen__i32 one, flowc_span_uint8_t s) {
  return one.fn(one.env, g);
}
