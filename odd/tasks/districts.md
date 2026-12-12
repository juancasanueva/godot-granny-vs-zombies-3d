# Playable districts
Expand the Godot street into three increasingly hard districts. Workspace: unborn master, existing game untracked; local delivery, no initial project commit. Strategy: ask-on-risk before commits.
Checks: Godot headless district tests and tests/*.gd, then isolated Vulkan captures. Forecast: ~520 authored lines.
## Specs
S1 "We need the levels to be bigger, with different streets, streest with curves, graveyard, parks, parking lots, etc... like in the video." Check connected roads, walkable landmarks, pursuit, framing and supplies outside the old bounds.
S2 "Also, we need different levesl with increased difficulty" Check different layouts, depot selection, progression, increasing wave pressure and replay.
## Tasks
T1 S1, S2 · inline · complete (RED: missing district maps → GREEN: all 18 scripts passed; no commit on unborn workspace) · shared layout drives ground, landmarks, navigation, gameplay, selector and HUD in one integrated change; no independent writer surfaces.
## Log
L1 right now, the game level is only a small street. We need the levels to be bigger, with different streets, streest with curves, graveyard, parks, parking lots, etc... like in the video. Also, we need different levesl with increased difficulty
L2 Local footage shows curved curbs, crosswalks, lamp pools and marked parking bays. Existing code limits both actors to ±15.85 by ±4.81. Preserve the title backdrop and five-wave runs.
L3 Added Willow Park, Motor Row and Hollow Hill with progressively larger road networks, five harder waves per district, Q/R depot selection, automatic next selection, a rotating-coordinate minimap, relocated supplies and street-aware movement and effects.
L4 Closed parking pair gaps with shared rectangles and a half-unit routing grid. An endurance run ran out of ammo chasing distant enemies; added catch-up beyond 11 meters. The unchanged playthrough won wave 5 with 11850 points. All 18 scripts passed, 4500 seeded pursuit probes finished with no stalls, and a Vulkan tour rendered locally at .godot/previews/districts.mp4. Risk: none.
