- Checker: a read through a pointer after `free`, through a copy or a slice
  of it, or a second `free`, is an error when straight line code makes it
  certain.
