# Getting started

BRIK64 is Software Logic Evidence Infrastructure. You declare logic in a description file. The command checks that file on your machine.

## What you need

- Linux, macOS, or Windows.
- Node.js 22 or newer when you use a Node.js build of the command.
- A description file. The shape is in the [command reference](cli-reference.md).

Download URLs on the [README](../README.md) are placeholders. <!-- TEMP --> See [LINKS.md](LINKS.md).

Worked blueprints are in [Use cases](use-cases.md). Agent skills are in [`brik64/skills`](https://github.com/brik64/skills).

## Install

On Linux or macOS:

```sh
./install/install.sh
```

On Windows:

```powershell
./install/install.ps1
```

Both scripts download the signed release archive from GitHub Releases, verify its SHA-256 against `SHA256SUMS.txt`, and install a `brik64` launcher. Node.js 20 or newer is required.

npm and Homebrew lines are also placeholders:

```sh
npm install -g example-invalid-brik64
brew install brik64/tap/brik64
```

## First check

Save a description as `description.json`, using a sample from the [command reference](cli-reference.md). Then run:

```sh
brik64 validate description.json
```

`Accepted.` means the file is well formed. The command does not send the file anywhere, and it does not run the rules.

## Credential and MCP file

```sh
brik64 login --token <token>
brik64 mcp configure --out mcp.json
brik64 logout
```

`login` stores a credential on this machine and does not contact a host. `logout` removes it. `mcp configure` writes a client file and does not contact a host.

Client setup for Cursor, Claude Desktop, VS Code, and Grok Bot is in [mcp/README.md](../mcp/README.md).
