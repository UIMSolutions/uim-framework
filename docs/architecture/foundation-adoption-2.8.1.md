# Phase 2.8.1 — Foundation adoption

Baseline Framework: 5600f42b6405c5c087e5c1a0336c6c2fcdf3e8af (15/15 main workflows passed). [Phase 2.7 closure](phase-2.7-closure.md).

Foundation old: 1abb5552932b58af66e43f55b89ac7f1c967498d
Foundation candidate: ededb0c9518836f70333ca8b211225375367c756

[Exact comparison](https://github.com/UIMSolutions/uim-foundation/compare/1abb5552932b58af66e43f55b89ac7f1c967498d...ededb0c9518836f70333ca8b211225375367c756): 89 commits ahead, 0 behind, 241 changed paths (224 additions, 15 modifications, 2 renames). Both candidate Foundation main workflows succeeded (Foundation CI 49622296468; Documentation 49622296525). The full returned changed-path inventory is below; this is not a line-by-line semantic audit of all added implementations.

## Compatibility decisions

| Area | Finding | Decision |
|---|---|---|
| Core | Existing selective exports preserved; additional UUID, enum, boolean, string and sort functions | Keep Framework public contracts; avoid broad imports of the new names |
| UUID | isNilUuid now pure nothrow @nogc, UUID.init equivalent to UUID() | Keep compatibility adapters and test nil and compact format |
| Collections | arrays.d/maps.d relocated to package modules; legacy imports re-export implementations | Test old package paths, stable deduplication, positions, key selection |
| Strings | New canonical legacy-style functions, Core forwarding imports, old technical naming unchanged | Retain conservative guard and fallbacks pending detailed behavioral parity (delimiters, Unicode, morphology, stored identifiers) |
| Numerics/types | Approximate tolerance and checked fixed-scale decimal, quantity, typed IDs and other values | No implicit replacement of legacy rounding or numeric semantics |
| Errors | New separate errors types and strict conversion adapters; Core error/result contracts retained | Keep existing Core contracts at boundary; modern conversion can reject context, categories and structured issues. No silent type substitution |
| Reflection/OOP | Portable metadata and patterns overlap Framework utilities | Review individually; retain runtime/service contracts |
| JSON/XML/YAML | New portable implementations with bounded/subset semantics | Do not replace Framework parsers, schema, transport, or external dependencies without conformance tests |
| I18N/EMF | Catalogs, models, constraints, change tracking and compatibility policies | Separate adoption; retain Framework entities and persistence behavior |
| Testing | New testing utilities | No replacement of existing CI |
| Packaging | Ten additional subpackages, Core depends on Strings, numerics targetType removed | Verify full root and all consumers with actual DUB resolution |
| Documentation | Release preparation and Pages configuration | No runtime behavior assumed |

The candidate keeps the old public Core errors and Result types, and root selective exports unchanged. Broad imports can introduce name ambiguity even when individual signatures survive. The full Framework and Platform builds are mandatory evidence. No legacy functions removed in this PR. No new dependency on the newer error types is introduced. Existing Foundation pin enforcement and regression fixture are updated together; independent Foundation baseline in Ecosystem CI is updated to this same candidate.

## Gates

All 14 public PR workflows and four ecosystem jobs must pass. Private consumer candidate and kernel validation must pass against exact PR head before merge. Revalidate main after merge and repeat the private gate against final merge SHA. Existing documented maintainer gate remains mandatory; no private access from public CI. The previous validated revision remains available for rollback. No actual ERP or Developer dependency adoption is implied.

## Complete changed-path inventory

### .github (2)

- modified: `.github/workflows/ci.yml` (+22/-1)
- added: `.github/workflows/pages.yml` (+37/-0)

### CHANGELOG.md (1)

- added: `CHANGELOG.md` (+23/-0)

### README.md (1)

- modified: `README.md` (+25/-2)

### _config.yml (1)

- added: `_config.yml` (+53/-0)

### collections (26)

- added: `collections/README.md` (+37/-0)
- modified: `collections/dub.sdl` (+1/-0)
- added: `collections/source/uim/foundation/collections/arrays/chunks.d` (+30/-0)
- added: `collections/source/uim/foundation/collections/arrays/compact.d` (+24/-0)
- added: `collections/source/uim/foundation/collections/arrays/deduplicate.d` (+17/-0)
- renamed: `collections/source/uim/foundation/collections/arrays/distinct.d` (was `collections/source/uim/foundation/collections/arrays.d`) (+1/-1)
- added: `collections/source/uim/foundation/collections/arrays/duplicates.d` (+29/-0)
- added: `collections/source/uim/foundation/collections/arrays/flatten.d` (+22/-0)
- added: `collections/source/uim/foundation/collections/arrays/legacy.d` (+4/-0)
- added: `collections/source/uim/foundation/collections/arrays/package.d` (+11/-0)
- added: `collections/source/uim/foundation/collections/arrays/unique.d` (+21/-0)
- added: `collections/source/uim/foundation/collections/arrays/without.d` (+25/-0)
- added: `collections/source/uim/foundation/collections/compatibility_tests.d` (+35/-0)
- modified: `collections/source/uim/foundation/collections/counting.d` (+5/-0)
- added: `collections/source/uim/foundation/collections/maps/check.d` (+20/-0)
- added: `collections/source/uim/foundation/collections/maps/every.d` (+31/-0)
- added: `collections/source/uim/foundation/collections/maps/filter.d` (+29/-0)
- added: `collections/source/uim/foundation/collections/maps/get.d` (+29/-0)
- added: `collections/source/uim/foundation/collections/maps/has.d` (+49/-0)
- renamed: `collections/source/uim/foundation/collections/maps/keys.d` (was `collections/source/uim/foundation/collections/maps.d`) (+1/-1)
- added: `collections/source/uim/foundation/collections/maps/legacy.d` (+4/-0)
- added: `collections/source/uim/foundation/collections/maps/package.d` (+17/-0)
- added: `collections/source/uim/foundation/collections/maps/pairs.d` (+48/-0)
- added: `collections/source/uim/foundation/collections/maps/remove.d` (+27/-0)
- added: `collections/source/uim/foundation/collections/maps/set.d` (+22/-0)
- modified: `collections/source/uim/foundation/collections/package.d` (+25/-3)

### core (29)

- modified: `core/README.md` (+10/-0)
- modified: `core/dub.sdl` (+2/-0)
- added: `core/source/uim/foundation/core/compatibility_tests.d` (+37/-0)
- added: `core/source/uim/foundation/core/constants/sort.d` (+22/-0)
- added: `core/source/uim/foundation/core/datatypes/booleans/toggle.d` (+55/-0)
- added: `core/source/uim/foundation/core/datatypes/booleans/translate.d` (+28/-0)
- added: `core/source/uim/foundation/core/datatypes/nulls.d` (+26/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/camelize.d` (+8/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/capitalize.d` (+8/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/classify.d` (+8/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/convert.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/delimit.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/endswith.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/humanize.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/inflection.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/lower.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/migration_tests.d` (+17/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/pascalize.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/pluralize.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/singularize.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/startswith.d` (+7/-0)
- added: `core/source/uim/foundation/core/datatypes/strings/underscore.d` (+8/-0)
- added: `core/source/uim/foundation/core/datatypes/uuids/convert.d` (+48/-0)
- added: `core/source/uim/foundation/core/datatypes/uuids/nulls.d` (+35/-0)
- added: `core/source/uim/foundation/core/enumerations/conversion.d` (+57/-0)
- added: `core/source/uim/foundation/core/enumerations/enumerations.d` (+8/-0)
- modified: `core/source/uim/foundation/core/package.d` (+20/-0)
- added: `core/source/uim/foundation/core/portable_tests.d` (+25/-0)
- modified: `core/source/uim/foundation/core/uuid.d` (+2/-2)

### docs (44)

- added: `docs/architecture/branch-consolidation-0.1.md` (+3/-0)
- added: `docs/architecture/collections-api-consolidation-0.1.md` (+3/-0)
- added: `docs/architecture/core-api-consolidation-0.1.md` (+7/-0)
- added: `docs/architecture/core-migration-batch-1.md` (+15/-0)
- added: `docs/architecture/core-migration-batch-2.md` (+7/-0)
- added: `docs/architecture/core-migration-batch-3.md` (+5/-0)
- added: `docs/architecture/core-migration-batch-4.md` (+7/-0)
- added: `docs/architecture/core-migration-batch-5.md` (+7/-0)
- added: `docs/architecture/core-migration-batch-6.md` (+5/-0)
- added: `docs/architecture/core-migration-batch-7.md` (+3/-0)
- added: `docs/architecture/decimal-specification-0.1.md` (+14/-0)
- added: `docs/architecture/emf-change-tracking-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-model-catalog-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-model-compatibility-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-model-evolution-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-relationships-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-specification-0.1.md` (+3/-0)
- added: `docs/architecture/emf-validation-specification-0.1.md` (+3/-0)
- added: `docs/architecture/error-handling-consolidation-0.1.md` (+3/-0)
- added: `docs/architecture/error-handling-specification-0.1.md` (+9/-0)
- added: `docs/architecture/i18n-advanced-specification-0.1.md` (+3/-0)
- added: `docs/architecture/i18n-specification-0.1.md` (+3/-0)
- added: `docs/architecture/json-document-operations-0.1.md` (+5/-0)
- added: `docs/architecture/json-mapping-specification-0.1.md` (+3/-0)
- added: `docs/architecture/json-schema-generation-0.1.md` (+5/-0)
- added: `docs/architecture/json-schema-specification-0.1.md` (+3/-0)
- added: `docs/architecture/json-specification-0.1.md` (+7/-0)
- added: `docs/architecture/numerics-types-consolidation-0.1.md` (+3/-0)
- added: `docs/architecture/oop-advanced-specification-0.1.md` (+13/-0)
- added: `docs/architecture/oop-specification-0.1.md` (+5/-0)
- added: `docs/architecture/quantity-units-specification-0.1.md` (+9/-0)
- modified: `docs/architecture/reference-architecture.md` (+15/-13)
- added: `docs/architecture/strings-api-consolidation-0.1.md` (+3/-0)
- added: `docs/architecture/testing-specification-0.1.md` (+3/-0)
- added: `docs/architecture/value-types-specification-0.1.md` (+9/-0)
- added: `docs/architecture/xml-advanced-specification-0.1.md` (+3/-0)
- added: `docs/architecture/xml-mapping-specification-0.1.md` (+3/-0)
- added: `docs/architecture/xml-specification-0.1.md` (+3/-0)
- added: `docs/architecture/xml-xpath-specification-0.1.md` (+3/-0)
- added: `docs/architecture/yaml-configuration-specification-0.1.md` (+5/-0)
- added: `docs/architecture/yaml-specification-0.1.md` (+3/-0)
- added: `docs/compatibility.md` (+3/-0)
- added: `docs/index.md` (+78/-0)
- added: `docs/release-0.1.0.md` (+14/-0)

### dub.sdl (1)

- modified: `dub.sdl` (+31/-1)

### emf (13)

- added: `emf/README.md` (+17/-0)
- added: `emf/dub.sdl` (+13/-0)
- added: `emf/source/uim/foundation/emf/attributes.d` (+14/-0)
- added: `emf/source/uim/foundation/emf/changes.d` (+222/-0)
- added: `emf/source/uim/foundation/emf/compatibility.d` (+162/-0)
- added: `emf/source/uim/foundation/emf/constraints.d` (+21/-0)
- added: `emf/source/uim/foundation/emf/evolution.d` (+129/-0)
- added: `emf/source/uim/foundation/emf/exporting.d` (+136/-0)
- added: `emf/source/uim/foundation/emf/metadata.d` (+207/-0)
- added: `emf/source/uim/foundation/emf/package.d` (+18/-0)
- added: `emf/source/uim/foundation/emf/registry.d` (+114/-0)
- added: `emf/source/uim/foundation/emf/relationships.d` (+16/-0)
- added: `emf/source/uim/foundation/emf/validation.d` (+157/-0)

### errors (9)

- added: `errors/README.md` (+15/-0)
- added: `errors/dub.sdl` (+9/-0)
- added: `errors/source/uim/foundation/errors/compatibility.d` (+133/-0)
- added: `errors/source/uim/foundation/errors/diagnostic.d` (+16/-0)
- added: `errors/source/uim/foundation/errors/error.d` (+59/-0)
- added: `errors/source/uim/foundation/errors/exceptions.d` (+26/-0)
- added: `errors/source/uim/foundation/errors/package.d` (+15/-0)
- added: `errors/source/uim/foundation/errors/result.d` (+74/-0)
- added: `errors/source/uim/foundation/errors/validation.d` (+40/-0)

### i18n (9)

- added: `i18n/README.md` (+7/-0)
- added: `i18n/dub.sdl` (+11/-0)
- added: `i18n/source/uim/foundation/i18n/catalog.d` (+88/-0)
- added: `i18n/source/uim/foundation/i18n/formatting.d` (+64/-0)
- added: `i18n/source/uim/foundation/i18n/locale.d` (+49/-0)
- added: `i18n/source/uim/foundation/i18n/message.d` (+41/-0)
- added: `i18n/source/uim/foundation/i18n/package.d` (+9/-0)
- added: `i18n/source/uim/foundation/i18n/plural.d` (+36/-0)
- added: `i18n/source/uim/foundation/i18n/service.d` (+89/-0)

### index.md (1)

- added: `index.md` (+12/-0)

### json (12)

- added: `json/README.md` (+19/-0)
- added: `json/dub.sdl` (+11/-0)
- added: `json/source/uim/foundation/json/codec.d` (+53/-0)
- added: `json/source/uim/foundation/json/conversion.d` (+58/-0)
- added: `json/source/uim/foundation/json/mapping.d` (+159/-0)
- added: `json/source/uim/foundation/json/mergepatch.d` (+36/-0)
- added: `json/source/uim/foundation/json/package.d` (+14/-0)
- added: `json/source/uim/foundation/json/patch.d` (+157/-0)
- added: `json/source/uim/foundation/json/pointer.d` (+75/-0)
- added: `json/source/uim/foundation/json/schema.d` (+170/-0)
- added: `json/source/uim/foundation/json/schemageneration.d` (+159/-0)
- added: `json/source/uim/foundation/json/value.d` (+32/-0)

### numerics (4)

- added: `numerics/README.md` (+7/-0)
- modified: `numerics/dub.sdl` (+1/-1)
- modified: `numerics/source/uim/foundation/numerics/package.d` (+2/-0)
- added: `numerics/source/uim/foundation/numerics/tolerance.d` (+42/-0)

### oop (13)

- added: `oop/README.md` (+16/-0)
- added: `oop/dub.sdl` (+8/-0)
- added: `oop/source/uim/foundation/oop/builder.d` (+32/-0)
- added: `oop/source/uim/foundation/oop/chain.d` (+34/-0)
- added: `oop/source/uim/foundation/oop/command.d` (+68/-0)
- added: `oop/source/uim/foundation/oop/factory.d` (+56/-0)
- added: `oop/source/uim/foundation/oop/lifecycle.d` (+51/-0)
- added: `oop/source/uim/foundation/oop/observer.d` (+49/-0)
- added: `oop/source/uim/foundation/oop/package.d` (+12/-0)
- added: `oop/source/uim/foundation/oop/registry.d` (+47/-0)
- added: `oop/source/uim/foundation/oop/specification.d` (+46/-0)
- added: `oop/source/uim/foundation/oop/statemachine.d` (+57/-0)
- added: `oop/source/uim/foundation/oop/strategy.d` (+28/-0)

### reflection (7)

- added: `reflection/README.md` (+16/-0)
- added: `reflection/dub.sdl` (+9/-0)
- added: `reflection/source/uim/foundation/reflection/attributes.d` (+43/-0)
- added: `reflection/source/uim/foundation/reflection/members.d` (+35/-0)
- added: `reflection/source/uim/foundation/reflection/metadata.d` (+41/-0)
- added: `reflection/source/uim/foundation/reflection/package.d` (+5/-0)
- added: `reflection/source/uim/foundation/reflection/traits.d` (+31/-0)

### strings (18)

- added: `strings/README.md` (+6/-0)
- modified: `strings/dub.sdl` (+1/-0)
- added: `strings/source/uim/foundation/strings/camelize.d` (+73/-0)
- added: `strings/source/uim/foundation/strings/capitalize.d` (+36/-0)
- added: `strings/source/uim/foundation/strings/classify.d` (+24/-0)
- added: `strings/source/uim/foundation/strings/convert.d` (+18/-0)
- added: `strings/source/uim/foundation/strings/delimit.d` (+54/-0)
- added: `strings/source/uim/foundation/strings/endswith.d` (+64/-0)
- added: `strings/source/uim/foundation/strings/humanize.d` (+90/-0)
- added: `strings/source/uim/foundation/strings/inflection.d` (+34/-0)
- added: `strings/source/uim/foundation/strings/lower.d` (+54/-0)
- added: `strings/source/uim/foundation/strings/migration_tests.d` (+17/-0)
- modified: `strings/source/uim/foundation/strings/package.d` (+13/-0)
- added: `strings/source/uim/foundation/strings/pascalize.d` (+66/-0)
- added: `strings/source/uim/foundation/strings/pluralize.d` (+83/-0)
- added: `strings/source/uim/foundation/strings/singularize.d` (+52/-0)
- added: `strings/source/uim/foundation/strings/startswith.d` (+65/-0)
- added: `strings/source/uim/foundation/strings/underscore.d` (+51/-0)

### testing (6)

- added: `testing/README.md` (+8/-0)
- added: `testing/dub.sdl` (+12/-0)
- added: `testing/source/uim/foundation/testing/assertions.d` (+66/-0)
- added: `testing/source/uim/foundation/testing/cases.d` (+40/-0)
- added: `testing/source/uim/foundation/testing/fixtures.d` (+41/-0)
- added: `testing/source/uim/foundation/testing/package.d` (+4/-0)

### tools (1)

- added: `tools/check_dependency_graph.py` (+43/-0)

### types (23)

- added: `types/README.md` (+17/-0)
- added: `types/dub.sdl` (+9/-0)
- added: `types/source/uim/foundation/types/colors/common.d` (+83/-0)
- added: `types/source/uim/foundation/types/colors/hsva.d` (+97/-0)
- added: `types/source/uim/foundation/types/colors/rgba.d` (+104/-0)
- added: `types/source/uim/foundation/types/colors/rgba8.d` (+81/-0)
- added: `types/source/uim/foundation/types/datetime/systime.d` (+38/-0)
- added: `types/source/uim/foundation/types/geographic/bounds.d` (+66/-0)
- added: `types/source/uim/foundation/types/geographic/circle.d` (+34/-0)
- added: `types/source/uim/foundation/types/geographic/common.d` (+23/-0)
- added: `types/source/uim/foundation/types/geographic/coordinate.d` (+113/-0)
- added: `types/source/uim/foundation/types/identifiers/identifier.d` (+35/-0)
- added: `types/source/uim/foundation/types/numeric/decimal.d` (+177/-0)
- added: `types/source/uim/foundation/types/numeric/percentage.d` (+24/-0)
- added: `types/source/uim/foundation/types/numeric/range.d` (+37/-0)
- added: `types/source/uim/foundation/types/numeric/ratio.d` (+35/-0)
- added: `types/source/uim/foundation/types/numeric/tolerance.d` (+35/-0)
- added: `types/source/uim/foundation/types/package.d` (+26/-0)
- added: `types/source/uim/foundation/types/regression_tests.d` (+36/-0)
- added: `types/source/uim/foundation/types/units/package.d` (+10/-0)
- added: `types/source/uim/foundation/types/units/quantity.d` (+66/-0)
- added: `types/source/uim/foundation/types/units/unit.d` (+45/-0)
- added: `types/source/uim/foundation/types/validation/values.d` (+56/-0)

### xml (14)

- added: `xml/README.md` (+15/-0)
- added: `xml/dub.sdl` (+11/-0)
- added: `xml/source/uim/foundation/xml/builder.d` (+24/-0)
- added: `xml/source/uim/foundation/xml/mapping.d` (+191/-0)
- added: `xml/source/uim/foundation/xml/model.d` (+33/-0)
- added: `xml/source/uim/foundation/xml/namespaces.d` (+57/-0)
- added: `xml/source/uim/foundation/xml/navigation.d` (+42/-0)
- added: `xml/source/uim/foundation/xml/package.d` (+12/-0)
- added: `xml/source/uim/foundation/xml/parser.d` (+191/-0)
- added: `xml/source/uim/foundation/xml/serializer.d` (+76/-0)
- added: `xml/source/uim/foundation/xml/xpath/ast.d` (+19/-0)
- added: `xml/source/uim/foundation/xml/xpath/evaluator.d` (+137/-0)
- added: `xml/source/uim/foundation/xml/xpath/package.d` (+4/-0)
- added: `xml/source/uim/foundation/xml/xpath/parser.d` (+83/-0)

### yaml (6)

- added: `yaml/README.md` (+7/-0)
- added: `yaml/dub.sdl` (+10/-0)
- added: `yaml/source/uim/foundation/yaml/configuration.d` (+114/-0)
- added: `yaml/source/uim/foundation/yaml/package.d` (+6/-0)
- added: `yaml/source/uim/foundation/yaml/parser.d` (+176/-0)
- added: `yaml/source/uim/foundation/yaml/serializer.d` (+53/-0)
