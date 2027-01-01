- Compiler: an underscore spelling of a path is now an error (#2184). `Color_Red` is written
  `Color.Red`, `Point_new(...)` is `Point.new(...)`, `first_i32(...)` is `first<i32>(...)` and
  `Sq_Shape_area(s)` is `Shape.area(s)`. This includes a function declared in `impl Type`.
  `FLOWC_OLD_PATHS=off` no longer does anything. `flow tool path_migrate --write --dir DIR`
  and `--functions` change the first two in the files that git tracks. A function declared in
  `extern` keeps its C name.
