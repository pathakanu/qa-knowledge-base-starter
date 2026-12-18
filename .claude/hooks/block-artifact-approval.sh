#!/bin/sh
# PreToolUse hook for mcp__claude-artifacts__db_write (registered in .claude/settings.json).
# Only human reviewers approve a test case artifact, each from the artifact page (approvals/<user id>). Claude may
# write Azure DevOps IDs (ado/ids), but any db write that touches approvals or contains "Approved" is refused here.
input=$(cat)
if printf '%s' "$input" | grep -qE 'approvals|Approved'; then
  echo "Blocked: only reviewers can approve a test case artifact, each on the artifact page. Claude never writes approvals (.claude/rules/test-cases.md)." >&2
  exit 2
fi
exit 0
