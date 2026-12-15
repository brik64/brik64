# Command reference

This reference covers the [current public CLI](https://github.com/brik64/brik64/releases/latest).

```text
brik64 <command> [args] [flags]
```

| Command | What it does |
| --- | --- |
| `check <file.pcd>` | Check a PCD file on the hosted engine |
| `validate --suite <suite.json>` | Compare declared cases with expected results and export a Logic Blueprint |
| `extract <root> [--cases FILE] [--out DIR] [--validate]` | Generate PCDs from reviewed source profiles |
| `login [--no-browser]` | Connect Workspace through browser approval |
| `account status` | Check the current Workspace session |
| `logout` | Remove the local session and request revocation |
| `init` | Create the local `.brik` project layout |
| `audit [path]` | Check every `.pcd` file on the hosted engine |
| `blueprint [path]` | Write a local blueprint of the repository |
| `logic <subcommand>` | Browse, search, import, and verify brik64-logic records |
| `mcp` | Start the read-only stdio MCP server |
| `telemetry <subcommand>` | Show or change anonymous telemetry |
| `update` | Check for a newer CLI release (`self-update` is an alias) |
| `version` | Show the CLI version and hosted engine |
| `help [command]` | Show help for a command |

The hosted engine is [https://check.brik64.tech](https://check.brik64.tech). There is no local engine. Source code is never uploaded. Only `.pcd` files are sent.

`check` and `audit` are checked against rules R1-R9 (v0.1). This is not a claim of correctness. The client does not evaluate rules and does not generate code.

Run `brik64 help <command>` or `brik64 <command> --help` for the same text the binary prints.

## Extract decisions from source

From the checkout of one of these research projects run the following command. Choose a new output directory.

```sh
brik64 extract . --out review
```

| Project | Source | Decision |
| --- | --- | --- |
| [Silent Errors](https://github.com/brik64/silent-errors-ai-science#readme) | Python | Primary period acceptance, including strict and harmonic cases |
| [Meter Map](https://github.com/brik64/meter-map#readme) | JavaScript | Fare in integer cents or 0 for an unknown route |
| [Turbine No. 4](https://github.com/brik64/turbine-no-4#readme) | C | Energy in micro-watt-hours, -1 for missing, -2 for invalid |
| [Earth, Unmuted](https://github.com/brik64/earth-unmuted#readme) | Rust | Elapsed nanoseconds at a selected sample, -1 for incompatible records |

The command selects a reviewed source profile by path and verifies the relevant source revision. It reads source without executing it. Each preset supplies inputs and expectations. A PCD is generated for each supported case. The directory includes the PCDs, a JSON report, Mermaid and a PDF. Use `--cases FILE` for explicit cases in an admitted profile. Review skipped inputs and unobserved files before interpreting the result.

Add `--validate` to send each generated PCD and expectation to hosted validation. An intentional mismatch can produce a REJECT. Exit codes are `0` for complete extraction or all PASS, `1` for a conclusive rejection, `2` for invalid usage or unsupported source and `3` for skipped or inconclusive checks. A local extraction alone records no hosted verdict.

These profiles are specific to the documented source contracts and input ranges. They do not translate arbitrary projects or establish correctness outside those cases.

## Global flags

- `--json`. Machine-readable JSON output. Disables the banner and color.
- `--quiet`, `-q`. Suppress the banner and non-essential notices.
- `--no-banner`. Suppress the TTY ASCII banner.
- `--no-color`. Disable ANSI color output. Also honors `NO_COLOR`.
- `--no-update-check`. Disable passive or active update checks.
- `--version`, `-v`. Show the CLI version and exit 0.
- `--help`, `-h`. Show help and exit 0.

```sh
brik64 init
brik64 blueprint . --mermaid
brik64 audit . --json
brik64 check order_gate.pcd --json
brik64 version
brik64 help check
```

`export BRIK64_CHECK_KEY=...` is optional on official v0.1.8 builds. See [Configuration](configuration.md).

## check

```text
check <file.pcd> [--json] [--map <dir>] [--no-map] [--quiet] [--endpoint <url>]
```

Checks a PCD file on the hosted engine. The default origin is `https://check.brik64.tech`.

Official v0.1.8 builds embed key id `public-v018` for that origin, so `check` works with no setup. `BRIK64_CHECK_KEY`, or `key_env` / `invite_key` in `.brik/check-client.json`, always takes priority. The key is sent as a Bearer token and is never printed. The built-in key is sent only to `https://check.brik64.tech`. Other non-loopback origins need `BRIK64_CHECK_KEY`.

Override the origin with `--endpoint <url>` or `BRIK64_CHECK_ORIGIN`. An origin in `.brik/check-client.json` is used when those are unset.

Loopback origins (`127.0.0.1`, `localhost`, `::1`) are for the local contract stub and may run without a key.

A missing key on a non-loopback origin exits 2 with `CHK_KEY_REQUIRED` and does not send the file: `BRIK64_CHECK_KEY is not set.` Then: `Export BRIK64_CHECK_KEY=<your key> (request one at brik64.tech/contact?intent=access or contact@brik64.tech; details at brik64.tech/cli) or set key_env/invite_key in .brik/check-client.json. Official v0.1.8 builds include a built-in key for https://check.brik64.tech. This build has none.`

HTTP 401 and 403 exit 2 with `CHK_KEY_INVALID`. When the built-in key is rejected: "The built-in key was rejected. It has probably been revoked." Run `brik64 update` or see [https://brik64.tech/cli](https://brik64.tech/cli), or export `BRIK64_CHECK_KEY`.

Exit codes: 0 PASS, 1 REJECT, 2 usage/key/input, 3 INCONCLUSIVE, 4 internal, 5 transport.

```sh
brik64 check order_gate.pcd --json
```

## init

```text
init [--profile startup|enterprise] [--structure modular|flat] [--force] [--json]
```

Creates a local project layout for the hosted engine. Does not call the network and does not read a check key.

Writes `.brik/config.json`, `.brik/pcd/README.md`, and `.brik/.gitignore`. Leaves an existing `.brik/check-client.json` in place.

Refuses to replace an existing `.brik/config.json` unless `--force` is set (exit 1).

The default profile is `startup`. The default structure is `modular`.

```sh
brik64 init
brik64 init --profile enterprise --structure flat --force
brik64 blueprint . --mermaid
brik64 audit . --json
```

## audit

```text
audit [path] [--out .brik/audit] [--json] [--endpoint <url>] [--no-map] [--fail-on reject|inconclusive]
```

Checks every `.pcd` file through the hosted engine. The default origin is `https://check.brik64.tech`.

Official v0.1.8 builds embed key id `public-v018` for that origin, so `audit` works with no setup. `BRIK64_CHECK_KEY`, or `key_env` / `invite_key` in `.brik/check-client.json`, always takes priority. The key is sent as a Bearer token and is never printed. The built-in key is sent only to `https://check.brik64.tech`. Other non-loopback origins need `BRIK64_CHECK_KEY`.

Override the origin with `--endpoint` or `BRIK64_CHECK_ORIGIN`. An origin in `.brik/check-client.json` is used when those are unset.

A missing key on a non-loopback origin exits 2 with `CHK_KEY_REQUIRED` and does not walk the tree: `BRIK64_CHECK_KEY is not set.` Then: `Export BRIK64_CHECK_KEY=<your key> (request one at brik64.tech/contact?intent=access or contact@brik64.tech; details at brik64.tech/cli) or set key_env/invite_key in .brik/check-client.json. Official v0.1.8 builds include a built-in key for https://check.brik64.tech. This build has none.`

HTTP 401 and 403 exit 2 with `CHK_KEY_INVALID`. When the built-in key is rejected: "The built-in key was rejected. It has probably been revoked." Run `brik64 update` or see [https://brik64.tech/cli](https://brik64.tech/cli), or export `BRIK64_CHECK_KEY`.

Writes `<out>/blueprint/`, `<out>/audit-report.json`, and `<out>/BRIK64_AUDIT_REPORT.md`. The default `--out` directory is `.brik/audit`.

Exit codes: 0 PASS (or nothing to check), 1 REJECT, 2 usage/key/input, 3 INCONCLUSIVE, 5 transport.

`--fail-on reject` exits 0 when the only verdicts are INCONCLUSIVE. `--fail-on inconclusive` keeps exit 3 for those verdicts. The default failure policy exits 1 on REJECT and 3 on INCONCLUSIVE.

```sh
brik64 init
brik64 blueprint . --mermaid
brik64 audit . --json
```

## blueprint

```text
blueprint [path] [--out brik64-blueprint] [--mermaid] [--json]
```

Walks a repository on disk and writes a local blueprint. Does not call the network, does not read a check key, and does not upload source.

The default path is `.`. The default output directory is `brik64-blueprint`.

Writes `BRIK64_BLUEPRINT_PLAN.md`, `blueprint-report.json`, `operation-coverage.json`, and `pcd-inventory.csv`. `--mermaid` also writes `architecture-map.mmd`.

In CLI v0.1.6, the output directory also includes the technical Markdown (`BLUEPRINT-TECHNICAL.md`), structured JSON (`blueprint-technical.json`), and a printable PDF draft (`BRIK64-LOGIC-BLUEPRINT.pdf`). `SHA256SUMS`, `SHA256SUMS.ed25519`, and `signer-public.pem` let you verify package integrity. The per-package signature does not establish an auditor's identity or verify the source logic.

For hosted verdicts, use `brik64 validate --suite brik64/suite.json --lang en --out brik64-validation` with prepared PCD cases and independent expected results. Keep that output separate from the local inventory.

`mode` is `pcd_ready` when at least one `.pcd` file is found. Otherwise `mode` is `inspection_draft`.

```sh
brik64 blueprint . --mermaid
brik64 blueprint . --out brik64-blueprint --json
```

## logic

```text
brik64 logic <subcommand> [args] [flags]
```

Records come from [brik64-logic](https://github.com/brik64/brik64-logic#readme). The pinned ref defaults to `bc57c0e`.

| Subcommand | What it does |
| --- | --- |
| `list [node-id]` | Browse taxonomy domains, areas, or subareas with counts |
| `show <logic-id>` | Show metadata, inputs, outputs, and the validation record |
| `search <query>` | Search by id, title, description, and tags |
| `import <logic-id>` | Download and SHA-256 verify a `.pcd` file to disk |
| `pull <logic-id>` | Alias of `import` (same behavior and flags) |
| `cache status`, `cache path`, `cache clear` | Inspect or clear the local logic library cache |
| `verify <file.pcd>` or `verify <logic-id>` | Verify a local or cached `.pcd` against the logic library SHA-256 |
| `update` | Refresh cached logic-library metadata for the pinned ref |

Common flags:

- `--ref <tag|sha>`. Pinned brik64-logic ref. Default: `bc57c0e`.
- `--offline`. Use the local cache only. Fail if it is missing.
- `--source <dir>`. Read from a local brik64-logic directory. No network.
- `--json`. Emit machine-readable JSON on stdout.
- `--help`, `-h`. Show help and exit 0.

Search flags:

- `--area <node-id>`. Filter by taxonomy node prefix.
- `--domain <domain>`. Filter by top-level domain.
- `--status <status>`. Filter by `VALIDATED`, `DRAFT`, or `PLANNED`.
- `--limit <n>`. Maximum number of results.

Import and pull flags:

- `--dest <dir>`. Destination directory for the verified `.pcd` file. Default: `.`.
- `--check`. Run the hosted check on the imported `.pcd` file.
- `--dry-run`. Verify and show the destination without writing files.
- `--force`, `--yes`. Overwrite an existing differing destination file.

Cache, verify, and update flags:

- `--all`. Apply `cache path` or `cache clear` across all cached refs.
- `--dry-run`. Show `cache clear` or `update` without modifying the cache.
- `--id <logic-id>`. Explicit logic-id when verifying a local `.pcd` file.

Exit codes: 0 success, 1 not found / planned / digest mismatch, 2 usage error, 3 offline / auth / fetch error, 4 internal.

```sh
brik64 logic list
brik64 logic search mass --area science/laboratory --json
brik64 logic pull science/laboratory/tare_net --dest ./logics
brik64 logic verify ./logics/tare_net.pcd --id science/laboratory/tare_net
brik64 logic cache status
brik64 logic cache clear --dry-run
brik64 logic update --dry-run
```

## mcp

```text
brik64 mcp [--ref <tag|sha>] [--offline] [--source <dir>]
brik64-logic-mcp [--ref <tag|sha>] [--offline] [--source <dir>]
```

Starts a read-only JSON-RPC 2.0 MCP server over newline-delimited stdio.

Tools: `search_logics`, `list_area`, `get_logic`, `import_logic` (never writes to disk).

- `--ref <tag|sha>`. Pinned brik64-logic ref. Default: `bc57c0e`. Environment: `BRIK64_LOGIC_REF`.
- `--offline`. Serve strictly from the local cache. Fail if it is missing.
- `--source <dir>`. Read from a local brik64-logic directory. Environment: `BRIK64_LOGIC_SOURCE`.
- `--help`, `-h`. Show this help and exit 0.

```sh
brik64 mcp --offline
brik64 mcp --source ./brik64-logic
```

Client notes for Cursor, Claude Desktop, VS Code, and Grok Bot are in [mcp/README.md](../mcp/README.md).

## telemetry

```text
brik64 telemetry <subcommand> [flags]
```

Telemetry is off by default. Run `brik64 telemetry on` to opt in and `brik64 telemetry off` to disable it.

| Subcommand | What it does |
| --- | --- |
| `status` | Show whether anonymous telemetry is enabled, the notice state, and why |
| `off` | Disable telemetry and persist the choice locally |
| `on` | Enable anonymous telemetry |
| `explain` | Explain what is collected, what is never collected, and the opt-out controls |

Flags: `--json`, `--help`, `-h`.

Environment overrides. Any one disables telemetry immediately:

- `DO_NOT_TRACK=1`
- `BRIK64_TELEMETRY=0`

Optional remote endpoint, unset by default. It stays a stub with no outbound traffic until set:

```sh
BRIK64_TELEMETRY_ENDPOINT=<https-url>
```

Exit codes: 0 success, 2 usage error, 4 internal error.

```sh
brik64 telemetry status
brik64 telemetry status --json
brik64 telemetry off
brik64 telemetry explain
```

## update

```text
brik64 update [--check] [--dry-run] [--no-update-check] [--json]
brik64 self-update [--check] [--dry-run] [--no-update-check] [--json]
```

Checks for newer `@brik64/cli` releases and verifies SHA-256 integrity before applying. `self-update` is an alias of `update`.

- `--check`. Check release metadata only. Do not modify the installation.
- `--dry-run`. Verify release metadata and SHA-256 integrity without writing files.
- `--no-update-check`. Skip the remote version check and exit 0.
- `--json`. Emit machine-readable JSON on stdout.
- `--help`, `-h`. Show this help and exit 0.

Disable switches: `--no-update-check`, `BRIK64_NO_UPDATE=1`, or `update_check: false` in `.brik/config.json`.

Exit codes: 0 up to date / checked / dry-run ok, 1 integrity failure, 2 usage error, 3 network/auth error, 4 internal.

```sh
brik64 update --check
brik64 self-update --dry-run --json
BRIK64_NO_UPDATE=1 brik64 update --json
```

## version

```text
brik64 version [--json]
brik64 --version
```

Prints the installed `@brik64/cli` version, the resolved hosted engine origin, and the key status: `set`, `missing`, or the built-in v0.1.8 label.

```text
brik64 0.1.8 (engine: hosted https://check.brik64.tech) key: set
brik64 0.1.8 (engine: hosted https://check.brik64.tech) key: missing
```

Use `brik64 version --json` to check the built-in key identifier.

`brik64 version --json` adds `engine.key_configured` and `engine.key_source` (`env`, `config`, `none`, or `builtin`). When the built-in key is active, `engine.builtin_key` is `public-v018`.

Stop and ask for a key only when `engine.key_source` is `none`.

Omits decorative output when stdout is not a TTY.

```sh
brik64 version
brik64 --version
brik64 version --json
```

## help

```text
help [command]
```

Shows help for a command. `brik64 help <command>` and `brik64 <command> --help` print the same text.
