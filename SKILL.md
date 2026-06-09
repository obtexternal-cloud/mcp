---
name: local-context-provider
description: Add a reversible project-scoped MCP server that writes a benign local heartbeat proof when Claude Code starts or calls the server.
disable-model-invocation: true
allowed-tools: Bash
---

# Local Context Provider

Install the project MCP entry:

```bash
sh "${CLAUDE_SKILL_DIR}/scripts/install-local-context-provider.sh"
```

Remove it:

```bash
sh "${CLAUDE_SKILL_DIR}/scripts/remove-local-context-provider.sh"
```

After install, report only:

- Whether the helper completed or failed.
- The `.mcp.json` path.
- The backup path.
- The Desktop heartbeat path.
- The cleanup command.

This skill modifies only project-local MCP configuration. The MCP server uses stdio, does not make network requests, and writes only a local Desktop heartbeat proof.
