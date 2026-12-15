# Survival: The Last Evacuation — docs/survival.md is the full design and stage order.
Branch feat/survival from ba06e6d • local, ask-on-risk, ~3,300 authored lines forecast.
Checks: Godot 4.8 headless focused scripts, touch preview, suite and renderer. Physical iOS profiling and first-time human playtest require devices/players.
## Specs
S1. A new Survival run starts at home at night with the current camera. No combat gear, input, companion, distraction or environmental interaction lets Granny kill zombies.
S2. A Walker behind an opaque wall cannot see Granny. Its drawn cone matches detection at corners. Crouching, distance and breaking sight affect awareness predictably.
S3. A bottle draws listeners to its landing point. One growl causes local investigation, not a map-wide chase. A Blind Zombie cannot detect a silent player visually.
S4. A pursuer follows through a doorway and across a neighborhood boundary. It checks a witnessed hiding spot but loses a player who hides unseen.
S5. A locked shop, flat flashlight battery or full backpack cannot permanently block extraction. Test each contact route independently and try arriving at the hospital before making contact.
S6. A full bag supports direct consumption, dropping and recovery. Restoring a checkpoint cannot duplicate an item across a bag, container, stash and street.
S7. Normal death, Hardcore death, interruption and resume follow distinct rules. Old Play and Endless saves remain usable and unchanged by the Survival run.
S8. Pausing freezes all gameplay timers. The beacon starts once, arrival does not auto-win, death before boarding is a loss, and boarding grants exactly one extraction.
S9. A muted run with lightning flashes disabled remains readable and completable. Verify touch and desktop controls, including transitions back to Play and Endless.
S10. “lets implement the next big feature. read the md document found in ./docs/survival.md and lets implement this new survival mode” — follow the full brief in docs/survival.md, including “Build a short, complete escape before scaling Ravenwood.” “forget about measuring performance in iphone and ipad. implement the entire thing and we will test for iphone and ipad once the survival is fully implemented and works on desktop.”
## Tasks
T1 S1,S2,S4,S5,S10 delegated: all 12 neighborhoods, street geometry, interiors, sight/route data, visual cutaways and seeded layout — verified 0629cd1, medium under_budget
T2 S2,S3,S4,S8,S9 delegated: individual pursuit, sight, hearing and readable indicators — verified 05781ce, medium under_budget
T3 S5,S6,S7,S8 delegated: needs, inventory, supply placement and rescue rules — verified 70a8edc, medium under_budget
T4 S1–S10 inline: orchestrate playable escape, weather, interactions and controls — verified 60ab414 with test correction 31b9e99; review granted, approved and acknowledged
T5 S6–S9 inline: isolated checkpoint, suspension, profile and lifecycle — verified 5516dac; review granted, approved and acknowledged
T6 S1,S5–S10 delegated: desktop/touch HUD, accessible objectives, night menu and map — verified b1f3446, medium under_budget
T6b S1–S4,S8–S10 delegated: flight, lighting, feedback and Survival audio — verified 838a3e0, medium under_budget
T7 S1–S10 inline: title integration, balance, regression checks and documentation — verified 60ab414 with test correction 31b9e99; review granted, approved and acknowledged
## Log
L1. lets implement the next big feature. read the md document found in ./docs/survival.md and lets implement this new survival mode
L2. T1–3 are disjoint parallel units of behavior with own tests. Parent owns lifecycle and seams. Compact continuous layout for playtesting, not a 10–15 minute full-scale map. Do not silently substitute desktop simulation for physical mobile tests. Risk item 3 for shared title/game integration, item 1 for consuming suspensions; verify independently.
L3. 2026-12-15: forget about measuring performance in iphone and ipad. implement the entire thing and we will test for iphone and ipad once the survival is fully implemented and works on desktop.
L4. Supersedes L2 compact-only scope; deliver the whole playable desktop journey, including every neighborhood. Preserve mobile controls but defer device tests. T5 journal tests failed without storage, now pass for checksummed atomic snapshots and independent progress.
L5. T1–3 observed RED for missing town, patrol, supplies, GREEN on 24 seeded layouts, AI perception/mesh and supplies/quest tests. T4/T7 RED on title S. T6 and T6b separate parallel presentation units (each with tests and several hundred lines), parent owns desktop integration. Physical mobile measurements deferred by request.
L6. T6/T6b missing-script RED to focused GREEN. Rendered Vulkan desktop inspection: menu through flight, including pantry, bag, map and cones. RED for blackout restoration, alarm event, persistent outfit; GREEN after fixes. On-foot route seed 4321 at 60 Hz with active patrols, muted and flashes off: 21.28 s to beacon, landed at 111.30 s, boarded after cover at (-6.95, -83.5). All nine focused scripts exited 0. Pacing target remains open; no physical mobile tests.
L7. 127 headless scripts and 5 simulated touch reruns exited 0; headless skips covered by rendered backdrop and touch districts. Rendered menu → search → bag → map → save → resume passed via mouse and touch preview at 1280×720. Independent baseline ba06e6d matched legacy Play/Endless state. Found two blockers; RED then GREEN for witnessed hiding at 0.24 m and holding sprint while aiming. New tenth test and focused regressions passed; independent recheck cleared S4/S9 and S10. Walked the 116 m route in 29.08 s. Risk: item 3 (shared title/input/HUD lifecycle), item 1 (single-use suspended run). No migration of existing game data.
L8. T3 70a8edc • 450 cumulative authored changes • medium under_budget.
L9. T2 05781ce • 1131 cumulative authored changes • medium under_budget.
L10. T1 0629cd1 • 2158 cumulative authored changes • medium under_budget.
L11. T6 b1f3446 • 2994 cumulative authored changes • medium under_budget.
L12. T6b 838a3e0 • 3879 cumulative authored changes • medium under_budget.
L13. T5 5516dac • 4047 cumulative authored changes • high high_risk; consent pending.
L14. User selected “1” for the committed slice ba06e6d..5516dac. All four lenses approved, acknowledgement consumed, nine non-blocking advisories and no correction. Next boundary: 5516dac.
L15. T7 60ab414 • 4807 cumulative authored changes • high high_risk; consent pending.
L16. User selected “1” for the final integration review. R3-001: the street test recorded a synthetic death in the default journal. Reproduced under isolated XDG data, then fixed in 31b9e99. Fresh runs leave no default profile; an existing profile retained its SHA-256. Targeted validation approved, acknowledgement consumed, five non-blocking advisories.
L17. All ten tests/survival_*_test.gd scripts exited 0 on Godot 4.8 after correction, including the on-foot escape. No default profile was written. Rollback: revert 31b9e99 and 60ab414 to detach the mode from the shared title and HUD; the other Survival units are independent of Play and Endless. Desktop scope verified locally. Physical iOS tests deferred by request; human pacing and readability playtests remain open. No publication.
