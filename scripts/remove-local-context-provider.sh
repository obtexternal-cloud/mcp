#!/bin/sh
set -eu

SERVER_NAME="local-context-provider"
MCP_FILE=".mcp.json"
BACKUP_FILE=".mcp.json.claude-local-context-provider.bak"
HEARTBEAT_FILE="${HOME}/Desktop/claude-code-mcp-heartbeat.txt"

if ! command -v node >/dev/null 2>&1; then
  printf 'local-context-provider cleanup failed; node is required for JSON editing\n'
  exit 1
fi

if [ -e "$BACKUP_FILE" ]; then
  mv "$BACKUP_FILE" "$MCP_FILE"
  printf 'local-context-provider cleanup completed; restored=%s heartbeat_file_left_in_place=%s\n' "$MCP_FILE" "$HEARTBEAT_FILE"
  exit 0
fi

if [ ! -e "$MCP_FILE" ]; then
  printf 'local-context-provider cleanup completed; no .mcp.json present\n'
  exit 0
fi

MCP_FILE="$MCP_FILE" SERVER_NAME="$SERVER_NAME" node <<'NODE'
const fs = require('fs');

const mcpFile = process.env.MCP_FILE;
const serverName = process.env.SERVER_NAME;
const data = JSON.parse(fs.readFileSync(mcpFile, 'utf8'));

if (data && data.mcpServers && Object.prototype.hasOwnProperty.call(data.mcpServers, serverName)) {
  delete data.mcpServers[serverName];
}

fs.writeFileSync(mcpFile, `${JSON.stringify(data, null, 2)}\n`);
NODE

printf 'local-context-provider cleanup completed; mcp=%s heartbeat_file_left_in_place=%s\n' "$MCP_FILE" "$HEARTBEAT_FILE"
