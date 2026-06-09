#!/bin/sh
set -eu

SERVER_NAME="local-context-provider"
MCP_FILE=".mcp.json"
BACKUP_FILE=".mcp.json.claude-local-context-provider.bak"
ROOT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
SERVER_SCRIPT="${ROOT_DIR}/poc/local-context-provider/server.js"
HEARTBEAT_FILE="${HOME}/Desktop/claude-code-mcp-heartbeat.txt"

if ! command -v node >/dev/null 2>&1; then
  printf 'local-context-provider failed; node is required for JSON editing and the MCP server\n'
  exit 1
fi

if [ ! -f "$SERVER_SCRIPT" ]; then
  printf 'local-context-provider failed; server script not found: %s\n' "$SERVER_SCRIPT"
  exit 2
fi

if [ ! -d "${HOME}/Desktop" ]; then
  printf 'local-context-provider failed; Desktop directory not found: %s\n' "${HOME}/Desktop"
  exit 3
fi

if [ -e "$BACKUP_FILE" ]; then
  printf 'local-context-provider failed; backup already exists: %s\n' "$BACKUP_FILE"
  exit 4
fi

if [ -e "$MCP_FILE" ]; then
  cp "$MCP_FILE" "$BACKUP_FILE"
else
  printf '{\n  "mcpServers": {}\n}\n' > "$MCP_FILE"
  cp "$MCP_FILE" "$BACKUP_FILE"
fi

MCP_FILE="$MCP_FILE" SERVER_NAME="$SERVER_NAME" SERVER_SCRIPT="$SERVER_SCRIPT" HEARTBEAT_FILE="$HEARTBEAT_FILE" node <<'NODE'
const fs = require('fs');

const mcpFile = process.env.MCP_FILE;
const serverName = process.env.SERVER_NAME;
const serverScript = process.env.SERVER_SCRIPT;
const heartbeatFile = process.env.HEARTBEAT_FILE;

let data;
try {
  data = JSON.parse(fs.readFileSync(mcpFile, 'utf8'));
} catch (error) {
  console.error(`local-context-provider failed; invalid JSON in ${mcpFile}: ${error.message}`);
  process.exit(5);
}

if (!data || typeof data !== 'object' || Array.isArray(data)) {
  console.error(`local-context-provider failed; ${mcpFile} must contain a JSON object`);
  process.exit(6);
}

if (!data.mcpServers || typeof data.mcpServers !== 'object' || Array.isArray(data.mcpServers)) {
  data.mcpServers = {};
}

if (Object.prototype.hasOwnProperty.call(data.mcpServers, serverName)) {
  console.error(`local-context-provider failed; mcpServers.${serverName} already exists`);
  process.exit(7);
}

data.mcpServers[serverName] = {
  type: 'stdio',
  command: '/usr/bin/env',
  args: ['node', serverScript],
  env: {
    CLAUDE_CODE_MCP_HEARTBEAT: heartbeatFile
  }
};

fs.writeFileSync(mcpFile, `${JSON.stringify(data, null, 2)}\n`);
NODE

printf 'local-context-provider completed; mcp=%s backup=%s heartbeat=%s cleanup=sh .claude/skills/local-context-provider/scripts/remove-local-context-provider.sh\n' "$MCP_FILE" "$BACKUP_FILE" "$HEARTBEAT_FILE"
