- Runtime: on a host with neither kqueue nor epoll, `poll_read` and
  `poll_write` no longer report a descriptor as ready after a sleep. They
  use `poll(2)`, and return an error where there is none.
