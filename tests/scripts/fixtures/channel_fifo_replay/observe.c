/* Sequential native calls only. No inspection of production ring indices. */
#define main fixture_main
#include REPLAY_C
#undef main
#include <stdio.h>
#include <string.h>

static int frame(FILE *f, int lane, int cap, int scenario, int step,
                 int op, int64_t value, int ok, int64_t got) {
    const int64_t words[] = {lane, cap, scenario, step, op, value, ok, got};
    return fwrite(words, sizeof words, 1, f) == 1;
}

#define RUN(NAME, TYPE, VALUE, NEW, SEND, RECV, CLOSE, DESTROY, LANE) \
static int NAME(FILE *f) { \
    for (int cap = 1; cap <= 3; ++cap) { \
        for (int scenario = 0; scenario <= 256; ++scenario) { \
            TYPE ch = NEW(cap); \
            int code = scenario == 0 ? 36 : (scenario == 36 ? 0 : scenario); \
            int count = scenario == 256 ? 128 : 4; \
            for (int step = 0; step < count; ++step) { \
                int op = scenario == 256 ? (step % 4 < 2 ? 0 : 2) : code % 4; \
                code /= 4; \
                int64_t value = scenario == 256 ? -(int64_t)(step + 1) * (LANE == 2 ? INT64_C(10000000000) : 1) : (op == 1 ? 22 : 11); \
                VALUE got = -999; \
                int ok; \
                if (op < 2) ok = SEND(&ch, value); \
                else if (op == 2) ok = RECV(&ch, &got); \
                else { CLOSE(&ch); ok = 1; } \
                if (!frame(f, LANE, cap, scenario, step, op, value, ok, got)) return 0; \
            } \
            CLOSE(&ch); DESTROY(&ch); \
        } \
    } \
    return 1; \
}

RUN(generic, Chan_i32, int32_t, channel_new_i32, channel_try_send_i32,
    channel_try_recv_i32, channel_close_i32, channel_destroy_i32, 0)
RUN(special32, Channel_i32, int32_t, channel_i32_new, channel_i32_try_send,
    channel_i32_try_recv, channel_i32_close, channel_i32_destroy, 1)
RUN(special64, Channel_i64, int64_t, channel_i64_new, channel_i64_try_send,
    channel_i64_try_recv, channel_i64_close, channel_i64_destroy, 2)

int main(int argc, char **argv) {
    if (argc != 2 && (argc != 3 || strcmp(argv[2], "--nul-suffix"))) return 1;
    FILE *f = fopen(argv[1], "wbx");
    if (!f) return 1;
    int ok = generic(f) && special32(f) && special64(f);
    if (ok && argc == 3) {
        static const char suffix[] = "\0suffix";
        ok = fwrite(suffix, 1, sizeof suffix - 1, f) == sizeof suffix - 1;
    }
    if (fflush(f) == EOF) ok = 0;
    if (fclose(f) == EOF) ok = 0;
    return !ok;
}
