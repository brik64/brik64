# Getting started

The published BRIK64 CLI v0.2.0 requires Node.js 24 or newer. Check [CLI lifecycle](https://brik64.tech/versions.json) and the [official release manifest](https://brik64.tech/downloads/manifest.json) for the current version and package inventory.

## Try without installing

[Inspect the queue rule at the threshold](https://brik64.tech/try.md). The public page shows recorded results for a bounded integer rule: an alert is expected when 80 jobs are waiting. It does not evaluate your repository.

## Choose a package

- [Official signed GitHub releases](https://github.com/brik64/brik64/releases/latest)
- [Downloads and setup guide](https://brik64.tech/downloads/)
- [Release integrity](https://brik64.tech/trust/integrity.md)

Select Apple Silicon, Intel macOS, Linux x64 or ARM64, or Windows x64 as appropriate. Review the official installer instructions and checksum; the installer checks SHA-256 but does not itself verify the Sigstore signature. Review the signature bundle independently before running downloaded software. There is no public npm package.

Once installed, inspect its reported version and capabilities:

```sh
brik64 version --json
```

## First local inventory

With permission to inspect the selected project and create the local output, use `brik64 blueprint . --mermaid` in that project. This inventories sources and produces a visual blueprint; it does not prove behavior or automatically convert the whole repository to PCD.

For a bounded logic review, start from an approved rule, list allowed inputs, and determine expected outputs independently. The [agent audit guide](https://brik64.tech/agents/audit.md) describes the optional validation workflow. Hosted validation sends rendered PCD cases and expected outcomes to the hosted engine; obtain separate authorization before transmitting data. PASS, REJECT and INCONCLUSIVE refer only to the submitted cases.

## Next

- [CLI reference](cli-reference.md)
- [Official agent skills](https://github.com/brik64/skills#readme)
- [Platform availability](https://brik64.tech/platform/availability/)
- [Changelog](CHANGELOG.md)

Telemetry is optional and off by default. Installation, account creation and integration setup are voluntary.
