/* Test-only ABI adapter. The Flow subject selects the port and payload. */
#include <arpa/inet.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/socket.h>
#include <unistd.h>

extern uint8_t vs09_network_subject(int32_t, int32_t, int32_t, int32_t);

int32_t vs09_send_loopback(int32_t port, uint8_t *bytes, int32_t length)
{
    if (port < 1 || port > 65535 || length < 1 || length > 4) {
        fprintf(stderr, "invalid loopback send\n");
        return -1;
    }
    struct sockaddr_in address = {0};
    address.sin_family = AF_INET;
    address.sin_port = htons((uint16_t)port);
    address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
#ifdef __APPLE__
    address.sin_len = sizeof(address);
#endif

    int socket_fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (socket_fd < 0) {
        perror("sender socket");
        return -1;
    }
    ssize_t sent = sendto(socket_fd, bytes, (size_t)length, 0,
                          (const struct sockaddr *)&address, sizeof(address));
    int result = 0;
    if (sent < 0) {
        perror("sendto");
        result = -1;
    } else if (sent != length) {
        fprintf(stderr, "sendto length %zd, expected %d\n", sent, length);
        result = -1;
    }
    if (close(socket_fd) != 0) {
        perror("close sender");
        result = -1;
    }
    return result;
}

static int32_t argument(const char *text, int32_t low, int32_t high)
{
    char *end;
    long value = strtol(text, &end, 10);
    if (end == text || *end != '\0' || value < low || value > high) {
        fprintf(stderr, "invalid subject argument\n");
        exit(125);
    }
    return (int32_t)value;
}

int main(int argc, char **argv)
{
    if (argc != 5) {
        fprintf(stderr, "expected public, secret and two loopback ports\n");
        return 125;
    }
    return vs09_network_subject(argument(argv[1], 0, 7), argument(argv[2], 0, 7),
                                argument(argv[3], 1, 65535), argument(argv[4], 1, 65535));
}
