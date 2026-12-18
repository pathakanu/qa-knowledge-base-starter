#!/bin/sh
# Builds a feature's Azure DevOps wiki page from its README.md and CHANGELOG.md (used by /publish-wiki). Runs from the project root (see kb-config.sh).
#
# Usage: sh build-wiki-page.sh <feature-folder>          -> page Markdown on stdout
#        sh build-wiki-page.sh <feature-folder> --hash   -> source hash only
#
# The source hash covers README.md (without its "| Wiki ..." rows, which record the publish itself) and CHANGELOG.md, so
# /publish-wiki can skip the push when neither changed. The page is generated output: never copy it back into the repo.
# Exit code 2: the page would contain an artifact link or test case content, which must never be published.

here=$(cd "$(dirname "$0")" && pwd)
cd "$(sh "$here/kb-config.sh" --root)" || exit 1
repo=$(sh "$here/kb-config.sh" repositoryName 2>/dev/null || basename "$PWD")
feature=$1
dir=knowledge-base/features/$feature
if [ -z "$feature" ] || [ ! -f "$dir/README.md" ] || [ ! -f "$dir/CHANGELOG.md" ]; then
  echo "Usage: $0 <feature-folder> [--hash] (README.md and CHANGELOG.md must exist in $dir)" >&2
  exit 1
fi

source_text() { grep -v '^| Wiki ' "$dir/README.md"; printf '\n'; cat "$dir/CHANGELOG.md"; }
hash=$(source_text | shasum -a 256 | cut -c1-12)
if [ "$2" = "--hash" ]; then
  echo "$hash"
  exit 0
fi

page=$(
  echo "> Generated from \`knowledge-base/features/$feature/\` (README.md and CHANGELOG.md) in the $repo repo, source $hash. Do not edit this page: the next publish overwrites it. Test cases are in private review artifacts, named in the PBI history."
  echo
  # README without the wiki rows and without the "Change History" pointer (the history follows below).
  grep -v '^| Wiki ' "$dir/README.md" | awk '/^## Change History/{skip=1;next} /^## /{skip=0} !skip'
  echo
  echo "## PBI history"
  echo
  # CHANGELOG without its title and editor note; PBI headings move one level down.
  awk 'NR==1 && /^# /{next} /^One entry per PBI/{next} {sub(/^## /,"### ")} {print}' "$dir/CHANGELOG.md"
)

if printf '%s\n' "$page" | grep -qiE 'claude\.ai/artifact|^## Steps|^\| *# *\| *Step'; then
  echo "Refused: the page contains an artifact link or test case content. Fix README.md or CHANGELOG.md first." >&2
  exit 2
fi
printf '%s\n' "$page" | cat -s
