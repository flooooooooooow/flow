- A build of one file on the C backend calls the overload whose parameters
  match the argument types exactly. It took the first that fitted, so an
  `i64` could be cut to `i32` (#2842).
