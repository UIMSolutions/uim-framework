# Legacy JSON document storage migration — snapshot safety

Source review: UIMSolutions/uim at `62ca6be30b0e44ec542df46ab64c1aba9af0189f`, `infralevel/jsonbases/uim/jsonbases/`.

| Legacy concern | Target | Decision |
| --- | --- | --- |
| Memory collection CRUD | Framework MemoryDocumentStore | Already implemented with collection/tenant/key isolation and cloning; do not copy UUID-only nested maps. |
| File collection | Framework FileDocumentStore | Already implemented with a JSON snapshot; do not copy path construction or directory iteration. |
| Field selectors and revision selection | Foundation PR #80 | Use Foundation's transport-neutral JSON helpers after its approved pin; do not duplicate them in Framework. |
| Legacy version updates | Framework future adapter | Do not copy the identity/revision overwrite bug (the old OR guard is always true), ignored selection, or arbitrary associative-array revision deletion. |
| Restore integrity | Framework | Validate the entire snapshot before replacing state; malformed collection/tenant envelopes throw; arbitrary document payloads and an empty object remain valid. |

The storage key remains a string wire key, preserving numeric identifiers encoded as text (including leading zeros), business text IDs, and UUID strings. This change does not add numeric coercion, UUID normalization, revision-aware persistence, concurrency controls or a new Foundation pin. It retains the existing policy for blank snapshot files and the existing file format.

Regression tests exercise malformed nested envelopes, no partial replacement, tenant isolation, valid empty restore and recovery after a malformed snapshot on disk.

Keep this independent of Framework PR #33 (no overlapping source files, no changes to its exact private validation candidate). Sequence integration and any required private validation after #33 stabilizes.
