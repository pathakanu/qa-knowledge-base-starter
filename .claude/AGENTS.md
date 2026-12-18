# QA knowledge base: where things are

Distilled **feature knowledge** for the product named in `qa-kb.config.json`. PBIs live in Azure DevOps; test cases live in private claude.ai artifacts. Rules: `.claude/rules/knowledge-base.md`. For a feature question without a skill, follow `/ask-feature`.

- `knowledge-base/knowledge/feature-index.md`: START HERE. One row per feature.
- `knowledge-base/knowledge/feature-map.yml`: dependencies and impact.
- `knowledge-base/knowledge/glossary.md`: domain terms (search it).
- `knowledge-base/knowledge/ado-test-plan-structure.md`: ADO test plan (uploads only).
- `knowledge-base/features/<feature>/README.md`: current behaviour, wiki link.
- `knowledge-base/features/<feature>/CHANGELOG.md`: one entry per PBI.
- `knowledge-base/templates/`: feature README, changelog entry, test case artifact.
