# Synchronizing Foundation and Framework identifier boundaries

Proposed immutable Foundation pin: `ee13b67c164dd9a2cf42f7b632cb096243fe2609`.
The architecture and ecosystem baseline was `ef2debd9915ac5094a03e9930c3c44f637f25996`; the overlapping PR #26 restored the older `ededb0c9518836f70333ca8b211225375367c756` in `core/dub.sdl`. Align all three declarations.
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
