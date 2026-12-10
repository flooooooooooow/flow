#!/usr/bin/env bash
# Build the Stage-A flowc driver from the checked-in bootstrap C.
# Needs a C compiler and nothing else: no Python, no pip, no network.
#
#   ./compiler/scripts/bootstrap_from_c.sh           # build compiler/build/flowc_bootstrap
#   ./compiler/scripts/bootstrap_from_c.sh --verify  # check the snapshot against compiler/src
#   ./compiler/scripts/bootstrap_from_c.sh --regen   # regenerate the snapshot from the pinned seed
#
# --regen needs no Python. The binary built from the pinned seed compiles
# compiler/src/main.flow; the result compiles it again, and so on until two
# consecutive generations emit the same C (a fixed point, usually the second
# generation). That C replaces the checked-in snapshot, so --verify then holds.
#
# compiler/bootstrap/flowc_seed.c is the pinned compiler used to regenerate
# flowc_stage_a.c. The generated snapshot is how a user gets a working
# compiler out of this repo without Python or network access.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
mkdir -p compiler/build

BOOT_C=compiler/bootstrap/flowc_stage_a.c
BOOT_BIN=compiler/build/flowc_bootstrap
SEED_C=compiler/bootstrap/flowc_seed.c
SEED_SHA_FILE=compiler/bootstrap/flowc_seed.sha256
CC="${CC:-cc}"
CFLAGS="${CFLAGS:--O2}"
mode="${1:-}"

if [[ ! -f "$BOOT_C" ]]; then
    echo "bootstrap_from_c: missing ${BOOT_C}" >&2
    exit 1
fi

if [[ ! -f "$SEED_C" || ! -f "$SEED_SHA_FILE" ]]; then
    echo "bootstrap_from_c: missing pinned seed or checksum" >&2
    exit 1
fi
expected_seed_sha="$(cut -d ' ' -f 1 "$SEED_SHA_FILE")"
actual_seed_sha="$(shasum -a 256 "$SEED_C" | cut -d ' ' -f 1)"
if [[ "$expected_seed_sha" != "$actual_seed_sha" ]]; then
    echo "FAIL bootstrap seed checksum: expected ${expected_seed_sha}, got ${actual_seed_sha}" >&2
    exit 1
fi

echo "=== cc ${BOOT_C} -> ${BOOT_BIN} ==="
$CC $CFLAGS -o "$BOOT_BIN" "$BOOT_C" -lm

# Smoke: the bootstrap compiler compiles an ordinary Stage-A program.
# Positional argv runs the self-test suite; emit needs FLOWC_IN / FLOWC_OUT.
FLOWC_IN=compiler/fixtures/stage_a_sum.flow \
FLOWC_OUT=compiler/build/bootstrap_sum.c \
    "$BOOT_BIN"
$CC -O0 -o compiler/build/bootstrap_sum compiler/build/bootstrap_sum.c
set +e
./compiler/build/bootstrap_sum
sum_code=$?
set -e
if [[ "$sum_code" -ne 45 ]]; then
    echo "FAIL bootstrap: stage_a_sum exit ${sum_code} (want 45)" >&2
    exit 1
fi
echo "PASS bootstrap compiles stage_a_sum (exit 45)"

# Emit compiler/src/main.flow in bundle mode with the flowc binary $1 into $2.
emit_main() {
    FLOWC_PERMISSIVE_EFFECTS=1 FLOWC_BUNDLE=1 FLOWC_DIR=compiler/src \
    FLOWC_IN=compiler/src/main.flow FLOWC_OUT="$2" \
        "$1"
    [[ -s "$2" ]]
}

# The hash of compiler/src that the stamp beside the snapshot records. The
# flow command computes the same value (flowc_src_hash) and builds flowc
# from compiler/src when the two differ.
STAMP=compiler/bootstrap/flowc_stage_a.srchash
src_hash() { (cd compiler/src && LC_ALL=C && cksum *.flow) | cksum; }

if [[ "$mode" == "--regen" ]]; then
    SEED_BIN=compiler/build/flowc_seed
    echo "=== cc ${SEED_C} -> ${SEED_BIN} ==="
    $CC $CFLAGS -w -o "$SEED_BIN" "$SEED_C" -lm
    emitter="$SEED_BIN"
    prev=""
    gen=1
    while (( gen <= 4 )); do
        out="compiler/build/bootstrap_regen_gen${gen}.c"
        echo "=== regen gen${gen}: ${emitter} compiles compiler/src ==="
        emit_main "$emitter" "$out"
        if [[ -n "$prev" ]] && cmp -s "$prev" "$out"; then
            cp "$out" "$BOOT_C"
            src_hash > "$STAMP"
            echo "FIXED POINT at gen${gen}"
            echo "REGEN ${BOOT_C} ($(wc -c <"$BOOT_C") bytes)"
            # The checked-in binary beside it, and the local build.
            $CC $CFLAGS -w -o compiler/bootstrap/flowc_stage_a "$BOOT_C" -lm
            $CC $CFLAGS -w -o "$BOOT_BIN" "$BOOT_C" -lm
            exit 0
        fi
        $CC $CFLAGS -w -o "compiler/build/bootstrap_regen_gen${gen}" "$out" -lm
        emitter="compiler/build/bootstrap_regen_gen${gen}"
        prev="$out"
        gen=$(( gen + 1 ))
    done
    echo "FAIL regen: no fixed point after 4 generations" >&2
    exit 1
fi

if [[ "$mode" == "--verify" ]]; then
    emitter="$BOOT_BIN"
    echo "=== verify against ${emitter} emit of compiler/src ==="
    emit_main "$emitter" compiler/build/bootstrap_regen.c
    if ! cmp -s "$BOOT_C" compiler/build/bootstrap_regen.c; then
        echo "FAIL bootstrap drift: ${BOOT_C} != flowc emit of compiler/src" >&2
        echo "  regenerate with: ./compiler/scripts/bootstrap_from_c.sh --regen" >&2
        exit 1
    fi
    if [[ "$(cat "$STAMP" 2>/dev/null)" != "$(src_hash)" ]]; then
        echo "FAIL bootstrap stamp: ${STAMP} is not the hash of compiler/src" >&2
        echo "  regenerate with: ./compiler/scripts/bootstrap_from_c.sh --regen" >&2
        exit 1
    fi
    echo "PASS bootstrap C matches compiler/src (self-reproducing)"
fi

echo "ALL PASS bootstrap_from_c (${BOOT_BIN})"
