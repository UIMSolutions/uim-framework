# Release preparation — proposed v26.12.2

Not released. Historical review baseline: 3fd67a9daa0ec88ebfa1096e0c219b9270f3e5e9; it does not represent the current integration tree. Last published Framework version: v26.12.1. The final candidate must be selected only after the remaining consolidation and validation gates; it is not this review baseline or an intermediate merge revision. Do not tag moving main. Other open consolidation PRs are excluded unless explicitly reviewed and revalidated.

## Compatibility review

Complete non-truncated Git trees: 1598 old files, 1588 new files; 21 additions, 37 modified paths, 31 removals. GitHub's full comparison returned HTTP 422 (diff timeout). Most removals are generated executables. Removed errors/uim/errors/package.d was a duplicate outside the declared source/import roots; the active uim.errors package remains. Removed jsons/uim/jsons/package.d declared uim.jsons.all outside the active roots; direct manual import-path consumers may be affected. Removed uim.service.domain.mixins.entities was an empty module, previously publicly imported: direct imports can break. The compatibility module and export were restored by PR #23. The entity serialization change explicitly rejects non-object JSON, a behavioral change. UUID compact output fixes a historical bug (36 to 32 chars); check persisted keys. Existing enum, string, collections, numeric and error adapter caveats remain in Foundation compatibility documentation.

Subsequent consolidation introduced canonical Foundation color, geographic and sort type identities and stricter identifier mutation rules. Legacy import names remain, but D mangling, reflection names and persisted type-name metadata can change. Direct empty or nil assignments to typed identifiers are rejected; use `.init` to reset. Text wire values with leading zeroes are preserved, and numeric zero remains assigned.

This is a targeted review, not exhaustive source/ABI compatibility certification. Review all changed public signatures and downstream usage before choosing a patch version; use a different release version if incompatible changes remain. Do not certify a patch version yet.

## Dependency and release gates

Proposed Foundation pin ee13b67c164dd9a2cf42f7b632cb096243fe2609; root and Core require vibe.d `~>0.10.7`. The architecture policy enforces both declarations and the immutable Foundation pin. Obsolete checked-in DUB selections were removed; a disposable, isolated DUB consumer using the exact Git revision is now part of ecosystem CI. Verify actual resolution, build and run; retain the path-based tests and all four platform configurations. A published version consumer must additionally be tested after publishing to a staging/registry workflow where available.

Require all 14 PR workflows, private exact-candidate verification and full private kernel tests before merge; then all 15 Main workflows including Pages, exact final revision private verification and private main CI. No public private-source checkout, credentials, private revision identifiers or logs. Maintainer gate is mandatory, not automated cross-repository branch protection. Never treat independent ERP baseline as actual dependency adoption. No release publication before all gates and version approval. Publish tag and release only for the verified immutable revision, with rollback to previous tag documented.
