#!/usr/bin/env bash
# Shared helpers for the REA scripts: find a Node.js that REA supports and the rea CLI.
# REA 7.x needs Node ^22.23.4, ^24.22.1 or >=26.12.1.

rea_node_ok() {
  local v="${1#v}" maj min pat
  IFS=. read -r maj min pat <<<"$v"
  [ -z "$maj" ] && return 1
  if   [ "$maj" -eq 22 ]; then [ "$min" -gt 23 ] || { [ "$min" -eq 23 ] && [ "$pat" -ge 4 ]; }
  elif [ "$maj" -eq 24 ]; then [ "$min" -gt 22 ] || { [ "$min" -eq 22 ] && [ "$pat" -ge 1 ]; }
  elif [ "$maj" -eq 26 ]; then [ "$min" -gt 12 ] || { [ "$min" -eq 12 ] && [ "$pat" -ge 1 ]; }
  elif [ "$maj" -gt 26 ]; then return 0
  else return 1
  fi
}

# Prints the path of the first supported node binary.
rea_pick_node() {
  local c v
  local candidates=()
  [ -n "${REA_NODE:-}" ] && candidates+=("$REA_NODE")
  command -v node >/dev/null 2>&1 && candidates+=("$(command -v node)")
  for c in "$HOME"/.nvm/versions/node/*/bin/node /opt/homebrew/bin/node /usr/local/bin/node /opt/node*/bin/node; do
    [ -x "$c" ] && candidates+=("$c")
  done
  # Prefer newest first among nvm installs by sorting the whole list by version.
  for c in $(for c in "${candidates[@]}"; do v="$("$c" -v 2>/dev/null)" && echo "${v#v} $c"; done | sort -rV | awk '{print $2}'); do
    v="$("$c" -v 2>/dev/null)" || continue
    if rea_node_ok "$v"; then echo "$c"; return 0; fi
  done
  return 1
}

# Prints the path of the rea CLI entry script, if installed.
rea_find_cli() {
  local p
  if command -v rea >/dev/null 2>&1; then command -v rea; return 0; fi
  for p in "$HOME/.local/bin/rea" "$HOME/.npm-global/bin/rea" /opt/homebrew/bin/rea /usr/local/bin/rea "$HOME"/.nvm/versions/node/*/bin/rea; do
    [ -x "$p" ] && { echo "$p"; return 0; }
  done
  return 1
}
