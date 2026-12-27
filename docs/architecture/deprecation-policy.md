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


## Pinned Foundation update — 2026-12-21

Candidate Foundation commit `072969419b6edacc57c752501434fcdb73d2e5e3` replaces `1887ca96f52093ffbe28681b01c7c9fb4eb91f65` in core's sole direct dependency, the architecture contract and the independent ecosystem baseline. The 11-commit delta includes identifier helper/refactoring changes, Plist and the structured validation report API (Foundation #88). DMD and LDC builds/tests, architecture and documentation passed on that Foundation main commit. No lockfile containing Foundation is tracked at the candidate Framework base; do not fabricate a selection.

Existing `uim.errors.ValidationResult` remains the Core compatibility contract. New structured reports should use `uim.foundation.errors.ValidationResult` and explicit `tryLegacyValidation`/`tryModernValidation` at representable boundaries. The Framework regression test covers ordered diagnostics, warning/error severity, round-trip conversion, and nonrepresentable critical severity; the ecosystem fixture checks a composite document key as well as existing numeric, text and UUID invariants. No implicit conversions, public signature changes, or second Foundation dependency.

Historical merge gate: all public package/architecture/ecosystem CI of this candidate, plus successful private ERP validation on the exact candidate (previous ERP PR #14 is not a pass). On 2026-12-21 the owner excluded ERP and the two historical consumers from this consolidation. The [current scope and verified public checkpoint](ecosystem-integration.md#current-release-scope-and-validation--2026-12-21) supersede the ERP-specific gate prospectively; the historical private result remains unverified. All public package/architecture/ecosystem CI and exact merge-revision checks remain required.

## Resource and service identifier consolidation — 2026-12-21

Candidate Foundation pin `06926f450a178837e62331c3e37225e69af67bdd` replaces `072969419b6edacc57c752501434fcdb73d2e5e3` in the core manifest, architecture check and ecosystem baseline only. Foundation #89 merged with DMD/LDC/architecture and documentation green on main. Its short resource helper preserves the existing 16-character format; Framework's generateId, newUUID and serviceInitialEntityId deliberately continue to generate full UUIDs, now using Foundation's canonical generator. Existing text IDs retain leading zeroes, typed numeric and composite keys remain caller-assigned, raw integral initialization continues to reject implicit generation, and zero remains assigned. Regression tests cover these contracts. No import or public compatibility function is removed. Legacy mixins and unrelated Phobos calls are not changed in this batch. The current [public consolidation scope](ecosystem-integration.md#current-release-scope-and-validation--2026-12-21) applies; verify exact candidate and merge CI before release.

## Published import compatibility checkpoint — 2026-12-27

The delta from verified v26.12.3 (`59b365b12605bd8ceabf7a5263a6b0ac0d18f6bd`) exposed a removal of published modules before the stated retirement window. Retain the original empty `uim.core.html.dom`, `uim.core.html.form`, `uim.core.html.table` modules and `uim.core.paths`, preserving umbrella imports and original attribution. These are legacy import compatibility only, not a second HTML or path implementation. New HTML functionality belongs in Framework web/html; general path operations use Phobos. The removed sequential/lists file declared `uim.core.containers.collections` rather than its path and was never imported by the sequential umbrella; do not restore the malformed module. No claim is made that arbitrary source-tree consumers of that malformed file remain compatible. The ecosystem consumer explicitly imports all four restored paths. Run the exact candidate and main CI before release.
