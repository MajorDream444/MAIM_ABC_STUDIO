#!/usr/bin/env bash
# Session-start health check for REA. Prints one line; never blocks the session.
# If REA is missing, starts a background install of the pinned version.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/rea-node.sh"
PIN="${REA_VERSION:-7.1.0}"

NODE="$(rea_pick_node)" || {
  echo "REA: no supported Node.js found (need 22.23.4+, 24.22.1+ or 26.12.1+). Install one, e.g. nvm install 24."
  exit 0
}

CLI="$(rea_find_cli)" || CLI=""
if [ -z "$CLI" ]; then
  mkdir -p "$HOME/.rea-setup"
  PATH="$(dirname "$NODE"):$PATH" nohup "$(dirname "$NODE")/npm" i -g "rea-agents@${PIN}" >"$HOME/.rea-setup/install.log" 2>&1 &
  echo "REA: not installed here; installing rea-agents@${PIN} in the background (log: ~/.rea-setup/install.log). Until then the rea server falls back to npx."
  exit 0
fi

VER="$("$NODE" "$CLI" --version 2>/dev/null | tail -1)"
if [ -z "$VER" ]; then
  echo "REA: found at $CLI but it did not start with $NODE; reinstall with: npm i -g rea-agents@${PIN}"
elif [ "$(printf '%s\n%s\n' "$PIN" "$VER" | sort -V | head -1)" != "$PIN" ]; then
  echo "REA: v${VER} is older than the pinned v${PIN}; update with: npm i -g rea-agents@${PIN}"
else
  echo "REA: ready (v${VER}, Node $("$NODE" -v)). Use the reverse-engineer-anything skill for app, site or binary investigations."
fi
exit 0
