# Architecture overview

BRIK64 is Software Logic Evidence Infrastructure. This page stays at product level. It names what a person sees, not how the command is built.

## What a person does

1. Declare the logic in a description file. That file is the logic blueprint.
2. Run `brik64 validate` on this machine. `Accepted.` means the file is well formed. The command does not run the rules.
3. Compile to code. <!-- TEMP --> This command reference has no compile command. Hosted documentation names TypeScript, Rust, and Python as output targets. The product repository records compile jobs and says the compiler runner does not execute client logic yet.
4. Evidence. Paid plans add hash-signed evidence receipts, a verifiable hash for each compiled artifact. The receipt file layout is not in this repository. <!-- TEMP -->

Plan names are Free, Pro, and Enterprise. See [Plans](plans.md). Worked files are in [Use cases](use-cases.md).

## The three parts a person sees

1. A description file a person can read. It states a purpose, the inputs and outputs, the rules, the steps, and the edge cases.
2. The command line tool. `validate` checks that file on the machine. `login` and `logout` store or remove a credential on the machine. `mcp configure` writes a client file on the machine. None of these commands contacts a host.
3. This showcase. It documents the command and lists download and SDK placeholders in [LINKS.md](LINKS.md). The command source is not stored here. SDK source is not stored here.

```mermaid
flowchart LR
  person[Person] --> description[Description file]
  description --> cli[brik64 validate]
  cli --> result[Accepted or rejected]
  person --> credential[Credential on this machine]
  person --> mcpFile[MCP client file]
```

## What validate does

`validate` checks that the description is well formed. It does not run the rules. It does not compare an edge case `expected` object with a computed result.

## What this repository does not hold

- Command source.
- SDK source.
- A live binary download. Those URLs are `TEMPORARY`.
- Hosted documentation at <https://docs.brik64.tech>.

When a row in [LINKS.md](LINKS.md) changes from `TEMPORARY` to `REAL`, the URL in that row is the destination to use.
