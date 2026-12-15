# Phase 2.7 — Foundation compatibility, first slice

Foundation baseline: UIMSolutions/uim-foundation@1abb5552932b58af66e43f55b89ac7f1c967498d (LDC, DMD and architecture CI green). Framework baseline: 17f367de7604be61e919a3eaa17935577b0acf6b. Core declares a Git dependency pinned to the full Foundation commit using DUB repository syntax. Consumers need a DUB release supporting Git dependencies and access to the repository. No reverse Foundation dependency.

| Framework API | Decision |
|---|---|
| isUUID | Delegate to isUuidText; retain optional whitespace stripping and strict mode |
| isNullUUID, isNull(UUID) | Delegate to isNilUuid; keep NULLID/NULLUUID and Null overload |
| toStringCompact(UUID), array overload | Delegate to compactUuid; intentional bug fix: remove hyphens, not underscores; output changes from 36 to 32 chars |
| positions | Delegate to indexPositions; preserve size_t indices and empty result |
| unique | Defer: previous equality-only API may accept types not suitable for hash keys |
| duplicates | Defer: audit equality/hash semantics and single-value overload |
| fuzzy/toFuzzy | Defer: checked double API differs from implicit integral rounding and legacy NaN handling |
| camelize/pascalize/underscore/humanize | Defer: delimiter, ASCII, suffix and acronym behavior differ |
| Enum values | Defer: preserve persisted values and name/wire distinction |
| UIMError/IError | Defer: map codes, severity, context and diagnostics explicitly; no raw diagnostic exposure |

No legacy API removal or deprecation in this slice. Compact UUID behavior is a deliberate correction; audit persisted keys and consumers before broad rollout. Tests exercise UUID formatting, nil, whitespace, invalid separators and positions parity. Full downstream application validation and remaining adapters are separate work. Existing Framework CI had at least one failing job before this change; do not treat unrelated failures as introduced without checking logs.


## Phase 2.7.2 — Collections adapters

Baseline main c345fa919c5cf1c22e41aa155f79302b687f94b9: all 12 library workflows and GitHub Pages passed. Foundation pin unchanged.

- unique delegates to distinctStable for integral, bool and immutable built-in string types. All other types retain original equality scan; this preserves custom equality and NaN behavior.
- duplicates(array) delegates to duplicateCounts for the same conservative types; other types retain the original algorithm. duplicates(array, search) remains a direct equality count to avoid allocating a map.
- groupBy preserves runtime @safe delegate signatures and forwards captured selectors to groupCollect. Selectors must run once per item, key before value, in input order; bucket order stable.
- positions already delegates to indexPositions.
- No changes to public signatures or deprecations. Map-selection helpers and countValues require a separate consumer/contract review. No general claim of constant-time hashing or complete compatibility for arbitrary user-defined keys.
- Regression tests cover order, copies, empty input, strings, structs, NaN, duplicate counts, runtime delegate captures and call counts.


## Phase 2.7.3 — Numerics adapters

Baseline main 608b3ca9dac882654d62ded86be67f38a491b2d9: all 13 workflows, including Pages, passed. Foundation pin unchanged (1abb5552932b58af66e43f55b89ac7f1c967498d). Targeted review of core/datatypes/doubles/fuzzy.d and Foundation numerics ranges/fuzzy modules.

- fuzzy and toFuzzy delegate finite double mappings to tryMapRange after legacy endpoint checks; preserve original implementation for float, real, integral types and rejected inputs. Extreme opposite finite double bounds now avoid intermediate overflow. Interior double results can differ by floating-point rounding; no bitwise-equivalence guarantee.
- isFuzzy delegates double inputs to isMembership. Other types preserve precision and original comparisons.
- fuzzyNot delegates valid double degrees to tryComplement; out-of-range and nonfinite inputs preserve legacy arithmetic.
- triangularMembership and trapezoidalMembership delegate valid finite nondegenerate shapes; fallback retains point supports (all equal knots), infinity/NaN behavior, and original contract checks. Descending slope may have different last-bit rounding.
- clampFuzzy, fuzzyAnd, fuzzyOr remain unchanged (no equivalent Foundation API).
- Preserve signatures, FuzzyType, pure/nothrow/@nogc/@safe and integral half-up offset rounding. Existing integral overflow/NaN conversion risks for wide integers remain unresolved; do not use these helpers for exact decimal arithmetic. Prefer checked Foundation APIs for new code; no new deprecations or silent change to legacy invalid-input policy.
- Tests cover extreme finite double bounds, ordinary mappings, infinities, NaN, integer rounding, float/real return types, out-of-range complement and degenerate memberships. Full downstream application compatibility and performance benchmarks are not established by unit tests.


## Phase 2.7.4 — Strings adapters

Baseline main b1dd50023b690899eed99dcc84a34e5d00fe7776: all 13 workflows including Pages passed. Foundation pin unchanged.

- Package-private tryLegacyName delegates only lowercase ASCII alphabetic words separated by single underscore, hyphen or space, without leading/trailing separators. This deliberately conservative subset avoids changing persisted identifiers.
- camelize, pascalize, underscore and humanize use the guard and Foundation NameStyle; otherwise retain their original code. Array overloads already delegate to scalar methods.
- humanize excludes _id and -id suffixes from delegation because the legacy API removes them. Foundation retains them.
- delimit remains a literal replacement operation, preserving case, repeated separators and arbitrary replacement text; not equivalent to technical name normalization. classify and tableize retain their morphology and indirectly use migrated helpers. Custom delimiter argument in camelize/pascalize remains historically ignored; changing it requires a separate explicit compatibility decision.
- Non-ASCII, punctuation, digits, acronyms, repeated and edge separators use legacy behavior; no claim that legacy Unicode implementation is fully correct. New code needing normalized technical names should call Foundation tryFormatName directly.
- Tests cover guard rejection, array overloads, Unicode fallback, case and acronym retention, suffix stripping and custom delimiter legacy behavior. No public signature changes, deprecations, dependency changes or downstream application verification.


## Phase 2.7.5 — Enumerations compatibility

Baseline main 75f1add7dd41380f0e0184b9fd9c6127e424d337: all 13 workflows including Pages passed. Foundation pin unchanged.

- Core re-exports Foundation enum metadata, declared-value checks, canonical names, checked name parsing and exact string wire-value operations through the existing enumerations package. No duplicate implementations of these APIs.
- The active service EnumSwitch mixin keeps its signature, generated return semantics, explicit fallback, optional case sensitivity, Unicode lowercase comparison and lack of whitespace trimming. Its implementation now delegates to the shared parseLegacyEnumName helper in Core. This helper deliberately does not use Foundation's whitespace-trimming ASCII name parser, because that would change the existing contract. It chooses the first declared matching name if case-insensitive names collide (the previous generated switch could reject duplicate case labels).
- SORTORDERS numeric values, service domain enums, EMF EEnum runtime model and persisted wire values remain unchanged. No general enumText conversion or suffix stripping is introduced; version_ remains a declared name. No numeric wire-value parsing is added.
- Foundation name parsing and wire parsing are distinct APIs; failed checked parsing resets the output to the enum init value, so callers must check the boolean.
- Regression tests cover alias metadata, canonical names, sparse invalid values, exact string wire values, whitespace, case-sensitive and insensitive legacy parsing, Unicode names and trailing underscores. Existing service mixin tests retained. No full downstream consumer audit or local compiler execution.


## Phase 2.7.6 — Errors compatibility

Baseline main 2e75ad0c35eed44b8ea58b292ad278a9ca440f9b: all 13 workflows including Pages passed. Foundation pin unchanged.

- Foundation owns ErrorCode, ErrorCategory, ErrorInfo, ErrorContext, Result, Outcome and validation types. The errors package re-exports these types.
- LegacyErrorMapping explicitly associates a validated stable code and semantic category with a legacy int code. No implicit interpretation of ERRORS bit masks, log levels or HTTP statuses.
- tryFoundationError validates the matching numeric code and snapshots the diagnostic message with caller-supplied context. Null, empty diagnostic and invalid mapping fail. No recursive cause traversal or copying of arbitrary JSON attributes, traces, timestamps, file names.
- tryLegacyError projects a descriptor to a fresh UIMError with explicit legacy code and severity. Context and structured validation issues are not representable in this projection; retain the original descriptor. No reverse mapping registry, no automatic category-to-severity mapping, no implicit redaction.
- Existing IError/UIMError signatures, error codes, renderers, logging, filter and transform middleware, and HTTP writeError response contract remain unchanged. LoggingMiddleware currently compares uppercase severity labels exactly, whereas UIMError defaults to lowercase; caller must explicitly select the intended severity. Existing pipeline remove TODO and renderer/factory defects are outside this migration.
- Tests exercise both directions, invalid mappings, snapshots, validation outcomes, logging callback and filtering through the existing pipeline. Diagnostics may contain sensitive information: adapters do not authorize external disclosure. No new automatic HTTP mapping or logging of validation fields. No downstream audit or local compiler execution.

## Phase 2.7.7 — Deprecation and cleanup

See [deprecation policy and migration guide](deprecation-policy.md). The initial table above is historical; subsequent phase sections supersede deferred decisions. The new architecture workflow checks manifest ownership, acyclic internal package dependencies and tracked build artifacts. Public compatibility APIs remain supported until downstream integration and release gates are satisfied.
