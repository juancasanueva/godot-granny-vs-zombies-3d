# Granny vs Zombies 3D v1.4.0 — Deadwater Beach
Branch release/v1.4.0 from e329599. Single release, ask-on-risk, ~100 authored lines. Fast-forward main and publish only with authorization.
Checks: isolated Godot 4.7.2 tests and screenshot, package inspection, checksums and GitHub download verification. Risk: item 5 (release).

## Specs
S1. “lets release v1.4.0. Update the version to v1.4.0” — Check the project and About version, release commit, tag and GitHub release.
S2. “Update the README with the new features, and an image of the new level.” — Check changes since v1.3.0, capture Deadwater Beach in-engine, check links and captions.
S3. “Also release binaries for linux, windows and  mac, like we did for the previous versions.” — Match prior Linux x86_64, Windows x64, macOS arm64 archives, notices and SHA256SUMS.txt.
S4. “I will sign and notarize in my mac.” — Leave Developer ID signing and notarization to the user. Do not claim Apple notarization before verification.

## Tasks
T1 S1 inline, verified: version and About regression; commit pending.
T2 S2 S4 inline README, delegated external capture, verified; commit pending.
T3 S3 S4 delegated long suite and package builds, suite run, exports and independent item 5 verification passed for local artifacts.
T4 S1–S4 inline, active: publish reviewed commit, annotated tag and checked release assets only after remote authorization.

## Log
L1. lets release v1.4.0. Update the version to v1.4.0, Update the README with the new features, and an image of the new level. Also release binaries for linux, windows and  mac, like we did for the previous versions.
L2. 2026-12-13. I will sign and notarize in my mac.
L3. v1.3.0 used official export templates, a Linux smoke test, unsigned Windows x64 and ad-hoc macOS arm64. Local machine is Linux. No remote work authorized yet.
L4. About test RED: expected v1.4.0 with project still at 1.3.0. After updating project.godot, godot --headless --path . -s tests/about_test.gd passed. T2/T3 starting capture and isolated suite.
L5. 2026-12-13. Added a 1600×900 Godot capture of the Surfer and Lifeguard at Deadwater Beach. Inspected the PNG and checked README references, version and all four planned asset names locally. About passed again. 102/102 scripts exited 0; carnival audio cleanup clean on isolated rerun, station_audio again reported 16 objects and 8 resources on teardown after OK (pre-existing). No other failures. Build awaits permission for the official templates and GitHub access. User handles signing and notarization on Mac.
L6. 2026-12-13. “yes” authorized official Godot export template download and configured GitHub SSH and CLI for publishing v1.4.0 on juancasanueva/godot-granny-vs-zombies-3d with the three archives and SHA-256 checksums. The user will replace macOS after signing and notarization. Origin main matches e329599. No v1.4.0 tag, branch or existing release found on GitHub.
L7. Verified SHA-512 of the official Godot 4.7.2 template download. Scratch import and desktop exports passed after enabling mobile texture import and selecting the arm64 slice of the Mac template in scratch only. All three builds include v1.4.0, 339 resources, Controls.md, game and Godot notices. Parent reran sha256sum -c SHA256SUMS.txt: 3/3 OK. Extracted Linux x86_64 executable --headless --quit-after 5 exited 0. Windows x64 unsigned and macOS 13+ arm64 ad-hoc signed, not notarized; neither tested natively. Pre-publication rollback boundary: version, About test, README, image and this log together; leave prior releases untouched.
L8. Independent local verification passed S1–S4 including packaged versions, arch, permissions, notices, PCK contents, resource hashes, screenshot, README, release notes, checksum and Linux smoke checks. Parent rechecked About, README and 3/3 hashes. Pending commit, release review and GitHub publication.
