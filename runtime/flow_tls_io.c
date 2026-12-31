/* TLS over a non-blocking socket, for std.tls. OpenSSL does the protocol
 * when the build has it (FLOW_HAS_OPENSSL=1); without it every call fails
 * with a text that says so. No call here waits. A call that has to wait
 * returns -EAGAIN, and flow_tls_io_wants tells what for. */
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <arpa/inet.h>

#ifndef FLOW_HAS_OPENSSL
#define FLOW_HAS_OPENSSL 0
#endif

#define WANTS_READ 1
#define WANTS_WRITE 4

#if !FLOW_HAS_OPENSSL

const char *flow_tls_io_setup_error(void) { return "this program was built without OpenSSL"; }
void *flow_tls_io_client(const char *ca_file) { (void)ca_file; return NULL; }
void *flow_tls_io_server(const char *cert, const char *key) { (void)cert; (void)key; return NULL; }
void flow_tls_io_setup_free(void *setup) { (void)setup; }
void *flow_tls_io_open(void *setup, int32_t fd, const char *host) { (void)setup; (void)fd; (void)host; return NULL; }
int64_t flow_tls_io_read(void *s, uint8_t *p, int64_t n) { (void)s; (void)p; (void)n; return -EPROTO; }
int64_t flow_tls_io_write(void *s, uint8_t *p, int64_t n) { (void)s; (void)p; (void)n; return -EPROTO; }
int32_t flow_tls_io_wants(void *s) { (void)s; return WANTS_READ; }
void flow_tls_io_finish(void *s) { (void)s; }
void flow_tls_io_close(void *s) { (void)s; }
const char *flow_tls_io_error(void *s) { (void)s; return flow_tls_io_setup_error(); }
int32_t flow_tls_io_self_signed(const char *cert, const char *key, const char *host) { (void)cert; (void)key; (void)host; return 0; }

#else

#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#include <openssl/bio.h>
#include <openssl/err.h>
#include <openssl/ec.h>
#include <openssl/evp.h>
#include <openssl/pem.h>
#include <openssl/rand.h>
#include <openssl/ssl.h>
#include <openssl/x509v3.h>

typedef struct {
    SSL *ssl;
    int wants;
    /* An error ends the session: OpenSSL allows no call after one. */
    int failed;
    char error[256];
} tls_io;

static char setup_error[256];

const char *flow_tls_io_setup_error(void) { return setup_error; }

/* The first error in OpenSSL's queue. The later ones say where it passed. */
static void take_error(char *out, size_t n, const char *what) {
    unsigned long e = ERR_get_error();
    const char *reason = e ? ERR_reason_error_string(e) : NULL;
    snprintf(out, n, "%s%s%s", what, reason ? ": " : "", reason ? reason : "");
    ERR_clear_error();
}

/* OpenSSL's own socket BIO writes with write(), which raises SIGPIPE on
 * Linux when the other side is gone. This one asks it not to. */
static int sock_bio_write(BIO *b, const char *p, int n) {
    int fd = (int)(intptr_t)BIO_get_data(b);
    ssize_t r;
#if defined(MSG_NOSIGNAL)
    do { r = send(fd, p, (size_t)n, MSG_NOSIGNAL); } while (r < 0 && errno == EINTR);
#else
    do { r = send(fd, p, (size_t)n, 0); } while (r < 0 && errno == EINTR);
#endif
    BIO_clear_retry_flags(b);
    if (r < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) BIO_set_retry_write(b);
    return (int)r;
}

static int sock_bio_read(BIO *b, char *p, int n) {
    int fd = (int)(intptr_t)BIO_get_data(b);
    ssize_t r;
    do { r = recv(fd, p, (size_t)n, 0); } while (r < 0 && errno == EINTR);
    BIO_clear_retry_flags(b);
    if (r < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) BIO_set_retry_read(b);
    return (int)r;
}

static long sock_bio_ctrl(BIO *b, int cmd, long num, void *ptr) {
    (void)b; (void)num; (void)ptr;
    return cmd == BIO_CTRL_FLUSH ? 1 : 0;
}

static int sock_bio_create(BIO *b) { BIO_set_init(b, 1); return 1; }

static BIO *sock_bio(int fd) {
    static BIO_METHOD *method;
    BIO *b;
    if (!method) {
        BIO_METHOD *m = BIO_meth_new(BIO_get_new_index() | BIO_TYPE_SOURCE_SINK, "flow socket");
        if (!m) return NULL;
        BIO_meth_set_write(m, sock_bio_write);
        BIO_meth_set_read(m, sock_bio_read);
        BIO_meth_set_ctrl(m, sock_bio_ctrl);
        BIO_meth_set_create(m, sock_bio_create);
        method = m;
    }
    b = BIO_new(method);
    if (b) BIO_set_data(b, (void *)(intptr_t)fd);
    return b;
}

static SSL_CTX *new_ctx(const SSL_METHOD *method) {
    SSL_CTX *ctx;
    ERR_clear_error();
    ctx = SSL_CTX_new(method);
    if (!ctx) { take_error(setup_error, sizeof setup_error, "OpenSSL did not start"); return NULL; }
    SSL_CTX_set_min_proto_version(ctx, TLS1_2_VERSION);
    SSL_CTX_set_mode(ctx, SSL_MODE_ENABLE_PARTIAL_WRITE | SSL_MODE_ACCEPT_MOVING_WRITE_BUFFER | SSL_MODE_RELEASE_BUFFERS);
    SSL_CTX_set_options(ctx, SSL_OP_NO_RENEGOTIATION | SSL_OP_NO_COMPRESSION);
    return ctx;
}

/* A client that checks the certificate and the name in it. ca_file holds
 * the certificates to trust; "" is the system's own list. */
void *flow_tls_io_client(const char *ca_file) {
    SSL_CTX *ctx = new_ctx(TLS_client_method());
    int ok;
    if (!ctx) return NULL;
    if (ca_file[0]) {
        ok = SSL_CTX_load_verify_locations(ctx, ca_file, NULL);
    } else {
        ok = SSL_CTX_set_default_verify_paths(ctx);
    }
    if (ok != 1) {
        take_error(setup_error, sizeof setup_error, "cannot read the trusted certificates");
        SSL_CTX_free(ctx);
        return NULL;
    }
    SSL_CTX_set_verify(ctx, SSL_VERIFY_PEER, NULL);
    return ctx;
}

static int pick_http11(SSL *ssl, const unsigned char **out, unsigned char *outlen,
                       const unsigned char *in, unsigned int inlen, void *arg) {
    static const unsigned char ours[] = "\x08http/1.1";
    unsigned char *found;
    (void)ssl; (void)arg;
    if (SSL_select_next_proto(&found, outlen, ours, sizeof ours - 1, in, inlen) != OPENSSL_NPN_NEGOTIATED) {
        return SSL_TLSEXT_ERR_NOACK;
    }
    *out = found;
    return SSL_TLSEXT_ERR_OK;
}

void *flow_tls_io_server(const char *cert, const char *key) {
    SSL_CTX *ctx = new_ctx(TLS_server_method());
    if (!ctx) return NULL;
    if (SSL_CTX_use_certificate_chain_file(ctx, cert) != 1) {
        take_error(setup_error, sizeof setup_error, "cannot use the certificate");
    } else if (SSL_CTX_use_PrivateKey_file(ctx, key, SSL_FILETYPE_PEM) != 1) {
        take_error(setup_error, sizeof setup_error, "cannot use the key");
    } else if (SSL_CTX_check_private_key(ctx) != 1) {
        take_error(setup_error, sizeof setup_error, "the key does not belong to the certificate");
    } else {
        SSL_CTX_set_alpn_select_cb(ctx, pick_http11, NULL);
        return ctx;
    }
    SSL_CTX_free(ctx);
    return NULL;
}

void flow_tls_io_setup_free(void *setup) { SSL_CTX_free((SSL_CTX *)setup); }

/* A session on fd. host is the name the certificate has to carry, or "" on
 * the server's side. The handshake runs inside the first reads and writes. */
void *flow_tls_io_open(void *setup, int32_t fd, const char *host) {
    tls_io *s = calloc(1, sizeof *s);
    BIO *b;
    if (!s) return NULL;
    s->ssl = SSL_new((SSL_CTX *)setup);
    b = s->ssl ? sock_bio((int)fd) : NULL;
    if (!b) { SSL_free(s->ssl); free(s); ERR_clear_error(); return NULL; }
    SSL_set_bio(s->ssl, b, b);
    s->wants = WANTS_READ;
    if (host[0]) {
        unsigned char ip[16];
        int ok;
        if (inet_pton(AF_INET, host, ip) == 1 || inet_pton(AF_INET6, host, ip) == 1) {
            ok = X509_VERIFY_PARAM_set1_ip_asc(SSL_get0_param(s->ssl), host);
        } else {
            SSL_set_hostflags(s->ssl, X509_CHECK_FLAG_NO_PARTIAL_WILDCARDS);
            ok = SSL_set1_host(s->ssl, host) == 1 && SSL_set_tlsext_host_name(s->ssl, host) == 1;
        }
        if (ok != 1) { SSL_free(s->ssl); free(s); ERR_clear_error(); return NULL; }
        SSL_set_connect_state(s->ssl);
    } else {
        SSL_set_accept_state(s->ssl);
    }
    return s;
}

static int64_t outcome(tls_io *s, int r) {
    int saved = errno;
    int e = SSL_get_error(s->ssl, r);
    if (e == SSL_ERROR_WANT_READ) { s->wants = WANTS_READ; return -EAGAIN; }
    if (e == SSL_ERROR_WANT_WRITE) { s->wants = WANTS_WRITE; return -EAGAIN; }
    if (e == SSL_ERROR_ZERO_RETURN) return 0;
    s->failed = 1;
    if (e == SSL_ERROR_SYSCALL) {
        ERR_clear_error();
        snprintf(s->error, sizeof s->error, "%s", r < 0 && saved ? strerror(saved) : "the connection was cut off");
        return r < 0 && saved > 0 ? -saved : -ECONNRESET;
    }
    if (SSL_get_verify_result(s->ssl) != X509_V_OK && !SSL_is_init_finished(s->ssl)) {
        snprintf(s->error, sizeof s->error, "the certificate is not accepted: %s",
                 X509_verify_cert_error_string(SSL_get_verify_result(s->ssl)));
        ERR_clear_error();
    } else {
        take_error(s->error, sizeof s->error, "TLS failed");
    }
    return -EPROTO;
}

/* Up to n bytes, 0 at the proper end of the session. A connection that
 * stops without that end is an error, because someone could have cut it. */
int64_t flow_tls_io_read(void *session, uint8_t *p, int64_t n) {
    tls_io *s = session;
    int r;
    if (s->failed) return -EPROTO;
    if (n > 1 << 30) n = 1 << 30;
    ERR_clear_error();
    errno = 0;
    r = SSL_read(s->ssl, p, (int)n);
    return r > 0 ? r : outcome(s, r);
}

int64_t flow_tls_io_write(void *session, uint8_t *p, int64_t n) {
    tls_io *s = session;
    int64_t done;
    int r;
    if (s->failed) return -EPROTO;
    if (n <= 0) return 0;
    if (n > 1 << 30) n = 1 << 30;
    ERR_clear_error();
    errno = 0;
    r = SSL_write(s->ssl, p, (int)n);
    if (r > 0) return r;
    done = outcome(s, r);
    return done == 0 ? -EPIPE : done;
}

int32_t flow_tls_io_wants(void *session) { return ((tls_io *)session)->wants; }

/* Tell the other side that nothing more comes. */
void flow_tls_io_finish(void *session) {
    tls_io *s = session;
    if (!s->failed && SSL_is_init_finished(s->ssl)) {
        ERR_clear_error();
        SSL_shutdown(s->ssl);
        ERR_clear_error();
    }
}

void flow_tls_io_close(void *session) {
    tls_io *s = session;
    SSL_free(s->ssl);
    free(s);
    ERR_clear_error();
}

const char *flow_tls_io_error(void *session) { return ((tls_io *)session)->error; }

static int add_ext(X509 *cert, int nid, const char *value) {
    X509V3_CTX c;
    X509_EXTENSION *e;
    int ok;
    X509V3_set_ctx_nodb(&c);
    X509V3_set_ctx(&c, cert, cert, NULL, NULL, 0);
    e = X509V3_EXT_conf_nid(NULL, &c, nid, value);
    ok = e && X509_add_ext(cert, e, -1);
    X509_EXTENSION_free(e);
    return ok;
}

static FILE *open_new(const char *path, int mode) {
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, mode);
    FILE *f;
    if (fd < 0) return NULL;
    if (fchmod(fd, (mode_t)mode) != 0) { close(fd); return NULL; }
    f = fdopen(fd, "w");
    if (!f) close(fd);
    return f;
}

static EVP_PKEY *new_key(void) {
    EVP_PKEY_CTX *c = EVP_PKEY_CTX_new_id(EVP_PKEY_EC, NULL);
    EVP_PKEY *key = NULL;
    if (c && EVP_PKEY_keygen_init(c) == 1 && EVP_PKEY_CTX_set_ec_paramgen_curve_nid(c, NID_X9_62_prime256v1) == 1) {
        if (EVP_PKEY_keygen(c, &key) != 1) key = NULL;
    }
    EVP_PKEY_CTX_free(c);
    return key;
}

/* A key and a certificate for host that signs itself, good for 30 days.
 * For development: nobody trusts it who was not given the file. */
int32_t flow_tls_io_self_signed(const char *cert_path, const char *key_path, const char *host) {
    unsigned char ip[16];
    char alt[300];
    int isip = inet_pton(AF_INET, host, ip) == 1 || inet_pton(AF_INET6, host, ip) == 1;
    EVP_PKEY *key = new_key();
    X509 *cert = X509_new();
    X509_NAME *name = X509_NAME_new();
    ASN1_INTEGER *serial = ASN1_INTEGER_new();
    FILE *f;
    int64_t number = 1;
    int ok = 0;
    if (strlen(host) == 0 || strlen(host) > 250 || strpbrk(host, ",\r\n:") != (isip ? strchr(host, ':') : NULL)) goto done;
    snprintf(alt, sizeof alt, "%s:%s", isip ? "IP" : "DNS", host);
    if (!key || !cert || !name || !serial) goto done;
    if (RAND_bytes((unsigned char *)&number, sizeof number) != 1) goto done;
    number &= INT64_MAX;
    if (!ASN1_INTEGER_set_int64(serial, number) || !X509_set_serialNumber(cert, serial)) goto done;
    if (!X509_set_version(cert, 2)) goto done;
    if (!X509_gmtime_adj(X509_getm_notBefore(cert), -3600) || !X509_gmtime_adj(X509_getm_notAfter(cert), 30L * 86400)) goto done;
    if (!X509_NAME_add_entry_by_txt(name, "O", MBSTRING_ASC, (const unsigned char *)"Flow development", -1, -1, 0)) goto done;
    if (!X509_set_subject_name(cert, name) || !X509_set_issuer_name(cert, name) || !X509_set_pubkey(cert, key)) goto done;
    if (!add_ext(cert, NID_basic_constraints, "critical,CA:TRUE") || !add_ext(cert, NID_subject_alt_name, alt)) goto done;
    if (!X509_sign(cert, key, EVP_sha256())) goto done;
    f = open_new(key_path, 0600);
    if (!f) goto done;
    ok = PEM_write_PrivateKey(f, key, NULL, NULL, 0, NULL, NULL);
    ok = fclose(f) == 0 && ok;
    if (!ok) goto done;
    f = open_new(cert_path, 0644);
    if (!f) { ok = 0; goto done; }
    ok = PEM_write_X509(f, cert);
    ok = fclose(f) == 0 && ok;
done:
    ASN1_INTEGER_free(serial);
    X509_NAME_free(name);
    X509_free(cert);
    EVP_PKEY_free(key);
    ERR_clear_error();
    return ok ? 1 : 0;
}

#endif
