/* The <pthread.h> that compiler/scripts/parity_mlir.flow compiles against.
 *
 * The MLIR of a program holds the size of each C type it names, and the
 * pthread types have other sizes on macOS than on Linux. A digest recorded on
 * one would fail on the other, so the gate gives the types one layout. The
 * functions are the system's own. Nothing is linked with this header.
 */
#ifndef FLOW_PARITY_PTHREAD_H
#define FLOW_PARITY_PTHREAD_H

#include_next <pthread.h>

typedef void* flow_parity_thread;
typedef struct { long word[8]; } flow_parity_mutex;
typedef struct { long word[6]; } flow_parity_cond;
typedef struct { long word[25]; } flow_parity_rwlock;

flow_parity_thread flow_parity_self(void);

#define pthread_t flow_parity_thread
#define pthread_mutex_t flow_parity_mutex
#define pthread_cond_t flow_parity_cond
#define pthread_rwlock_t flow_parity_rwlock
#define pthread_self flow_parity_self

#endif
