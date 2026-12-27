# database

An SQL database that keeps everything in one file. It is written in Flow, in 21
modules, with its own file format.

```
cd examples/database
flow build --release
build/database shop.db
```

The shell reads SQL and a few commands of its own: `.tables`, `.schema`,
`.import file.csv table`, `.mode list|csv|column|insert`, `.dump`, `.check` and
`.help`. SQL can also come on standard input.

## What it does

- `SELECT` with joins, `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT`, subqueries,
  `UNION`, `EXCEPT` and `INTERSECT`
- `INSERT`, `UPDATE`, `DELETE`, with `NOT NULL`, `UNIQUE`, `CHECK` and
  `PRIMARY KEY`
- Indexes. `EXPLAIN` shows which ones a query uses.
- Transactions. A process killed at any point leaves the last committed state.

The value types and their conversions follow SQLite.

## How it is built

| Module | Work |
| --- | --- |
| `lexer`, `parser`, `ast` | SQL text to a tree |
| `binder`, `planner`, `plan` | names to slots, the tree to a plan |
| `steps`, `group`, `rowtable`, `eval` | run the plan |
| `change`, `catalog` | change rows, keep the schema |
| `btree`, `record`, `pager` | trees, rows as bytes, pages and transactions |
| `database`, `main`, `output`, `csv` | the library's entry and the shell |

A statement has one arena. Its tree, plan and texts live there and go at once.

## Tests

`flow test` runs them. `tests/sql.flow` compares the scripts in `tests/sql` with
what `sqlite3` printed for them. `tests/crash.flow` kills a process that moves
money between accounts, then checks the sum. After a script changes, write the
expected output again with `flow run tools/goldens.flow`. That needs `sqlite3`.
