<p align="center">
  <img src="brand/github-readme-banner.png" alt="BRIK64 — Software Logic Evidence Infrastructure">
</p>

# BRIK64

Software Logic Evidence Infrastructure.

[![status](https://img.shields.io/badge/status-beta-1D4ED8)](#status)
[![license](https://img.shields.io/badge/license-commercial-1D4ED8)](LICENSE)
[![docs](https://img.shields.io/badge/docs-docs.brik64.tech-1D4ED8)](https://docs.brik64.tech)
[![CI](https://github.com/brik64/brik64/actions/workflows/ci.yml/badge.svg)](https://github.com/brik64/brik64/actions/workflows/ci.yml)

`brik64/brik64` is the public showcase and documentation repository for the BRIK64 command-line workflow. It explains what BRIK64 is, how the public pieces fit together, and where to install and use the CLI. The CLI implementation source is not stored here.

## What BRIK64 is, and the problem it addresses

BRIK64 is Software Logic Evidence Infrastructure. It is an evidence layer for repositories, AI-written code, and software changes.

AI systems can now generate more code than teams can realistically review from raw diffs alone. A small edit can change important behavior. A large refactor can preserve behavior while hiding the change in structure. The problem is not only writing code. The problem is reviewing, explaining, and governing software logic before anyone assumes it is safe to ship.

BRIK64 turns selected requirements and code into structured logic blueprints. Teams can then inspect how critical rules compose, and what evidence is missing, before release. Review happens on the logic. This is a technical evidence workflow. It is not a substitute for a legal or audit opinion, and it does not promise that a result is free of errors.

A public one-line formulation of the same idea: review the logic in AI-generated code before it ships.

## The product flow: Import → Structure → Govern → Promote

The product workflow has four named moves:

1. **Import** — Point BRIK64 at a repository or a workflow. The computational core is lifted into a bounded blueprint.
2. **Structure** — Critical rules become dependencies a person can read. Intent no longer lives only in commit messages.
3. **Govern** — Constraints, profiles, and evidence attach to the blueprint. Missing evidence is named, not guessed.
4. **Promote** — Review happens on the logic, before release. The trail travels with the artifact.

In short: from a repository to inspectable evidence, in four moves.

## Public concepts: PCD, monomers, and polymers

PCD, monomers, and polymers are the public building blocks of BRIK64.

- **PCD (Program Circuit Description)** is a bounded intermediate format for selected software logic. A PCD is a circuit-shaped blueprint: declared inputs and outputs, finite operations, and explicit composition. It is meant to be read and reviewed before the logic spreads across a system.
- **Monomers** are the atomic operations in that vocabulary. Each monomer is a small, named unit of work used inside a blueprint.
- **Polymers** are composed logic built from one or more PCDs. A polymer is how larger behavior is assembled from those bounded pieces.

A typical reading path is: monomer → PCD blueprint → polymer. This README does not treat those words as a completeness claim, a formal endorsement, or an external compliance result.

These public building blocks come from **Digital Circuitality**, published on [Academia.edu](https://ub.academia.edu/CarlosPerez) and on Zenodo:

- [Digital Circuitality I: The Post-Debt Paradigm](https://doi.org/10.5281/zenodo.17448329)
- [Digital Circuitality II: A Thermodynamic Framework for Computational Systems](https://doi.org/10.5281/zenodo.17448474)
- [Digital Circuitality III: The Circuit of Coherence](https://doi.org/10.5281/zenodo.17448562)
- [Digital Circuitality IV: The EVA Algebra](https://doi.org/10.5281/zenodo.17448596)

## The BRIK64 ecosystem

The public surface is a set of repositories and a documentation site. This showcase explains how they fit together.

| Piece | Role | Where |
| --- | --- | --- |
| CLI | Command-line client for the current v0.1 workflow (`check`, `logic`, `mcp`, and related commands). Public install and usage instructions live in this repository and in the docs. The source of the internal client is not in this repository. | [`brik64/brik64`](https://github.com/brik64/brik64) · [Installation](https://docs.brik64.tech/cli-v01/install) |
| Agent skills | Instructions for coding agents that help write, check, and work with PCD logic and the CLI. | [`brik64/skills`](https://github.com/brik64/skills) |
| Logic library | Reusable PCD programs, organized by domain, that the CLI can search, show, and import. | [`brik64/brik64-logic`](https://github.com/brik64/brik64-logic) |
| Documentation | The public documentation site for the CLI, language concepts, and current status. | [https://docs.brik64.tech](https://docs.brik64.tech) |
| Research | Open methods work on silent errors in AI-written scientific analysis pipelines. | [`brik64/silent-errors-ai-science`](https://github.com/brik64/silent-errors-ai-science) |

The website for the product is [https://brik64.tech](https://brik64.tech).

## Releases and downloads

The BRIK64 CLI ships as signed, compiled release archives on [GitHub Releases](https://github.com/brik64/brik64/releases) for Linux (x64, arm64), macOS (x64, arm64), and Windows (x64). Each release carries `SHA256SUMS.txt` and Sigstore (cosign) signature bundles. The CLI needs Node.js 20 or newer.

Linux and macOS:

```sh
curl -fsSL https://raw.githubusercontent.com/brik64/brik64/main/install/install.sh | bash
brik64 --version
```

Windows (PowerShell): run [`install/install.ps1`](install/install.ps1).

Both installers download the archive for your platform from `https://github.com/brik64/brik64/releases/download`, verify its SHA-256 against `SHA256SUMS.txt`, and install a `brik64` launcher. More detail is in [Installation](https://docs.brik64.tech/cli-v01/install). npm, Homebrew, and SDK packages are not published yet and stay `TEMPORARY` in [LINKS.md](docs/LINKS.md).

## Quickstart

1. Read [What Is BRIK64?](https://docs.brik64.tech/what-is-brik64) and the [CLI overview](https://docs.brik64.tech/cli).
2. Follow [Installation](https://docs.brik64.tech/cli-v01/install) and this repository ([`brik64/brik64`](https://github.com/brik64/brik64)) once a public install path is published.
3. Confirm the install with:

   ```sh
   brik64 version
   brik64 help
   ```

4. Browse public command pages under [CLI v0.1](https://docs.brik64.tech/cli-v01/commands). Do not invent commands that `brik64 help` and those pages do not list.
5. To work with reusable logics, see the [logic library](https://github.com/brik64/brik64-logic) and the [logic-library guide](https://docs.brik64.tech/cli-v01/logic-library).
6. To work from a coding agent, start with [`brik64/skills`](https://github.com/brik64/skills).

Worked examples of logic-description files in this repository remain under `docs/examples`, for example [ticket-route.md](docs/examples/ticket-route.md). They are illustrations of the description format. They are not a substitute for the live CLI reference.

## Compile to code

Compile and export are not part of the published v0.1 command surface. This showcase does not document a compile command, an output directory, or a sample of generated source. See [blueprints](docs/blueprints.md).

## Status

This is a v0.1 beta. The public CLI package is unpublished. No GitHub Release binaries have been issued. Hosted collaboration, cloud execution, and paid entitlements are not active in v0.1. Public documentation must not imply that those hosted features are in use unless a release note lists their access model and endpoints.

A check against a `.pcd` file reports a technical result for the current rules of v0.1. The standard boundary still applies: this is not a claim of correctness.

## Next versions

In future versions, BRIK64 is planned to emit and compile code with a hash in the supported languages. The planned path is:

reviewed blueprint → emission to a target language → compilation → a reproducible hash linked to the blueprint

That link lets teams check that the compiled output matches the reviewed blueprint. This capability is planned and not part of v0.1.

## Roadmap

The following stages describe the planned direction up to v1.0. Scope and ordering may change.

- **Current beta (v0.1):** CLI `check`, agent skills, and the logic library.
- **Next (planned):** Emission and compilation with a reproducible hash, added per target language.
- **v1.0 (planned):** Compilation across all supported target languages, the platform where everything is visible, and paid plans, including Team and Enterprise.

## License

BRIK64 Commercial License. Copyright © 2026 BRIK64 Inc. (Delaware). All rights reserved. No use, copy, modify, or distribute without a written commercial agreement with BRIK64 Inc.. Documentation in this repository is viewable only. See [LICENSE](LICENSE).

## Community and security

- [Contributing](.github/CONTRIBUTING.md)
- [Code of conduct](.github/CODE_OF_CONDUCT.md)
- [Support](.github/SUPPORT.md)
- [Changelog](docs/CHANGELOG.md)
- [Repository settings](docs/REPO-SETTINGS.md)

Report a security issue as described in [SECURITY.md](.github/SECURITY.md). Do not file a public issue for a vulnerability.
