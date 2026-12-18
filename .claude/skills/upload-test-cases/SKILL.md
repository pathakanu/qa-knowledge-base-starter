---
name: upload-test-cases
description: "Upload an Approved test case artifact to Azure DevOps (idempotent), link each test case to its PBI and write the IDs back"
disable-model-invocation: true
---
The user gives a PBI ID (for example `1234`), optionally with a subset of TC IDs or a different test plan (default `config.azureDevOps.testPlan`).

UPLOAD AND LINK ONLY. Allowed writes: Azure DevOps test cases, the artifact's `ado/ids` db document, and the `Test cases:` line of the PBI's CHANGELOG entry.

Read `.claude/GUARDRAILS.md` and `.claude/rules/test-cases.md` first and follow them. Read `knowledge-base/knowledge/ado-test-plan-structure.md` once. **Do not create test plans or suites.** Perform the steps IN ORDER.

## Step 1 — Find the artifact
- Search `knowledge-base/features/*/CHANGELOG.md` for `^## PBI <id>:` and read its `Test cases:` line for the artifact name. No entry or no artifact: STOP and point to `/add-pbi` or `/generate-test-cases`.
- Find it with `list_artifacts` (query `<id> :`) and `read_artifact` it. Note the `revision` in its `#data` JSON.

## Step 2 — Gate: Approved only
- `db_list` the `approvals` collection. Count the approvals whose `revision` equals the page's `revision`; `requiredApprovals` comes from `#data` (default `config.artifacts.defaultRequiredApprovals`, else 1).
- Continue only if the count is at least `requiredApprovals`. Show the approvals list (reviewer, revision, date; outdated ones marked).
- Otherwise STOP: "Upload blocked: revision <r> has <k> of <required> approvals. Reviewers must approve it on the artifact page." Never write approvals yourself.

## Step 3 — Classify
`db_get` `ado/ids`. For each test case (apply the user's subset):
- **Create:** no ADO ID.
- **Update:** has an ADO ID: update that test case, never create a new one.
- **Skip — missing platform/smoke:** `platform` or `smoke` is `TBC`. The test cases must be edited (a new revision, which needs approval again).
Show a table: TC ID | ADO title | Platform | Smoke | ADO ID | Action. Nothing eligible: STOP.

## Step 4 — PBI and suites (read only)
- `wit_work_item` (`expand: Relations`) on the PBI (project `config.azureDevOps.project`): title, `System.AreaPath`, parent Feature (Hierarchy-Reverse). Fails: STOP.
- Duplicate check: read titles of test cases already linked to the PBI. A **Create** that matches one (ignore case and the `<PBI>: ` prefix, or the older `<PBI> - AC<n>: ` and `US-<PBI> - ` prefixes): do not create it; report its ID and ask whether it is the same test case (if yes, treat it as **Update** and record that ID).
- Find the plan (`testplan`, `list_plans`) and the suites `Features` > `<Feature ID>: <Feature title>` > `<PBI ID>: <PBI title>` (`list_suites`, match on ID prefix). Missing: tell the user how to create them (structure doc) and ask whether to continue without suite placement.

## Step 5 — Build each payload
- **Title:** `<PBI ID>: <title>`. **Tags:** `Manual`, each platform, `Smoke` if smoke is Yes, joined with `; `. **Priority:** High 1, Medium 2, Low 3. **Area path:** from the PBI. **No iteration path.**
- **Steps:** `1. <action>|<expected>` per line. Preconditions (if any) first as `Precondition|<text joined with '; '>`, then the steps renumbered. If the test case has an overall `expected`, append it to the last step's expected result. Replace `"` with `'`, `|` with `/`; strip Markdown.
- **Update:** read the current ADO test case, confirm it is a Test Case linked to this PBI (else skip and report), keep its existing tags and add missing ones, and show what changes.

## Step 6 — Preview and approve
Show every payload (title, tags, priority, area path, steps; for updates, the diff against ADO). Ask (ask-user tool) for approval, naming how many test cases will be created and how many existing ADO test cases will be overwritten. Without a clear yes, STOP. Write only what was shown.

## Step 7 — Upload, one at a time
For each approved test case, finish Step 8 before the next, so a failure never loses an ID:
- **Create:** `testplan_test_case_write` (`action: create`, `project` = `config.azureDevOps.project`, `title`, `steps`, `priority`, `areaPath`, `testsWorkItemId` = PBI ID).
- **Update:** `testplan_test_case_write` (`action: update_steps`, `id`, `steps`), and set `System.Title` with `wit_work_item_write`.
- Verify the "Tests" link with `wit_work_item` (relations); add it with `wit_work_item_link_write` (`type: tests`) if missing. Set `System.Tags` with `wit_work_item_write`.
- Static PBI suite: add the IDs with `testplan_test_suite_write` (`add_test_cases`); requirement-based suites list them automatically. Check with `testplan` (`list_cases`).
- On a failure: stop, keep what succeeded, report. Never retry a create before checking it did not go through.

## Step 8 — Write the IDs back
- Artifact: `db_write` `merge` on `ado/ids` with `{ids: {<TC ID>: <ADO ID>}, revision: <page revision>, at: <now>}` (`ifVersion` from your latest read). Do not republish the page, change `revision` or write `approvals`.
- CHANGELOG: update the entry's `Test cases:` line with the ADO ID count and IDs (`review Approved (revision <r>, <k> of <required> approvals)`). Nothing else.

## Step 9 — Report
1. Table: TC ID | ADO ID | ADO title | Tags | Created/Updated | Linked to PBI | In suite.
2. Skipped test cases and reasons, duplicates, missing suites.
3. Failures and what is still to upload.
4. Pull Request reminder for the CHANGELOG line: branch `kb/tc-ids-pbi-<id>`, commit `docs(kb): upload TC ids for PBI <id>`.
