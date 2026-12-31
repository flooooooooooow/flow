# A refinement type and its checked conversion parse, and hover knows the
# type and the function that names it. The Python server predates them.
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"capabilities":{}}}
@open file:///test/refinement.flow tests/tools/lsp/fixtures/refinement.flow
@sleep
{"jsonrpc":"2.0","id":2,"method":"textDocument/hover","params":{"textDocument":{"uri":"file:///test/refinement.flow"},"position":{"line":9,"character":12}}}
{"jsonrpc":"2.0","id":3,"method":"textDocument/definition","params":{"textDocument":{"uri":"file:///test/refinement.flow"},"position":{"line":3,"character":11}}}
{"jsonrpc":"2.0","id":4,"method":"textDocument/formatting","params":{"textDocument":{"uri":"file:///test/refinement.flow"},"options":{"tabSize":4,"insertSpaces":true}}}
{"jsonrpc":"2.0","id":5,"method":"shutdown","params":null}
{"jsonrpc":"2.0","method":"exit","params":null}
