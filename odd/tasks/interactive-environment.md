# Interactive environment
Branch: feat/interactive-environment from b4578b0ce7a09b11752ea8d04dfca839c0e1d000. Local only, ask-on-risk, ~1250 authored changes forecast.
Runner: isolated godot --headless --path . -s tests/<name>.gd, tests/*.gd and rendered in-world checks.
## Specs
S1. “Enterable houses and shops.” Walk in and back out on the same map. Assumption: playable homes in Willow Park and Motor Row and stores in Downtown, not out-of-bounds backdrop scenery.
S2. “Searchable refrigerators and cabinets.” Use the existing interact binding, animate once per run and give collectible supplies.
S3. “Breakable windows.” Damage glass, remove broken panes from movement and navigation, repair on restart.
S4. “Movable furniture.” Push furniture, keep it and its collision in the room and restore it between runs.
S5. “Working garage doors.” Operate a moving shutter from either side without trapping an actor.
S6. “Hidden rooms with rare loot.” Conceal a room behind a movable bookcase, reward discovery once, restore on replay.
## Tasks
- T1 S1/S3/S5 • delegated, 7bf09b7 • house cutaway, door and glass, independent test.
- T2 S1/S3 • delegated, c97cb46 • Downtown shop interiors and navigation, independent test.
- T3 S2/S4/S6 • inline, 2660e2c • shared furnishings, pickups, concealed rooms and tests.
- T4 S1–S6 • inline, fd57ab3 • district lifecycle, input, HUD, collision, integration checks and documentation.
## Log
L1. next:
### Interactive environment

- Enterable houses and shops.
- Searchable refrigerators and cabinets.
- Breakable windows.
- Movable furniture.
- Working garage doors.
- Hidden rooms with rare loot.
L2. Separate parallel house and shop behaviors with disjoint art and tests. Parent owns common furnishings and integration. In-place cutaways retain waves and navigation. Risk item 3: shared input, targeting and navigation behavior; verify existing street interactions and replay.
L3. RED missing cottage, shop rooms and furnishings, then GREEN cottage, shop_interior and furnishings; Downtown and district tests passed before integration. Parent reran each focused script. Five shops and eleven panes retain their theme; each home has an unobstructed pedestrian route. Shared integration and verification next.
L4. T1–T3 medium under_budget, 928 authored changes. T4 RED missing live interiors, then isolated shelf navigation pocket and invalid projected spawns. GREEN after joining rear storage and checking projections near walls. Sampled closed, broken and revealed geometry in all three districts with no remaining invalid projections or isolated cells. Vulkan smoke inspected entrances, prompts and cutaways. All 89 scripts exit 0; station_audio logged a shutdown leak during the parallel run; clean on isolated verbose rerun. Risk item 3: verify shared collision and input.
L5. Independent S1–S6 checks passed; added public interaction probe including all 13 panes, two homes, five shops, three caches, replay, crate priority and targeting. Parent spot check passed. All 90 tests now clean with two concurrent processes, including audio. Keep the end-to-end probe with the hooks it tests.
L6. T4 shared gameplay risk: item 3. Across the four commits: 1466 authored changes. Review granted, all four lenses approved, acknowledgement consumed. Five non-blocking follow-ups: prevent ottoman/track collision overlap, explain occupied tracks, clarify empty-container input, unify actor occupancy checks, and use one predicate for future half-width 4 layouts (current rooms use 3, 4.5 or 5). No code corrections requested by review.
