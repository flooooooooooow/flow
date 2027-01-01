- `std.deflate` and the JPEG decoder build their code tables through spans,
  so a bad length in a file cannot write outside a table.
- The fast decode loops of `std.deflate`, its match loops and the baseline
  block loop of the JPEG decoder test a span once a turn over the bytes
  they read and write. Table entries stay unchecked.
