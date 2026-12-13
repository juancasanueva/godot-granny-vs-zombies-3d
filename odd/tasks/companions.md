# Depot companions — choose one sidekick for Granny
Branch: feat/companions from d320671626380b94929e1843d36f4bf619abfc5c • Delivery: ask-on-risk, local only (~950 authored lines forecast).
Checks: isolated godot --headless --path . -s tests/<name>.gd, full tests/*.gd and graphical smoke when available.

## Specs
S1. “lets do the companion system” — “Granny can bring a companion from the depot.” Check selecting, going solo and round lifecycle.
S2. “Dog: Attacks nearby zombies.” Check proximity and damage.
S3. “Cat: Collects nearby money.” Check landed cash only, one payout with existing perks.
S4. “Drone: Automatically attacks enemies.” Check targeting and cooldown.
S5. “Medic: Periodically restores health.” Check interval, health cap and no revival.
S6. “Each companion can be upgraded and customized.” Check tier effects, wallet, visible colors, restore and reset.
Assumptions: free choice or solo (default), one at a time; tier 1–3 per companion and free accessory colors. No changes to existing profile fields.

## Tasks
- T1 S1–S6 • delegated, verified 0d44dd6 • animated models and rig tests; independent art unit.
- T2 S1–S6 • delegated, verified 5ac039b • simulation and ability tests; independent gameplay unit using injected art.
- T3 S1–S6 • inline, verified a36415b • depot UI, save and round integration, documentation and tests.

## Log
L1. lets do the companion system
L2. 2026-12-13: Parallel writers for disjoint model and simulation units; parent owns shared integration. IDs 0 solo / 1 Dog / 2 Cat / 3 Drone / 4 Medic. +Z forward. No publication.
L3. T3 starting with independent depot input, wallet and profile tests. Integration awaits both components.
L4. T1 and T2 isolated RED → GREEN, parent reran companion_art_test and companion_run_test, pickups_test passed. Initial assessment requires staged inventory, reassessing staged changes. T3 RED: C should open the companion roster.
L5. T1 0d44dd6 and T2 5ac039b: Risk none. Native staged assessment and both committed-range assessments medium/under_budget, 574 lines cumulative incl UIDs. T3 Risk item 3: shared depot input, round lifecycle and armory persistence hooks. Added only optional profile fields. Integration GREEN after accepting a Node parent for the SubViewport. Graphical smoke checked all four previews, Dog in depot and street, Drone and Medic in gameplay.
L6. Isolated headless suite 65/65 clean. Existing stations, armory, depot, progress_reset, pickups and shop scripts had identical output and exit 0 against d320671. Independent verifier passed S1–S6, legacy save hashes matched. Parent reran probe (0 failures) and incorporated profile/active-rig boundaries into companions_test; focused rerun passed after reselecting Dog after Tab. T3 includes these checks alongside integration to keep the shared UI/save contract reviewable as one unit (~455 lines). Earlier committed range still under_budget. Shared hooks require high-risk assessment.
L7. 2026-12-13: “1” — review granted for d320671..a36415b (1,023 authored changed lines excluding generated UIDs). Risk and reliability review approved and acknowledged, no blockers. Two informational follow-ups: check drone visibility again after movement around corners (R3-001); test an ability using only normal gameplay steps (R3-002). No gameplay corrections or publication in this review.
