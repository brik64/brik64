# Getting started

BRIK64 CLI v0.1.2 sends `.pcd` files to the hosted engine at [https://check.brik64.tech](https://check.brik64.tech). There is no local engine.

## Install

Linux or macOS:

```sh
curl -fsSL https://dl.brik64.tech/install.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/brik64/brik64/main/install/install.ps1 | iex
```

## Verify

```sh
brik64 version --json
```

## Key

```sh
export BRIK64_CHECK_KEY=<key>
```

Request a key at [contact@brik64.tech](mailto:contact@brik64.tech). The key is sent as a Bearer token and is never printed.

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

`init` and `blueprint` do not call the network. `audit` and `check` use the hosted engine. Results are checked against rules R1-R9 (v0.1). This is not a claim of correctness.

## Next

- [Command reference](cli-reference.md)
- [Configuration](configuration.md)
- [Agent skills 0.1.2](https://github.com/brik64/skills#readme)
- [Use cases](use-cases.md)
- [Changelog](CHANGELOG.md)
