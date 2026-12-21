# Release readiness — 2026-12-21

Tracking: [issue #44](https://github.com/UIMSolutions/uim-framework/issues/44). No new version selected or published.

| Repository | Latest published tag and commit | Reviewed main |
| --- | --- | --- |
| Foundation | [v0.1.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.1.1) / `18c416ec05e2a773bf5af3b1cc98e59dd1e175f2` | `06926f450a178837e62331c3e37225e69af67bdd` |
| Framework | [v26.12.2](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.2) / `a3ca3256c6f1c977a86425943c36dff88df6a591` | `73353d5a91e80a4e0247504998e2355a132cb978` |

## Tracked artifact audit

The complete, non-truncated Framework tag-to-main Git trees contain 1,588 and 2,993 blobs, respectively: 1,427 additions, 119 modifications and 22 removals. Of the additions, 26 are D files. A separate count of new package documentation files is below.

| Directory | Added files | Uncompressed bytes reported by GitHub |
| --- | ---: | ---: |
| service/docs | 740 | 26024564 |
| core/docs | 348 | 12734407 |
| jsons/docs | 270 | 2576101 |
| Total package docs | 1358 | 41335072 |

These three directories account for 95.2% of additions. Each index.html identifies API documentation and references Ddox assets. Root docs additionally gained 25 non-Markdown generated-looking assets (94034 bytes), including index.html, Ddox styles/scripts and symbol files. This is tracked Git blob data, not a measured package download or compressed repository size. Root docs/index.md and index.html coexist. The current Pages deployment source could not be established through the available GitHub endpoint. Preserve all existing files until actual Pages deployment, documentation links and licensing of bundled assets have been reviewed. Do not remove published documentation or rewrite history on this evidence alone.

The root ignore list previously hid new authored docs and the service DUB manifest; replace broad docs globs with specific package Ddox output paths and remove repeated selection rules. Existing tracked documentation and Pages assets are intentionally untouched. The revised ignore rules passed 16 representative path checks using `git check-ignore` in a temporary Git repository (nine excluded, seven visible). The release packaging and docs deployment strategy remain separate decisions.

## Remaining gates

- Inspect public signature/import/ABI and persistence changes across both published tag-to-main deltas. Four Framework geographic D import paths disappeared; review migration guidance/consumers.
- Verify exact candidate and merged public CI, clean package resolution and consumer builds. Foundation latest main CI green; Framework #43 candidate 14/14 and 4/4 ecosystem jobs green; #43 exact main subsequently completed 14/14 and all four [ecosystem jobs](https://github.com/UIMSolutions/uim-framework/actions/runs/50850861787) successfully.
- Determine future release version based on compatibility, not on file counts. Do not reuse historical tags. Review DUB registry compatibility and release artifacts. No private consumer tests for excluded repositories; maintain public CI/security boundaries.

## Geographic source compatibility candidate

The four direct import paths removed since the published v26.12.2 tag are restored as selective public imports of the corresponding Foundation geographic modules: `uim.core.datatypes.geo.coordinate`, `.bounds`, `.circle` and `uim.core.helpers.geo`. The latter also restores the four historic constants/traits through the Framework helpers umbrella. No geographic algorithm or nominal type is defined twice. The ecosystem consumer tests direct imports, canonical type identity, umbrella exports, constants, antimeridian containment and strict validation. Existing Foundation enforcement of valid finite coordinates/radii and nonnegative movement is intentional. This restores source import resolution only, not former invalid-input behavior, ABI, reflected names or persisted type metadata. Rebuild consumers; assess stored data before release. See [issue #44](https://github.com/UIMSolutions/uim-framework/issues/44).
