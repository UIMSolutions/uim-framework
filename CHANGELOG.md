# Changelog

## Unreleased — proposed v26.12.2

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

Unreleased. See [release preparation](docs/architecture/release-26.12.2.md). No compatibility certification or publication is implied.
