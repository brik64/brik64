# FAQ

## What is this repository?

Public documentation for the BRIK64 CLI. BRIK64 is Software Logic Evidence Infrastructure. The CLI implementation source is not stored here.

## Which release is this?

[v0.1.2](https://github.com/brik64/brik64/releases/tag/v0.1.2). See the [changelog](CHANGELOG.md).

## How do I install the CLI?

Linux or macOS:

```sh
curl -fsSL https://dl.brik64.tech/install.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/brik64/brik64/main/install/install.ps1 | iex
```

Verify with `brik64 version --json`.

## Where is the engine?

[https://check.brik64.tech](https://check.brik64.tech) is the default hosted engine. There is no local engine.

```sh
export BRIK64_CHECK_KEY=<key>
```

Request a key at [contact@brik64.tech](mailto:contact@brik64.tech). The key is sent as a Bearer token and is never printed. See [Configuration](configuration.md).

## Does a run upload source code?

No. Source code is never uploaded. Only `.pcd` files are sent.

`blueprint` writes a local blueprint, does not call the network, and does not read `BRIK64_CHECK_KEY`. `check` sends one `.pcd` file. `audit` sends every `.pcd` file under the path.

## What does a check result mean?

`check` and `audit` report a technical result against rules R1-R9 (v0.1). This is not a claim of correctness. The client does not evaluate rules and does not generate code.

## What is the audit flow?

```sh
brik64 init
brik64 blueprint . --mermaid
```

Write `.pcd` files in `.brik/pcd/`, then:

```sh
brik64 audit . --json
```

## Which commands exist?

`check`, `init`, `audit`, `blueprint`, `logic`, `mcp`, `telemetry`, `update`, `version`, and `help`. Flags and exit codes are in the [command reference](cli-reference.md).

## Where are the agent skills?

Skills 0.1.2: [`brik64/skills`](https://github.com/brik64/skills#readme).

## Where is the logic library?

[`brik64/brik64-logic`](https://github.com/brik64/brik64-logic#readme). Search and import with `brik64 logic`.

## What license applies?

The BRIK64 Commercial License. BRIK64 Inc. (Delaware). All rights reserved. No use, copy, modify, or distribute without a written commercial agreement. Documentation is viewable only. See [LICENSE](../LICENSE).

## How do I report a security issue?

Email [contact@brik64.tech](mailto:contact@brik64.tech). Do not file a public issue for a vulnerability. See [SECURITY.md](../.github/SECURITY.md).

## Which language are the pages written in?

English.
