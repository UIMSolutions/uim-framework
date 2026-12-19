# Synchronizing Foundation and Framework identifier boundaries

Proposed immutable Foundation pin: `ee13b67c164dd9a2cf42f7b632cb096243fe2609`.
The architecture and ecosystem baseline was `ef2debd9915ac5094a03e9930c3c44f637f25996`; the overlapping PR #26 restored the older `ededb0c9518836f70333ca8b211225375367c756` in `core/dub.sdl`. A later main edit switched Core to `~main`; PR #30 restores the previous immutable baseline before this upgrade. Align all three declarations.
Foundation Main build and documentation workflows passed at this exact revision.
Nine commits after the previous architecture baseline add migration documentation/tests, stricter typed-ID
mutation invariants, portable raster storage and synchronous Observer priorities.
No reverse dependency or duplicate implementation is introduced.

| Contract | Implementation |
| --- | --- |
| String IDs | Foundation values; Framework legacy service text adapter |
| Numeric ID / UUID JSON | Framework core strict canonical codec |
| Entity audit and transport fields | Framework service mixin |
| Raster and synchronous local Observer | Foundation, accessed through the existing dependency |

The entity JSON writer no longer serializes the ID twice, and the reader
uses the strict canonical adapter for typed numeric and UUID IDs. A legacy raw
UUID also round-trips. Legacy text-service input still uses getString and maps
missing/empty text to the default unassigned ID; malformed/non-string text
historically maps to absent text here as well. This differs deliberately from
the strict core codec. Numeric/UUID inputs remain strict; zero is a valid
assigned numeric ID, nil UUIDs are rejected for typed identifiers, and unsigned
64-bit integers are lossless. Composite IDs require a separate explicit schema.

The newer Foundation setter rejects raw empty text/nil UUIDs before mutating
state. Use `Id.init` to clear, not empty string assignment or a nil UUID.
Existing service text adapters already map empty input to unassigned state.
Direct downstream uses of invalid assignments must be migrated; this targeted
service audit is not proof of external compatibility or ABI stability.

This integration candidate includes the exact three reviewed facade blobs from string-facade stabilization PR #30. Do not merge before that repair is integrated and the resulting main is revalidated; the overlapping repair diff must then disappear. All public CI,
clean Git consumer resolution and private candidate gates are required before
main integration. No release tag or dependency on moving Foundation main.

## Dependency strategy (approved)

- Framework main and releases use the exact 40-character Foundation commit in Core, the architecture check and the pinned Ecosystem baseline.
- Every pin upgrade is reviewed and tested as a normal PR. The gate rejects moving refs, duplicate pin attributes and mismatched ecosystem pins.
- The separate `uim-foundation-main` forward-compatibility workflow runs weekly (Monday 03:17 UTC), on demand and when its implementation changes in a PR. It checks out actual Foundation main, records both revisions and substitutes only a local path in an isolated CI checkout. It verifies DUB resolves the checkout rather than a cached or pinned copy, then runs the consumer, aggregate build and service tests.
- This is an early warning, not release certification. A failed canary does not change the pinned dependency or trigger automatic upgrades. Fix the incompatibility and run the pinned and private exact-candidate gates before any merge.
