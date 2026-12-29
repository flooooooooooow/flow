/* The <arpa/inet.h> that compiler/scripts/parity_mlir.flow compiles against.
 *
 * macOS defines the byte order functions as macros and Linux declares them, so
 * the MLIR of a call had another type on each. Here they are functions. See
 * ../pthread.h for why the gate has headers of its own.
 */
#ifndef FLOW_PARITY_ARPA_INET_H
#define FLOW_PARITY_ARPA_INET_H

#include_next <arpa/inet.h>

#undef htons
#undef ntohs
#undef htonl
#undef ntohl
unsigned short htons(unsigned short);
unsigned short ntohs(unsigned short);
unsigned int htonl(unsigned int);
unsigned int ntohl(unsigned int);

#endif
