---
name: setup-kb
description: "Set up or check this QA knowledge base: fill in qa-kb.config.json, check .env and .gitignore, and confirm the Azure DevOps organisation, project and test plan exist"
disable-model-invocation: true
---
Set up (or re-check) the QA knowledge base in this repo. Safe to run again: it never overwrites a file that exists and changes nothing in Azure DevOps. Perform the steps IN ORDER.

## Step 1 — Repository
- Run `git rev-parse --show-toplevel`; work from that root. Not a git repo: STOP and tell the user to run `git init` (or clone the team's copy of this starter).
- Run `git status -sb`. With uncommitted changes outside `qa-kb.config.json`: STOP and ask the user to commit or stash them first (do not do it yourself). On the main branch of a repo that already has commits: ask for a `kb/setup` branch.

## Step 2 — Config
- Read `qa-kb.config.json`. Missing: STOP and say to restore it from the README sample.
- List every value still equal to the sample: `Contoso Logistics shipment tracking app`, `Contoso.ShipmentApp.QA`, `contoso`, `Shipment App`, `Shipment App - Features`, the all-zero folder ID.
- Ask (ask-user tool, one question per sample value, the sample shown as an example) for the team's value:
  - `product`: what the knowledge base describes.
  - `repositoryName`: this repo's name in Azure DevOps.
  - `mainBranch`: the protected branch (usually `main`).
  - `azureDevOps.organization`: the part after `https://dev.azure.com/`.
  - `azureDevOps.project`, `azureDevOps.testPlan`: as named in Azure DevOps.
  - `azureDevOps.wikiRootPath`: parent wiki page for feature pages (default `/QA Knowledge Base`).
  - `artifacts.folderId`: the claude.ai folder reviewers use (the user can leave it as is until the folder exists; say test case artifacts must then be filed by hand).
  - `artifacts.defaultRequiredApprovals`: approvals each artifact needs (default 1).
- Write the answers into `qa-kb.config.json`, keeping its key order and `$schema`. Check the file still parses (`node -e 'JSON.parse(require("fs").readFileSync("qa-kb.config.json","utf8"))'`).

## Step 3 — Secrets and ignores
- Never open, print or copy `.env`. Check `git check-ignore -q .env` and `git check-ignore -q knowledge-base/.pbi-cache/x`; add the missing lines to `.gitignore`.
- Say whether `.env` exists (`test -f .env`), without reading it. Missing: tell the user to `cp .env.example .env` and set `AZURE_DEVOPS_PAT` (scopes: Work Items, Test Management, Wiki: Read & write).

## Step 4 — Azure DevOps connection (read only)
- If the Azure DevOps MCP tools are not available in this session: tell the user to set the token (Step 3), restart Claude Code in this folder, approve the `azure-devops` server when asked (or enable it in `/mcp`), and run `/setup-kb` again. Then go to Step 5.
- If available: confirm the project exists, the test plan named in the config exists (`testplan`, list plans), and the project wiki exists (`wiki`, list wikis). Report mismatches. Create nothing.

## Step 5 — Knowledge base files
- Check these exist (create only a missing one, from the same file in the starter repo): `knowledge-base/knowledge/feature-index.md`, `feature-map.yml`, `glossary.md`, `ado-test-plan-structure.md`, `knowledge-base/features/`.
- Tell the user to compare `knowledge-base/knowledge/ado-test-plan-structure.md` with their real test plan and edit it to match before the first upload.
- Run `sh knowledge-base/scripts/check-context-size.sh`.

## Step 6 — Report
- Config values set, values still sample, `.env` and `.gitignore` status, Azure DevOps check result, size check result.
- Next step: `/add-pbi <id>` (or `/summarise <id>` to look first).
- Pull Request reminder: commit `docs(kb): set up the QA knowledge base` with `qa-kb.config.json` and any files created.
