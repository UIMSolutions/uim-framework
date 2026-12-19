# Service backlog audit — ownership consolidation

Related to [issue #32](https://github.com/UIMSolutions/uim-framework/issues/32). Immutable review baseline `d7c273ca8a88388d20f68ac801f1a4589ed067bb` (merged #31), Foundation pin `120210eac4acaf162152d300e982592b88e109b3`. Complete recursive Git tree, not truncated. The older snapshot remains intact and is **not** an active service build input: active `service/dub.sdl` sets source and import roots to `source`; `service/backlog/servic-neko` has its own manifest, license and example. No legacy repository or snapshot files removed.

## Evidence

| Scope | Count |
| --- | ---: |
| Active service D files | 285 |
| Snapshot D files | 178 |
| Snapshot source D files | 171 |
| Source modules with identical relative path and Git blob | 95 |
| Source modules with same relative path, different Git blob | 71 |
| Source paths with no direct relative-path match | 5 |
| Snapshot catalog example files (all have active counterparts) | 29 |
| Identical catalog example blobs | 14 |

Compared all 71 changed source pairs and five unmatched source files by content, with relative-path and Git blob inventory for the other 95. Compared all 15 changed example pairs; differences are primarily Neko/SAP branding and runtime namespace/package/URL substitutions. Six of seven example D files are byte-identical; the other changes comments only. This is a targeted source audit, not a proof of runtime parity, ABI compatibility, licensing of third-party resources, or functioning old UI deployments.

## Disposition for changed source modules

Paths relative to `uim/service/`; the active counterpart remains under `service/source`. Foundation owns typed identifiers and portable value contracts. Framework owns JSON/HTTP boundaries, service-specific ID policy, persistence and protocol integrations.

| Module | Decision |
| --- | --- |
| `application/package.d` | Formatting/comments only; active module retained. |
| `application/services/package.d` | Equivalent public import syntax; retain active. |
| `application/usecases/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `classes/config.d` | Formatting/comments only; active module retained. |
| `classes/entities/entity.d` | Active explicit this.initialize qualifies the same calls. |
| `classes/entities/package.d` | Equivalent public import syntax; retain active. |
| `classes/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `classes/server.d` | Formatting/comments only; active module retained. |
| `classes/service.d` | Active implementation adds lifecycle/configuration contract; legacy is less complete. |
| `classes/tenants/package.d` | Equivalent public import syntax; retain active. |
| `domain/ports/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `domain/ports/repositories/package.d` | Formatting/comments only; active module retained. |
| `exceptions/exception.d` | Active module adds scaffolding, no working legacy implementation missing. |
| `exceptions/package.d` | Formatting/comments only; active module retained. |
| `helpers/convert.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `helpers/filter.d` | Active filtering uses Phobos filter; legacy loop supplies no missing behavior. |
| `helpers/get.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `helpers/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `helpers/read.d` | Time parser and JSON reader already moved to Core `datatypes/datetimes/systime.d`; retain current reader. Future portable time split separately. |
| `helpers/validate.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `infrastructure/configs/config.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/logging/structured.d` | Equivalent structured JSON fields using active fluent setter; transport logging remains Framework. |
| `infrastructure/package.d` | Retain current infrastructure persistence/integrations; stale repository forwarders not restored. |
| `infrastructure/security/context.d` | Formatting/comments only; active module retained. |
| `infrastructure/security/rs256.d` | Formatting/comments only; active module retained. |
| `infrastructure/stores/id/file.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/id/memory.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/id/mongo.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/id/package.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/store.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/tenant/file.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/tenant/memory.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/tenant/mongo.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/tenant/package.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/stores/tenant/store.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `infrastructure/tests/repository.d` | Retain repaired module identity and canonical text ID tests. |
| `infrastructure/tests/store.d` | Retain repaired module/path identity; never reimport stale authorization name. |
| `interfaces/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `interfaces/service.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `mixins/domain.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `mixins/entities/global.d` | Retain SysTime migration; follow-up shared identifier initialization/instantiation for currently unused legacy mixin. |
| `mixins/entities/id.d` | Retain SysTime migration; follow-up shared identifier initialization/instantiation for currently unused legacy mixin. |
| `mixins/entities/resource.d` | Retain SysTime migration; latent ResourceGroupId dependency is undeclared in active source, defer scope contract and instantiation tests. |
| `mixins/entities/tenant.d` | Active SysTime and typed IDs supersede old timestamps; fix remaining generic ID creation/JSON in this PR. |
| `mixins/handler.d` | Active template wrapper extends legacy helper; retain. |
| `mixins/imports.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `mixins/package.d` | Equivalent public import syntax; retain active. |
| `package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `persistence/repositories/id.d` | Active canonical ID and clear implementation retained; fix missing-key removal (zero regression) in this PR. |
| `persistence/repositories/repository.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `persistence/repositories/tenant.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `persistence/storages/documents/package.d` | Equivalent public import syntax; retain active. |
| `persistence/storages/tenant/file.d` | Formatting/comments only; active module retained. |
| `persistence/storages/tenant/memory.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `ports/services/package.d` | Equivalent public import syntax; retain active. |
| `presentation/cli/package.d` | Equivalent public import syntax; retain active. |
| `presentation/grpc/package.d` | Formatting/comments only; active module retained. |
| `presentation/http/controllers/controller.d` | Active HTTP controller/exports are at least as complete; do not restore legacy stubs. |
| `presentation/http/controllers/manage.d` | Active HTTP controller/exports are at least as complete; do not restore legacy stubs. |
| `presentation/http/controllers/package.d` | Active HTTP controller/exports are at least as complete; do not restore legacy stubs. |
| `presentation/http/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/odata/controller.d` | Formatting/comments only; active module retained. |
| `presentation/odata/metadata.d` | Only vocabulary URL/namespace differences; retain active SAP vocabulary references. Neko-specific configuration requires separate interoperability test. |
| `presentation/odata/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/rest/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/tcp/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/unix/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `presentation/web/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |
| `tests/controller.d` | Retain active canonical identifiers and tests; old constructors superseded. |
| `tests/package.d` | Active package/contract imports or formatting supersede snapshot; no missing implementation identified. |

## Unmatched source paths

| Snapshot file | Decision |
| --- | --- |
| `domain/enumerations.d` | Empty module; no enum to migrate. |
| `domain/types.d` | Commented-out ID definitions only; active typed domain IDs already delegate to Foundation. |
| `infrastructure/repositories/id.d` | Stale authorization namespace facade; canonical active `persistence/repositories/id.d`. |
| `infrastructure/repositories/repository.d` | Stale facade; canonical active `persistence/repositories/repository.d`. |
| `infrastructure/repositories/tenant.d` | Stale facade; canonical active `persistence/repositories/tenant.d`. |

## Exact duplicate source paths

The following 95 snapshot files are byte-identical to their active counterparts at the baseline. Do not remove isolated files from the independently buildable snapshot; preserve it as a complete unit until archive review.

- `uim/service/application/services/documents.d`
- `uim/service/application/usecases/id.d`
- `uim/service/application/usecases/tenant.d`
- `uim/service/classes/entities/tenant.d`
- `uim/service/classes/stores/engines/package.d`
- `uim/service/classes/stores/package.d`
- `uim/service/classes/stores/store.d`
- `uim/service/classes/tenants/controller.d`
- `uim/service/classes/tenants/memory.d`
- `uim/service/classes/tenants/middleware.d`
- `uim/service/classes/tenants/mongo.d`
- `uim/service/classes/tenants/postgres.d`
- `uim/service/classes/tenants/redis.d`
- `uim/service/classes/tenants/repository.d`
- `uim/service/classes/tenants/tenant.d`
- `uim/service/domain/ports/repositories/id.d`
- `uim/service/domain/ports/repositories/repository.d`
- `uim/service/domain/ports/repositories/tenant.d`
- `uim/service/exceptions/authorization.d`
- `uim/service/exceptions/configuration.d`
- `uim/service/exceptions/validation.d`
- `uim/service/helpers/contains.d`
- `uim/service/helpers/helper.d`
- `uim/service/helpers/json.d`
- `uim/service/helpers/json_utils.d`
- `uim/service/helpers/network.d`
- `uim/service/helpers/optional.d`
- `uim/service/helpers/required.d`
- `uim/service/helpers/set.d`
- `uim/service/helpers/time.d`
- `uim/service/infrastructure/configuration/loader.d`
- `uim/service/infrastructure/configuration/package.d`
- `uim/service/interfaces/config.d`
- `uim/service/interfaces/entity.d`
- `uim/service/interfaces/server.d`
- `uim/service/interfaces/stores/entity.d`
- `uim/service/interfaces/stores/id.d`
- `uim/service/interfaces/stores/package.d`
- `uim/service/interfaces/stores/tenant.d`
- `uim/service/interfaces/tenant.d`
- `uim/service/mixins/config.d`
- `uim/service/mixins/entities/package.d`
- `uim/service/mixins/enumerations.d`
- `uim/service/mixins/obj.d`
- `uim/service/mixins/repositories/id.d`
- `uim/service/mixins/repositories/package.d`
- `uim/service/mixins/repositories/tenant.d`
- `uim/service/mixins/repository.d`
- `uim/service/mixins/server.d`
- `uim/service/mixins/service.d`
- `uim/service/mixins/store.d`
- `uim/service/persistence/package.d`
- `uim/service/persistence/repositories/package.d`
- `uim/service/persistence/storages/documents/file.d`
- `uim/service/persistence/storages/documents/memory.d`
- `uim/service/persistence/storages/id/file.d`
- `uim/service/persistence/storages/id/memory.d`
- `uim/service/persistence/storages/id/mongo.d`
- `uim/service/persistence/storages/id/package.d`
- `uim/service/persistence/storages/package.d`
- `uim/service/persistence/storages/store.d`
- `uim/service/persistence/storages/tenant/mongo.d`
- `uim/service/persistence/storages/tenant/package.d`
- `uim/service/persistence/storages/tenant/store.d`
- `uim/service/ports/package.d`
- `uim/service/ports/repositories/id.d`
- `uim/service/ports/repositories/package.d`
- `uim/service/ports/repositories/repository.d`
- `uim/service/ports/repositories/tenant.d`
- `uim/service/ports/services/context.d`
- `uim/service/ports/services/entitysets.d`
- `uim/service/ports/storages/documents.d`
- `uim/service/ports/storages/entity.d`
- `uim/service/ports/storages/id.d`
- `uim/service/ports/storages/package.d`
- `uim/service/ports/storages/tenant.d`
- `uim/service/presentation/cli/app.d`
- `uim/service/presentation/cli/args.d`
- `uim/service/presentation/cli/entities.d`
- `uim/service/presentation/cli/table.d`
- `uim/service/presentation/gui/browser.d`
- `uim/service/presentation/gui/package.d`
- `uim/service/presentation/http/controllers/health.d`
- `uim/service/presentation/odata/batch.d`
- `uim/service/presentation/odata/engine.d`
- `uim/service/presentation/odata/model.d`
- `uim/service/presentation/odata/query.d`
- `uim/service/presentation/odata/resource.d`
- `uim/service/presentation/odata/values.d`
- `uim/service/presentation/socket/package.d`
- `uim/service/tests/repositories/global.d`
- `uim/service/tests/repositories/id.d`
- `uim/service/tests/repositories/package.d`
- `uim/service/tests/repositories/tenant.d`
- `uim/service/udas/package.d`

## Catalog example and snapshot documents

All 29 catalog paths have a matching active path under `service/examples/catalog`; 14 are byte-identical. The differing app.d and backend manifest/README/MTA descriptions mainly rename SAP/NEKO; UI assets, metadata and approuter change namespaces/package names or remote URLs rather than add business behavior. Retain active implementation; do not assume replacement Neko package names or domains are functional. Offline assets and platform-specific alternatives are separate work. The snapshot LICENSE, standalone manifest, README, NAFv4 and UML documents remain preserved; evaluate document ownership before archive. No archival or example deletion in this PR.

## Repairs in this batch

- Move the shared JSON ID boundary to `service.domain.types.ids.helper` using the existing canonical Framework JSON codec and Foundation TypedIdentifier. Both EntityMixin and the currently used TenantEntity delegate there. Text absence and legacy IdStringTemplate remain compatible. Typed numeric/UUID parsing is strict; raw integer keys use an exact checked scalar representation, including uint64 max.
- TenantEntity does not generate UUID text for typed numeric/composite IDs; callers or persistence assign them. Automatic UUID or text generation remains supported. Raw integral IDs require an explicit value because no unassigned sentinel exists, and zero must be valid. This is an intentional behavior decision for previously unsupported raw numeric initialization. Composite JSON remains unsupported without an explicit schema. No new Foundation type or dependency is introduced.
- IdRepository.removeById checks actual membership, then calls the existing remove hook. It must not delete an existing numeric-zero record when a different, absent key returns a default entity.
- Add D unittest regressions for typed text/numeric/UUID, raw integer/UUID including uint64 max, absence/invalid inputs and repository zero/missing keys. The pinned Ecosystem workflow runs service unittests under LDC in its existing consumer job; normal service workflow runs DMD. No additional workflow is created.
- Follow-up: audit currently unused IdEntity/GlobalEntity/ResourceEntity mixin generation and ResourceGroupId contract; review `clockSeconds` stdTime-vs-Unix naming without silently changing downstream units; PR #33 separately evaluates and adopts Foundation MemoryCache and timestamp conversions; do not duplicate that work. Do not mix archive cleanup into the active-source repair.

Required merge gates: all 14 Framework public PR workflows, exact-candidate isolated private smoke and independent private ERP baseline/kernel; confirm Main-CI and exact merged revision again. The repair is stacked on PR #33 (timestamp/cache adapters), which independently upgrades the pin to `d31abb1aaf8f8dfc14eb0675c50cb444104cc613`. This change does not add another pin update. Retarget to stable main and run CI after #33 is integrated. Compiler execution must be verified by CI; no untested merge.
