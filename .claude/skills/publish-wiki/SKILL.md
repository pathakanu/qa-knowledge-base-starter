---
name: publish-wiki
description: "Generate a feature's Azure DevOps wiki page from its README.md and CHANGELOG.md and push it to its fixed path (skipped when unchanged)"
disable-model-invocation: true
---
The user gives a feature folder name or a PBI ID (use the feature whose CHANGELOG has `^## PBI <id>:`). `/resync-pbi` also runs this skill.

The wiki page is generated output: one page per feature, always the same page, never copied back into the repo. Allowed writes: that wiki page (and its parent page if missing), and the `Wiki page` / `Wiki published` rows of the feature README.

Read `.claude/GUARDRAILS.md` first (skip if already read in this chat). Perform the steps IN ORDER.

## Target
- Organisation `config.azureDevOps.organization`, project `config.azureDevOps.project`, the project wiki (find it with the MCP wiki tools: the wiki of type `projectWiki`).
- Path `<config.azureDevOps.wikiRootPath>/<Feature name>` (sample: `/QA Knowledge Base/<Feature name>`), where `<Feature name>` is the README's `# ` title.

## Step 1 — Skip if unchanged
Run `sh knowledge-base/scripts/build-wiki-page.sh <feature> --hash`. Read the README's `| Wiki published |` row. If it ends in `(source <same hash>)`, report "Wiki unchanged since <date>: skipped" and stop.

## Step 2 — Build the page
Run `sh knowledge-base/scripts/build-wiki-page.sh <feature>` and save the output in the session scratchpad (never the repo). Exit code 2 means it found an artifact link or test case content: STOP, report it, and fix the README or CHANGELOG first. Do not add anything to the page by hand.

## Step 3 — Push
With the Azure DevOps MCP wiki tools (for example `wiki_get_page` and `wiki_create_or_update_page`; use the names the server lists):
- Read the page at the target path. If it exists, update it in place (pass its current version or ETag). If not, create it; if the parent `config.azureDevOps.wikiRootPath` page is missing, create it with one line: "Generated feature pages from the QA knowledge base. Do not edit by hand."
- Never create a second page for the feature, rename or move pages, or touch other pages.
- On any failure: STOP. Do not retry in a loop. Report the error. Keep all repo changes already made (the CHANGELOG update stays).

## Step 4 — Record the publish
In the feature README, set `| Wiki page | <page URL> |` and `| Wiki published | <YYYY-MM-DD> (source <hash from Step 1>) |`. Change nothing else. These rows are excluded from the hash, so recording them does not trigger another publish.

## Step 5 — Report
Wiki page URL and whether it was created, updated, skipped or failed. Pull Request reminder if the README changed (commit `docs(kb): publish wiki for <feature>`).
