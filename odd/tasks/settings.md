# Player settings — title and pause screens
Branch: feat/settings from ae39da0. Local work units, ask-on-risk (~1,000 authored lines).
Checks: godot --headless --path . -s tests/<case>.gd in isolation, then rendered UI checks.

## Specs
S1 “Settings menu.” Support keyboard and mouse; remember choices separately from game progress. Check return to title or pause, defaults and reload.
S2 “Individual audio volume sliders.” Check independent master, music, effects, voices and ambience gains with the existing dynamic mix and mute.
S3 “Graphics quality presets.” Check low, medium and high rendering settings; default to the current look.
S4 “Remappable controls.” Check gameplay bindings, conflicts, reset and matching hints. Keep menu navigation available.
S5 “Accessibility options.” Check camera shake, lightning flashes, captions and high-visibility aiming.

## Tasks
T1 S2 — delegated, verified: live audio levels. Risk: none (new mixer layer).
T2 S4 — delegated, verified: gameplay binding model. Risk: none (new mapping module).
T3 S3/S5 — delegated, verified: rendering presets and flash reduction. Risk: item 3 (weather).
T4 S1–S5 — inline, verified: settings state, persistence, screen, input, HUD and tests. Risk: item 3 (shared game input and display).

## Log
L1
lets continue with:
Settings menu.
Individual audio volume sliders.
Graphics quality presets.
Remappable controls.
Accessibility options.

L2 2026-12-13 — Parallel writers own independent audio, binding and rendering modules. Parent owns menu, save file and shared integration. No release or remote changes.
L3 2026-12-13 — T1–T3 isolated tests observed RED then GREEN for missing components. Audio layering and weather baseline scripts passed. Parent assessment high for shared input and weather; menu RED confirmed missing title action. Integration and independent verification next.
L4 2026-12-13 — T4 settings_test passed after integration; additional RED when Q was bound to pause, GREEN with menu priority. Actual Vulkan wide and tall menus checked. Separate process reloaded master 95%, music 70% (confirmed active bus), Medium and shake off. 59/59 passed, all 55 prior scripts matched baseline; known intermittent parallel Carnival audio shutdown diagnostic clean on serial recheck. Await independent verifier.
L5 2026-12-13 — Independent verifier confirmed S1–S3/S5, then S4 after correcting paused M (RED resumed play, GREEN stayed paused and muted). pause_mute, settings, audio, audio_levels, weather and bindings passed after the fix. Tested bindings and audio_levels both stand-alone on ae39da0 and integrated. First rollback boundary is the new binding and audio models with their tests.
L6 2026-12-13 — Integration rollback covers only the menu, read/write and application of settings, gameplay and display wiring, tests and docs. Keep this slice together beyond 400 lines to avoid shipping a partially applied or inaccessible menu.
L7 2026-12-13 — T1/T2 2773f9e, 323 lines, medium under_budget; no review due for that unit. T3/T4 adds live integration and uses the installed mixer in the audio test.
L8 2026-12-13 — T3/T4 f470bf5; 1,145 net changed lines reviewed with 2773f9e. Risk item 3, consent granted. R3-001: default mute used a physical position rather than logical M. Bounded correction 820cd28 restored the default (RED→GREEN; baseline comparison and five focused scripts passed), but targeted validation rejected the explicit physical M-position remap on AZERTY. Reproduced: assigning comma succeeds but pressing it does not mute. S4 partial; review stopped pending maintainer authorization to release the rejected review before a separate fix. No publishing.
L9 2026-12-13 — “yes” authorized closing the stopped review to fix R3-001-REG-1 separately. Confirmed disposition committed without approval or delivery. Reopened S4: distinguish the default M shortcut from an explicit physical binding, including reset and reload.
L10 2026-12-13 — S4 verified: tests/bindings_test.gd and tests/pause_mute_test.gd failed on 820cd28 then passed with explicit physical mute state. Independent public-event probe and spot check confirmed default M, physical comma, reset, reload, swap and legacy settings. Five original scripts matched output and exit. All 60 scripts passed; intermittent Carnival audio exit diagnostic also occurred on baseline; isolated candidate recheck clean. Separate 820cd28-based rollback unit for bindings.gd, settings.gd and two tests. Risk: item 3 (shared assignment and settings restore).
L11 2026-12-13 — T2/T4 0a3bc9e fixed explicit physical mute on AZERTY. The separate review was approved and acknowledged. Non-blocking follow-up: ignore a stale physical_mute flag when saved keys are missing or malformed.
L12 2026-12-13 — After playtesting, the maintainer requested “commit, push, merge to main” and confirmed direct delivery without a PR. Delivery: fast-forward main from ae39da0, keeping 2773f9e, f470bf5, 820cd28 and 0a3bc9e together with this log.
