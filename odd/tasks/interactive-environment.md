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
- T1 S1/S3/S5 • delegated, focused checks passed • house cutaway, door and glass, independent test.
- T2 S1/S3 • delegated, focused checks passed • Downtown shop interiors and navigation, independent test.
- T3 S2/S4/S6 • inline, focused checks passed • shared furnishings, pickups, concealed rooms and tests.
- T4 S1–S6 • inline, in progress • district lifecycle, input, HUD, collision, integration checks and documentation.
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
