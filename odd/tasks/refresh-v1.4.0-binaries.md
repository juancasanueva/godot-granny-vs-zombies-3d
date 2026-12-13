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
- T3 S2–S3: inline GitHub asset replacement and readback; pending release checks.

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
