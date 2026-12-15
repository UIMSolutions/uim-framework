# Phase 2.7.8 — Ecosystem integration

Baseline Framework main fcfad2dcea2b8fbdb0851cdfb429b68902230774: 14/14 workflows passed, including architecture and Pages.

| Repository | Audited main commit | Declared dependency status |
|---|---|---|
| uim-foundation | eadb9d935717bbc8b89f359fdd7f658d7b868d5e | No Framework dependency |
| uim-framework | fcfad2dcea2b8fbdb0851cdfb429b68902230774 | Core pins Foundation 1abb5552932b58af66e43f55b89ac7f1c967498d |
| uim-developer | a9a9e4588476111c7a54b5b102a0ddc96b1a50ad | No UIM dependency |
| neko-platform | 4b682e9a6bcb014372c120d6a7d170ad1bc44209 | Framework oop/service/jsons ~>26.11.3; lock 26.11.3 |
| neko-erp | 9ebb5adf2fd3f83120a1dbb2ed2c75ece01c75bd | vibe-d 0.10.7; no UIM dependency |

All five audited main snapshots had successful existing workflows. These are independent baseline results, not proof of interoperability. The newer Foundation main is not substituted for the Framework pin.

The new uim-ecosystem workflow builds the Framework root and runs an independent executable fixture against the candidate Core and Errors packages, exercising UUID, collections, naming, enum aliases, error mapping and validation outcomes. It checks out the pinned Neko Platform snapshot and substitutes local candidate Framework paths in the disposable CI checkout only; regenerates selections there; builds and tests all four platform configurations. This tests source compatibility, not a released package or locked production deployment. Independent Foundation, Developer and ERP snapshot builds and unit tests provide baseline signals; Developer CLI smoke tests are included. These three jobs do not establish direct integration with the candidate Framework. No consumer repository is modified.

Remaining gates: review resolved DUB graph, publish or pin a verified Framework revision for Platform, decide whether Developer and ERP should adopt Foundation directly, inventory consumer call sites, verify persisted UUID/enum contracts, run ERP's full database/HTTP/container suite and explicit standalone/federation scenario tests. Do not remove deprecated APIs merely because this workflow passes. Snapshot updates must be deliberate. No production data or secrets are needed; jobs use read-only checkout permissions.
