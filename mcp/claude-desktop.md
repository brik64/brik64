# Claude Desktop

Claude Desktop reads `claude_desktop_config.json`.

- macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`
- Windows: `%APPDATA%\Claude\claude_desktop_config.json`
- Linux: `~/.config/Claude/claude_desktop_config.json`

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

`brik64 mcp configure --out <path>` writes a client file on this machine. It does not contact a host. Merge the `brik64` entry into the client file you already have rather than replacing unrelated entries.
