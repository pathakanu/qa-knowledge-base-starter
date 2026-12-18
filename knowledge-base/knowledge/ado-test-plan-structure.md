# Azure DevOps Test Plan Structure

Test cases in Azure DevOps must follow this structure. `/upload-test-cases` places manual test cases according to it. Read this file only when uploading test cases or working on the Azure DevOps test plan.

- **Test plan:** `azureDevOps.testPlan` in `qa-kb.config.json` (project `azureDevOps.project`). Check the tree below against your real test plan and change it to match before the first upload.

```text
<App Name> (Test Plan)
│
├── Features | Static Suite
│   ├── <WorkItem-ID>: <Feature Name> | Static Suite
│   │   └── <UserStory-ID>: <User Story Name> | Requirement-based Suite
│   │       ├── <PBI ID>: <Test Case Title> | Test Case
│   │       ├── <PBI ID>: <Test Case Title> | Test Case
│   │       └── ...
│   └── ...
│
└── Regression | Static Suite
    ├── v<x>.<y>.<z> - <DD> <Mon> <YYYY> | Static Suite
    │   ├── Automated | Static Suite
    │   │   ├── Sprint Stories | Static Suite
    │   │   │   └── <WorkItem-ID>: <User Story Name> | Query-based Suite/Requirement-based Suite
    │   │   ├── Bug Verification | Static Suite
    │   │   │   └── <WorkItem-ID>: <Bug Title> | Query-based Suite/Requirement-based Suite
    │   │   ├── Smoke | Static Suite
    │   │   │   ├── Smoke - Contract | Query-based Suite
    │   │   │   ├── Smoke - API | Query-based Suite
    │   │   │   ├── Smoke - Web UI | Query-based Suite
    │   │   │   └── Smoke - Mobile | Query-based Suite
    │   │   ├── Contract | Query-based Suite
    │   │   ├── API | Query-based Suite
    │   │   ├── Web UI | Query-based Suite
    │   │   └── Mobile | Query-based Suite
    │   └── Manual | Static Suite
    │       ├── Sprint Stories | Static Suite
    │       │   └── <WorkItem-ID>: <User Story Name> | Query-based Suite/Requirement-based Suite
    │       ├── Bug Verification | Static Suite
    │       │   └── <WorkItem-ID>: <Bug Title> | Query-based Suite/Requirement-based Suite
    │       ├── Smoke | Static Suite
    │       │   ├── Smoke - Web UI | Query-based Suite
    │       │   └── Smoke - Mobile | Query-based Suite
    │       ├── Web UI | Query-based Suite
    │       ├── Mobile | Query-based Suite
    │       └── Exploratory / Visual | Static Suite
    └── <Next Release Version> - <DD> <Mon> <YYYY> | Static Suite
        ├── Automated | Static Suite
        └── Manual | Static Suite
```

## How the repository maps to it

| Azure DevOps | Repository source |
|---|---|
| `<WorkItem-ID>: <Feature Name>` | The PBI's parent **Feature** work item in Azure DevOps (ID and title). |
| `<UserStory-ID>: <User Story Name>` | The PBI's ID and title, read from Azure DevOps. Requirement-based, so it lists every test case with a "Tests" link to the PBI. |
| Test case title `<PBI ID>: <test case title>` | From the PBI's test case artifact: `pbi` and `title`, for example `1234: <title>`. The artifact shows the same title on each test case. |
| `Manual > Web UI` / `Mobile` query suites | Tag `Manual` plus the artifact test case's `platform` values (`Web UI`, `Mobile`). |
| `Manual > Smoke > Smoke - Web UI` / `Smoke - Mobile` | Tag `Smoke` (from `smoke: Yes`) plus the platform tag. |

All test cases in the knowledge base artifacts are manual. The `Automated` branch, the release suites under `Regression` and `Bug Verification` are maintained in Azure DevOps and are not filled by the skills.

## Tags set on upload
- `Manual` on every test case.
- `Web UI` and/or `Mobile` from `platform`.
- `Smoke` when `smoke: Yes`.

Suggested query for a Manual query-based suite (for example `Manual > Mobile`): Work Item Type = Test Case **and** Tags Contains `Manual` **and** Tags Contains `Mobile` **and** State <> Closed. For `Smoke - Mobile`, also add Tags Contains `Smoke`.

## Suites are not created by the skills
`/upload-test-cases` only finds existing suites. If the Feature static suite or the PBI requirement-based suite is missing, the skill reports it. Create it in Azure DevOps: under `Features`, add a static suite `<Feature ID>: <Feature Name>`, then inside it add a **requirement-based suite** for the PBI. The suite then lists the linked test cases automatically.
