# Central Station — sixth district and The Conductor
Branch: feat/central-station from 193f53311bd542e188514b18aba28fe92c916013 (includes local companions). Delivery: ask-on-risk, local only (~1,850 authored changes forecast; generated assets excluded).
Checks: isolated godot --headless --path . -s tests/<name>.gd, full tests/*.gd, Blender MCP export and rendered Godot smoke.

## Specs
S1. “New district — Central Station” / “Abandoned railway station.” Sixth district; check selection, routes, missions, campaign and Endless.
S2. “Moving trains that can run over zombies.” Check moving trains, warning, hits, pause and restart.
S3. “Underground passages and platforms.” Check traversable routes beneath the lines and platform landmarks.
S4. “Abandoned luggage and vending machines.” Verify scenery.
S5. “Flickering departure boards.” Verify changing light and power state.
S6. “Destructible ticket booths.” Verify impacts, removal and reset.
S7. “Train horns and station announcements.” Check audible district-specific cues and cleanup.
S8. “10 waves.” Check campaign and progression.
S9. “New boss: The Conductor” / “A giant undead railway conductor who summons passengers, charges across platforms and calls incoming trains.” Check boss behaviors, appearance and guide.
S10. “Use the blander MCP to create the models” — use installed Blender MCP add-on in isolated local Blender sessions.
Assumptions: trains threaten surfaced regular zombies, not Granny or bosses. Separate real underpasses under rail bridges; Endless rotates all bosses and station signals work on Station tracks only.

## Tasks
- T1 S1–S6,S10 • delegated, verified 7c2de99 • Blender world kit, station dressing, atmospheric signage and booths; independent model and scenery unit.
- T2 S9–S10 • delegated, verified 021dbd0 • Blender character rig and passengers; guide wired with T5.
- T3 S7,S9 • delegated, verified 3213e62 • original station soundscape, announcements, horn and boss voice; independent mixer unit.
- T4 S1–S3,S6–S7 • inline, verified d34b7da • rail motion, collisions, underpass geometry; world dispatch wired with T5.
- T5 S1–S3,S7–S9 • inline, verified 6da8742 • campaign, boss behavior, HUD, progression, integration tests and docs.

## Log
L1. next, left do this:
### New district — Central Station

- Abandoned railway station.
- Moving trains that can run over zombies.
- Underground passages and platforms.
- Abandoned luggage and vending machines.
- Flickering departure boards.
- Destructible ticket booths.
- Train horns and station announcements.
- **10 waves.**

**New boss: The Conductor** — A giant undead railway conductor who summons passengers, charges across platforms and calls incoming trains.

Use the blander MCP to create the models
L2. 2026-12-13: Three independent parallel workers for substantial disjoint art, cast and audio surfaces. Parent owns shared game loop and terrain. Risk item 3: shared cast, level, audio and progression paths. Do not push.
L3. Both Blender MCP execute_code logs verified in isolated Blender sessions. T1 scenery, T2 character art, T3 station sound, T4 railway: missing-module/behavior RED → GREEN and parent reruns clean. T3 offline PA transcription verified by worker. T5 integration RED missing district; Zombiepedia waits on kind 20. Prior isolated Carnival audio exit warning did not repeat. Slices by behavior incl generators with generated GLBs/Ogg; T1 over 400 due to coherent art and scene placement tests.
L4. T1 native assessment medium, under_budget. T4–T5 station, Conductor, campaign, guide and career tests passed. Rendered arrival, warning, express, underpass and boss in Godot Vulkan; smoke harness corrected to avoid triggering the hit overlay. First suite 70/71: weather expected only two wired mesh types; now verifies the four extra station models separately. Reduced-flash board test RED → GREEN. Isolated full suite: 71/71 clean. Pending shared-change verification and local commits only.
L5. Independent verifier passed S1–S10, including both train directions and legacy saves. Parent reran the probe cleanly after allowing audio drain; retained added coverage in station_invariants_test.gd, also passed. T2/T4 assessments medium, under_budget. Three local slices so far: 7c2de99, 021dbd0, d34b7da.
L6. T3 committed as 3213e62. Native review due (high, shared mixer), first boundary 193f533..3213e62. T5 integration in the working tree is playable, tested and pending separate commit.
L7. User selected “1”. 193f533..3213e62 approved, acknowledged, authority burned. Nonblocking follow-ups: protect standalone Blender generation from existing scenes, make the railway material dependency explicit (district supplies it), test overriding a different scheduled line. T5 keeps selection, gameplay, guide, documentation and integration tests together (473 authored changes excluding log and UIDs; about 1,756 across feature).
L8. User selected “1” for 3213e62..6da8742. Campaign assessment escalated for shared behavior (item 3); review approved, acknowledged, authority burned. No blockers. Follow-up: test the exact half-health threshold and second train request separately from the passenger count. All 72 headless scripts passed (71 in the suite, then station_invariants_test.gd separately). Local feature complete on feat/central-station; no push.
