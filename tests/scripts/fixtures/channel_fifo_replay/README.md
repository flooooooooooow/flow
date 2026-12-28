# Bounded native channel replay

Run `./flow tool tests/scripts/channel_fifo_replay.flow` from the repository root.
The test adds no channel API or implementation. It emits the reviewed private
subject together with an exact snapshot of `lib/stdlib/concurrent.flow`, and
calls the generated generic i32 and specialized i32/i64 functions from C.
For each capacity 1, 2, and 3 it checks every length-four word over send(11),
send(22), receive, and close, followed by a separate 128-operation signed
wraparound scenario. The i64 wrap payloads exceed the i32 range.

The Flow model uses a logical list and a closed bit, with no ring indices.
Raw native frames include exact operation order, refusal results, and the
receive output sentinel. All inputs, imported dependency, runner, model,
observer source, tool binaries, flags, toolchain description, emitted C,
native executables, and raw trace are bound in canonical SHA-256 records.
The verifier checks actual argument bytes against both records, admits only
the reviewed whole emitted translation unit or the exact private mutants,
and rebuilds and reruns a producer in a fresh directory with a cleared
environment. Fresh emitted C, both executable bytes, and trace must agree.
Malformed raw bytes, crossed traces, changed actual arguments, rebound
source/dependency, and missing, duplicate, extra, or changed record fields
are rejected. SHA-256 here identifies artifacts; it is not a signed receipt.

The decisive mutant suppresses only the emitted generic try-send tail
advance. Its capacity-one legacy smoke remains green while capacity-two
send(11), send(22), receive returns 22 instead of 11. A second private
mutant incorrectly refuses receive on a closed queue with pending data;
the smoke remains green and the model rejects its lost drain.

The claim is bounded sequential, one-actor native C/POSIX behavior on an ELF
host supporting the recorded C/link flags. It excludes scheduler fairness,
blocking, wakeup, linearizability, data races, allocation failure, general
lifetime, and portability to untested ABIs. Production race hooks and their
runtime archive are linked and identified; no test stubs replace them.
The runner, verifier, compiler, C compiler, linker, runtime archive, host OS,
and filesystem remain in the trusted computing base. Matching receipts and
fresh production do not establish correctness against a malicious toolchain
or host, nor exhaust all possible histories.
