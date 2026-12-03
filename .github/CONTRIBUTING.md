# Contributing

This repository is the BRIK64 showcase. It holds documentation, install notes, and community files. Product source is not accepted here.

1. Use English in issues, pull requests, and documentation.
2. Register every new link in [LINKS.md](../docs/LINKS.md). Mark a placeholder `TEMPORARY`.
3. Run these commands before you open a pull request:

   ```sh
   node scripts/leak-guard.mjs --probes
   node scripts/leak-guard.mjs .
   node scripts/banned-words.mjs
   node scripts/check-links.mjs
   ```

4. Do not widen the license in a pull request. The text is the BRIK64 Commercial License, a draft pending Comandante legal review.

## What the command does

- `brik64 login` stores a credential on this machine.
- `brik64 logout` removes it.
- `brik64 validate <file>` checks a description file on this machine.
- `brik64 mcp configure` writes an MCP client configuration.
