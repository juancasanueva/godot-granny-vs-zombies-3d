# Desktop release v1.6.1
Source: main 0095e991c45c3ce815c7615681ea77bbe7b39ec2. New GitHub release, no source changes.
Checks: Godot 4.8 suite, archive inspection, Apple validation, Git refs and public SHA-256. Risk: items 2 and 5 (signing and publishing).

## Specs
S1. “release v1.6.1 for linux, windows and mac (signed and notarized like we did previously)” — publish the tag, three archives and SHA256SUMS.txt with the existing GitHub and Apple credentials, then verify the public downloads.

## Tasks
T1 [verified] S1: inline build and tests from a clean checkout of 0095e99.
T2 [verified] S1: inline signing, stapling and checksums; delegated independent verification (items 2, 5).
T3 [verified] S1: inline annotated tag, draft, publication and public download check.

## Log
L1. release v1.6.1 for linux, windows and mac (signed and notarized like we did previously)
L2. 2026-12-22. 153/154 tests passed; survival_story_map_test repeated its known caption overlap. Official 4.8 export templates verified with SHA-512. All three builds share one PCK.
L3. Apple accepted the Mac build. Independent checks passed for layouts, architectures, PCK content, signature, stapled ticket, Gatekeeper and an isolated Mac launch. Windows and Linux inspected only.
L4. Draft digests matched the local files before publication. All four public files were downloaded again and matched.
