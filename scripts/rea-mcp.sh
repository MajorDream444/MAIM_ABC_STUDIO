#!/usr/bin/env bash
# Starts the REA MCP server for this repo (stdio).
# Picks a Node.js that REA supports, prefers a permanent `rea` install,
# and falls back to a pinned npx copy. stdout is the MCP channel: messages go to stderr.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/rea-node.sh"

PIN="${REA_VERSION:-7.1.0}"

NODE="$(rea_pick_node)" || {
  echo "[rea-mcp] no supported Node.js found (need ^22.23.4, ^24.22.1 or >=26.12.1)" >&2
  exit 1
}

if CLI="$(rea_find_cli)"; then
  exec "$NODE" "$CLI" mcp
fi

NODE_DIR="$(dirname "$NODE")"
export PATH="$NODE_DIR:$PATH"
if [ -x "$NODE_DIR/npx" ]; then NPX="$NODE_DIR/npx"
elif command -v npx >/dev/null 2>&1; then NPX="$(command -v npx)"
else
  echo "[rea-mcp] permanent rea not found and no npx available; install with: npm i -g rea-agents@${PIN}" >&2
  exit 1
fi
echo "[rea-mcp] permanent rea not found; using npx rea-agents@${PIN} with $NODE" >&2
exec "$NPX" -y "rea-agents@${PIN}" mcp
