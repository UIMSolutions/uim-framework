# Foundation migration and deprecation policy

Phase 2.7.7. Baseline main d50e32476ba5398b10de781e45aaf9e970ad83a3: all 13 CI workflows passed. This policy applies to future changes; no public API is removed or compiler-deprecated in this phase.

## Ownership and migration

| Existing API | Preferred API for new code | Compatibility boundary |
|---|---|---|
| isUUID, isNullUUID | isUuidText, isNilUuid | whitespace option |
| toStringCompact | compactUuid | 32-character corrected format; audit persisted keys |
| positions | indexPositions | same index contract |
| unique, duplicates | distinctStable, duplicateCounts | only compatible hash/equality types; retain fallback |
| groupBy | groupCollect | runtime delegate versus template selector |
| fuzzy, toFuzzy | tryMapRange | finite double; explicit failure; legacy rounding and real precision differ |
| isFuzzy, fuzzyNot | isMembership, tryComplement | checked double contract |
| triangularMembership, trapezoidalMembership | checked Foundation equivalents | point supports and nonfinite legacy behavior differ |
| camelize, pascalize, underscore, humanize | tryFormatName | ASCII technical names only; not a drop-in replacement |
| EnumSwitch | tryParseEnumName or tryParseEnumWire | whitespace, Unicode, case and wire semantics differ |
| IError, UIMError | ErrorInfo, Outcome, ValidationResult | explicit lossy mapping at transport boundary |

Retain literal delimit, morphology, runtime EMF enums, logging, transport and middleware in Framework. Use Phobos for general algorithms rather than adding wrappers. Map selection and count helpers require a separate consumer review; no exhaustive semantic duplicate audit is claimed.

## Lifecycle

1. Preferred: document the new API and its owner.
2. Compatibility: preserve old signatures and behavior, record differences and regression tests.
3. Deprecated: only after consumer inventory and successful Neko integration tests; announce replacement and earliest removal release, use D deprecated annotation where appropriate.
4. Removal: only in a declared breaking release after at least two published releases and six months from deprecation, whichever is later, with migration notes and explicit maintainer approval. If there are no releases, the release criterion is not met.

No automatic removal based on age. Security fixes may need separate documented exceptions. Persisted keys, wire formats and numeric rounding require explicit migration decisions. Compiler deprecation settings are unchanged pending a baseline audit.

## Dependency and repository hygiene

Core is the single direct owner of the pinned Foundation Git dependency. Other packages receive it transitively. No Foundation dependency on Framework or Neko is permitted. Keep direct dependencies used by public imports even if transitively available. Root aggregate dependencies and DUB selections are retained pending a real root build and lockfile regeneration; do not hand-edit resolved versions. The current root aggregate source imports uim.main; package-level CI does not establish root aggregate compatibility.

The root manifest no longer lists commented-out historical package declarations. Authored docs are tracked; generated Jekyll output is ignored. The tracked VS Code settings and service-neko design notes are retained. The architecture check validates active root/subpackage declarations, internal dependency acyclicity, the single immutable Foundation pin and tracked generated-file patterns. It is not a D parser, security scanner or full dependency resolver.

## Acceptance gates

Run the architecture check and package CI; then test Neko Platform and business application consumers before deprecation or removal. Keep Foundation errors diagnostic-only until an explicit redaction/transport policy is applied. See [compatibility history](foundation-compatibility.md) for precise fallbacks.
