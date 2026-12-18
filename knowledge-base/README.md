# QA Knowledge Base

Distilled feature knowledge for the product named in `qa-kb.config.json`, maintained with Claude Code skills (see the
repo `README.md` for setup and usage).

## Where to look
- `knowledge/feature-index.md`: every feature, with keywords and a one-line summary. Start here.
- `features/<feature>/README.md`: current behaviour: business rules (`BR-<CODE>-nn`), decision tables, flows,
  dependencies, open questions (`OQ-nn`), and the link to the feature's wiki page.
- `features/<feature>/CHANGELOG.md`: one entry per PBI (at most 15 lines): decisions, comment summary, AC changes, test
  case artifact name, review state, ADO test case IDs, and the last sync with Azure DevOps.
- `knowledge/feature-map.yml`: which features depend on or impact which.
- `knowledge/glossary.md`: domain terms.
- `knowledge/ado-test-plan-structure.md`: how test cases are placed in Azure DevOps Test Plans.

## What is not here
- **PBI text:** read it in Azure DevOps. The skills cache a local copy in `.pbi-cache/` (gitignored).
- **Test case steps:** they live in each PBI's private test case artifact (named in the CHANGELOG entry) and, once
  approved and uploaded, in Azure DevOps Test Plans.
- **Wiki pages:** generated from README + CHANGELOG by `/publish-wiki`. Don't edit them in the wiki: the next publish
  overwrites them.

## Editing by hand
That's allowed. Follow `templates/`, keep IDs unchanged (never reuse or renumber them), and run
`sh knowledge-base/scripts/check-context-size.sh` before raising a Pull Request.
