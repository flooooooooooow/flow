/* The few socket differences between POSIX and Winsock that the TCP and HTTP
 * kernels need. A descriptor crosses into Flow as int32_t. */
#ifndef FLOW_SOCK_H
#define FLOW_SOCK_H

#include <stdint.h>
#include <unistd.h>

#if defined(_WIN32)
#include <winsock2.h>
#include <ws2tcpip.h>

static inline void flow_sock_startup(void) {
    WSADATA data;
    /* Reference counted by Winsock; the process exit releases it. */
    (void)WSAStartup(MAKEWORD(2, 2), &data);
}

static inline int flow_sock_narrow(SOCKET s) {
    if (s == INVALID_SOCKET) return -1;
    if ((uintptr_t)s > (uintptr_t)INT32_MAX) {
        (void)closesocket(s);
        return -1;
    }
    return (int)s;
}

static inline int flow_socket(void) {
    flow_sock_startup();
    return flow_sock_narrow(socket(AF_INET, SOCK_STREAM, 0));
}

static inline int flow_accept(int fd) {
    return flow_sock_narrow(accept((SOCKET)fd, NULL, NULL));
}

static inline int flow_sock_close(int fd) {
    return closesocket((SOCKET)fd);
}

/* Winsock's SO_REUSEADDR lets another process take a bound port. */
static inline void flow_sock_reuse(int fd) { (void)fd; }

#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>

static inline int flow_socket(void) { return socket(AF_INET, SOCK_STREAM, 0); }
static inline int flow_accept(int fd) { return accept(fd, NULL, NULL); }
static inline int flow_sock_close(int fd) { return close(fd); }
static inline void flow_sock_reuse(int fd) {
    int yes = 1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));
}
#endif

#endif /* FLOW_SOCK_H */
