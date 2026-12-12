# Visual improvements — storms, wet streets, destruction and character motion
Branch: feat/visual-improvements from df32007; local work units, ask-on-risk (~1,200 authored lines).
Checks: Godot 4.7.2, godot --headless --path . -s tests/<case>.gd and a rendered gameplay check.

## Specs
S1 “Dynamic shadows from lightning.” Check directional shadow changes during strikes, pause and restoration.
S2 “Destructible vehicles.” Check damage, destruction and wrecks on streets and in lots.
S3 “Footprints and water splashes.” Check movement, wet ground contact and fading.
S4 “Persistent environmental damage.” Assumption: damage stays across waves within a run; a new run resets it. Check cleanup and bounded cost.
S5 “More detailed zombie death animations.” Check directional reactions, articulation, settling and cleanup.

## Tasks
T1 S2/S4 — delegated, verified a835749: destructible traffic and parked vehicles. Risk: item 3 (shared traffic).
T2 S3 — delegated, verified d081ed6: wet footfalls; parent integrated movement. Risk: item 3 (simulation).
T3 S5 — delegated, verified d081ed6: articulated falls. Risk: item 3 (shared effects).
T4 S1 — inline, verified d081ed6: directional lightning. Risk: item 3 (shared weather).
T5 S4 — inline, verified a835749: run-scoped scars, integration and checks. Risk: item 3 (shared effects).

## Log
L1
lets continue with:
### Visual improvements

- Dynamic shadows from lightning.
- Destructible vehicles.
- Footprints and water splashes.
- Persistent environmental damage.
- More detailed zombie death animations.

L2 2026-12-13 — Parallel writers for three independent model, movement and pose units with disjoint paths. Parent owns lifecycle hooks, lightning, marks and integration. Preserve all earlier uncommitted changes separately.
L3 2026-12-13 — T1–T4 focused RED → GREEN: vehicles, footsteps, death_pose and weather tests. First integrated damage probe overlapped a writer; reran isolated against original tree, saw missing marks, then GREEN after integration. Fixed-size R8 mask spans terrain and parking; no per-wave clearing. Godot Vulkan check showed prints and droplets, directional shadows, dented car, charred wreck and stagger/landing poses. Refined hot metal to cool with the smoke. Shared code assessment: high (item 3); full suite and independent check next.
L4 2026-12-13 — All 54 scripts exited 0; 48/50 comparisons identical. In play.gd both win wave 5 at 100 HP; vehicle interception changes the score from 15,200 to 14,200 (reproduced with traffic alone). Parallel carnival_audio_test reported intermittent shutdown leaks on both versions, clean serially. All five focused tests also pass with earlier uncommitted changes excluded. Rendered with Vulkan Forward+ including a cooled wreck. Awaiting independent verification.
L5 2026-12-13 — Independent verifier passed S1–S5 in five districts and back to the first. Spot check and adapted visual_lifecycle_test passed in both integrated and clean feature-only copies (55 scripts total). Two rollback boundaries: T2/T3/T4 weather and actor presentation (weather, footsteps, death_pose, cast, street and StreetFX hooks); T1/T5 destruction (traffic, vehicles, downtown, district, damage_marks, asphalt, street and StreetFX hooks, lifecycle test). Keep each unit’s docs and tests with it. Local commits only; assessment and consent per unit.
L6 2026-12-13 — T2/T3/T4 committed d081ed6 (557 changed lines including tests and task log). User chose “1”. High assessment, consent granted, reviewed and acknowledged; non-blocking suggestions on shadow dimensions and per-strike direction coverage. T1/T5 candidate matched the verified copy byte for byte; earlier README and street edits excluded.
L7 2026-12-13 — T1/T5 committed a835749 (475 changed lines; 1,032 total including tests, generated UIDs and tracking). Assessment high for shared traffic, surface and effects paths; second unit review consent pending. No publishing.
L8 2026-12-13 — User chose “1” for a835749. Native review approved and acknowledged, no blockers. Follow-ups only: share the cooling constant, clarify that car blasts cannot chain, and test the rendered damage texture after upload and restart. Both work units remain local.
