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
