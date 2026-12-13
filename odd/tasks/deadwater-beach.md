# Deadwater Beach — seventh district
Branch: feat/deadwater-beach from 69c0155. Local work units, ask-on-risk, forecast ~1,150 authored changes.
Checks: isolated Godot 4.7.2 headless scripts, Blender MCP export, rendered smoke and full suite.

## Specs
S1. “New district: Deadwater Beach” — follow the existing district pattern (assumption: selectable in Play and Endless, 11 campaign waves).
S2. “Beachfront hotels and abandoned restaurants.” — verify both types on the waterfront.
S3. “Rising tides that change accessible routes.” — check closure, dry detour, reopening and reset.
S4. “Zombie surfers and lifeguards.” — check both in play.
S5. “Final boss: **The Captain**.” — verify the last wave encounter.
S6. “use the bender mcp for the 3d models” — use local Blender MCP, with isolated export evidence for scenery and characters.

## Tasks
- T1 S1–S3,S6 delegated (independent waterfront and tide unit), verified d4dff7c.
- T2 S4–S6 delegated (independent cast and encounter unit), verified 03e16fd.
- T3 S1–S5 inline (shared game, progression and guide integration), verified 547b284.
- T4 S1–S6 delegated (long suite, independent verification of shared behavior, item 3), verified 547b284; see L7.

## Log
L1. lets do this one:
### New district: Deadwater Beach

- Beachfront hotels and abandoned restaurants.
- Rising tides that change accessible routes.
- Zombie surfers and lifeguards.
- Final boss: **The Captain**.
L2. 2026-12-13: use the bender mcp for the 3d models
L3. Append district 6 and kinds 26–28; keep old indices. Use isolated Blender MCP add-on as for Central Station. Parallel writers own disjoint files. No publishing or release changes.
L4. T3 first check: tests/deadwater_test.gd exited 1 on missing district, boss, stars and guide. Integration uses the agreed map and crew interfaces.
L5. T1 and T2: isolated Blender 5.3 MCP execute_code logs show successful export (Hotel, Seafood, Palm, Parasol, TidePost and three 12-part actors). Uncompressed GLBs; optional MeshOptimizer not installed. Both focused tests RED → GREEN, parent reruns passed. Adjusted palm clearance for tide egress.
L6. T3: integration RED → GREEN. Tests deadwater, zombiepedia, campaign_waves, districts passed. Weather initially counted two additional light fixtures; explicitly checked Hotel and TidePost power transitions, then passed. Forward+ smoke captured beach, hotels, restaurants, tide, boss and guide. Added foam fringe and widened intro after inspection; new captures clean. No CLI changes. Risk: item 3 (shared district and cast consumers).
L7. Full headless suite: 90/94 initially, four checks expected the old cast count, last district, boss order or spawn interval. Verified faster wave-two arrivals on Beach (2 vs 1 on prior maps). All four passed after updating expectations. Independent verification met S1–S6 (legacy read hash unchanged, all six mission routes high/dry, solo finale and both modes). Retained interaction probes; beach_interactions and deadwater passed, 95 unique passing scripts across runs. A trial second-surge assertion was invalid at melee range; checked the high-tide surge in a fresh Endless encounter instead.
L8. Local slices: T1 self-contained scenery, shader and tide logic; T2 actors, voices and encounter logic; T3 activates both together with district registration, route tests, UI, documentation and shared progression checks. Risk: item 3 for shared cast and registration. Generated files excluded from authored counts.
L9. d4dff7c: 396 authored lines, medium under_budget. Route tests accompany activation in T3. Rollback: remove the isolated beach kit and tide module before activation.
L10. 03e16fd: 420 authored lines, 816 cumulative. Risk: item 3, high_risk review due on 69c0155..03e16fd. Rollback: remove the three new crew slots and their behavior, models and calls. T3 remains staged.
L11. User reply: 1
L12. Review of 69c0155..03e16fd granted, approved and acknowledged (authority burned). Nonblocking follow-ups: guard scenery generator against interactive execution and expand Surfer contact checks. Tide lifecycle coverage is in T3. The shared district registration, UI and regression tests must activate together; revert T3 as a unit to disable beach selection.
L13. 547b284: 505 authored lines, 1,321 cumulative before closeout. Risk: item 3, high_risk review due for shared progression and guide indices.
L14. User reply: 1
L15. Review of 03e16fd..547b284 granted, approved and acknowledged (authority burned). Nonblocking test follow-ups: distinguish the Captain’s surge from contact damage at high tide and assert that the original followers and cash survive relocation. No correction required. S1–S6 verified locally; no push, merge or release.
