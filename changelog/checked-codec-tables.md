- `std.deflate` and the JPEG decoder build their code tables through spans,
  so a bad length in a file cannot write outside a table. The decode loops
  are unchanged.
