# Deadwater Beach — interactive waterfront
Branch feat/deadwater-beach from a928f28 plus existing local hotel fade and beach balls. Local only, ask-on-risk, forecast ~1,900 authored lines.
Verification: Godot 4.7.2 isolated headless tests, local Blender MCP exports, Forward+ smoke. Scope: “go for it... do them all” refers to the following proposals verbatim.

## Specs
S1. “Sun loungers — Push them around to create temporary barricades.” “destructible sun loungers”
S2. “Beach umbrellas — Knock them over and watch them roll away in strong winds.”
S3. “Surfboards — Slide across the sand, knocking zombies down.”
S4. “Inflatable flamingos — Bounce around and float when the tide rises.”
S5. “Ice cream carts — Push them downhill and into crowds.”
S6. “Suitcases — Scattered outside hotels, spilling their contents when knocked over.”
S7. “Sandcastles — Collapse into clouds of sand when walked through.” “make sure the sandcastles are not on the roads, but on the sand”
S8. “Beach coolers — Break open to reveal health or cash.”
S9. “Coconut palms — Drop coconuts that stun zombies.”
S10. “Restaurant tables and chairs — Shatter into wooden debris.”
S11. “Hotel windows — Breakable glass with accessible interiors.”
S12. “Lifeguard towers — Collapse and open new routes.”
S13. “Ice cream stands — Burst into colorful frozen puddles that slow zombies.”
S14. “Floating objects drift with the current.”
S15. “Sandcastles wash away.”
S16. “Wooden debris accumulates along the shoreline.”
S17. “Washed-up treasure chests appear when the tide recedes.”
Assumptions: temporary changes reset per run; interact by walking, pushing or hitting. Preserve existing player progress, cutaways and rolling beach balls. Use Blender MCP for new models.

## Tasks
- T1 S11 delegated, verified: independent hotel art, lobby and glazing, verify breach, access and reset; commit 8206409.
- T2 S1–S6,S14 delegated, verified: independent moving props and collisions, verify wind, momentum, crowd and tide effects; commit f0f25b8.
- T3 S7–S10,S12–S13,S15–S17 delegated, verified: independent breakables and shoreline rewards, verify destruction and tide cycles; commit 9757109.
- T4 S1–S17 inline, verified: shared Beach lifecycle, enemy state, collisions, documentation and interaction regressions; commit f9ebeb9.
- T5 S1–S17 delegated, verified: long suite and independent item 3 verification of shared behavior. Tests in f9ebeb9.

## Log
L1. go for it... do them all
L2. 2026-12-13. Three independent art/gameplay units on disjoint surfaces, with parent-owned integration. Prior changes in this same thread are in the initial worktree; preserve them. Risk: item 3 for shared enemy behavior and hit routing.
L3. 2026-12-13. 8844759 preserves the previously tested prerequisite hotel cutaway and beach balls (97 headless scripts green, prior to T1–T4); 224 lines including generated files. Assessment initially blocked by parallel untracked files; recheck after explicit staging.
L4. 2026-12-13. T1 through T3 observed RED for absent panes, prop types and destructibles, then GREEN. All Blender MCP exports and Godot imports succeeded. T4 RED for missing glazing, prop modules and stun. Integrated headless checks passed: godot --headless --path . -s tests/<name>_test.gd for beach_{playground,lobby,movers,breakers,tide,balls,hotel,interactions} and districts. Forward+ smoke verified arrival, beach, window breach, lobby, occlusion, high and low water. Revert each module with its same-name asset, generator, test and integration hooks. T5 now checking all scripts and shared contracts.
L5. 2026-12-13. Preliminary suite: 101 scripts passed, two audio teardown warnings clean on isolated reruns. 8844759 reassessment medium under_budget. Parent escalation item 3 confirmed on staged changes.
L6. 2026-12-13. make sure the sandcastles are not on the roads, but on the sand
L7. T3 S7 reopened: channel centerlines follow avenues, not beach blocks. Verify all five visible mesh footprints on sand and recheck washout and restart.
L8. Four of five castles were on asphalt; the fifth was on a sandy hotel plot. All five are now on beach plots. RED → GREEN for actual mesh containment and obstacle clearance. tests/beach_breakers_test.gd, isolated geometry probe and Forward+ inspection of each placement passed, including collapse, washout and reset.
L9. After S7, 101/101 passed cleanly. Independent checks verified S2–S17, including all five castle footprints. S1 reopened: two mirrored beds failed to move at ordinary speed because palms overlapped their safety margins. No changes to collision rules planned.
L10. T2 regression RED for two beds → GREEN after 0.30 placement shift. All four passed an independent four-direction recheck. T5 verified S1–S17. Final suite: 101/101 exit 0; station_audio teardown warning passed cleanly in isolation. Independent baseline and candidate agreed on ordinary pursuit, sight and beach balls. Parent reran S1 and S7 probes successfully.
L11. Commit modules with their own model sources and imports, then activate all three together with shared routing and scene tests (those tests require the integrated scene). T1 205, T2 411, T3 385 authored lines. Shared activation and coverage stay together to avoid tests against an unwired level. Prerequisite 8844759 counted separately.
L12. T1 8206409: 205 cumulative module lines, medium under_budget.
L13. T2 f0f25b8: 616 cumulative module lines, medium under_budget.
L14. T3 9757109: 1001 cumulative module lines, medium under_budget.
L15. T4 f9ebeb9: 563 authored lines including activation, integration tests and log; 1,564 cumulative excluding 177 prerequisite lines. Risk: item 3 shared hit and enemy updates. High-risk assessment on a928f28..f9ebeb9; consent pending for native review. No push or release.
L16. User reply: 1
L17. Native review of a928f28..f9ebeb9 granted, approved and acknowledged (authority burned). No blocking findings or corrections. Four follow-ups: carts at rest in flooded crossings, glancing contacts between frames, position-dependent cooler rewards and a movement-based slow test for unstunned zombies. Local implementation complete; nothing published.
