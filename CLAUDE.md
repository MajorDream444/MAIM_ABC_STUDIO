# CLAUDE.md

Instructions for Claude working in MAIM ABC Studio.

## Reverse engineering (REA)

This repo has REA ("Reverse Engineer Anything") wired in for studying how an app, site, JavaScript bundle or binary does something, so MAIM can build its own version.

- **Server:** `.mcp.json` registers `rea` via `scripts/rea-mcp.sh`. The script uses a permanent `rea` install if there is one, otherwise a pinned `npx -y rea-agents@7.1.0`.
- **Health check:** `scripts/rea-check.sh` runs at session start (see `.claude/settings.json`). It prints one status line and installs REA in the background if it's missing.
- **Skill:** `.claude/skills/reverse-engineer-anything/` (REA, MIT licence). Follow it for routing: JavaScript/Electron → `analyze_javascript_application`; a saved browser capture (HAR) → `inspect_web_network_capture`; native programs need Hopper/Ghidra/IDA, which are not installed by default.
- **Manual check:** `rea doctor --json`. **Update:** bump `REA_VERSION` / the pin in both scripts, then `npm i -g rea-agents@<version>`.
- **Rules:** only analyse things we own or are allowed to examine. Rebuild the *pattern*, never copy another product's code, assets or branding. See REA's DISCLAIMER.
