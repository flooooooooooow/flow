# Governance

Flow version 2.0.0 and later are licensed under the PolyForm Perimeter License
1.0.0. See the [LICENSE](LICENSE) for terms. Version 1.0.2 and earlier remain available under
the MIT License ([licenses/LICENSE-1.x-MIT](licenses/LICENSE-1.x-MIT)).

Contributors work under the [contributor terms](CONTRIBUTOR_TERMS.md).

## Decision authority

Flow has a benevolent dictator. Abhishek Shivakumar owns the project and has
the final say on every change. Contributors propose and argue their case in
issues and pull requests.

| Domain | Who decides |
|--------|-------------|
| Language design & syntax | Maintainer (human final) |
| Implementation & refactors | Contributors propose; maintainer has the final say |
| Security advisories | Maintainer |
| Releases & version tags | Maintainer |

Design questions that need a human call are logged in
[`docs/project/Questions.md`](docs/project/Questions.md).

## Issue priority for contributors

Issues are triaged in this order:

1. Security problems, data loss and broken builds, from anyone.
2. Issues from contributors.
3. Everything else.

A contributor here is anyone with a pull request merged into Flow in the last
12 months. An issue opened by a contributor's agent counts as the
contributor's. The maintainer adds the `contributor` label.

Priority decides which issue is looked at first. It does not promise a fix, a
date or a particular answer.

## Roadmap

Strategic priorities live in [`ROADMAP.md`](ROADMAP.md). Day-to-day issues
are tracked on GitHub with labels (`bug`, `enhancement`, `self-hosting`, …).

## Releases

- Semantic versioning: `MAJOR.MINOR.PATCH` (`v0.8.0`, …)
- When to release: [`docs/project/release-policy.md`](docs/project/release-policy.md)
- Changelog: [`docs/project/CHANGELOG.md`](docs/project/CHANGELOG.md)
- Artifacts: GitHub Releases (source tarball/zip + SHA256)
- Docs: https://flooooooooooow.github.io/flow/ (published from `main`)

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
