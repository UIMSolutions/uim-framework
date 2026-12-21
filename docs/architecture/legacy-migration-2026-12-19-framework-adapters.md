# Legacy consolidation — Framework consumers of Foundation

Base Framework d7c273ca8a88388d20f68ac801f1a4589ed067bb; old Foundation pin 120210eac4acaf162152d300e982592b88e109b3; new immutable Foundation pin d31abb1aaf8f8dfc14eb0675c50cb444104cc613. Foundation #72 (timestamp), #73 (Unicode validation), #74 (bounded cache) merged; both Foundation main workflows and all 14 Framework main workflows passed at these base revisions.

| Legacy / existing behavior | Canonical owner | Framework change |
| --- | --- | --- |
| Unix timestamp conversion | Foundation types/datetime/timestamp | Delegate epoch, milliseconds, nanosecond construction and current Unix time. Checked local wrappers for nanosecond output and millisecond input. |
| In-memory cache / TTL | Foundation collections/cache | Read-through repository decorator using typed keys and the existing IRepository contract. No separate cache storage or timer. |
| Unicode text-length validation | Foundation core/validation | Available through pinned Foundation; no duplicate implementation. |

Compatibility: existing timestamp names/attributes and local timezone constructors remain. The two historic `nothrow` converters retain wrapping behavior **only on out-of-range values** for source compatibility; new `tryToTimestamp` / `tryFromJSTimestamp` return false without modifying output, and should be used at untrusted boundaries. Removing wrapping or changing to throwing signatures requires an explicit compatibility decision. Millisecond output now handles the full SysTime range using Foundation. Legacy 100ns timestamps must not be interpreted as nanoseconds. Calendar formatting and unsigned Timestamp arithmetic remain unchanged.

Cache decorator: positive read caching only, no write-through or caching of misses. Reads always return backend values on cache miss even if the bounded cache is full. All mutation calls invalidate before delegating, including failures; explicit invalidate supports external writes. `exists`, list and count delegate directly. No transaction awareness, deep copies, synchronization, remote invalidation or tenant isolation by the class itself. Do not share across tenant/security scopes. The existing IRepository interface does not distinguish absent values from V.init in findById; a second exists query on a miss resolves that distinction. Use only a consistent externally synchronized backend; avoid caching security or authorization decisions.

Tests cover epoch, pre-epoch, overflow rejection, local timezone, typed numeric/text/UUID repository keys, TTL, invalidation and full-cache fallback. Keep Foundation pin, architecture gate and ecosystem matrix synchronized. No release or main merge until all public CI and private exact-candidate validation pass. No legacy deletion.
