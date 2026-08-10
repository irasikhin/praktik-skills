# Changelog

All notable changes to this library are documented here. Format based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning follows
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

`scripts/release.sh` appends new sections automatically from
[Conventional Commits](https://www.conventionalcommits.org/) — please write
commit messages with that in mind. See [CONTRIBUTING.md](./CONTRIBUTING.md).

## [0.1.0] — 2026-08-10

Initial public release.

### Added

- 52 skills across 10 axes: process (`proc-*`), working methods (`flow-*`),
  tool how-tos (`tool-*`), languages (`lang-java/go/rust/python/shell/sql`),
  build tools (`build-maven/go/cargo/python`), architecture
  (`arch-hexagonal/go-cli/rust-cli`), data (`data-*`), frameworks
  (`framework-micronaut/spring`), CI hosts
  (`ci-github/github-binary/gitlab/forgejo/jenkins`), and the
  `praktik-index` umbrella map.
- `HANDBOOK.md` — generated per-axis index (`praktik handbook`), gated in CI.
- Vendoring/distribution via the [`praktik`](https://github.com/irasikhin/praktik) CLI.

### Changed

- Extracted from a private skill library with a fresh history;
  infrastructure-specific skills stayed behind in a private overlay library.
