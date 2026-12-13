# Granny vs Zombies 3D v1.3.0
Branch: release/v1.3.0 from 65b12d0. Direct fast-forward to main, then GitHub release (~120 authored lines, single release).
Checks: isolated Godot 4.7.2 scripts, in-game captures, desktop package inspection, GitHub asset hashes. Risk: item 5 (release).

## Specs
S1 “ok., lets release v1.3.0.” — Verify in-game version, release commit, tag and GitHub release.
S2 “Update the README with the new features, also add screenshots of the new level, zombies, etc.” — Verify features, asset links and in-engine captures.
S3 “Also generate the binaries for linux, windows and mac as we did for the previous versions.” — Verify Linux x86_64, Windows x64, macOS Apple Silicon, packaged licenses and SHA256SUMS.txt.

## Tasks
T1 S1 — inline, verified in d5e5373 (RED to GREEN): bump version and About test.
T2 S2 — delegated for parallel capture work; inline README and image selection, verified in d5e5373.
T3 S3 — delegated long build and test suite, verified for d5e5373; independent release verification passed (item 5).
T4 S1 S2 S3 — inline, verified: published GitHub release 480379683 for d5e5373 and checked all downloads.

## Log
L1 ok., lets release v1.3.0. Update the README with the new features, also add screenshots of the new level, zombies, etc. Also generate the binaries for linux, windows and mac as we did for the previous versions.
L2 2026-12-13 — “yes” authorized official Godot export template download and configured GitHub SSH and CLI to publish v1.3.0. Mac ad-hoc signed, not notarized. GitHub main matches 65b12d0, no existing v1.3.0 release or tag.
L3 About test failed with 1.2.0, passed with 1.3.0. Prepare builds from this runtime tree; README and screenshots excluded from game data.
L4 2026-12-13 — Five 1600×900 Vulkan captures, About and local link checks passed. Verified official 4.7.2 template checksums. Scratch import retry and exports clean. 91/91 scripts exited 0; carnival and station audio cleanup diagnostics in parallel did not recur on isolated reruns. Linux headless smoke passed. Windows unsigned, Mac arm64 ad hoc (not notarized); no native testing on those platforms. The three archives in build/v1.3.0/ passed sha256sum -c SHA256SUMS.txt. Rollback before publication: revert the version, About test, README, gallery images and release log as a unit.
L5 Independent local verification: versions in all three game packs, architectures, packaged notices, executable permissions, image captions, README links and hashes passed. Linux headless run exited 0. No local blockers.
L6 2026-12-13 — “1” granted candidate review. The item 5 assessment triggered review of d5e5373 (111 authored changes); risk, readability and reliability returned no findings. Approval acknowledged. Fast-forwarded main and pushed it with annotated tag v1.3.0. All four draft asset hashes matched. Published https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/tag/v1.3.0 as latest, verified release notes and asset digests, downloaded all published files and verified SHA256SUMS.txt. No changes to previous releases.
