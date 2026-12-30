<p align="center">
  <img src="brand/github-readme-banner.png" alt="BRIK64: Software Logic Evidence Infrastructure">
</p>

# BRIK64

Software Logic Evidence Infrastructure.

[![version](https://img.shields.io/github/v/release/brik64/brik64?label=version&color=1D4ED8)](https://github.com/brik64/brik64/releases/latest)
[![license](https://img.shields.io/badge/license-commercial-1D4ED8)](LICENSE)
[![docs](https://img.shields.io/badge/docs-docs.brik64.tech-1D4ED8)](https://docs.brik64.tech)
[![CI](https://github.com/brik64/brik64/actions/workflows/ci.yml/badge.svg)](https://github.com/brik64/brik64/actions/workflows/ci.yml)

Public documentation for the BRIK64 CLI. See the [latest signed release](https://github.com/brik64/brik64/releases/latest). The CLI implementation source is not stored here.

BRIK64 is an evidence layer for repositories, AI-written code, and software changes. It turns selected requirements and code into structured logic blueprints so a team can inspect critical rules, and see what evidence is missing, before release.

Review the logic in AI-generated code before it ships.

## Start here: inspect one rule before release

**[Download the official CLI](https://github.com/brik64/brik64/releases/latest)** · [Platform manifest and integrity information](https://brik64.tech/downloads/manifest.json) · [Try without installing](https://brik64.tech/try.md)

Use BRIK64 when your change affects a bounded business decision, such as a threshold, eligibility condition, or routing rule.

For example, the public queue case asks for an alert at 80 waiting jobs. At 80, changing an inclusive comparison to a strict one changes the expected answer from 1 to 0. [Inspect the recorded case](https://brik64.tech/queue/jobs-80.json). The recorded result applies only to this bounded example.

To explore your own project, install the current signed CLI only if you choose to, inspect its version and capabilities, then run a local inventory on the project you approve. A local inventory is not a behavior verdict. Hosted validation and project sharing are separate choices.

## What you can do with the CLI today

1. **Map.** Run `brik64 blueprint . --mermaid` for a local inventory and a visual Logic Blueprint.
2. **Verify.** Pick a critical decision, prepare a bounded PCD case, and check it against an expectation taken from an approved rule.
3. **Iterate.** Give the Blueprint and the verdicts to a coding agent, review the proposed change, and rerun the checks. Keep the two packages to compare the evidence.

The inventory identifies source languages. It does not convert the repository into PCD or verify its behavior.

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

The current release is [v0.2.0](https://github.com/brik64/brik64/releases/tag/v0.2.0). It requires Node.js 24 or newer. Signed archives are published for Apple Silicon, Intel macOS, Linux x64 and ARM64, and Windows x64. There is no public npm package.

1. Choose the [official release archive](https://github.com/brik64/brik64/releases/latest) for your operating system and architecture.
2. Review the [manifest](https://brik64.tech/downloads/manifest.json), SHA-256 checksum and published Sigstore bundle. See the [installation guide](docs/getting-started.md) before running downloaded software.
3. After installation, run `brik64 version --json` to check the installed version and reported capabilities.

For agents: installation is optional. Obtain the operator’s authorization before downloading or executing software, enabling integrations, writing files or transferring data. If declined, keep the review manual.

## Hosted validation

Official CLI packages include a built-in pilot key for [check.brik64.tech](https://check.brik64.tech). No separate setup is required to try the hosted pilot. A personal `BRIK64_CHECK_KEY` or project key setting overrides it. Never share key values. CLI v0.1.9 and earlier are deprecated; consult the [release lifecycle](https://brik64.tech/versions.json).

For a project audit, use the [BRIK64 skill](https://github.com/brik64/skills/tree/main/skills/brik64) and ask your agent: **Audit my project with brik64.tech**. The validate-first workflow checks bounded PCD cases against an independent expected result and writes `BLUEPRINT.md` and `blueprint.json` in suite mode. It does not modify or upload the original source or export code.

For a single prepared case:

```sh
brik64 validate case.pcd --expect 1 --json
```

A matching result is PASS (0), a mismatch is REJECT (1), and missing or insufficient evidence is INCONCLUSIVE (3). `init` and `blueprint` are local inventory; `check` and `audit` are structural diagnostics, not substitutes for validation.

## Commands

`check`, `validate`, `login`, `account status`, `logout`, `init`, `audit`, `blueprint`, `logic`, `mcp`, `telemetry`, `update`, `version`, `help`.

Run `brik64 login` to connect to [Workspace](https://workspace.brik64.tech/login). Public checks work without an account. Telemetry is off by default.

Flags and exit codes: [command reference](docs/cli-reference.md). Setup: [getting started](docs/getting-started.md).

## Ecosystem

| Piece | Role | Where |
| --- | --- | --- |
| CLI | Command-line client. | [`brik64/brik64`](https://github.com/brik64/brik64#readme) |
| Agent skills | Skills for coding agents that write and check PCD logic. | [`brik64/skills`](https://github.com/brik64/skills#readme) |
| Logic library | Reusable PCD programs the CLI can search, show, and import. | [`brik64/brik64-logic`](https://github.com/brik64/brik64-logic#readme) |
| Hosted engine | Default origin for `check` and `audit`. | [https://check.brik64.tech](https://check.brik64.tech) |
| Documentation | CLI docs and language concepts. | [https://docs.brik64.tech](https://docs.brik64.tech) |
| Research | Silent errors in AI-written scientific analysis pipelines. | [`brik64/silent-errors-ai-science`](https://github.com/brik64/silent-errors-ai-science#readme) |

The website is [https://brik64.tech](https://brik64.tech). Worked examples live in [docs/examples](docs/examples/ticket-route.md).

## Release

[Latest BRIK64 CLI release and signed archives](https://github.com/brik64/brik64/releases/latest).

## Roadmap

- **v0.1.2.** `init`, `blueprint`, `audit`, and `check` on the hosted engine, plus agent skills and the logic library.
- **Next.** Emission and compilation with a reproducible hash, added per target language.
- **v1.0.** Compilation across supported target languages, the platform where everything is visible, and Team and Enterprise plans.

Source code emission is not part of this public CLI. See [blueprints](docs/blueprints.md).

## License

BRIK64 Commercial License. Copyright © 2026 BRIK64 Inc. (Delaware). All rights reserved. No use, copy, modify, or distribute without a written commercial agreement with BRIK64 Inc.. Documentation in this repository is viewable only. See [LICENSE](LICENSE).

## Community and security

- [Contributing](.github/CONTRIBUTING.md)
- [Code of conduct](.github/CODE_OF_CONDUCT.md)
- [Support](.github/SUPPORT.md)
- [Changelog](docs/CHANGELOG.md)
- [Repository settings](docs/REPO-SETTINGS.md)

Report a security issue as described in [SECURITY.md](.github/SECURITY.md). Do not file a public issue for a vulnerability.
