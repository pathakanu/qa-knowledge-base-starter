#!/bin/sh
# Starts the Azure DevOps MCP server the knowledge base skills use (.mcp.json), for this repo.
#
# Organisation: AZURE_DEVOPS_ORG if set, else azureDevOps.organization in the project qa-kb.config.json.
#
# Token: PERSONAL_ACCESS_TOKEN if set (base64 of ":<pat>", as the server expects), else AZURE_DEVOPS_PAT from the
# environment or from .env in the project root. Only that one line of .env is read.
# PAT scopes the skills need: Work Items (Read & write), Test Management (Read & write), Wiki (Read & write).

here=$(cd "$(dirname "$0")" && pwd)
cd "$(sh "$here/kb-config.sh" --root)" || exit 1

org=${AZURE_DEVOPS_ORG:-$(sh "$here/kb-config.sh" azureDevOps.organization)} || exit 1

if [ -z "$PERSONAL_ACCESS_TOKEN" ]; then
  pat=$AZURE_DEVOPS_PAT
  if [ -z "$pat" ] && [ -f .env ]; then
    pat=$(sed -n 's/^[[:space:]]*\(export[[:space:]][[:space:]]*\)\{0,1\}AZURE_DEVOPS_PAT[[:space:]]*=[[:space:]]*//p' .env |
      tail -n 1 | tr -d "\r\"'")
  fi
  if [ -z "$pat" ]; then
    echo "AZURE_DEVOPS_PAT is not set: add it to .env in the project root, or export it in your shell." >&2
    exit 1
  fi
  PERSONAL_ACCESS_TOKEN=$(printf ':%s' "$pat" | base64 | tr -d '\n')
  export PERSONAL_ACCESS_TOKEN
fi

exec npx -y @azure-devops/mcp@2.11.0 "$org" --authentication pat \
  -d work work-items repositories pipelines test-plans wiki
