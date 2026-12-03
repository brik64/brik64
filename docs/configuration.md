# Configuration

The hosted engine is [https://check.brik64.tech](https://check.brik64.tech). There is no local engine. Command flags are in the [command reference](cli-reference.md).

## Check key

Official v0.1.3 builds embed key id `public-v013`. `check` and `audit` work on `https://check.brik64.tech` with no setup. That key is sent only to that origin and is never printed.

`BRIK64_CHECK_KEY`, or `key_env` / `invite_key` in `.brik/check-client.json`, always takes priority.

```sh
export BRIK64_CHECK_KEY=<key>
```

Request your own key at [brik64.tech/contact?intent=access](https://brik64.tech/contact?intent=access) or [contact@brik64.tech](mailto:contact@brik64.tech). Page: [https://brik64.tech/contact](https://brik64.tech/contact).

`brik64 --version` prints `brik64 0.1.3 (engine: hosted https://check.brik64.tech) key: set`, or `key: missing`, or `key:` plus the built-in v0.1.3 label. That label is the middle word of key id `public-v013`, then `(v0.1.3)`. `brik64 version --json` reports `engine.key_configured` and `engine.key_source` (`env`, `config`, `none`, or that same word). When the built-in key is active, `engine.builtin_key` is `public-v013`.

Stop and ask for a key only when `engine.key_source` is `none` (a source build without that built-in key, or a custom origin).

A missing key on a non-loopback origin exits 2 with `CHK_KEY_REQUIRED` and does not walk the tree.

`BRIK64_CHECK_KEY is not set.`

`Export BRIK64_CHECK_KEY=<your key> (request one at brik64.tech/contact?intent=access or contact@brik64.tech; details at brik64.tech/cli) or set key_env/invite_key in .brik/check-client.json. Official v0.1.3 builds include a built-in key for https://check.brik64.tech. This build has none.`

HTTP 401 and 403 exit 2 with `CHK_KEY_INVALID`. When the built-in key is rejected, the CLI prints: "The built-in v0.1.3 built-in key was rejected. It has probably been revoked." Run `brik64 update` or see [https://brik64.tech/cli](https://brik64.tech/cli), or export `BRIK64_CHECK_KEY`.

Loopback origins (`127.0.0.1`, `localhost`, `::1`) are for the local contract stub and may run without a key.

## Engine origin

The default origin is `https://check.brik64.tech`.

Override it with `--endpoint <url>` or `BRIK64_CHECK_ORIGIN`. When those are unset, the CLI uses the origin in `.brik/check-client.json`.

## Project layout

`brik64 init` does not call the network. It writes:

- `.brik/config.json`
- `.brik/pcd/README.md`
- `.brik/.gitignore`

It leaves an existing `.brik/check-client.json` in place. It refuses to replace an existing `.brik/config.json` unless `--force` is set (exit 1).

The default profile is `startup`. The default structure is `modular`. Profiles are `startup` and `enterprise`. Structures are `modular` and `flat`.

```sh
brik64 init --profile enterprise --structure flat --force
```

## Update checks

`brik64 update` checks for a newer `@brik64/cli` release and verifies SHA-256 integrity before applying. `self-update` is an alias.

Disable checks with any one of:

- `--no-update-check`
- `BRIK64_NO_UPDATE=1`
- `update_check: false` in `.brik/config.json`

## Telemetry

The default policy is opt-out, with a first-run notice on a TTY. Transport is a stub in v0.1, and no endpoint is configured. In CI or non-TTY runs, nothing is sent unless that notice was already shown on a TTY.

```sh
brik64 telemetry status
brik64 telemetry off
```

Any one of these disables telemetry immediately:

- `DO_NOT_TRACK=1`
- `BRIK64_TELEMETRY=0`

`BRIK64_TELEMETRY_ENDPOINT` is optional and unset by default. With it unset, telemetry stays on the stub and sends no outbound traffic.

## Logic library

`brik64 logic` and `brik64 mcp` read [brik64-logic](https://github.com/brik64/brik64-logic#readme).

- `--ref <tag|sha>` pins the ref. The default is `bc57c0e`. `BRIK64_LOGIC_REF` sets the same pin for `mcp`.
- `--source <dir>`, or `BRIK64_LOGIC_SOURCE` for `mcp`, reads a local brik64-logic directory and does not use the network.
- `--offline` uses the local cache only and fails if it is missing.
