# Changelog

## Unreleased — next candidate (version to be reviewed)

- Foundation pin `06926f450a178837e62331c3e37225e69af67bdd` and canonical service UUID generation (#43), with full UUID format and numeric, text and composite identifier contracts retained.
- Public consolidation scope documented (#42); historical aggregate `uim` archived, no package withdrawal.
- Restore four published geographic import paths as Foundation forwarding modules; retain canonical type identity and stricter input validation. No binary or invalid-input behavior compatibility is implied.
- Release readiness: [actual published baselines and audit](docs/architecture/release-readiness-2026-12-21.md). No new release published.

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
