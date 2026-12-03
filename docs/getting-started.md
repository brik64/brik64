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

Official v0.1.3 builds embed key id `public-v013`. `check` and `audit` work on [https://check.brik64.tech](https://check.brik64.tech) with no setup. That key is sent only to that origin and is never printed.

`BRIK64_CHECK_KEY`, or `key_env` / `invite_key` in `.brik/check-client.json`, always takes priority. Request your own key at [brik64.tech/contact?intent=access](https://brik64.tech/contact?intent=access) or [contact@brik64.tech](mailto:contact@brik64.tech). Page: [https://brik64.tech/contact](https://brik64.tech/contact).

```sh
brik64 version --json
```

`brik64 --version` prints `key: set`, `key: missing`, or `key:` plus the built-in v0.1.3 label (the middle word of `public-v013`, then `(v0.1.3)`). JSON reports `engine.key_configured` and `engine.key_source` (`env`, `config`, `none`, or that same word). When the built-in key is active, `engine.builtin_key` is `public-v013`.

Stop and ask for a key only when `engine.key_source` is `none`. A rejected built-in key exits 2 with `CHK_KEY_INVALID` and tells you to run `brik64 update` or see [https://brik64.tech/cli](https://brik64.tech/cli). Exact text: [Configuration](configuration.md).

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

`init` and `blueprint` do not call the network and do not read a check key. `audit` and `check` use the hosted engine. Results are checked against rules R1-R9 (v0.1). This is not a claim of correctness.

## Next

- [Command reference](cli-reference.md)
- [Configuration](configuration.md)
- [Agent skills 0.1.2](https://github.com/brik64/skills#readme)
- [Use cases](use-cases.md)
- [Changelog](CHANGELOG.md)
