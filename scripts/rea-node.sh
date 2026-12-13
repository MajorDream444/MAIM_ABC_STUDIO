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
# REA_NODE, when set and supported, always wins; otherwise the newest supported version is chosen.
# Paths may contain spaces: candidates are kept as "version<TAB>path" lines and never word-split.
rea_pick_node() {
  local c v
  if [ -n "${REA_NODE:-}" ] && [ -x "$REA_NODE" ]; then
    v="$("$REA_NODE" -v 2>/dev/null)" && rea_node_ok "$v" && { printf '%s\n' "$REA_NODE"; return 0; }
  fi
  local candidates=()
  command -v node >/dev/null 2>&1 && candidates+=("$(command -v node)")
  for c in "$HOME"/.nvm/versions/node/*/bin/node /opt/homebrew/bin/node /usr/local/bin/node /opt/node*/bin/node; do
    [ -x "$c" ] && candidates+=("$c")
  done
  local line
  while IFS= read -r line; do
    c="${line#*$'\t'}"
    v="${line%%$'\t'*}"
    if rea_node_ok "$v"; then printf '%s\n' "$c"; return 0; fi
  done < <(for c in "${candidates[@]}"; do v="$("$c" -v 2>/dev/null)" && printf '%s\t%s\n' "${v#v}" "$c"; done | sort -t$'\t' -k1,1 -rV)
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
