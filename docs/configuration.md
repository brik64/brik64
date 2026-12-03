# Configuration

The command keeps its state on the machine where you run it. It does not contact a host during `validate`, `login`, `logout`, or `mcp configure`.

## BRIK64_HOME

The credential directory is `~/.brik64` unless `BRIK64_HOME` names another directory.

## Credential file

`login` writes `credentials.json` in that directory. The directory and the file are restricted to the current user. `login` does not print the token.

Pass the token with `--token`, or pipe one line on standard input. A blank token is rejected.

`logout` removes `credentials.json`. If no credential was stored, the command says so and still exits 0.

## MCP client file

`brik64 mcp configure` writes `mcp.json` in the working directory unless `--out` names another path. If that file already exists, the command stops until you pass `--force`.

The server package name and any remote endpoint are placeholders. <!-- TEMP -->

- Endpoint: <https://example.invalid/brik64/mcp-TEMPORARY>
- Server package: <https://example.invalid/brik64/mcp-server-TEMPORARY>

How each client reads a configuration file is in [mcp/README.md](../mcp/README.md).

## Description file

`validate` reads a path you pass on the command line. It does not send that file anywhere. The fields it accepts are in the [command reference](cli-reference.md).
