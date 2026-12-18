---
name: ask-feature
description: Answer a question about a feature using only repository content
disable-model-invocation: true
---
Answer the user's question about a feature. This skill is read-only: do not create or edit files. Read `.claude/GUARDRAILS.md` first and follow it throughout. Follow the context rules in `.claude/rules/knowledge-base.md`, including the staleness check.

1. Locate the feature through `knowledge-base/knowledge/feature-index.md`. If several features match, open only those. If none match, say so and stop.
2. Read only the matched `knowledge-base/features/<feature>/README.md` (current behaviour). For a narrow question (one BR, OQ or term), search the README for it instead of reading it in full.
3. Open `CHANGELOG.md` (only the relevant PBI entry) when the question is about history, decisions or rationale. For the original PBI wording, read `knowledge-base/.pbi-cache/<id>.md` if it exists, else fetch the PBI from Azure DevOps (do not write the cache: this skill is read-only).
4. For terms, search `knowledge-base/knowledge/glossary.md` for the term. Do not read the whole glossary.
5. For impact or "what else is affected" questions, read only the feature's block in `knowledge-base/knowledge/feature-map.yml`, and search the map for other features that list it.
6. For test case questions, answer from the entry's `Test cases:` line (artifact name, count, review state, ADO IDs). Open the artifact (`read_artifact`) only when the user asks about specific test cases.
7. If the question touches an Open Question, say the behaviour is not yet confirmed and quote the OQ ID.
8. If nothing in the repository answers the question, say so. Do not guess.
9. Answer briefly. End with **Sources:** file paths and PBI IDs (and artifact names, never links).
