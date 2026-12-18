#!/bin/sh
# Prints the project root, or one value from the project's QA knowledge base config (qa-kb.config.json).
#
# Usage: sh kb-config.sh --root          -> project root
#        sh kb-config.sh <dotted.key>    -> value, e.g. azureDevOps.organization (exit 1 if the config or key is missing)
#
# Project root: CLAUDE_PROJECT_DIR (set by Claude Code for hooks, MCP servers and skills), else the git top level of
# the current folder, else the current folder. Reading JSON needs Node, which the Azure DevOps MCP server needs anyway.

root=${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}
if [ "$1" = "--root" ]; then
  echo "$root"
  exit 0
fi
config=$root/qa-kb.config.json
if [ ! -f "$config" ]; then
  echo "No QA knowledge base config at $config: copy it from the README sample, or run /setup-kb." >&2
  exit 1
fi
node -e '
  const [file, key] = process.argv.slice(1);
  let v = JSON.parse(require("fs").readFileSync(file, "utf8"));
  for (const k of key.split(".")) v = v == null ? undefined : v[k];
  if (v === undefined || v === null || v === "") { console.error("Missing " + key + " in " + file); process.exit(1); }
  console.log(typeof v === "object" ? JSON.stringify(v) : String(v));
' "$config" "$1"
