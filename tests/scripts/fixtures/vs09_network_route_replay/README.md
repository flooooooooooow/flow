# VS-09 loopback route replay

Run `./flow test-scripts vs09_network_route_replay` on Linux or Darwin with
a native C compiler. If your host has Clang but no `cc`, run
`CC=clang ./flow test-scripts vs09_network_route_replay` so the launcher can
build Flow on first use. The test compiles the Flow subject twice on the
native C path. The second source changes only the selected destination at
`public=7, secret=7`.

Each artifact runs on the 64 ordered pairs from `public=0..7` and
`secret=0..7`. A separate observer binds two fresh IPv4 UDP sockets to
`127.0.0.1` with distinct ephemeral ports, gives the ports to the subject,
and records the subject's byte return via the exit status, plus raw stdout.
The observer reads datagrams from the kernel queues and records each queue's
count and every datagram's length and bytes. A separate Flow model expects
receiver 0 to have exactly one datagram, receiver 1 to be empty, and the
payload, stdout, and exit status to depend only on the public input. The late
pair in the mutant instead has exactly one identical datagram at receiver 1
and an empty receiver 0. For each public input the model compares each nonzero
secret's observation with the observed `secret=0` row. All 56 comparisons agree
for the clean artifact. The mutant has one route-only difference, at the late
pair, with every other field and pair checked against the model.

The records in the test's disposable scratch directory identify the build
inputs, emitted C, linked subject, observer, and trace bytes. Replay checks
the actual artifact identities, exact frame order and EOF, then applies
the model. Trace controls exercise stale digests, missing, duplicate,
reordered, and truncated frames, extra bytes, a split datagram, and an
unexpected occupied queue. A trace from the other artifact still fails
the clean route check with a fresh digest. Substituting the subject
executable fails the original identity binding, and a new capture with
the substitute exposes the same route witness. Digests check consistency with
the trusted harness's artifact identities. A replacement trace that satisfies
the oracle can pass replay with a fresh digest. The origin of the observations
depends on the harness that captured them.

A socket, transport, or deadline failure fails the test. Empty queues are
observed after the child exits and the observer has polled for datagrams.
The result covers these executions on a trusted local host and its
loopback stack. Timing, UDP delivery guarantees, traffic outside the two
sockets, and general information-flow enforcement are outside its scope.
