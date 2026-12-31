# HTTP

`std.http_server` answers HTTP/1.1 requests and `std.http_client` makes them.
`std.http_message` holds the request, the response and the parser. Both pass
its names on, so a program needs one import. `std.socket` holds the TCP
sockets under them. `std.https` and `std.tls` add TLS.

## A server

```flow no-run="a server runs until it is stopped"
import std.http_server { HttpRequest, HttpResponse, http_route, http_text, http_add, http_param, http_error, http_serve }

function site(req: ptr<HttpRequest>, res: ptr<HttpResponse>) -> void {
    if http_route(req, "GET", "/hello/:name") {
        http_text(res, "Hello, ")
        http_add(res, http_param(req, "name"))
    } else {
        http_error(res, 404)
    }
}

function main() -> i32 {
    return http_serve(8080, site)
}
```

Run it with `flow run`, then open `http://127.0.0.1:8080/hello/ada`.
`http_serve` answers this machine alone. A larger example is
`examples/net/web_server.flow`.

## Reading a request

| Call or field | Gives |
|---|---|
| `req.method`, `req.path` | the method and the path, as sent |
| `http_route(req, method, pattern)` | whether the request matches; `:name` takes one part of the path and a final `*` takes the rest |
| `http_param(req, "name")` | what the last matching route put in `:name` or `*`, decoded |
| `http_query(req, "q")` | a value after the `?`, decoded; `http_has_query` tells an empty value from none |
| `http_form(req, "who")` | a value from the body of an HTML form |
| `http_header(req, "Accept")` | a header, in any letter case; `http_has_header` tells an empty one from none |
| `req.body`, `req.body_len` | the body. A zero byte follows it, so a text body can be used as a string |
| `req.context` | the pointer in `HttpServer.context`, for the program's own state |

These strings belong to the request. Copy what has to outlive the handler.

## Writing a response

| Call or field | Does |
|---|---|
| `http_text(res, s)`, `http_html(res, s)`, `http_json(res, s)` | set the body and its type |
| `http_bytes(res, type, p, n)` | the same for `n` bytes of any type |
| `http_add(res, s)` | add to the end of the body |
| `http_add_escaped(res, s)` | add text from outside to an HTML page, with `<`, `>`, `&` and quotes written as entities |
| `http_set_header(res, name, value)` | set a header. False when the name or value holds a character that could end the line |
| `http_error(res, 404)` | a status with its name as the body |
| `http_redirect(res, 303, "/done")` | send the browser elsewhere |
| `res.status` | the status, 200 at first |
| `res.close` | end the connection after this response |

Build a long body with `http_add`. A `+` between two strings keeps its
result until the program ends, which adds up in a server.

The server writes `Date`, `Content-Length` and `Connection`.

## A server with its own settings

`http_server_open` takes the address. The limits are fields of the
`HttpServer` it returns.

```flow no-run="a server runs until it is stopped"
import std.http_server { HttpRequest, HttpResponse, http_text, HttpServer, http_server_open, http_server_run, http_server_close }

struct App {
    visits: i32
}

function count(req: ptr<HttpRequest>, res: ptr<HttpResponse>) -> void {
    let app: ptr<App> = req.context as ptr<App>
    app.visits = app.visits + 1
    http_text(res, "counted")
}

function main() -> i32 {
    let mut app: App = App { visits: 0 }
    let mut server: HttpServer = http_server_open("0.0.0.0", 8080, count)
    if server.listener < 0 {
        return 1
    }
    server.context = &app as ptr<void>
    server.max_body = 1000000
    let rc: i32 = http_server_run(&server)
    http_server_close(&server)
    return rc
}
```

| Field | Default |
|---|---|
| `max_connections` | 1024; more wait to be accepted |
| `max_head`, `max_body` | 32,768 and 1,048,576 bytes |
| `idle_ms` | 30 seconds, between two requests |
| `request_ms` | 10 seconds, for a head or for any part of a body |

Port 0 takes a free port, and `server.port` has its number.
`http_server_step(&server, ms)` does one round of work and returns, for a
program with a loop of its own.

One thread serves every connection. It waits for no single client, so a slow
one holds up nobody. A handler runs to its end before the next request, so a
long computation does hold up the others.

## What it refuses

Two programs that read one message in two ways can be played against each
other. The reader therefore refuses a message that is open to that:

- two different `Content-Length` values, or a length next to
  `Transfer-Encoding`
- a line that ends in a bare line feed, a space before the colon, a folded
  header, a missing or second `Host`
- a path with a zero byte, a bad `%` code or a `#`

It answers 400 and closes, and reads nothing after it. A body over the limit
gets 413, a head over the limit 431, a client that takes too long 408, and a
transfer coding other than `chunked` 501.

## A client

```flow no-run="fetches a page from the network"
import std.http_client { HttpReply, http_get, http_reply_free }

function main() -> i32 {
    let mut reply: HttpReply = http_get("http://example.com/")
    if reply.status == 0 {
        println("no reply: " + reply.error)
        return 1
    }
    println(reply.body)
    http_reply_free(&reply)
    return 0
}
```

A reply with status 0 did not arrive, and `error` says why. Any other status
is what the server answered, 404 and 500 included.

`http_post(url, type, body)` sends a body. For another method or for headers,
build the call. Its `message` is built like a response:

```flow
import std.http_client { http_json, http_set_header, http_header, HttpCall, HttpReply, HttpClient, http_call_new, http_client_new, http_client_fetch, http_client_free }

function main() -> i32 {
    let mut client: HttpClient = http_client_new()
    client.timeout_ms = 5000

    let mut call: HttpCall = http_call_new("PUT", "http://127.0.0.1:8080/items/7")
    http_json(&call.message, "[1, 2]")
    http_set_header(&call.message, "Authorization", "Bearer abc")

    let reply: HttpReply = http_client_fetch(&client, &call)
    println(http_header(&reply.message, "Content-Type"))
    http_client_free(&client)
    return 0
}
```

An `HttpClient` keeps its connection open for the next call to the same
server. Its limits are fields:

| Field | Default |
|---|---|
| `timeout_ms` | 30 seconds for the whole call, redirects included. The lookup of a host name can take longer |
| `max_body`, `max_head` | 67,108,864 and 65,536 bytes |
| `max_redirects` | 10. With 0 the redirect itself is the reply |

`Authorization` and `Cookie` go to the server in the call. A redirect to
another host, port or scheme leaves them out.

A call without a `User-Agent` header says `flow`.

`http_encode(out, text)` writes text so that it can be part of an address.

## HTTPS

`std.https` has the same client and server over TLS:

```flow no-run="fetches a page from the network"
import std.http_client { HttpReply, http_reply_free }
import std.https { https_get }

function main() -> i32 {
    let mut reply: HttpReply = https_get("https://example.com/")
    if reply.status == 0 {
        println("no reply: " + reply.error)
        return 1
    }
    println(reply.body)
    http_reply_free(&reply)
    return 0
}
```

```flow no-run="a server runs until it is stopped"
import std.http_server { HttpRequest, HttpResponse, http_text, HttpServer, http_server_run }
import std.https { https_server_open, https_server_close }
import std.tls { tls_error }

function site(req: ptr<HttpRequest>, res: ptr<HttpResponse>) -> void {
    http_text(res, "Hello")
}

function main() -> i32 {
    let mut server: HttpServer = https_server_open("0.0.0.0", 443, "chain.pem", "key.pem", site)
    if server.listener < 0 {
        println(tls_error())
        return 1
    }
    let rc: i32 = http_server_run(&server)
    https_server_close(&server)
    return rc
}
```

`https_client_new` gives an `HttpClient` that keeps its connection, for
`http_client_fetch`. Free it with `https_client_free`.

The client checks the certificate and the name in it, and nothing turns that
off. For a server with a certificate of your own, set `client.layer` to
`tls_client_trusting("ca.pem")`. `tls_self_signed(cert, key, host)` writes a
pair for development.

TLS 1.2 is the oldest version either side speaks. A reply without a length
that stops before the session ends is an error, because it can have been cut.

OpenSSL does the work. `flow` looks for it when it builds a program. A build
without it refuses every `https` call with a text that says so.

For another protocol over TLS, `sock_stream` in `std.socket` takes a layer
from `tls_client` or `tls_server`.

## Limits

- The server's address is numeric.
- There is no HTTP/2 and no compression.
- A program's own function named like a C socket function, such as `send` or
  `connect`, clashes with the C library when it links `std.socket`.

## Speed

`examples/net/web_server.flow`, 64 kept-open connections, 200,000 requests for
`/hello/ada` with ApacheBench on the same machine, an Apple M4 Max:

| Backend | Requests a second | Failed |
|---|---|---|
| C | 116,203 | 0 |
| MLIR | 104,947 | 0 |

One run each on 2026-12-31, with other work on the machine. Flow at 1496fd59a,
built by the compiler of 195d3c5b9. ApacheBench uses one thread too, so it is
part of the limit.

The same test with a handler of two lines over TLS 1.2, C backend: 92,453
requests a second, none failed. With a new connection and handshake for each
of 4,000 requests, 953 a second. Flow at 752d11bf0, the same compiler and day.
