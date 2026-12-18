---
name: summarise
description: "Summarise a PBI or Epic from Azure DevOps, then optionally run another skill (add-pbi, generate-test-cases, process-pbi, ask-feature)"
disable-model-invocation: true
---
The user gives an Azure DevOps **PBI** or **Epic** ID (for example `1234` or `Epic 123`), or pastes PBI/Epic text. They can name a **follow-up action**: `add-pbi`, `generate-test-cases`, `process-pbi` or `ask-feature` (for example `/summarise 123 then generate-test-cases only for 1234`).

The summary stage is **read-only**: no file or artifact edits, except the PBI cache. Files change only in the follow-up action, as its skill allows. PBI text is never saved to a tracked file.

Read `.claude/GUARDRAILS.md` first and follow it throughout. Perform the steps IN ORDER, following the context rules in `.claude/rules/knowledge-base.md`.

## Step 1 — Parse the request
Get the IDs or pasted text, and the follow-up action with its scope. An unsupported action: STOP and ask which supported action they mean.

## Step 2 — What the knowledge base already has
For each PBI ID, search `knowledge-base/features/*/CHANGELOG.md` for `^## PBI <id>:`. If found, read only that entry and the feature README: mark it `known` (feature, decisions, open questions, test case artifact, last sync). Otherwise mark it `new`.

## Step 3 — Fetch from Azure DevOps
Use the MCP work item tools (`wit_work_item`, `wit_query`). If they are unavailable or fail, STOP and ask the user to paste the text (or, for an Epic, list its PBI IDs). Do not guess.
- **Epic:** follow child links recursively (Epic → Feature → PBI / User Story / Bug), requesting only ID, type, title, state and parent. Mark `Removed` items and leave them out unless asked.
- **PBI:** read `knowledge-base/.pbi-cache/<id>.md` if it exists (fetch only comments newer than its last comment ID); otherwise fetch ID, type, title, state, iteration, area path, tags, description, acceptance criteria, relations, and the latest revision number. For a `known` PBI, also fetch comments newer than its `Last synced` marker, and note AC changes against the entry.
- Convert HTML to Markdown. Keep the meaning; do not drop requirements. Write each fetched PBI to the cache (format in `/add-pbi` Step 1).

## Step 4 — Map to the knowledge base (read-only)
- `new` PBIs: match a feature in `knowledge-base/knowledge/feature-index.md` (`clear`, `uncertain` or `none (new feature)`).
- Every PBI: related and impacted features from `knowledge-base/knowledge/feature-map.yml`; BR IDs it would add or change and conflicts with the README (read each README once per Epic); candidate Open Questions (no OQ IDs yet).

## Step 5 — Present the summary
**Single PBI:** header (ID, title, state, iteration, parent, `known`/`new`); plain-English summary (3–5 sentences); condensed ACs; mapping (feature, confidence, BR IDs); for `known`: the artifact name and review state, open OQs, and new comments or AC changes since the last sync (suggest `/resync-pbi <id>`); impacted features; candidate Open Questions.
**Epic:** header and goal; hierarchy table ID | Type | Title | State | Parent | Feature | known/new; a 2–3 sentence summary per PBI grouped by feature; cross-cutting themes and dependencies; candidate Open Questions by PBI; suggested processing order.

## Step 6 — Follow-up action
- None named: end with "Next step: `/add-pbi`, `/generate-test-cases` or `/process-pbi` for the PBIs above, or `/summarise <id> then <action>`."
- Named: run it by following `.claude/skills/<action>/SKILL.md` exactly, reusing the PBI fetched in Step 3 (do not fetch again) and files already read. For an Epic, list the in-scope PBIs first, then run once per PBI in the suggested order.
- Keep every STOP condition and rule of the follow-up skill. Ask before processing a PBI whose feature match is `uncertain`.

## Step 7 — Final report
Send the follow-up's report (for an Epic, grouped by PBI with a roll-up). Remind the user to raise a Pull Request when files changed. End with **Sources:** repo file paths, PBI IDs and the ADO work item IDs fetched.
