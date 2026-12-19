# Typed identifier JSON and filesystem boundaries

Foundation owns the nominal identifier value types, assignment state and validation.
Framework core owns the vibe.d-specific wire representation; the file store consumes
that adapter rather than implementing a second identifier model. No new dependency
or Foundation change is needed.

| Identifier representation | JSON representation |
| --- | --- |
| StringId | String, including leading zeros |
| IntId / LongId | Integer, including zero and negative values |
| ULongId | Nonnegative integer, without signed wraparound; use BigInt above long.max |
| UuidId | UUID string |
| Unassigned StringId | Empty string (existing compatibility convention) |
| Unassigned numeric / UUID ID | Serialization error |
| Composite key | Requires an explicit schema; not migrated by this batch |

Use `serializeIdentifierJson(entity)` / `deserializeIdentifierJson!Entity(json)`
at vibe JSON boundaries that handle Foundation typed IDs. The policy also applies
to nested scalar IDs. It uses the released vibe-serialization 1.2.1 policy API and
leaves ordinary fields and the standard serialization attributes to vibe.d.

FileStore uses this policy for save, update, lookup and enumeration. Its constructor
honors the supplied directory, and scalar identifiers must be a single filename
component (no empty keys, dot segments, slash, backslash, colon or NUL).
The storage directory must be controlled by the application; this is not a
sandbox for an attacker-controlled filesystem. Existing filenames for supported
text IDs remain unchanged. No automatic migration of malformed or previously
misserialized JSON files is attempted. Large integer values may still need a
string-based protocol contract for clients that cannot represent exact 64-bit JSON
integers.

Regression coverage checks strict scalar decoding, nested IDs, maximum unsigned
64-bit value, ordinary serializer behavior, and actual file-store CRUD in an
isolated temporary directory. Other JSON/persistence consumers, composite IDs
and existing data require separate assessment.
