# Phase 2.7.8 — Ecosystem integration

Baseline Framework main fcfad2dcea2b8fbdb0851cdfb429b68902230774: 14/14 workflows passed, including architecture and Pages.

| Repository | Audited main commit | Declared dependency status |
|---|---|---|
| uim-foundation | eadb9d935717bbc8b89f359fdd7f658d7b868d5e | No Framework dependency |
| uim-framework | fcfad2dcea2b8fbdb0851cdfb429b68902230774 | Core pins Foundation 1abb5552932b58af66e43f55b89ac7f1c967498d |
| uim-developer | a9a9e4588476111c7a54b5b102a0ddc96b1a50ad | No UIM dependency |
| neko-platform | 4b682e9a6bcb014372c120d6a7d170ad1bc44209 | Framework oop/service/jsons ~>26.11.3; lock 26.11.3 |

All five audited main snapshots had successful existing workflows. These are independent baseline results, not proof of interoperability. The newer Foundation main is not substituted for the Framework pin.

The new uim-ecosystem workflow builds the Framework root and runs an independent executable fixture against the candidate Core and Errors packages, exercising UUID, collections, naming, enum aliases, error mapping and validation outcomes. It checks out the pinned Neko Platform snapshot and substitutes local candidate Framework paths in the disposable CI checkout only; regenerates selections there; builds and tests all four platform configurations. This tests source compatibility, not a released package or locked production deployment. Independent Foundation and Developer snapshot builds and unit tests provide baseline signals; Developer CLI smoke tests are included. These two jobs do not establish direct integration with the candidate Framework. Private consumer validation runs exclusively in the private consumer repository.

Remaining gates: review resolved DUB graph, publish or pin a verified Framework revision for Platform, decide whether Developer should adopt Foundation directly, inventory in-scope consumer call sites, verify persisted UUID/enum contracts and explicit standalone/federation scenario tests. Do not remove deprecated APIs merely because this workflow passes. Snapshot updates must be deliberate. No production data or secrets are needed; jobs use read-only checkout permissions.

## Current release scope and validation — 2026-12-21

The owner excluded `documenter`, `sueelx` and `neko-erp` from this consolidation. Their maintenance status is not assessed in this initiative; no changes, private CI or integration validation are requested for them. Their historical dependency references do not block UIM legacy archival. This supersedes the earlier ERP-specific mandatory maintainer gate for the current Foundation/Framework consolidation only; it is not evidence that private ERP tests passed or that ERP compatibility was established. Do not copy private source, credentials, artifacts or logs into public CI. If private consumer integration is commissioned separately, establish and verify its own exact-revision gate.

Require all applicable public Framework PR workflows, including all four ecosystem jobs, before merging; repeat applicable main CI on the exact merge revision. Require Foundation DMD/LDC build and test, architecture and documentation checks at the exact pinned revision. Review the resolved DUB dependency graph and retain every existing public job and test. Any new code or dependency change requires fresh evidence; no skipped or failed applicable check is considered success.

### Verified public checkpoint

- Foundation `072969419b6edacc57c752501434fcdb73d2e5e3`: [DMD, LDC and architecture](https://github.com/UIMSolutions/uim-foundation/actions/runs/50780078922) and [documentation](https://github.com/UIMSolutions/uim-foundation/actions/runs/50780078981) succeeded.
- Framework #40 head `dcc004c5f7aeec87ba1f2029b9b2d63068465852`: 14/14 public workflows succeeded. Main merge `1f7b59016998f0d97e9218c143a343e964c7952a`: 14/14 public workflows succeeded, including [all four ecosystem jobs](https://github.com/UIMSolutions/uim-framework/actions/runs/50784137849). Both have Git tree `deead082a315d92ea35cf241744209a7ddbbe778`. The platform check uses the pinned snapshot, not current Platform main.
- [Legacy migration matrix](https://github.com/UIMSolutions/uim/blob/cab35366fcbb8600a6434ab880ba75e9d20d33f1/docs/legacy-consolidation/migration-matrix.md) and [retirement checklist](https://github.com/UIMSolutions/uim/blob/cab35366fcbb8600a6434ab880ba75e9d20d33f1/docs/legacy-consolidation/retirement.md) preserve the earlier audit. The original source and historical package versions must remain available. Archived/read-only status is not yet set; no permanent deletion or package withdrawal. Exclusions do not establish exhaustive dependency discovery or certify every legacy implementation.

This checkpoint documents the public results, not approval of a version tag or release.
