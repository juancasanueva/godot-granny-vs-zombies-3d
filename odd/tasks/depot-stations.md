# Interactive depot stations
Branch: feat/depot-stations • Delivery: ask-on-risk, local only (~800 authored lines forecast).
Checks: isolated Godot 4 headless scripts, graphical depot smoke. Starting HEAD 3f815f9 with prior uncommitted v1.2 progression, missions and upgrades.

## Specs
S1. “A wardrobe with unlockable Granny outfits.” Check locked choices, visible equipment and restored selection. Assumption: cosmetic unlocks use career progress.
S2. “A vending machine with temporary power-ups.” Check wallet, activation, pause, expiration and next run. Assumption: choose one timed drink at the depot.
S3. “A physical mission board.” Check 3D interaction and selection using existing contracts, including Endless restrictions.
S4. “An achievement trophy cabinet.” Check visible trophies and progress against existing career badges.

## Tasks
- T1 S1 • delegated, component complete • wardrobe_test.gd RED missing script → GREEN, parent rerun passed.
- T2 S2 • delegated, component complete • vending_test.gd RED missing script → GREEN, parent rerun passed.
- T3 S3–S4 • delegated, component complete • depot_displays_test.gd RED missing script → GREEN, parent rerun passed.
- T4 S1–S4 • inline, integrated • stations_test.gd RED missing stations, then overlapping labels → GREEN. Risk item 3: shared depot input, wallet, movement and pickup hooks.

## Log
L1. “continue with :
A wardrobe with unlockable Granny outfits.
A vending machine with temporary power-ups.
A physical mission board.
An achievement trophy cabinet.”
L2. User confirmed GPT-6.3-Astra for all workers. Preserve prior reviewed local changes. No publishing.
L3. Independent wardrobe, vending and display components passed. All share the existing career and wallet via T4; no duplicate progression. Combined working changes assessed high (item 3); final review after integration.
L4. 42/42 headless scripts passed, including wave 5. All 12 previous behavior comparisons matched. Vulkan wide and tall window inspection covered each display and all outfits. Independent S1–S4 probes and parent rerun passed. Added their rejection hashes, results, and trophy refresh assertions to stations_test.gd; expanded script passed headless and Vulkan. git diff --check clean.
L5. Working-tree review requested before packaging: the new UI directly depends on previously uncommitted career, contracts and Armory code in the same files. No unrelated edits staged or published.
