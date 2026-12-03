<p align="center">
  <img src="brand/github-readme-banner.png" alt="BRIK64: Software Logic Evidence Infrastructure">
</p>

# BRIK64

Software Logic Evidence Infrastructure.

[![version](https://img.shields.io/badge/version-0.1.2-1D4ED8)](https://github.com/brik64/brik64/releases/tag/v0.1.2)
[![license](https://img.shields.io/badge/license-commercial-1D4ED8)](LICENSE)
[![docs](https://img.shields.io/badge/docs-docs.brik64.tech-1D4ED8)](https://docs.brik64.tech)
[![CI](https://github.com/brik64/brik64/actions/workflows/ci.yml/badge.svg)](https://github.com/brik64/brik64/actions/workflows/ci.yml)

Public documentation for the BRIK64 CLI. Release [v0.1.2](https://github.com/brik64/brik64/releases/tag/v0.1.2). The CLI implementation source is not stored here.

BRIK64 is an evidence layer for repositories, AI-written code, and software changes. It turns selected requirements and code into structured logic blueprints so a team can inspect critical rules, and see what evidence is missing, before release.

Review the logic in AI-generated code before it ships.

## Product flow

Import, Structure, Govern, Promote.

1. **Import.** Point BRIK64 at a repository. The computational core is lifted into a bounded blueprint.
2. **Structure.** Critical rules become dependencies a person can read.
3. **Govern.** Constraints and evidence attach to the blueprint. Missing evidence is named.
4. **Promote.** Review happens on the logic, before release.

## Public concepts

- **PCD (Program Circuit Description).** A bounded description of selected software logic: declared inputs and outputs, finite operations, and explicit composition.
- **Monomers.** Atomic operations in that vocabulary.
- **Polymers.** Composed logic built from one or more PCDs.

These building blocks come from **Digital Circuitality**, published on [Academia.edu](https://ub.academia.edu/CarlosPerez) and on Zenodo:

- [Digital Circuitality I: The Post-Debt Paradigm](https://doi.org/10.5281/zenodo.17448329)
- [Digital Circuitality II: A Thermodynamic Framework for Computational Systems](https://doi.org/10.5281/zenodo.17448474)
- [Digital Circuitality III: The Circuit of Coherence](https://doi.org/10.5281/zenodo.17448562)
- [Digital Circuitality IV: The EVA Algebra](https://doi.org/10.5281/zenodo.17448596)

## Install

Linux or macOS:

```sh
curl -fsSL https://dl.brik64.tech/install.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/brik64/brik64/main/install/install.ps1 | iex
```

Verify:

```sh
brik64 version --json
```

## Key

Official v0.1.3 builds embed key id `public-v013`. `check` and `audit` work on [https://check.brik64.tech](https://check.brik64.tech) with no setup. That key is sent only to that origin and is never printed. There is no local engine.

`BRIK64_CHECK_KEY`, or `key_env` / `invite_key` in `.brik/check-client.json`, always takes priority. Request your own key at [brik64.tech/contact?intent=access](https://brik64.tech/contact?intent=access) or [contact@brik64.tech](mailto:contact@brik64.tech). Page: [https://brik64.tech/contact](https://brik64.tech/contact).

```sh
brik64 --version
```

`brik64 --version` prints `brik64 0.1.3 (engine: hosted https://check.brik64.tech) key: set`, or `key: missing`, or `key:` plus the built-in v0.1.3 label. That label is the middle word of key id `public-v013`, then `(v0.1.3)`. `brik64 version --json` reports `engine.key_configured` and `engine.key_source` (`env`, `config`, `none`, or that same word). When the built-in key is active, `engine.builtin_key` is `public-v013`.

Stop and ask for a key only when `engine.key_source` is `none`.

After v0.1.4 launches, a rejected built-in key exits 2 with `CHK_KEY_INVALID`: "The built-in v0.1.3 built-in key was rejected. It has probably been revoked." Run `brik64 update`, see [https://brik64.tech/cli](https://brik64.tech/cli), or export `BRIK64_CHECK_KEY`.

## Audit a repository

```sh
brik64 init
brik64 blueprint . --mermaid
```

Write `.pcd` files in `.brik/pcd/`.

```sh
brik64 audit . --json
```

Source code is never uploaded. Only `.pcd` files are sent.

`init` and `blueprint` stay on disk and do not read a check key. `check` and `audit` use the hosted engine. A result is checked against rules R1-R9 (v0.1). This is not a claim of correctness.

## Commands

`check`, `init`, `audit`, `blueprint`, `logic`, `mcp`, `telemetry`, `update`, `version`, `help`.

Flags and exit codes: [command reference](docs/cli-reference.md). Setup: [getting started](docs/getting-started.md).

## Ecosystem

| Piece | Role | Where |
| --- | --- | --- |
| CLI | Command-line client v0.1.2. | [`brik64/brik64`](https://github.com/brik64/brik64#readme) |
| Agent skills | Skills 0.1.2 for coding agents that write and check PCD logic. | [`brik64/skills`](https://github.com/brik64/skills#readme) |
| Logic library | Reusable PCD programs the CLI can search, show, and import. | [`brik64/brik64-logic`](https://github.com/brik64/brik64-logic#readme) |
| Hosted engine | Default origin for `check` and `audit`. | [https://check.brik64.tech](https://check.brik64.tech) |
| Documentation | CLI docs and language concepts. | [https://docs.brik64.tech](https://docs.brik64.tech) |
| Research | Silent errors in AI-written scientific analysis pipelines. | [`brik64/silent-errors-ai-science`](https://github.com/brik64/silent-errors-ai-science#readme) |

The website is [https://brik64.tech](https://brik64.tech). Worked examples live in [docs/examples](docs/examples/ticket-route.md).

## Release

[BRIK64 CLI v0.1.2](https://github.com/brik64/brik64/releases/tag/v0.1.2).

## Roadmap

- **v0.1.2.** `init`, `blueprint`, `audit`, and `check` on the hosted engine, plus agent skills and the logic library.
- **Next.** Emission and compilation with a reproducible hash, added per target language.
- **v1.0.** Compilation across supported target languages, the platform where everything is visible, and Team and Enterprise plans.

Compile and export are not commands in v0.1.2. See [blueprints](docs/blueprints.md).

## License

BRIK64 Commercial License. Copyright © 2026 BRIK64 Inc. (Delaware). All rights reserved. No use, copy, modify, or distribute without a written commercial agreement with BRIK64 Inc.. Documentation in this repository is viewable only. See [LICENSE](LICENSE).

## Community and security

- [Contributing](.github/CONTRIBUTING.md)
- [Code of conduct](.github/CODE_OF_CONDUCT.md)
- [Support](.github/SUPPORT.md)
- [Changelog](docs/CHANGELOG.md)
- [Repository settings](docs/REPO-SETTINGS.md)

Report a security issue as described in [SECURITY.md](.github/SECURITY.md). Do not file a public issue for a vulnerability.
