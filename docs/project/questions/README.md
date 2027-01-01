# Language and design questions

Each question has one file here, so two pull requests never edit the same page.
Questions from before 2027 are in [Questions](../Questions.md).

Name the file `<date>-<topic>.md`, such as `2027-01-02-json-numbers.md`. The
file stays when the question is answered: other pages link to it as the record
of the decision.

```markdown
# May a JSON number lose precision? (#1234)

**Status:** open

**Context:** what came up, and where.

**Options:**
1. The first choice, and what it costs.
2. The second.

**Recommendation:** the choice you would make, and why.

**Answer:** added by the owner, with the date.
```

Change `open` to `decided` with the answer. To list what is open:

```bash
git grep -l '^\*\*Status:\*\* open' docs/project/questions
```
