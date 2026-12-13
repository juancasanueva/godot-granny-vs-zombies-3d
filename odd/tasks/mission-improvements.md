# Mission improvements — campaign contracts
Branch: feat/mission-improvements from 3f09319fbd9365d26888f021792b03c7169fc71d. Local only, ask-on-risk, forecast ~900 authored changes.
Runner: isolated godot --headless --path . -s tests/<name>.gd, full tests/*.gd and graphical smoke.
## Specs
S1. “Survivors follow Granny after being rescued.” Check movement, obstacles, pause, final survivor and cleanup.
S2. “Escort missions.” Check pickup, guided companion arrival and reward.
S3. “Multiple simultaneous objectives.” Check board controls, UI, independent resolution and Endless opt-out.
S4. “Daily challenges.” Check rotation, persistence, rollover and once-only claim.
S5. “Mission-specific rewards.” Show bonuses and test payout per contract.
S6. “Extra time after the final wave to finish outstanding objectives.” Check extra time, early finish, expiry, skip and existing loot collection.
S7. “reduce hold the fort to 1min and rescue to 20 seconds” amended by “actually, recue to 1o seconds” and “10”. Check 60s cumulative defense and 10s uninterrupted per survivor.
Assumptions: two distinct contracts, one star for any completed; UTC featured contract with bonus once per day; optional overtime long enough for blackouts; followers cannot be harmed.
## Tasks
- T1 S1,S2 • delegated, verified 863ede9 • independent survivor movement and character art, isolated tests.
- T2 S4,S5 • delegated, verified 5bd63de • independent daily challenge service, career storage and tests.
- T3 S1–S7 • inline, verified 5bd63de • mission lifecycle, escort, rewards, selection, overtime and regression tests.
- T4 S3–S6 • inline, verified 5bd63de • board, HUD, depot displays, docs and full verification.
## Log
L1. next:
### Mission improvements

- Survivors follow Granny after being rescued.
- Escort missions.
- Multiple simultaneous objectives.
- Daily challenges.
- Mission-specific rewards.
- Extra time after the final wave to finish outstanding objectives. Also, the rescue mission, make it 1minute instead of 2
L2. 2026-12-13: “reduce hold the fort to 1min and rescue to 20 seconds” → “actually, recue to 1o seconds” → “10”.
L3. Independent parallel T1 and T2 on disjoint surfaces, parent owns shared integration. Risk item 3: shared campaign UI, victory and career paths. Daily writes use one optional field in existing profile.
L4. T1 and T2 isolated RED → GREEN; parent reran both focused scripts cleanly. Native assessment after staging all intended files: shared career item 3; T1 committed assessment medium under_budget. Integration RED: second contract missing, 10s rescue fails.
L5. 10s rescue and 60s defense, continuous follow, escort handoff, two independent contracts, mission-specific perks and skippable overtime passed mission_run, missions, career and daily tests. Corrected old interruption setup to leave before 10s and ran tests/play.gd directly (no play_test.gd): won wave 5. End-to-end UI checks next.
L6. Board control RED → GREEN; rendered board, depot, two live HUD cards, overtime and results with Vulkan. Found overlapping legacy targets, added distinct marker RED → GREEN. Escort arrival verified on all six maps. Isolated 76/76 Godot scripts clean. The shared campaign state, career payout, selection and UI are one integration boundary: old UI cannot safely consume new slots or explain overtime. Keep together with tests and README (~650 lines excluding task log and UIDs). Await independent checks.
L7. Independent verification passed S1–S7. Parent reran mission_pairs probe, added it as an isolated regression, and passed it again (77th script). Risk item 3 shared victory, board and HUD, plus backward-compatible daily career field; legacy profiles load and reset checked. About 790 integration lines including over 400 test lines. Commit T2–T4 as one compatible change to avoid a partially usable board. No push.
L8. User selected “1”. 3f09319..5bd63de high-risk assessment (item 3); all four review lenses completed, approved and acknowledged, authority burned. No blockers. Nonblocking follow-ups: reflect career errors on the board, verify daily payout persistence on failed saves, share the escort offset definition and test Lights On with multiple depleted inventories. Local implementation complete; not pushed.
