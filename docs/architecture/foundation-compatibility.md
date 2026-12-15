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
