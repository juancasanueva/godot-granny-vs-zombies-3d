# Armory — pre-level shopping and playable loadouts
Workspace: unborn master with existing untracked game; local delivery, ask-on-risk, no baseline commit. Runner: Godot 4.7.2, isolated save directory and Vulkan.
Forecast: >400 authored lines excluding binary art. Independent art deliveries plus game integration.
## Specs
S1 "more weapons" — verify distinct visible fantasy blasters and different behaviors in combat.
S2 "the shop before we start the level, like in the video" — use uploaded gameplay 0:06–0:16 as visual reference. Check pre-level access, purchases, equipment and entry into combat.
## Tasks
T1 S1 verified — delegated parallel writer: new Blender props and cast selection, isolated cast test.
T2 S2 verified — delegated parallel writer: independent 3D staging lot, booth and helicopter art, isolated scene test.
T3 S1–S2 verified — inline integration: armory, save, game flow and combat. Headless suite and visual check.
## Log
L1 looks great! now lets do more weapons, the shop before we start the level, like in the video
L2 Assumptions: six total choices, four slots, new local wallet. Keep existing untracked work uncommitted. Art units have disjoint source, assets and checks.
L3 T1 and T2: isolated RED then GREEN cast_test and depot_test; parent confirmed both after import. Blender MCP generated 3 new props and a lit lot. Review: medium, under_budget. T3 armory_test RED missing catalog, GREEN purchase and reload.
L4 T3 RED: play and shop tests failed before depot entry. GREEN: all eight tests passed, including full 11,850-point victory and pad cancellation. Vulkan wide/tall renders and two-process mouse purchase, $60 reload and selected Sherbet verified with isolated data. Preview: .godot/previews/armory.mp4. No commits: pre-existing project is untracked on unborn master.
