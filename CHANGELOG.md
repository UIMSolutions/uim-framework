# Changelog

## Unreleased — proposed v26.12.2

- Consolidate portable UUID, collection, numeric, naming, enumeration and error contracts with UIM Foundation, pinned to ededb0c9518836f70333ca8b211225375367c756.
- Preserve Framework compatibility adapters and historical service mixin import path.
- Add architecture, external consumer and ecosystem CI gates; remove historical generated binaries.
- Document deprecation policy and private maintainer validation requirements.

### Compatibility considerations

- Compact UUIDs now contain 32 hexadecimal characters rather than retaining hyphens; audit stored keys and references.
- Entity JSON serialization explicitly rejects non-object inputs.
- Error and enum conversion contracts remain distinct; do not silently substitute new Foundation types.
- Review manual source-path consumers and all changed public signatures before approving the version.

### Release status

Unreleased. See [release preparation](docs/architecture/release-26.12.2.md). No compatibility certification or publication is implied.
