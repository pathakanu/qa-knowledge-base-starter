---
name: add-pbi
description: "Distil a PBI from Azure DevOps into the feature knowledge (README + CHANGELOG entry) — no test cases, no PBI copy"
disable-model-invocation: true
---
The user gives a PBI ID (preferred) or pastes the PBI text. Update the KNOWLEDGE BASE ONLY: the feature `README.md`, its `CHANGELOG.md` entry, and shared knowledge.

**Do NOT create or edit test cases** (that is `/generate-test-cases`). **Never save the PBI text** to a tracked file or create a PBI file or per-PBI folder: Azure DevOps is the PBI's source of truth. The only copy is the gitignored cache `knowledge-base/.pbi-cache/<id>.md`.

Read `.claude/GUARDRAILS.md` first and follow it throughout. Perform the steps IN ORDER. Follow the context rules in `.claude/rules/knowledge-base.md`.

## Step 1 — Get the PBI and cache it
- With an ID: fetch it with the Azure DevOps MCP work item tools: ID, title, state, description, acceptance criteria, tags, relations (parent, related items, linked bugs), plus its comments (author, date, ID) and the latest revision number. If the tools fail, STOP and ask the user to paste the PBI or retry later.
- With pasted text: use it, and fetch the comments and revision too if ADO is reachable; otherwise record `Last synced: never`.
- Convert HTML to Markdown. Extract: user story, business rules, ACs, definitions, decisions in comments.
- Write the cache `knowledge-base/.pbi-cache/<id>.md` (create the folder if missing; overwrite an existing file): a header with ID, title, state, revision, last comment ID and fetched date, then Description, Acceptance criteria, Relations and Comments (author, date, ID, text). Other skills read it instead of fetching again; `/resync-pbi` deletes it. Never `git add` it.

## Step 2 — New or update?
Search `knowledge-base/features/*/CHANGELOG.md` for `^## PBI <id>:`. Found: this is an UPDATE; read only that entry and compare. Not found: NEW.

## Step 3 — Identify the feature
- Read `knowledge-base/knowledge/feature-index.md`; open only the matched feature's README.
- Spans several features: choose the primary one, list the others. No match: new feature (Step 4b). Unsure: STOP and ask.

## Step 4a — Update an existing feature
In the feature `README.md` (read once):
- Add new business rules or replace changed ones (keep the BR ID, update "Source PBI"). Never leave contradictory rules.
- Update decision tables, flows and dependencies. Add ambiguities as `OQ-nn`; mark resolved ones `Closed (PBI <id>, <source>)`.
- Update `Last updated`. Do not touch the `Wiki page` / `Wiki published` rows.

## Step 4b — Create a new feature
- Choose a kebab-case folder and a 2–4 letter FEATURECODE.
- Create only `README.md` (from `knowledge-base/templates/feature-readme.md`) and `CHANGELOG.md` (from `knowledge-base/templates/changelog.md`). No other folders.
- Add the feature to `knowledge-base/knowledge/feature-index.md` and `knowledge-base/knowledge/feature-map.yml`.

## Step 5 — Write the CHANGELOG entry
Create or update in place the PBI's entry, following `knowledge-base/templates/changelog-entry.md` (max 15 lines, newest entry on top):
- PBI ID, title, ADO link, current state; QA `in progress` for a new entry.
- Comment summary by role (PO, DEV, QA; write the role `TBC` if unknown), PO decisions with name and date, AC changes since the first version, open questions, assumptions, out-of-scope items, linked bugs, dependencies and regression impact.
- `Knowledge base:` the BR IDs added or changed and the OQs raised or closed, with today's date.
- Keep the `Test cases:` line as it is (new entry: `none generated yet (no artifact)`).
- `Last synced:` today, the latest revision number and the last comment ID from Step 1.
Summarise; never paste PBI wording beyond a short quote of a decision.

## Step 6 — Shared knowledge
- Glossary: search each new term first; append one row per term (`TBC` if undefined).
- Feature map: edit only this feature's block. Feature index: add keywords; one row per feature, one-sentence summary.

## Step 7 — Impact note (no test cases)
- From `feature-map.yml`, list impacted features (this block plus a search for features that list it).
- For possibly outdated test cases, list the `Test cases:` lines (artifact names and TC ranges) of the affected PBIs in this and the impacted features' CHANGELOGs. Do not open artifacts.

## Step 8 — Report
1. New or updated PBI and its feature.
2. Business rule changes (added / changed / removed BR IDs) and Open Questions raised or closed.
3. Impacted features and artifacts that may need review.
4. Next step: `/generate-test-cases <id>`; and when the README or CHANGELOG changed, `/publish-wiki <feature>`.
5. Pull Request reminder: branch `kb/pbi-<id>-<short-desc>`, commit `docs(kb): PBI <id> <short title>`, PR title `[KB] PBI <id> – <title>`, template `kb-pbi`, only `knowledge-base/` files.
