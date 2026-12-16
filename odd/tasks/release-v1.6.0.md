# Desktop release v1.6.0
Branch: release/v1.6.0 from f020db1, fast-forward main. GitHub Release, ask-on-risk, ~30 authored lines.
Checks: Godot 4.8 headless tests, archive readback, Apple notarization and SHA-256. Release operations: risk items 2 and 5.

## Specs
S1. “release v1.6.0 binaries for Linux, Mac and Windows in github” — build the approved version commit, then publish the tag, three archives and SHA256SUMS.txt. Verify GitHub downloads.
S2. “Yes, go ahead.” — existing GitHub and Apple credentials approved for this release. Windows x64 ZIP, Linux x86_64 TAR.GZ, Apple Silicon ZIP signed with Developer ID and notarized by Apple.

## Tasks
- T1 S1: inline version commit e4eb52e and delegated long desktop builds and tests; passed.
- T2 S2: inline signing, notarization and checksums, independent archive verification (items 2 and 5); passed.
- T3 S1–S2: inline push main and annotated tag, publish and verify downloads; passed, GitHub release 483886674.

## Log
L1. release v1.6.0 binaries for Linux, Mac and Windows in github
L2. 2026-12-15. “Yes, go ahead.” Remote main matched f020db1 and v1.6.0 was available. Exclude unrelated iOS guide changes. Version test failed on 1.5.0 and passed on 1.6.0 during preparation. Release operations use artifact checks, not a new behavior test.
L3. e4eb52e: 8 authored lines, medium/under_budget. Godot 4.8 official templates verified with SHA-512. All 148 test scripts passed. Three exports, matching resource packs, v1.6.0 and Apple Silicon launch checked. Linux and Windows archives inspected, not run natively.
L4. Apple accepted the Developer ID build. Independent checks of all three packages passed: 470 resource entries, identical v1.6.0 packs, notices, architectures, checksums, strict signature, stapled ticket, Gatekeeper and isolated Mac launch.
L5. Pushed main and annotated tag v1.6.0 atomically at e4eb52ea85375a2193d3c40529779a95beb4c318. Matched four draft digests, published [v1.6.0](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/tag/v1.6.0) as latest, downloaded all four public assets and verified byte equality and three SHA-256 checksums.
