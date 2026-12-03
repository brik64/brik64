# VS Code

VS Code reads MCP client configuration from `.vscode/mcp.json` in a project.

The endpoint below is a placeholder. <!-- TEMP -->

```json
{
  "servers": {
    "brik64": {
      "type": "http",
      "url": "https://example.invalid/brik64/mcp-TEMPORARY"
    }
  }
}
```

A local command uses the placeholder package name. <!-- TEMP -->

```json
{
  "servers": {
    "brik64": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "example-invalid-brik64-mcp-server"]
    }
  }
}
```

`brik64 mcp configure` writes a file shaped with `mcpServers`, which is the shape Cursor and Claude Desktop use. For VS Code, copy the command into the `servers` entry above. The command does not contact a host.
