---
name: process-pbi
description: "Full flow — distil the PBI into the knowledge base, then generate its test case artifact"
disable-model-invocation: true
---
The user gives a PBI ID (or pastes the PBI). Run the two flows below in sequence. Read `.claude/GUARDRAILS.md` first and follow it throughout.

Read each file once, and fetch the PBI from Azure DevOps once (Part 1 caches it): Part 2 reuses the PBI, README, feature-map block and glossary matches from Part 1, re-reading only sections Part 1 changed.

## Part 1 — Knowledge base
Follow every step in `.claude/skills/add-pbi/SKILL.md`, except: do not send the Step 8 report yet. If Part 1 stopped because the feature match was uncertain, wait for the user's answer.

## Part 2 — Test cases
Follow every step in `.claude/skills/generate-test-cases/SKILL.md` for the same PBI ID, except: do not send the Step 7 report yet.

## Final report
1. Feature updated or created, and business rule changes.
2. Open Questions raised or closed (send these to the PO/BA before testing).
3. Table of test cases: ID | Title | AC | Type | Priority | Needs clarification, and the artifact link (chat only) with the reminder to move it to the artifact folder and share it with the reviewer.
4. Test cases updated or replaced, with reasons.
5. Next step: `/publish-wiki <feature>` if the README or CHANGELOG changed.
6. Pull Request reminder: branch `kb/pbi-<id>-<short-desc>`, commit `docs(kb): PBI <id> <short title>`, PR title `[KB] PBI <id> – <title>`, template `kb-pbi`, only `knowledge-base/` files.
