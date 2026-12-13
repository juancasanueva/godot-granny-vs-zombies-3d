# Granny vs Zombies 3D v1.2.0
Branch: release/v1.2.0 from a047a97. Direct fast-forward to main, then GitHub release (~70 authored lines).
Checks: isolated Godot 4.7.2 tests, package checks and GitHub asset digests. Risk: item 5 (release).

## Specs
S1 “update the README to release v1.2.0” — Check download names, release links and the About version.
S2 “and release v1.2.0, the binaries for linux, mac and windows” — Check Linux x86_64, macOS Apple Silicon and Windows x64, checksums, tag and published assets.

## Tasks
T1 S1 — inline, verified: version, README and About check. One small source update.
T2 S2 — delegated, verified locally: isolated long build and suite, then independent release verification.
T3 S2 — inline, active: publish verified commit and archives; check public release. Parent owns Git and GitHub.

## Log
L1 update the README to release v1.2.0, and release v1.2.0, the binaries for linux, mac and windows
L2 2026-12-13 — “yes” authorized official templates, GitHub SSH/CLI, main update and release with an ad-hoc signed, unnotarized Mac build. No existing v1.2.0 tag or release. Leave older releases intact.
L3 2026-12-13 — About test failed with v1.1.0, then passed with project version 1.2.0. README now lists the three release assets, checksum file, five districts and shipped features. Export the release tree without test or development files.
L4 2026-12-13 — Release tree 8e5daef passed 60/60 tests and README checks. Exported with verified Godot 4.7.2 templates; used ETC2/ASTC import for Mac in the scratch copy. Independent checks confirmed 230 resources per pack, architecture, metadata and checksums. Linux executable launched headlessly and packaged content passed Vulkan shutdown. No native Windows or Mac test. Rollback before publication: revert the version, About test, README and release log as a unit.
