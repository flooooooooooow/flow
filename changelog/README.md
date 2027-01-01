# Changelog entries

Each change that a user would notice adds one file here. Two pull requests
then never edit the same lines.

Name the file after the change, in lower case: `json-path.md`. Write it as it
should read in the changelog:

```markdown
- Standard library: `std.json_path` finds values in JSON text. See
  `docs/library/json-path.md`.
```

Every line starts an item with `- `, or continues one with two spaces.
`./flow tool changelog_check` checks the files.

At a release, `./flow tool prepare_release` moves the entries into
`docs/project/CHANGELOG.md`, in order of file name, and removes the files.
