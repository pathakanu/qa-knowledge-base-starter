---
paths:
  - "knowledge-base/templates/test-case-artifact.html"
description: "Test case artifacts: structure, approvals and upload to Azure DevOps"
---
# Test case rules (artifacts)

## Where and how
- Test cases exist only in private claude.ai artifacts: one per PBI, built from `knowledge-base/templates/test-case-artifact.html`, written to the scratchpad (never the repo) and published private. Title: `<PBI ID> : Test cases — <PBI title>`.
- Folder: claude.ai artifact folder `config.artifacts.folderId`. The tools cannot file artifacts in folders: ask the user to move each new one there.
- Declare `db` rules `[{path:"approvals",read:"view",write:"self"},{path:"approvals/{self}",read:"view",write:"interact"},{path:"ado",read:"view",write:"admin"}]` and `user` with scope `profile`.
- Repo and wiki name the artifact; neither links to it.

## Each test case
`id`, `title`, `pbi`, `ac`, `priority` (High/Medium/Low), `type` (Functional/Negative/Boundary/Regression/Integration), `platform` (`["Web UI"]`, `["Mobile"]`, both, or `TBC`), `smoke` (Yes/No/TBC), `clarify` (OQ IDs), `objective`, `preconditions`, `steps` (`action` + `expected`), `expected` (overall), `notes`. Required: id, title, pbi, steps, an expected result.
- Ask the user before generating whether to include preconditions; when included, state the exact test data. Steps: one action each. Expected results observable, never "works correctly". Undefined: `TBC — see OQ-nn` and add the OQ to `clarify`.

## Approvals (artifact db)
- `approvals/<user id>` = `{by, revision, at}`: one per reviewer, written only by that reviewer on the page. The page lists them all. **Claude never writes approvals** (a hook blocks it).
- `requiredApprovals` in `#data` (default `config.artifacts.defaultRequiredApprovals`, else 1) sets how many are needed. Approved = at least that many approvals whose `revision` equals the page's `revision`.
- Every content edit: `revision` + 1 and republish. Earlier approvals stay listed as outdated and no longer count.
- `ado/ids` = `{ids: {TC-ID: ADO ID}}`, written after upload. Do not bump `revision` for it.
- Reviewer feedback = comments on the artifact page, applied by `/generate-test-cases` (Step 3b). Answers to OQs go to the README.

## Upload to Azure DevOps
- Only with `/upload-test-cases`, only Approved, structure as in `knowledge-base/knowledge/ado-test-plan-structure.md`.
- Title `<PBI ID>: <title>`, the same title the artifact shows. Tags `Manual`, each platform, `Smoke` if smoke Yes. No iteration path. "Tests" link to the PBI.
- Preconditions become step 1 (action `Precondition`). Use single quotes in step text.
- Idempotent: a test case with an ADO ID is updated, never created again.
