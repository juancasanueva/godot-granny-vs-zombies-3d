# Storm polish — street atmosphere and combat aftermath
Branch: feat/storm-polish from 915e17305ecc78644a9b445edcfab1795ce6235e. Delivery: local work units, ask-on-risk, ~770 authored changes forecast.
Runner: isolated godot --headless --path . -s tests/<name>.gd, tests/*.gd and rendered Godot smoke.
## Specs
S1. “Animated grass and bushes reacting to wind.” Check rooted sway on Grass/Hedge/Fern and gust response.
S2. “Falling autumn leaves.” Check visible, bounded movement in the 3D scene, pause and cleanup.
S3. “Lightning bolts visible in the sky.” Check forked strikes synced to storms and flash accessibility. Assumption: imply sky at top of frame without changing the steep gameplay camera.
S4. “Wet surfaces with improved reflections.” Check visible road and parking highlights and reflections in rain; preserve surface masks.
S5. “More destruction debris.” Check additional, varied bounded physical-looking fragments and cleanup.
S6. “Zombie footprints in blood.” Check walking through blood leaves fading bloody tracks; preserve ordinary wet steps.
## Tasks
- T1 S1–S2 • delegated, 5f7ac1e • independent vegetation and leaf rendering; parent connects tick.
- T2 S5–S6 • delegated, 6e531b5 • independent destruction and blood pool/footprint behavior.
- T3 S3–S4 • inline, f3f7a8d • sky, lightning and wet rendering; integration, docs and verification.
## Log
L1. next:
### Visual polish

- Animated grass and bushes reacting to wind.
- Falling autumn leaves.
- Lightning bolts visible in the sky.
- Wet surfaces with improved reflections.
- More destruction debris.
- Zombie footprints in blood.
L2. T1 and T2 are independent, disjoint, substantial units run in parallel. Parent owns street.gd and weather/render settings. Risk item 3: shared rendering helpers, weather and effects used across game modes.
L3. Focused foliage, aftermath and storm_polish tests observed RED then GREEN. Parent reran them plus weather and video_settings. Vulkan smoke in the title and Willow Park showed both lightning bearings, wet street reflections, leaf movement, a trail fading over six prints and bouncing debris. The title bolt uses the left of the frame to avoid the cast; SSR only on High. Shared paths assessed high (item 3).
L4. 82/82 headless scripts passed. Independent verifier met S1–S6, matching previous weather/hero print behavior and confirming cleanup across levels 0→2→5→0. Integrated and reran its storm_transitions_test.gd successfully (83rd script). ~840 authored changes, generated UIDs excluded. Revert wet weather and transition checks first; foliage and aftermath can be reverted separately.
L5. 6e531b5 and 5f7ac1e each assessed medium, under_budget (second assessment succeeded after restaging remaining files). Runtime storm integration is the final slice.
L6. f3f7a8d completed T3. Shared-path review (item 3) granted and approved across four lenses; acknowledgement consumed (review-eef559ce528a253c). No blockers or corrections. Two non-blocking follow-ups: derive fork indices from subdivision counts and cover the title-specific lightning placement in the automated test. The title framing was verified in Vulkan. Local only.
