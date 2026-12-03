# BRIK64 CLI v0.1.0 Release Notes (Draft)

> **Status:** Draft, unpublished. Public CLI distribution is paused (`status: "paused"`, `publicDistribution: false`).

## Scope

This release covers the BRIK64 CLI client only. The core verification engine is never part of public distribution.

Local CLI mode stays account-free.

## Commands

CLI v0.1.0 provides the following commands:

- `brik64 check` — Run logic and contract checks locally.
- `brik64 logic` — Inspect and work with logic definitions and the logic library.
- `brik64 mcp` — Run or configure the Model Context Protocol (MCP) integration.
- `brik64 telemetry` — View or configure CLI telemetry settings.
- `brik64 update` — Check for and apply CLI updates when public distribution is active.
- `brik64 version` — Print the installed CLI version and build metadata.

## Supported platforms

Public release artifacts are pending signed builds.

- `linux-x86_64`: private candidate only (not publicly distributed).
- Other targets (`linux-arm64`, `macos-x86_64`, `macos-arm64`, `windows-x86_64`): pending signed artifacts.

## Integrity

Every published artifact must ship with both:

1. A SHA-256 checksums manifest.
2. A verifiable `cosign` signature over the artifacts and checksums.

A hash alone is not a signature. Unsigned binaries or checksum-only bundles must not be published.

## Acceptance gate before publishing

Before lifting the distribution pause and publishing v0.1.0:

1. A clean coding agent receiving the prompt `"Audit my code with brik64.tech"` must follow [https://brik64.tech/agents/audit.md](https://brik64.tech/agents/audit.md).
2. The agent must complete a read-only audit and leave the user repository completely unchanged (git tree hash identical before and after).
3. While distribution is paused, the agent must report the paused distribution honestly and never emit a fake verdict.

## Related resources

- Public site: [https://brik64.tech](https://brik64.tech)
- Documentation: [https://docs.brik64.tech](https://docs.brik64.tech)
- Agent skills: [`brik64/skills`](https://github.com/brik64/skills#readme)
