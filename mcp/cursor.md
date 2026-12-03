# Cursor

Cursor reads MCP client configuration from `.cursor/mcp.json` in a project, or from `~/.cursor/mcp.json` for the user account.

The endpoint below is a placeholder. <!-- TEMP -->

```json
{
  "mcpServers": {
    "brik64": {
      "url": "https://example.invalid/brik64/mcp-TEMPORARY"
    }
  }
}
```

A local command uses the placeholder package name. <!-- TEMP -->

```json
{
  "mcpServers": {
    "brik64": {
      "command": "npx",
      "args": ["-y", "example-invalid-brik64-mcp-server"]
    }
  }
}
```

`brik64 mcp configure --out .cursor/mcp.json` writes a client file on this machine. It does not contact a host.
