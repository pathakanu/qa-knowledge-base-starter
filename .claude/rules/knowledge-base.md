---
paths:
  - "knowledge-base/**"
description: "QA knowledge base: feature questions, PBIs, business rules, wiki pages and manual test cases"
---
# QA knowledge base rules

`knowledge-base/` holds distilled feature knowledge for `config.product`, for a manual QA team (not the product or tool code elsewhere in the repo). Feature changes often impact others: impact analysis is core. Write in English.

## Where things live
- **PBIs:** Azure DevOps only. A fetched PBI is cached in `knowledge-base/.pbi-cache/<id>.md` (gitignored, local) and reused until `/resync-pbi` deletes it. Never commit PBI text, PBI files or per-PBI folders.
- **Knowledge:** feature `README.md` (current behaviour) and `CHANGELOG.md` (one entry per PBI, max 15 lines, updated in place).
- **Test cases:** private claude.ai artifacts only, one per PBI (`.claude/rules/test-cases.md`). Never in the repo; name artifacts, never link them, in repo or wiki.
- **Wiki:** generated from README + CHANGELOG by `/publish-wiki`; never copied back.

## Skills
`/ask-feature`, `/summarise`, `/add-pbi` (knowledge only), `/generate-test-cases` (artifact only), `/process-pbi` (both), `/upload-test-cases` (Approved artifact to ADO), `/resync-pbi` (new ADO comments to changelog, then wiki), `/publish-wiki`. Feature question without a skill: follow `ask-feature`. PBI without a skill: ask which.

## Rules
- Answer from the repo (and ADO when a skill fetches it); never assume. Quote `OQ-nn` for open points. End with **Sources:**.
- A PBI that changes a rule: replace it in README, update the PBI's CHANGELOG entry.
- IDs `BR-<CODE>-nn` (with source PBI), `OQ-nn`, `TC-<CODE>-<NNN>`: never reuse or renumber.
- **Staleness check:** on the first task for a feature in a session, if ADO is reachable, compare each `QA: wrapped up` entry's `Last synced` with the PBI's latest revision and comment. If newer, say so and offer `/resync-pbi <id>`. Read only.

## Context rules
1. **Route first:** match the feature in `knowledge-base/knowledge/feature-index.md`; open only its folder.
2. **Search before reading:** grep IDs and terms. Glossary: search, never read in full. Feature map: the feature's block plus a search for features that list it.
3. **Current state first:** README; CHANGELOG only for history (the PBI's entry only). Open an artifact or fetch ADO only when the task needs it.
4. **Read once** per chat. **Keep files small:** `sh knowledge-base/scripts/check-context-size.sh`.
5. **Chat:** short and structured. Repo files stay in full, clear English.
