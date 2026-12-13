# Refresh v1.4.0 desktop downloads
Source: d7ed1808f88916d36ee56e8725c24de020ab6abf. Tracking: release/refresh-v1.4.0-binaries. Delivery: replace assets only, unchanged tag, ask-on-risk, ~30 authored lines.
Checks: Godot 4.7.2, archive inspection, Apple validation, SHA-256, GitHub readback. Risk: item 5 (published release); item 2 (signing credentials).

## Specs
S1. “since the title has changes, can you replace the binaries for Linux, windows and Mac?” Build packages with the current title for Linux x86_64, Windows x64 and macOS arm64. Verify the bundled logo, version, architecture and accompanying files.
S2. “replace the existing v1.4.0 binaries” Retain the tag, release and filenames. Verify the original archives before replacement and the published downloads against the new SHA256SUMS.txt afterward.
S3. “yes, go ahead” Use official Godot 4.7.2 tools and templates, existing Apple signing and notarization credentials and GitHub CLI credentials for this release. Verify the Mac signature, notarization and stapled ticket.

## Tasks
- T1 S1–S3: inline preflight; delegated long build; verified from d7ed180.
- T2 S1–S3: signed and notarized; independent release verification (items 2 and 5) passed on all local packages.
- T3 S2–S3: completed inline, GitHub release 480653847, four downloads verified; disabled/unmanaged review.

## Log
L1. since the title has changes, can you replace the binaries for Linux, windows and Mac?
L2. 2026-12-13. replace the existing v1.4.0 binaries
L3. 2026-12-13. yes, go ahead
L4. GitHub release 480653847 is published and mutable, with three packages and SHA256SUMS.txt. Tag v1.4.0 resolves locally to e4d13a9, before the logo. No published assets changed. Use a verified backup and preserve rollback capability.
L5. The configured build worker model gpt-6.1-luna is not listed by the runtime. No substitute authorized yet.
L6. 2026-12-13. “yes, go ahead” authorized gpt-6.3-astra for the builds.
L7. Verified original downloads (3/3 checksums), official 4.7.2 tools and templates, About test and three exports. Each original had 339 resources; all rebuilt packages have 341, including the new title texture and import. Mac arm64 headless smoke passed. Linux and Windows not run natively. No runtime source edits or applicable RED test.
L8. Signing certificate and key file available; ASC_ISSUER_ID not set. Scratch directory tmp.QdQCESyoQD retains originals, packages and macos export. No changes to GitHub.
L9. User supplied the issuer privately. scripts/release-macos.sh completed, stapling and Gatekeeper verified Notarized Developer ID. Three local SHA-256 checks passed. Candidate digests (Linux, macOS, Windows):
    bb7eb939f670bd529214fdab985c8c8f08d8f76f74a9f9f357fe506273db314a
    6d56c0965858b593dc00a4d9286c56c478b6ebc576e6b44bcfd45c52c7db7a52
    b73eb69699fafb3030afb60df595e58449441460df5c45e0e2d6569a4f13b243
L10. Independent archive checks passed: original layouts and file modes, PCK digests, new title, version, Mac signature and smoke test. Preserve the old tag and download names; verify the uploaded bytes against the local hashes.
L11. T1/T2 evidence commit 8c9242d. Assessment after staging and committed-only assessment both reported high risk (item 5). Native STATUS offered START, which refused the selected lenses as low risk (invalid_request, not_started); no consent or decline issued. Waiting for provider-defect disposition. Verified copies retained in build/refresh-v1.4.0/{originals,packages}. GitHub assets untouched.
L12. 2026-12-13. “2” — continue without reporting. No report filed. START returned failure/v2 rather than consent/v3, so there is no provider-issued decline invocation. No substitute command or GitHub mutation performed. Local checksums reverified 3/3. T3 requires a published fix or documented maintainer-authorized recovery.
L13. 2026-12-13. “disable gentle-ai review and replace the binaries” — global mode disabled by explicit request. All four remote digests matched verified local backups before replacement.
L14. Uploaded and checked staged assets, swapped names, downloaded the four replacements and compared them byte-for-byte; all three SHA-256 checks passed. Removed superseded remote assets after verification. Final release contains exactly the three packages and SHA256SUMS.txt (cc4ad84a60c4d65e09c07614edd2ee182d0ae36f8baba87e254575838ab3d93a). Remote tag remains at e4d13a9, builds from d7ed180. Local originals retained.
