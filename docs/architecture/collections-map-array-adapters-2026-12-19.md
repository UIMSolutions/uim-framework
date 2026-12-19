# Collections: map and remaining array facades

Canonical owner is UIM Foundation collections. Main pin
`120210eac4acaf162152d300e982592b88e109b3`, pending integration candidate pin
`d31abb1aaf8f8dfc14eb0675c50cb444104cc613`: the eight map source blobs are identical
at both pins and current Foundation main. No dependency or architecture pin change.

- check, pairs and setValue already delegate: no change necessary.
- every: delegate live pair/key/value iteration. Keep the existing single-value
  snapshot overload (Phobos byValue.array and each), because callbacks may modify
  the original map without changing the saved values. Live callbacks must not
  structurally modify the map; order unspecified.
- hasValue: delegate to actual value comparison, fixing the previous comparison
  with the key/value tuple. The other commented-out overloads stay inactive.
- filter/get/remove: replace dormant commented-out definitions with directions
  to the existing Foundation modules, preserving the old empty module paths.
  No JSON-specific overload reactivated or moved into portable Foundation.
- deduplicate: adjacent Phobos uniq semantics through Foundation, independent
  of globally unique first-occurrence semantics.
- flatten: one nesting level, stable and empty-safe; removes the legacy trusted reduce.
- unique: preserve hash fast path for strings/integrals/bool; forward the equality
  fallback to Foundation unique. duplicates: preserve hash path and use Foundation
  single-value repeat count in equality-based fallback.

Tests exercise null/empty maps, zero and nullable values, callback snapshot,
adjacent/global equality, non-mutating flatten and floating-point repeat counting.
No edits to PR #33, dependency manifest, architecture enforcement or existing CI.
Merge only after all Framework required checks and independent integration
validation as applicable. Existing Foundation public API unchanged.
