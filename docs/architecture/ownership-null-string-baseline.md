# Ownership batch 3: scalar defaults, text helpers and dependency baseline

This consolidates the work from Framework PRs #17, #18 and the remaining gate
from #26, after #27 and #28. The old PRs must not be independently merged.

| Legacy functionality | Owner | Framework contract |
| --- | --- | --- |
| Scalar Null defaults | Foundation core | Explicit legacy overload wrappers; integer return type remains int, floating defaults remain zero |
| Generic defaults, reference and array nulls | D / Phobos semantics | Existing overloads remain unchanged |
| Json null | Framework core | Json(null), not an identifier assignment state |
| capitalize, delimit, lower | Foundation strings | Existing module path, function signatures, purity and instrumentation retained |
| vibe.d dependency | Framework | Single accepted root/core constraint; architecture check and tests |

`Null!T` supplies default values; it is not an optional-value API. A numeric
zero can be a valid assigned identifier. For canonical typed identifiers use
`isAssigned`, and for optional values prefer the standard `Nullable!T` when
appropriate. No new nullable abstraction is introduced.

Color and geographic type aliases, sort enum identity, composite identifier
schemas and legacy data migrations remain distinct compatibility tasks.
Do not merge the older overlapping drafts until this batch is integrated
and validated. No Foundation dependency pin changes in this batch.
