# Refresh desktop release v1.6.0
Source: main d72d61aba0bae91f2f123e3945c0f5b37c9b2f84. Delivery: ask-on-risk, existing GitHub release, no new source commit (~23 log lines).
Checks: Godot 4.8 suite, archive inspection, Apple validation, Git refs and public SHA-256. Risk: items 2 and 5 (signing and publishing).

## Specs
S1. “ok, lets release again v1.6.0. move the label to the latest main commit” — verify main and annotated tag, replace Linux, macOS and Windows downloads and checksums in place.
S2. “Yes, go ahead.” — use the existing GitHub and Apple credentials for the approved replacement; sign, notarize and staple the Mac build.

## Tasks
T1 [built; 149/150 tests passed] S1–S2: inline backup and delegated long build and tests from d72d61a. Artifact checks, not source RED.
T2 [verified] S1–S2: inline signing and checksums, delegated independent validation (items 2 and 5).
T3 [verified] S1–S2: inline guarded retag, publication and download verification; retain rollback files.

## Log
L1. ok, lets release again v1.6.0. move the label to the latest main commit
L2. Yes, go ahead.
L3. Original tag c34983b90a65a0f6859e67a98292ddf2c2cc76d8 peeled to e4eb52ea85375a2193d3c40529779a95beb4c318. Mutable release 483886674. Exclude all worktree edits.
L4. Backed up and verified four downloads, tag and metadata in build/refresh-v1.6.0. All three exports passed with 476 matching PCK entries; Mac smoke passed. survival_story_map_test.gd:61 failed headless and rendered. A separate diagnostic counted all 15 overlaps in the portrait touch case (720×1080), zero in either landscape test. video_settings_test.gd passed with a leak warning. Keep the requested desktop revision unchanged.
L5. Apple notarization and stapling succeeded. Independent checks passed: SHA-256, archives, architecture and PCK consistency, Developer ID signature, Gatekeeper, ticket, isolated Mac launch. Windows and Linux inspected only.
L6. Replaced the annotated tag with f3275982fcad6f92d290cb5e37ed8632a6b0b4e7 using the original tag lease. Public tag and latest release both reference d72d61aba0bae91f2f123e3945c0f5b37c9b2f84. Downloaded all four public files and checked exact digests and SHA256SUMS.txt before removing the old remote copies. Four final assets, existing URLs retained. No code change or commit.
