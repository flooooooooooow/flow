- Language: `"${expr}"` in a string is the value of the expression. This
  changes what such a string prints: before, it printed the text. Write `$${`
  for a literal `${`. Text that is not an expression, such as
  `${TMPDIR:-/tmp}`, stays as written.
