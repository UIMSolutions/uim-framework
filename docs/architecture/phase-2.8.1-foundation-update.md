# Phase 2.8.1 — Foundation update

Baseline 1abb5552932b58af66e43f55b89ac7f1c967498d; candidate ededb0c9518836f70333ca8b211225375367c756. GitHub comparison: 89 commits ahead, zero behind, 241 changed-file entries. Independent complete recursive tree comparison: 41 old blobs, 265 new blobs, 15 modified paths, 2 removed paths and 226 added paths (including two moves). Both trees non-truncated. [Full source comparison](https://github.com/UIMSolutions/uim-foundation/compare/1abb5552932b58af66e43f55b89ac7f1c967498d...ededb0c9518836f70333ca8b211225375367c756). Foundation CI and Documentation passed at candidate (49622296468, 49622296525).

## Compatibility assessment

All changed pre-existing D modules were inspected via comparison patches. Existing core Result/Validation/ErrorInfo, checked enum and UUID APIs, naming, range/fuzzy operations and collection counting/grouping remain available. UUID nil comparison now uses UUID.init with stronger attributes. Old collections.arrays and collections.maps module paths are preserved as package modules re-exporting relocated definitions. Core now depends on strings; strings remains independent. Root adds ten subpackages (reflection, types, errors, oop, json, xml, yaml, i18n, emf, testing). The aggregate dependency therefore grows; avoid blanket imports and new public re-exports.

| Area | Overlap / decision |
|---|---|
| Core UUID | New Foundation legacy-name adapters delegate to canonical functions; compare whitespace and compact output, preserve Framework API and attributes. |
| Core enums | New enumText/parseEnum use external text, case-insensitive wire values and numeric trailing underscore removal; not equivalent to exact wire parser or EnumSwitch. Keep current adapters. |
| Collections | New unique uses linear equality, existing Framework fast path uses hashing for safe types; duplicates now has a hash-based Foundation implementation. Retain fallback and single-value semantics until parity is proven for all consumer types. |
| Strings | Foundation now owns legacy-style camelize/humanize/etc in strings with core forwarding modules. Selected fallback parity tests added; retain Framework guards and legacy behavior for now. |
| Numerics/types | New tolerance, fixed-scale decimal, quantity, range, geographic, color and typed value APIs. Not interchangeable with legacy float/integer contracts. |
| Errors | New errors package introduces distinct ErrorInfo/Result/ValidationResult types. Strict conversion rejects context/issues, unsupported categories or severity. Retain existing core error types and explicit Framework mapping; no silent substitution. |
| OOP/reflection | New factories, registry, lifecycle, observer, command, chain, state machine and metadata/UDAs overlap generic Framework utilities. Consumer-specific identity, lifecycle and attribute semantics require separate review. |
| JSON/XML/YAML | New portable bounded parsers, codecs, mapping, patch/schema, namespace/XPath and configuration overlays. Do not replace Framework's vibe.d JSON, dxml or dyaml adapters without format/security/behavior tests. |
| I18N | Local catalogs and plural/formatting/fallback overlap; keep external connectors in Framework. |
| EMF | Typed metadata, constraints, relationship registry, snapshots/change tracking, catalog export, evolution and compatibility classification. No drop-in replacement for runtime Framework model classes. |
| Testing | New native assertions, fixtures and parameterized cases; no existing test suite removed. |

The full file inventory below covers every changed-file entry. This is a complete revision inventory and targeted review of existing API changes and overlap areas, not a line-by-line semantic audit of every newly added implementation. No active legacy API removed. No lockfile manually rewritten. Existing regression tests retained, new downstream assertions cover old collection import paths and naming parity. Candidate and independent Foundation baseline pins aligned; existing architecture checker enforces the new immutable pin. Public CI and exact-commit private validation remain mandatory before merge, with final merge revision revalidated privately. No private credentials or evidence published. Phase 2.7 completion is documented separately.

## Full changed-file inventory

| File | Change | Added lines | Removed lines |
|---|---|---:|---:|
| `.github/workflows/ci.yml` | modified | 22 | 1 |
| `.github/workflows/pages.yml` | added | 37 | 0 |
| `CHANGELOG.md` | added | 23 | 0 |
| `README.md` | modified | 25 | 2 |
| `_config.yml` | added | 53 | 0 |
| `collections/README.md` | added | 37 | 0 |
| `collections/dub.sdl` | modified | 1 | 0 |
| `collections/source/uim/foundation/collections/arrays/chunks.d` | added | 30 | 0 |
| `collections/source/uim/foundation/collections/arrays/compact.d` | added | 24 | 0 |
| `collections/source/uim/foundation/collections/arrays/deduplicate.d` | added | 17 | 0 |
| `collections/source/uim/foundation/collections/arrays/distinct.d` | renamed (from `collections/source/uim/foundation/collections/arrays.d`) | 1 | 1 |
| `collections/source/uim/foundation/collections/arrays/duplicates.d` | added | 29 | 0 |
| `collections/source/uim/foundation/collections/arrays/flatten.d` | added | 22 | 0 |
| `collections/source/uim/foundation/collections/arrays/legacy.d` | added | 4 | 0 |
| `collections/source/uim/foundation/collections/arrays/package.d` | added | 11 | 0 |
| `collections/source/uim/foundation/collections/arrays/unique.d` | added | 21 | 0 |
| `collections/source/uim/foundation/collections/arrays/without.d` | added | 25 | 0 |
| `collections/source/uim/foundation/collections/compatibility_tests.d` | added | 35 | 0 |
| `collections/source/uim/foundation/collections/counting.d` | modified | 5 | 0 |
| `collections/source/uim/foundation/collections/maps/check.d` | added | 20 | 0 |
| `collections/source/uim/foundation/collections/maps/every.d` | added | 31 | 0 |
| `collections/source/uim/foundation/collections/maps/filter.d` | added | 29 | 0 |
| `collections/source/uim/foundation/collections/maps/get.d` | added | 29 | 0 |
| `collections/source/uim/foundation/collections/maps/has.d` | added | 49 | 0 |
| `collections/source/uim/foundation/collections/maps/keys.d` | renamed (from `collections/source/uim/foundation/collections/maps.d`) | 1 | 1 |
| `collections/source/uim/foundation/collections/maps/legacy.d` | added | 4 | 0 |
| `collections/source/uim/foundation/collections/maps/package.d` | added | 17 | 0 |
| `collections/source/uim/foundation/collections/maps/pairs.d` | added | 48 | 0 |
| `collections/source/uim/foundation/collections/maps/remove.d` | added | 27 | 0 |
| `collections/source/uim/foundation/collections/maps/set.d` | added | 22 | 0 |
| `collections/source/uim/foundation/collections/package.d` | modified | 25 | 3 |
| `core/README.md` | modified | 10 | 0 |
| `core/dub.sdl` | modified | 2 | 0 |
| `core/source/uim/foundation/core/compatibility_tests.d` | added | 37 | 0 |
| `core/source/uim/foundation/core/constants/sort.d` | added | 22 | 0 |
| `core/source/uim/foundation/core/datatypes/booleans/toggle.d` | added | 55 | 0 |
| `core/source/uim/foundation/core/datatypes/booleans/translate.d` | added | 28 | 0 |
| `core/source/uim/foundation/core/datatypes/nulls.d` | added | 26 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/camelize.d` | added | 8 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/capitalize.d` | added | 8 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/classify.d` | added | 8 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/convert.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/delimit.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/endswith.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/humanize.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/inflection.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/lower.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/migration_tests.d` | added | 17 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/pascalize.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/pluralize.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/singularize.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/startswith.d` | added | 7 | 0 |
| `core/source/uim/foundation/core/datatypes/strings/underscore.d` | added | 8 | 0 |
| `core/source/uim/foundation/core/datatypes/uuids/convert.d` | added | 48 | 0 |
| `core/source/uim/foundation/core/datatypes/uuids/nulls.d` | added | 35 | 0 |
| `core/source/uim/foundation/core/enumerations/conversion.d` | added | 57 | 0 |
| `core/source/uim/foundation/core/enumerations/enumerations.d` | added | 8 | 0 |
| `core/source/uim/foundation/core/package.d` | modified | 20 | 0 |
| `core/source/uim/foundation/core/portable_tests.d` | added | 25 | 0 |
| `core/source/uim/foundation/core/uuid.d` | modified | 2 | 2 |
| `docs/architecture/branch-consolidation-0.1.md` | added | 3 | 0 |
| `docs/architecture/collections-api-consolidation-0.1.md` | added | 3 | 0 |
| `docs/architecture/core-api-consolidation-0.1.md` | added | 7 | 0 |
| `docs/architecture/core-migration-batch-1.md` | added | 15 | 0 |
| `docs/architecture/core-migration-batch-2.md` | added | 7 | 0 |
| `docs/architecture/core-migration-batch-3.md` | added | 5 | 0 |
| `docs/architecture/core-migration-batch-4.md` | added | 7 | 0 |
| `docs/architecture/core-migration-batch-5.md` | added | 7 | 0 |
| `docs/architecture/core-migration-batch-6.md` | added | 5 | 0 |
| `docs/architecture/core-migration-batch-7.md` | added | 3 | 0 |
| `docs/architecture/decimal-specification-0.1.md` | added | 14 | 0 |
| `docs/architecture/emf-change-tracking-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-model-catalog-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-model-compatibility-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-model-evolution-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-relationships-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/emf-validation-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/error-handling-consolidation-0.1.md` | added | 3 | 0 |
| `docs/architecture/error-handling-specification-0.1.md` | added | 9 | 0 |
| `docs/architecture/i18n-advanced-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/i18n-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/json-document-operations-0.1.md` | added | 5 | 0 |
| `docs/architecture/json-mapping-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/json-schema-generation-0.1.md` | added | 5 | 0 |
| `docs/architecture/json-schema-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/json-specification-0.1.md` | added | 7 | 0 |
| `docs/architecture/numerics-types-consolidation-0.1.md` | added | 3 | 0 |
| `docs/architecture/oop-advanced-specification-0.1.md` | added | 13 | 0 |
| `docs/architecture/oop-specification-0.1.md` | added | 5 | 0 |
| `docs/architecture/quantity-units-specification-0.1.md` | added | 9 | 0 |
| `docs/architecture/reference-architecture.md` | modified | 15 | 13 |
| `docs/architecture/strings-api-consolidation-0.1.md` | added | 3 | 0 |
| `docs/architecture/testing-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/value-types-specification-0.1.md` | added | 9 | 0 |
| `docs/architecture/xml-advanced-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/xml-mapping-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/xml-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/xml-xpath-specification-0.1.md` | added | 3 | 0 |
| `docs/architecture/yaml-configuration-specification-0.1.md` | added | 5 | 0 |
| `docs/architecture/yaml-specification-0.1.md` | added | 3 | 0 |
| `docs/compatibility.md` | added | 3 | 0 |
| `docs/index.md` | added | 78 | 0 |
| `docs/release-0.1.0.md` | added | 14 | 0 |
| `dub.sdl` | modified | 31 | 1 |
| `emf/README.md` | added | 17 | 0 |
| `emf/dub.sdl` | added | 13 | 0 |
| `emf/source/uim/foundation/emf/attributes.d` | added | 14 | 0 |
| `emf/source/uim/foundation/emf/changes.d` | added | 222 | 0 |
| `emf/source/uim/foundation/emf/compatibility.d` | added | 162 | 0 |
| `emf/source/uim/foundation/emf/constraints.d` | added | 21 | 0 |
| `emf/source/uim/foundation/emf/evolution.d` | added | 129 | 0 |
| `emf/source/uim/foundation/emf/exporting.d` | added | 136 | 0 |
| `emf/source/uim/foundation/emf/metadata.d` | added | 207 | 0 |
| `emf/source/uim/foundation/emf/package.d` | added | 18 | 0 |
| `emf/source/uim/foundation/emf/registry.d` | added | 114 | 0 |
| `emf/source/uim/foundation/emf/relationships.d` | added | 16 | 0 |
| `emf/source/uim/foundation/emf/validation.d` | added | 157 | 0 |
| `errors/README.md` | added | 15 | 0 |
| `errors/dub.sdl` | added | 9 | 0 |
| `errors/source/uim/foundation/errors/compatibility.d` | added | 133 | 0 |
| `errors/source/uim/foundation/errors/diagnostic.d` | added | 16 | 0 |
| `errors/source/uim/foundation/errors/error.d` | added | 59 | 0 |
| `errors/source/uim/foundation/errors/exceptions.d` | added | 26 | 0 |
| `errors/source/uim/foundation/errors/package.d` | added | 15 | 0 |
| `errors/source/uim/foundation/errors/result.d` | added | 74 | 0 |
| `errors/source/uim/foundation/errors/validation.d` | added | 40 | 0 |
| `i18n/README.md` | added | 7 | 0 |
| `i18n/dub.sdl` | added | 11 | 0 |
| `i18n/source/uim/foundation/i18n/catalog.d` | added | 88 | 0 |
| `i18n/source/uim/foundation/i18n/formatting.d` | added | 64 | 0 |
| `i18n/source/uim/foundation/i18n/locale.d` | added | 49 | 0 |
| `i18n/source/uim/foundation/i18n/message.d` | added | 41 | 0 |
| `i18n/source/uim/foundation/i18n/package.d` | added | 9 | 0 |
| `i18n/source/uim/foundation/i18n/plural.d` | added | 36 | 0 |
| `i18n/source/uim/foundation/i18n/service.d` | added | 89 | 0 |
| `index.md` | added | 12 | 0 |
| `json/README.md` | added | 19 | 0 |
| `json/dub.sdl` | added | 11 | 0 |
| `json/source/uim/foundation/json/codec.d` | added | 53 | 0 |
| `json/source/uim/foundation/json/conversion.d` | added | 58 | 0 |
| `json/source/uim/foundation/json/mapping.d` | added | 159 | 0 |
| `json/source/uim/foundation/json/mergepatch.d` | added | 36 | 0 |
| `json/source/uim/foundation/json/package.d` | added | 14 | 0 |
| `json/source/uim/foundation/json/patch.d` | added | 157 | 0 |
| `json/source/uim/foundation/json/pointer.d` | added | 75 | 0 |
| `json/source/uim/foundation/json/schema.d` | added | 170 | 0 |
| `json/source/uim/foundation/json/schemageneration.d` | added | 159 | 0 |
| `json/source/uim/foundation/json/value.d` | added | 32 | 0 |
| `numerics/README.md` | added | 7 | 0 |
| `numerics/dub.sdl` | modified | 1 | 1 |
| `numerics/source/uim/foundation/numerics/package.d` | modified | 2 | 0 |
| `numerics/source/uim/foundation/numerics/tolerance.d` | added | 42 | 0 |
| `oop/README.md` | added | 16 | 0 |
| `oop/dub.sdl` | added | 8 | 0 |
| `oop/source/uim/foundation/oop/builder.d` | added | 32 | 0 |
| `oop/source/uim/foundation/oop/chain.d` | added | 34 | 0 |
| `oop/source/uim/foundation/oop/command.d` | added | 68 | 0 |
| `oop/source/uim/foundation/oop/factory.d` | added | 56 | 0 |
| `oop/source/uim/foundation/oop/lifecycle.d` | added | 51 | 0 |
| `oop/source/uim/foundation/oop/observer.d` | added | 49 | 0 |
| `oop/source/uim/foundation/oop/package.d` | added | 12 | 0 |
| `oop/source/uim/foundation/oop/registry.d` | added | 47 | 0 |
| `oop/source/uim/foundation/oop/specification.d` | added | 46 | 0 |
| `oop/source/uim/foundation/oop/statemachine.d` | added | 57 | 0 |
| `oop/source/uim/foundation/oop/strategy.d` | added | 28 | 0 |
| `reflection/README.md` | added | 16 | 0 |
| `reflection/dub.sdl` | added | 9 | 0 |
| `reflection/source/uim/foundation/reflection/attributes.d` | added | 43 | 0 |
| `reflection/source/uim/foundation/reflection/members.d` | added | 35 | 0 |
| `reflection/source/uim/foundation/reflection/metadata.d` | added | 41 | 0 |
| `reflection/source/uim/foundation/reflection/package.d` | added | 5 | 0 |
| `reflection/source/uim/foundation/reflection/traits.d` | added | 31 | 0 |
| `strings/README.md` | added | 6 | 0 |
| `strings/dub.sdl` | modified | 1 | 0 |
| `strings/source/uim/foundation/strings/camelize.d` | added | 73 | 0 |
| `strings/source/uim/foundation/strings/capitalize.d` | added | 36 | 0 |
| `strings/source/uim/foundation/strings/classify.d` | added | 24 | 0 |
| `strings/source/uim/foundation/strings/convert.d` | added | 18 | 0 |
| `strings/source/uim/foundation/strings/delimit.d` | added | 54 | 0 |
| `strings/source/uim/foundation/strings/endswith.d` | added | 64 | 0 |
| `strings/source/uim/foundation/strings/humanize.d` | added | 90 | 0 |
| `strings/source/uim/foundation/strings/inflection.d` | added | 34 | 0 |
| `strings/source/uim/foundation/strings/lower.d` | added | 54 | 0 |
| `strings/source/uim/foundation/strings/migration_tests.d` | added | 17 | 0 |
| `strings/source/uim/foundation/strings/package.d` | modified | 13 | 0 |
| `strings/source/uim/foundation/strings/pascalize.d` | added | 66 | 0 |
| `strings/source/uim/foundation/strings/pluralize.d` | added | 83 | 0 |
| `strings/source/uim/foundation/strings/singularize.d` | added | 52 | 0 |
| `strings/source/uim/foundation/strings/startswith.d` | added | 65 | 0 |
| `strings/source/uim/foundation/strings/underscore.d` | added | 51 | 0 |
| `testing/README.md` | added | 8 | 0 |
| `testing/dub.sdl` | added | 12 | 0 |
| `testing/source/uim/foundation/testing/assertions.d` | added | 66 | 0 |
| `testing/source/uim/foundation/testing/cases.d` | added | 40 | 0 |
| `testing/source/uim/foundation/testing/fixtures.d` | added | 41 | 0 |
| `testing/source/uim/foundation/testing/package.d` | added | 4 | 0 |
| `tools/check_dependency_graph.py` | added | 43 | 0 |
| `types/README.md` | added | 17 | 0 |
| `types/dub.sdl` | added | 9 | 0 |
| `types/source/uim/foundation/types/colors/common.d` | added | 83 | 0 |
| `types/source/uim/foundation/types/colors/hsva.d` | added | 97 | 0 |
| `types/source/uim/foundation/types/colors/rgba.d` | added | 104 | 0 |
| `types/source/uim/foundation/types/colors/rgba8.d` | added | 81 | 0 |
| `types/source/uim/foundation/types/datetime/systime.d` | added | 38 | 0 |
| `types/source/uim/foundation/types/geographic/bounds.d` | added | 66 | 0 |
| `types/source/uim/foundation/types/geographic/circle.d` | added | 34 | 0 |
| `types/source/uim/foundation/types/geographic/common.d` | added | 23 | 0 |
| `types/source/uim/foundation/types/geographic/coordinate.d` | added | 113 | 0 |
| `types/source/uim/foundation/types/identifiers/identifier.d` | added | 35 | 0 |
| `types/source/uim/foundation/types/numeric/decimal.d` | added | 177 | 0 |
| `types/source/uim/foundation/types/numeric/percentage.d` | added | 24 | 0 |
| `types/source/uim/foundation/types/numeric/range.d` | added | 37 | 0 |
| `types/source/uim/foundation/types/numeric/ratio.d` | added | 35 | 0 |
| `types/source/uim/foundation/types/numeric/tolerance.d` | added | 35 | 0 |
| `types/source/uim/foundation/types/package.d` | added | 26 | 0 |
| `types/source/uim/foundation/types/regression_tests.d` | added | 36 | 0 |
| `types/source/uim/foundation/types/units/package.d` | added | 10 | 0 |
| `types/source/uim/foundation/types/units/quantity.d` | added | 66 | 0 |
| `types/source/uim/foundation/types/units/unit.d` | added | 45 | 0 |
| `types/source/uim/foundation/types/validation/values.d` | added | 56 | 0 |
| `xml/README.md` | added | 15 | 0 |
| `xml/dub.sdl` | added | 11 | 0 |
| `xml/source/uim/foundation/xml/builder.d` | added | 24 | 0 |
| `xml/source/uim/foundation/xml/mapping.d` | added | 191 | 0 |
| `xml/source/uim/foundation/xml/model.d` | added | 33 | 0 |
| `xml/source/uim/foundation/xml/namespaces.d` | added | 57 | 0 |
| `xml/source/uim/foundation/xml/navigation.d` | added | 42 | 0 |
| `xml/source/uim/foundation/xml/package.d` | added | 12 | 0 |
| `xml/source/uim/foundation/xml/parser.d` | added | 191 | 0 |
| `xml/source/uim/foundation/xml/serializer.d` | added | 76 | 0 |
| `xml/source/uim/foundation/xml/xpath/ast.d` | added | 19 | 0 |
| `xml/source/uim/foundation/xml/xpath/evaluator.d` | added | 137 | 0 |
| `xml/source/uim/foundation/xml/xpath/package.d` | added | 4 | 0 |
| `xml/source/uim/foundation/xml/xpath/parser.d` | added | 83 | 0 |
| `yaml/README.md` | added | 7 | 0 |
| `yaml/dub.sdl` | added | 10 | 0 |
| `yaml/source/uim/foundation/yaml/configuration.d` | added | 114 | 0 |
| `yaml/source/uim/foundation/yaml/package.d` | added | 6 | 0 |
| `yaml/source/uim/foundation/yaml/parser.d` | added | 176 | 0 |
| `yaml/source/uim/foundation/yaml/serializer.d` | added | 53 | 0 |
