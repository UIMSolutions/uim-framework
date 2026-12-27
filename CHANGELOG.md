# Changelog

## Unreleased — 26.12.4 candidate

- Require published Foundation `0.3.0` at immutable commit `a79cbcc7009a457fb67e054993523a1e94131712`, identical to the validated RC1. Preserve existing identifier and compatibility APIs.
- Consolidate the RC-only registry checks into the stable registry gate: verify tag, registry SHA, all 16 subpackages, aggregate and service graphs, LDC build, service tests and public ecosystem consumer. Retain the independent baseline, four Platform configurations, and architecture guards.
- Existing release `26.12.3` retains Foundation `0.2.0`; no new Framework release is claimed pending CI and release approval.

## 26.12.3 (GitHub and DUB release)

- Canonical service UUID generation (#43); numeric, text, UUID and composite identifier contracts retained. Framework now requires exact published Foundation `0.2.0` (#48), source commit `82194d7d66cd80730dcd98143201b765f42ded7d`.
- Public consolidation scope documented (#42); historical aggregate `uim` archived, no package withdrawal.
- Restore four published geographic import paths as Foundation forwarding modules; retain canonical type identity and stricter input validation. No binary or invalid-input behavior compatibility is implied.
- Published [v26.12.3-rc.1](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.3-rc.1) and [v26.12.3](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.3) at the same verified commit `59b365b12605bd8ceabf7a5263a6b0ac0d18f6bd`. Both the RC and the stable release passed independent DUB consumer validation. The [stable registry job](https://github.com/UIMSolutions/uim-framework/actions/runs/50976349475/job/157373644284) verified the release SHA, exact Foundation `0.2.0`, and successful LDC build and execution of aggregate and Core/Errors-targeted consumers in an isolated DUB cache. See the [release record](docs/architecture/release-readiness-2026-12-21.md).

## Historical preparation notes — v26.12.2

Published 2026-12-17 at `a3ca3256c6f1c977a86425943c36dff88df6a591`. The following is the historical planning record, not a verified list of changes included in the tag.

- Consolidate portable UUID, collection, numeric, naming, enumeration and error contracts with UIM Foundation, pinned to 120210eac4acaf162152d300e982592b88e109b3.
- Use Foundation's canonical color, geographic and sort types; retain the Framework geo umbrella, but migrate removed direct geographic import paths to Foundation.
- Use strict typed identifier JSON adapters for signed/unsigned numeric and UUID entity identifiers; preserve leading zeroes for text identifiers and the legacy unassigned-text boundary.
- Reject assigning empty text or nil UUIDs directly to a typed identifier; reset with the corresponding type's `.init`.
- Fix eleven infrastructure store forwarding module names to match their paths; concrete storage stays in Framework persistence.
- Preserve Framework compatibility adapters and historical service mixin import path.
- Add architecture, external consumer and ecosystem CI gates; remove historical generated binaries.
- Document deprecation policy and private maintainer validation requirements.

### Compatibility considerations

- Compact UUIDs now contain 32 hexadecimal characters rather than retaining hyphens; audit stored keys and references.
- Entity JSON serialization explicitly rejects non-object inputs.
- Error and enum conversion contracts remain distinct; do not silently substitute new Foundation types.
- Canonical type identity, D mangling and reflected names change for relocated color, geographic and sort types; rebuild consumers and audit persisted type-name metadata.
- Review manual source-path consumers and all changed public signatures before approving the version.

### Release status

Historical preparation record; see [v26.12.2 review](docs/architecture/release-26.12.2.md). The next release requires separate compatibility review and version approval.
