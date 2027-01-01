- Standard library: `std.csv` looks for the end of a field 64 bytes at a
  time, and `csv_count` reads the same blocks. `csv_count_events` is the
  form that reads one event at a time.
- Standard library: `std.blake3` hashes four chunks at once when the input
  is longer than 4096 bytes. `blake3_one_lane` is the form with no lanes.
- Runtime: SHA-256 writes its rounds out sixteen at a time.
