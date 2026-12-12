# Maple Night — Blender MCP visual overhaul of the playable Godot street
Workspace: unborn master, untracked starter; local delivery, ask-on-risk before commits. Runner: Godot 4.7.2, tests/play.gd and Vulkan renders.
Forecast: >400 authored lines, generated models excluded. No PR requested; preserve untracked work and do not stage it.

## Specs
S1. “use the blender MCP to create proper 3d models with nice animations, like shown in the video here: [File: Zombieville USA 3D - Gameplay under50MB.mp4; ref=file_8545c78e-b7a2-45d2-a79b-72b600a8f88d]” — compare character poses, proportions and movement in Godot to supplied visuals.
S2. “make it look exactly the same. the houses, the props, the lighint,” — compare street, houses, props and local light pools to footage. Pixel equivalence is not independently provable.
S3. “the weapons, the effects, the particles, etc” — in-game stylized handheld prop, animated firing, impacts, particles and framing. Preserve playable loop.

## Tasks
- T1 S1/S3 delegated: Blender cast, motion and handheld game prop. Focused GREEN: four GLBs, cast.gd and tests/cast_test.gd.
- T2 S2 delegated: Blender neighborhood and lighting. Focused GREEN: 18 assemblies, block.gd and tests/block_test.gd.
- T3 S3 inline: integrate feedback, effects, camera and verify seams. GREEN: animated prop, new flashes, impacts, mist, HUD, shared stage tested.

## Log
L1. use the blender MCP to create proper 3d models with nice animations, like shown in the video here: [File: Zombieville USA 3D - Gameplay under50MB.mp4; ref=file_8545c78e-b7a2-45d2-a79b-72b600a8f88d]  make it look exactly the same. the houses, the props, the lighint, the weapons, the effects, the particles, etc
L2. 2026-12-12: use gpt-6.3-astra for all
L3. Existing scene is entirely procedural. Blender 5.3 local MCP verified in a separate factory scene. No Git baseline exists. Two disjoint asset pipelines justify parallel writers. Visual appearance needs render checks rather than a synthetic RED; check asset and animation integration with deterministic probes.
L4. Blender MCP via local isolated GUI (no background timer support). Both scratch imports passed after enabling vertex colors. Asset assessment medium / under_budget. Parent integrating motion, effects and camera.
L5. T3 added two Blender-built arcade prop designs using the same grip, selected by wave; firing and collisions remain unchanged. RED for missing effects and variants, GREEN for models, effects, and full playthrough. Vulkan frame checks confirm shadows, painted surfaces, and streaks. Godot 4.7.2 import, block_test, cast_test, effects_test and play all exited 0; victory at 11850 points, 7 HP. Ordinary launch clean. Local untracked files remain unstaged; no original Git commit exists.
