#include "ch.h"
#include <inttypes.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>

static uint64_t bits64(double value) {
    uint64_t bits;
    memcpy(&bits, &value, sizeof bits);
    return bits;
}

static uint32_t bits32(float value) {
    uint32_t bits;
    memcpy(&bits, &value, sizeof bits);
    return bits;
}

static void row(size_t index, const char *phase, const Packet *packet) {
    printf("%zu|%s|id=%016" PRIx64 "|x=%016" PRIx64 "|tag=%u"
           "|p.x=%08" PRIx32 "|p.y=%08" PRIx32 "\n",
           index, phase, packet->id, bits64(packet->x), (unsigned)packet->tag.tag,
           bits32(packet->p.x), bits32(packet->p.y));
}

int main(void) {
    _Static_assert(sizeof(float) == sizeof(uint32_t), "binary32 storage");
    _Static_assert(sizeof(double) == sizeof(uint64_t), "binary64 storage");
    puts("packet-roundtrip-v1|c");
    printf("layout|Packet=%zu/%zu|id=%zu|x=%zu|tag=%zu|p=%zu|p.x=%zu|p.y=%zu"
           "|Vec2=%zu/%zu|Vec2.x=%zu|Vec2.y=%zu|Shape=%zu/%zu|Shape.tag=%zu|Circle=%u|Square=%u\n",
           sizeof(Packet), _Alignof(Packet), offsetof(Packet, id), offsetof(Packet, x),
           offsetof(Packet, tag), offsetof(Packet, p), offsetof(Packet, p.x),
           offsetof(Packet, p.y), sizeof(Vec2), _Alignof(Vec2), offsetof(Vec2, x),
           offsetof(Vec2, y), sizeof(Shape), _Alignof(Shape), offsetof(Shape, tag),
           (unsigned)Shape_Circle, (unsigned)Shape_Square);
    Packet cases[] = {
        {UINT64_C(4), 1.5, {Shape_Circle}, {3.0f, 4.0f}},
        {UINT64_C(4294967315), -2.25, {Shape_Square}, {-7.5f, 0.5f}},
        {UINT64_MAX - 1, 0.0, {Shape_Square}, {-0.0f, 0.0f}},
        {UINT64_C(0), -0.0, {Shape_Circle}, {0.5f, -1.0f}},
    };
    for (size_t index = 0; index < sizeof cases / sizeof *cases; ++index) {
        Packet *input = &cases[index];
        row(index, "before", input);
        Packet result = flow_export_bump(*input);
        row(index, "after", input);
        row(index, "result", &result);
    }
    puts("end|c");
    return 0;
}
