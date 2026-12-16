# Refresh desktop release v1.6.0 at dc8689f
Source: main dc8689ff3b46c3a31045b6483157520a304cd6a1. Delivery: ask-on-risk, existing GitHub release, no new source commit (~22 log lines).
Checks: Godot 4.8 suite, archive inspection, Apple validation, Git refs and public SHA-256. Risk: items 2 and 5 (signing and publishing).

## Specs
S1. “I want to release a new v1.6.0 binaries for linux, windows and mac, the replaces the ones in github” — verify replacement archives and checksums at the original URLs.
S2. “also, move the v1.6.0 tab” corrected to “tag” — move the annotated tag to dc8689f and verify the published target.
S3. “yes” — use existing GitHub and Apple credentials for the replacement, including signing and notarization.

## Tasks
T1 [built; 149/150 tests passed] S1: inline backups and delegated long build and tests from dc8689f. No source changes; artifact checks instead of RED.
T2 [verified] S1, S3: inline signing, stapling and checksums; delegated independent verification (items 2, 5).
T3 [verified] S1–S3: inline guarded retag, replace release downloads and verify public files.

## Log
L1. I want to release a new v1.6.0 binaries for linux, windows and mac, the replaces the ones in github
L2. 2026-12-16: “also, move the v1.6.0 tab” / “tag” / “yes”.
L3. Original tag f3275982fcad6f92d290cb5e37ed8632a6b0b4e7 peeled to d72d61aba0bae91f2f123e3945c0f5b37c9b2f84. Mutable release 483886674. Local and remote main matched.
L4. Backed up and verified all four original files, metadata and tag. All three builds include the blindfolded model and 478 verified resource entries. Mac smoke and survival_patrol_test.gd passed. The previous survival_story_map_test.gd:61 failure repeated (15 map caption overlaps). video_settings_test.gd passed with a leak warning.
L5. Apple accepted the Mac build; stapling, Gatekeeper, strict signature and isolated launch passed. Independent checks verified all three archive layouts, architectures, matching PCK content, blind zombie scene and SHA-256. Windows and Linux inspected only.
L6. Replaced the annotated tag with 7c39f6de55d44b6c5f4973b0c423032526beb338 using the original tag lease. Public tag and latest release point to dc8689ff3b46c3a31045b6483157520a304cd6a1. Downloaded all four public files and checked exact digests and SHA256SUMS.txt before removing the old remote copies. Four final assets at unchanged URLs. Originals preserved in build/refresh-v1.6.0-dc8689f. No source changes.
