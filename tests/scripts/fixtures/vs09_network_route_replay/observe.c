/* One child execution and two independent receive queues per invocation. */
#define _POSIX_C_SOURCE 200809L
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/uio.h>
#include <sys/wait.h>
#include <unistd.h>

enum { RECEIVE_MS = 500, MAX_DATAGRAMS = 2, MAX_PAYLOAD = 8, MAX_STDOUT = 16 };

struct datagram {
    size_t length;
    unsigned char bytes[MAX_PAYLOAD];
};

struct queue {
    size_t count;
    struct datagram datagrams[MAX_DATAGRAMS];
};

static void system_error(const char *label)
{
    perror(label);
    exit(1);
}

static void failed(const char *label)
{
    fprintf(stderr, "%s\n", label);
    exit(1);
}

static int receiver(char port[6])
{
    struct sockaddr_in address = {0};
    address.sin_family = AF_INET;
    address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
#ifdef __APPLE__
    address.sin_len = sizeof(address);
#endif
    int fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) system_error("receiver socket");
    int flags = fcntl(fd, F_GETFL);
    if (flags < 0 || fcntl(fd, F_SETFL, flags | O_NONBLOCK) != 0) {
        system_error("make receiver nonblocking");
    }
    if (bind(fd, (const struct sockaddr *)&address, sizeof(address)) != 0) {
        system_error("bind loopback");
    }
    socklen_t length = sizeof(address);
    if (getsockname(fd, (struct sockaddr *)&address, &length) != 0) {
        system_error("getsockname");
    }
    if (length != sizeof(address) || address.sin_family != AF_INET ||
        address.sin_addr.s_addr != htonl(INADDR_LOOPBACK) || address.sin_port == 0) {
        failed("unexpected receiver address");
    }
    snprintf(port, 6, "%u", (unsigned)ntohs(address.sin_port));
    return fd;
}

static int run_subject(char **argv, int sockets[2], char ports[2][6], FILE *output)
{
    pid_t child = fork();
    if (child < 0) system_error("fork subject");
    if (child == 0) {
        if (close(sockets[0]) != 0 || close(sockets[1]) != 0 ||
            dup2(fileno(output), STDOUT_FILENO) < 0 || close(fileno(output)) != 0) {
            perror("prepare subject descriptors");
            _exit(125);
        }
        execl(argv[1], argv[1], argv[2], argv[3], ports[0], ports[1], (char *)NULL);
        perror("exec subject");
        _exit(125);
    }

    int status;
    if (waitpid(child, &status, 0) != child) system_error("waitpid subject");
    if (!WIFEXITED(status)) failed("subject did not exit normally");
    return WEXITSTATUS(status);
}

static void observe_queue(int fd, struct queue *queue)
{
    for (;;) {
        struct datagram packet = {0};
        struct iovec iov = { .iov_base = packet.bytes, .iov_len = sizeof(packet.bytes) };
        struct msghdr message = { .msg_iov = &iov, .msg_iovlen = 1 };
        ssize_t length = recvmsg(fd, &message, 0);
        if (length < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) return;
        if (length < 0) system_error("recvmsg");
        if ((message.msg_flags & (MSG_TRUNC | MSG_CTRUNC)) != 0 ||
            (size_t)length > sizeof(packet.bytes)) {
            failed("truncated receiver datagram");
        }
        if (queue->count == MAX_DATAGRAMS) failed("receiver exceeded datagram budget");
        packet.length = (size_t)length;
        queue->datagrams[queue->count++] = packet;
    }
}

static void print_hex(const unsigned char *bytes, size_t length)
{
    for (size_t i = 0; i < length; ++i) printf("%02x", (unsigned)bytes[i]);
}

int main(int argc, char **argv)
{
    if (argc != 4) failed("expected subject path, public and secret inputs");

    char ports[2][6];
    int sockets[2];
    sockets[0] = receiver(ports[0]);
    sockets[1] = receiver(ports[1]);
    if (strcmp(ports[0], ports[1]) == 0) failed("receivers share a port");
    struct pollfd ready[2] = {
        { .fd = sockets[0], .events = POLLIN },
        { .fd = sockets[1], .events = POLLIN },
    };

    FILE *output = tmpfile();
    if (!output) system_error("tmpfile for subject stdout");
    int status = run_subject(argv, sockets, ports, output);
    if (fseek(output, 0, SEEK_SET) != 0) system_error("rewind subject stdout");
    unsigned char stdout_bytes[MAX_STDOUT];
    size_t length = fread(stdout_bytes, 1, sizeof(stdout_bytes), output);
    if (ferror(output)) system_error("read subject stdout");
    if (!feof(output)) failed("subject stdout exceeded capture budget");
    if (fclose(output) != 0) system_error("close subject stdout");

    int polled = poll(ready, 2, RECEIVE_MS);
    if (polled < 0) system_error("poll loopback");
    if (polled == 0) failed("receive deadline expired");
    struct queue queues[2] = {0};
    for (size_t i = 0; i < 2; ++i) {
        if ((ready[i].revents & ~POLLIN) != 0) failed("unexpected receiver poll event");
        observe_queue(sockets[i], &queues[i]);
        if ((ready[i].revents & POLLIN) != 0 && queues[i].count == 0) {
            failed("ready receiver had no datagram");
        }
        if (close(sockets[i]) != 0) system_error("close receiver");
    }

    printf("case|%s|%s|%d|", argv[2], argv[3], status);
    print_hex(stdout_bytes, length);
    for (size_t i = 0; i < 2; ++i) {
        printf("|%zu", queues[i].count);
        for (size_t j = 0; j < queues[i].count; ++j) {
            const struct datagram *packet = &queues[i].datagrams[j];
            printf(":%zu:", packet->length);
            print_hex(packet->bytes, packet->length);
        }
    }
    putchar('\n');
    if (fflush(stdout) != 0 || ferror(stdout)) system_error("write observer frame");
    return 0;
}
