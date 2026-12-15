# Survival: hospital rooftop last stand
Branch feat/rooftop-siege from d3e80de • local work units, ask-on-risk, ~1600 authored lines forecast.
Godot 4.8 • godot --headless --path . -s tests/<name>.gd (isolated saves), Vulkan and touch preview.
## Specs
S1. “Once Granny hits the button to call the Helicopter, we get a text in the middle of the screen saying HOLD OFF THE HORDES! with nice slimy letters like the ones used in the game title” • “Thunder strikes, the music changes, and the camera pulls back slightly.” Trigger only at the rooftop beacon, not the radio. Keep “Granny completely unarmed throughout the journey.”
S2. “Granny gets 5 seconds before the hordes come, to pick up 4 guns and lots of ammo, and she must kill the zombies until the chopper comes.” • “An emergency supply crate opens containing four weapons and generous ammunition.” Use the game's arcade gear, maintain mouse and touch playability.
S3. “granny has to survive until the helicopter comes, and hordes and hordes of zombies storm the hospital.” Existing 90s countdown: “90–85s | Grab supplies”, “85–65s | Zombies storm the stairs”, “65–45s | Zombies start climbing the walls”, “45–25s | Faster zombies attack from every direction”, “25–10s | Massive hordes surround the hospital”, “10–0s | Total chaos as the helicopter approaches”.
S4. “Zombies can also climb walls so they can come from any direction, not just the stairs.” • “Zombies climbing over rooftop edges with dedicated animations.” • “Hands appearing over the ledges before zombies emerge.” • “enlarge the current 15 × 10 metre rooftop to accommodate the hordes.”
S5. “Red emergency lights flashing across the hospital.” • “Dramatic orchestral music that intensifies as rescue approaches.” • “Helicopter spotlights sweeping across the rooftop.” Respect mute, pause and reduced flashes.
S6. “The helicopter lands, but the zombies don't stop coming. Granny must physically reach the helicopter and board it to win.” • “A final kill count on the results screen.” Keep failure, retry and suspend/continue working. Check a real on-foot win.
## Tasks
T1 S2–S4,S6 delegated (parallel simulation) • verified 9f41d44 • test one-shot setup, timings, inventory, cover and flow
T2 S1–S5 delegated (parallel audiovisual layer) • verified 0f2fafe • test animated scenes, lights and score
T3 S1–S3,S6 delegated (parallel announcement, HUD and inputs) • verified d8f48d4 • test keyboard and touch, results
T4 S4 inline (independent hospital geometry) • verified 2677b87 • test larger roof and all routes
T5 S1–S6 inline (shared integration and docs) • verified be070bc • exercise boarding, death, restore, rendered scenes and suite
## Log
L1. What do you think of this last change: Once Granny hits the button to call the Helicopter, we get a text in the middle of the screen saying HOLD OFF THE HORDES! with nice slimy letters like the ones used in the game title, and granny has to survive until the helicopter comes, and hordes and hordes of zombies storm the hospital. Granny gets 5 seconds before the hordes come, to pick up 4 guns and lots of ammo, and she must kill the zombies until the chopper comes. Zombies can also climb walls so they can come from any direction, not just the stairs. Is that doable?
L2. 2026-12-15 “perfect. go for it... implement it all” — approved proposal. Desktop first; no physical mobile profiling. Disjoint parallel units coordinated via plain run data. No publishing.
L3. T1 9f41d44, observed RED then GREEN (survival_siege_test.gd); cumulative 326 changes, medium under_budget. Integration pending.
L4. T2 0f2fafe, observed RED then GREEN (survival_siege_view_test.gd); cumulative 795 changes, medium under_budget. Integration pending.
L5. T3 d8f48d4, observed RED then GREEN (survival_siege_hud_test.gd); cumulative 1132 changes, medium under_budget. Integration pending.
L6. T4 2677b87: 18×12 m deck; hospital RED then GREEN, town (24 seeds), siege, siege_view and escape passed. 1163 changes, medium under_budget.
L7. T5 be070bc: RED missing beacon siege and frozen stride, then GREEN through actual input. Seed 4321: full on-foot win on desktop (206 kills) and touch preview (209), including out-of-range boarding refusal. Mid-wave restore, death, retry, animated presentation, controls and results passed. Inspected Vulkan desktop and touch preview. Integration assessment: 1383 changes, medium under_budget.
L8. Full suite: 148 scripts, 153 clean exits including five touch previews and two Vulkan tests. The desktop-only invocation of touch_districts skipped by design; touch preview passed. Risk: none (Survival only; optional in-run state, no migration). Physical mobile profiling deferred. Local delivery only; player balance feedback remains open.
