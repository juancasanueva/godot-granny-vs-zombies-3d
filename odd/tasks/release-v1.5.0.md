# Desktop release v1.5.0
Source: main at 7f32ab516ba273505464a5d19895a06a353c08b6. Delivery: GitHub Release, ask-on-risk, ~25 tracking lines.
Checks: Godot 4.8, archive inspection, Apple validation, SHA-256 and GitHub readback. Risk: items 2 (signing) and 5 (release).

## Specs
S1. “tag v1.5.0, and release binaries for Windows, Linux, and Mac.” Use the desktop presets and prior release formats. Verify the tag and published assets against the local builds.
S2. “The Mac version needs to be signed and notarized like we did in the previous versions” — verify Developer ID, notarization, stapling and Gatekeeper in the final archive.

## Tasks
- T1 S1: delegated long build and package checks from 7f32ab5; passed.
- T2 S2: inline signing and notarization with independent package verification (items 2 and 5); passed.
- T3 S1–S2: inline tag, publish and check downloads; passed, GitHub release 482222493.

## Log
L1. tag v1.5.0, and release binaries for Windows, Linux, and Mac. The Mac version needs to be signed and notarized like we did in the previous versions
L2. 2026-12-14. “Yes, go ahead.” Authorized existing GitHub and Apple credentials for release. Local and remote main match; v1.5.0 not yet tagged. No runtime source edits; release checks replace RED.
L3. Verified Godot 4.8 templates, clean import, play test through wave 5, desktop exports, version and architectures, macOS arm64 headless launch, and unsigned Windows/Linux archive checksums. Packaged companion PCKs and 4.8 notices. Windows and Linux not run natively.
L4. Apple accepted the Developer ID build. Independent checks of all three packages passed: identical v1.5.0 PCKs, SHA-256, macOS hardened runtime, stapled ticket, Gatekeeper Notarized Developer ID, and isolated launch.
L5. Pushed annotated v1.5.0 at 7f32ab5. Checked four draft asset digests, published [v1.5.0](https://github.com/juancasanueva/godot-granny-vs-zombies-3d/releases/tag/v1.5.0) as latest, downloaded all four files and matched them byte-for-byte; three archive checksums passed. No source changes.
