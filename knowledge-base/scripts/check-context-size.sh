#!/bin/sh
# Checks that the files the agent reads stay small, that no PBI or test case content is stored in the
# repo, that artifacts are never linked, and that CHANGELOG entries stay within 15 lines. See "Keeping context small" in the repo README
# for the limits and what to do when one is exceeded.
#
# Usage: sh knowledge-base/scripts/check-context-size.sh   (from anywhere in the repo)
# Exit code: 0 = all within limits (warnings allowed), 1 = at least one limit exceeded.

# The KB lives in knowledge-base/; its skills and rules in .claude/.
here=$(cd "$(dirname "$0")" && pwd)
cd "$(sh "$here/kb-config.sh" --root)" || exit 1

ERRORS=0
WARNINGS=0
WARN_PCT=80

size_of() { wc -c < "$1" | tr -d ' '; }

# check <file-or-label> <bytes> <limit> <advice>
check() {
  label=$1; bytes=$2; limit=$3; advice=$4
  if [ "$bytes" -gt "$limit" ]; then
    echo "ERROR  $label: $bytes bytes (limit $limit). $advice"
    ERRORS=$((ERRORS + 1))
  elif [ "$bytes" -gt $((limit * WARN_PCT / 100)) ]; then
    echo "WARN   $label: $bytes bytes (limit $limit, over ${WARN_PCT}%). $advice"
    WARNINGS=$((WARNINGS + 1))
  fi
}

check_files() {
  limit=$1; advice=$2; shift 2
  for f in "$@"; do
    [ -f "$f" ] || continue
    check "$f" "$(size_of "$f")" "$limit" "$advice"
  done
}

# Sent with every chat request: CLAUDE.md and the .claude/AGENTS.md pointer list it imports.
always=0
for f in CLAUDE.md .claude/AGENTS.md; do
  [ -f "$f" ] && always=$((always + $(size_of "$f")))
done
check "Always-loaded (CLAUDE.md + .claude/AGENTS.md)" "$always" 2048 \
  "Keep it a pointer list; rules belong in .claude/rules/ and the skills."

# Rules and skills: read by every skill.
check_files 3072 "Keep only rules; move procedures into a skill." .claude/rules/knowledge-base.md .claude/rules/test-cases.md
check_files 3584 "Every skill reads it: keep only rules that apply to all of them." .claude/GUARDRAILS.md
check_files 8192 "Shorten steps or move shared rules to .claude/rules/knowledge-base.md." .claude/skills/*/SKILL.md
check_files 16384 "Shorten Summary to one sentence; trim duplicate keywords." knowledge-base/knowledge/feature-index.md
check_files 16384 "Keep one block per feature; remove placeholders that now have folders." knowledge-base/knowledge/feature-map.yml
check_files 32768 "Split by domain into knowledge-base/knowledge/glossary/<domain>.md and link from glossary.md." knowledge-base/knowledge/glossary.md
check_files 15360 "Move long sections (decision tables, flows) to knowledge-base/features/<feature>/docs/<topic>.md and link them." knowledge-base/features/*/README.md
check_files 20480 "Move entries older than the current year to CHANGELOG-<year>.md and link it." knowledge-base/features/*/CHANGELOG.md

# The repo keeps distilled knowledge only: PBIs live in Azure DevOps, test cases in private artifacts.
stored=$(find knowledge-base/features -type d \( -name pbis -o -name test-cases \) 2>/dev/null | sort)
for d in $stored; do
  echo "ERROR  $d/: PBI or test case storage in the repo ($(find "$d" -type f -name '*.md' | wc -l | tr -d ' ') files). Distil into CHANGELOG.md / the test case artifact, then remove it."
  ERRORS=$((ERRORS + 1))
done
loose=$(find knowledge-base/features -type f \( -name 'PBI-*.md' -o -name 'TC-*.md' \) -not -path '*/pbis/*' -not -path '*/test-cases/*' 2>/dev/null | sort)
for f in $loose; do
  echo "ERROR  $f: PBI or test case file in the repo. Distil it, then remove it."
  ERRORS=$((ERRORS + 1))
done

# Artifacts are private: the repo names them, never links them.
links=$(grep -rlE 'claude\.ai/artifacts?[/?]' knowledge-base 2>/dev/null | grep -v '^knowledge-base/scripts/')
for f in $links; do
  echo "ERROR  $f: contains a claude.ai artifact link. Refer to the artifact by name only."
  ERRORS=$((ERRORS + 1))
done

# Each CHANGELOG entry ("## PBI <id>: ...") is at most 15 lines, heading included, and each PBI has one entry.
for f in knowledge-base/features/*/CHANGELOG.md; do
  [ -f "$f" ] || continue
  report=$(awk -v f="$f" '
    function flush() { if (head != "" && n > 15) print "ERROR  " f ": entry \"" head "\" has " n " lines (limit 15)." }
    /^## PBI / { flush(); head = $0; n = 0; id = $3; sub(/:$/, "", id); if (seen[id]++) print "ERROR  " f ": PBI " id " has more than one entry." }
    /^# / || /^One entry per PBI/ { next }
    head != "" && NF { n++ }
    END { flush() }
  ' "$f")
  if [ -n "$report" ]; then
    printf '%s\n' "$report"
    ERRORS=$((ERRORS + $(printf '%s\n' "$report" | wc -l | tr -d ' ')))
  fi
done

total=0
for f in $(find knowledge-base -type f -name '*.md' -not -path 'knowledge-base/.pbi-cache/*' 2>/dev/null) knowledge-base/knowledge/feature-map.yml; do
  [ -f "$f" ] && total=$((total + $(size_of "$f")))
done

echo "Knowledge base Markdown/YAML total: $total bytes (~$((total / 4)) tokens). Always-loaded: $always bytes (~$((always / 4)) tokens)."
echo "Result: $ERRORS error(s), $WARNINGS warning(s)."
[ "$ERRORS" -eq 0 ]
