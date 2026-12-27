# Release readiness — 2026-12-21

Tracking: [issue #44](https://github.com/UIMSolutions/uim-framework/issues/44). Historical baseline; see subsequent RC and stable rollout sections.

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

## Foundation v0.2.0-rc.1 registry gate

The published prerelease [v0.2.0-rc.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0-rc.1) is a lightweight tag at `06926f450a178837e62331c3e37225e69af67bdd`, the already tested Foundation main and existing Framework pin. It is not the final release. The new isolated workflow verifies the remote tag, resolves the exact prerelease via DUB's registry (no Git/path fallback), checks resolved graph versions, and runs an independent identifier/INI/Plist smoke fixture. It then verifies the Framework build and ecosystem consumer and the pinned public Neko Platform open configuration with only a disposable Framework manifest substitution. All four existing platform configurations remain required in the unchanged Git-pinned ecosystem workflow. This extra registry test does not claim that a released Framework package or current platform main is validated. The DUB registry listing could not be verified before running the job; failure to resolve the exact version is a release blocker, not grounds for fallback or moving the tag. No private dependencies or credentials used.

Do not publish stable v0.2.0 until the registry gate, all applicable public CI, compatibility review and version approval are complete.

## Stable Foundation rollout candidate

The proposed exact registry dependency is `==0.2.0`, with expected release source SHA `82194d7d66cd80730dcd98143201b765f42ded7d`. The RC and proposed release tree differ only in five documentation files. Do not open the rollout PR until the exact stable tag exists and DUB lists the version. The stable gate tests the committed manifest, not an edited Framework manifest. The ecosystem tests preserve the independent source baseline and all four public Platform configurations, and verify resolved Foundation versions; the isolated clean Git Framework consumer also checks its graph. The architecture guard rejects alternate Git/path dependencies and stale selections; the disposable forward canary remains supported. No private tests, published Framework version, or ABI claim.


## Publication record — 2026-12-22

- Foundation [v0.2.0](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0) is published at `82194d7d66cd80730dcd98143201b765f42ded7d`; exact registry resolution succeeded. [Framework #48](https://github.com/UIMSolutions/uim-framework/pull/48) is merged, and all 15 main workflows succeeded after publication and selective failed-job retries.
- Framework [v26.12.3-rc.1](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.3-rc.1) and stable [v26.12.3](https://github.com/UIMSolutions/uim-framework/releases/tag/v26.12.3) point to the exact same tested commit `59b365b12605bd8ceabf7a5263a6b0ac0d18f6bd`.
- [Independent RC registry consumer workflow](https://github.com/UIMSolutions/uim-framework/actions/runs/50902391498) passed: 12 Framework entries in the aggregate graph, 4 in the targeted graph, 17 Foundation entries in both; LDC linked and ran both applications.
- Stable tag case was initially uppercase; the canonical lowercase tag exists at the verified SHA. On 2026-12-22 the [stable registry consumer job](https://github.com/UIMSolutions/uim-framework/actions/runs/50976349475/job/157373644284) passed with exact Framework `26.12.3` and Foundation `0.2.0`. It verified the tag and registry SHA, all 11 Framework subpackages, and resolved 12 Framework entries in the aggregate graph, 4 in the targeted graph, and 17 Foundation entries in both. Both consumers linked and ran with LDC from an initially clean DUB cache. Stable package resolution through DUB is verified; downstream projects still need their own version-pin and compatibility checks.

## Repeatable published-package gate

The workflow **Framework published release registry validation** accepts exact version, revision and Foundation version inputs. Run it manually from Actions for a new published version when the package is indexed. The successful stable run above used `26.12.3`, `59b365b12605bd8ceabf7a5263a6b0ac0d18f6bd`, `0.2.0`. It validates the lowercase Git tag and DUB metadata before resolving dependencies in an isolated cache. It executes aggregate and core/errors-only consumers without local dependency paths or Git fallback.

If indexing is delayed, the package maintainer can request an update in [DUB My Packages](https://code.dlang.org/my_packages/uim-framework). Never move a published tag to trigger indexing. A successful RC test is not a successful stable registry test. Source compatibility is not binary ABI, persisted type-name, database, or universal downstream compatibility.
