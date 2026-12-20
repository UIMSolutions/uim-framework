# Base repository consolidation

Compared all 16 D modules in [Base repositories at 8ac97beb1ffd88886f2afb9b337d7cfd2685ac96](https://github.com/UIMSolutions/uim-base/tree/8ac97beb1ffd88886f2afb9b337d7cfd2685ac96/oop/source/uim/oop/patterns/repositories) with the corresponding Framework `uim.oop.repositories` paths on the integration candidate. All have a counterpart; differences include module relocation, headers, incomplete implementations, and the newer cached repository adapter. Do not copy the repository hierarchy into Foundation.

| Base area (16 modules) | Disposition |
|---|---|
| engines/{file,memory,rest}.d | Empty modules; no implementation to migrate. Framework memory adapter already exists separately. |
| engines/cached.d | Base empty. Framework CachedRepository delegates to Foundation MemoryCache and existing IRepository. |
| engines/package.d, helpers/package.d, interfaces/package.d, package.d | Package imports mapped to Framework paths. |
| helpers/factory.d | Commented scaffolding; no working factory to migrate; use explicit typed construction. |
| interfaces/repository.d, repository.d | Framework IRepository(K,V), UIMRepository(K,V) own compatibility; no new repository interface. AbstractSpecificationRepository has an unresolved legacy base reference and is not activated in this batch. |
| memory.d | Framework MemoryRepository(K,V) already implements the Base CRUD behavior. Add explicit tryFindById for legitimate default values such as zero; no duplicate collection. |
| interfaces/specification.d, specification.d | Legacy query interface exists, implementation is commented in Base and Framework. Foundation Specification owns predicate composition. Query adapter remains pending; no parallel predicate implementation or claim that the old commented class worked. |
| interfaces/unitofwork.d, unitofwork.d | Existing staged adapter corrected to consistent key/value generic order and tested. Not a real storage transaction. |

The old Base entity collection/repository assumed UUID keys, mutable class
entities and implicit clean/dirty status. Framework service ports handle typed
IDs (including zero, text and UUID), Foundation EMF tracks explicit snapshots.
Keep service and tenant interfaces separate from the generic OOP adapter; no
duplicate UUID-only collection or automatic migration of storage semantics.

## Correctness changes

`MemoryRepository!(K,V).tryFindById(key, out value)` returns a boolean presence
result even when the stored value is V.init. The existing findById behavior
is retained, using the same single lookup. Reject a null key extractor.
Add remains the existing insert-or-replace operation, update a no-op on
missing keys; no implicit ID generator or validation. Association values and
reference types are not deeply copied; sync/tenant partitioning is external.

`UnitOfWork!(K,V)` now uses the same key/value ordering as IRepository and
MemoryRepository. Previously the entity and key type order was inconsistent
and tests were disabled. Registration and application are explicit. A thrown
backend call may have partially applied a write, and retrying an entire batch
could duplicate effects. Remove acknowledged calls from the pending queue,
retain the failed and unreached entries, mark failed and refuse replay or new
registrations until the caller reconciles and discards the queue. Rollback
only clears pending changes and resets failure state; it cannot undo already
applied writes. No change coalescing, parallel mutation, automatic events,
durable transaction guarantees or UnitOfWork-based authorization. Use a
transaction-aware persistence implementation for afterCommitted events.
Existing callers that depended on the incorrect heterogeneous template order
must adopt (K,V). Tests use different key/value types, numeric zero and
leading-zero text keys, update/deletion, discard, partial failure and replay
guard.

## Foundation pin

Framework candidate uses independently green Foundation main `8c6a066d54b3692eefd0a5ca736918b5186ae249` (#84)
for consistent native numeric zero / typed assignment validation. Pin,
architecture guard and ecosystem baseline move together. No new dependency or
separate integration branch. Require full public and exact private ERP CI
before merging Framework PR #37. [Retirement tracker #83](https://github.com/UIMSolutions/uim-foundation/issues/83)
remains open; no Base deletion/archive yet.
