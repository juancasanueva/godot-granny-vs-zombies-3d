# Midnight Mall — eighth playable district after v1.5.0
Branch feat/midnight-mall from 66bdc4e • ask-on-risk, ~1,650 authored lines forecast; local only.
Checks: isolated Godot headless scripts, full suite, rendered smoke, Blender MCP exports.
## Specs
S1. “I want to imple,ment a new level for the next version: New District — Midnight Mall” / “An abandoned shopping mall with:” — selectable campaign, Endless and existing controls.
S2. “Working escalators.” — moving steps carry the player between elevations.
S3. “Breakable storefronts.” — break glass to open a walking path; repair on replay.
S4. “Flickering neon signs.” — lit signs change, respecting reduced flashes.
S5. “Moving shopping carts.” — push and roll through the mall.
S6. “Interactive arcade machines.” — Use produces a visible gameplay effect.
S7. “A food court and underground parking.” — distinct reachable areas including below-grade parking.
S8. “New zombies: Security Guard, Shopaholic and Mascot.” — original rigs, behaviors and entries. Assumption: Mascot closes the district like previous bosses.
S9. “use the blander mcp” — isolated local Blender MCP model exports.
S10. “remove the streen lights. They do not belong in a Mall.” — no street fixtures; keep neon on the power grid.
S11. “we need much more shops” — expand the three existing stores with distinct enterable shops.
S12. “interactive objects, movable objects. The level is very empty” — add usable objects and movable props across the concourses, preserving navigation and replay.
## Tasks
T1 S1,S2,S4,S7,S9 delegated: mall environment, elevation, circulation, signage + tests — 5fdb67d; verified, review approved and acknowledged
T2 S3,S5,S6,S9 delegated: interactive storefronts, cabinets, carts + tests — ac72f96; verified, review approved and acknowledged
T3 S8,S9 delegated: cast, actions, voices + tests — 330220a; verified, review approved and acknowledged
T4 S1–S9 inline: integrate campaign, controls, UI, records and documentation; verify seams — 680e477; verified, review approved and acknowledged
T5 S3,S4,S9,S11 delegated: six additional stocked stores with glass + tests — 1059ca6; verified, medium under_budget
T6 S5,S9,S10,S12 delegated: movable mall props, remove indoor road fixtures + tests — c8f3095; verified, medium under_budget
T7 S4,S9–S12 inline: remove perimeter lamps, move seating, add interactive kiosks and store rewards, integrate and verify — d901675; verified, medium under_budget
## Log
L1. I want to imple,ment a new level for the next version: New District — Midnight Mall

An abandoned shopping mall with:

    Working escalators.
    Breakable storefronts.
    Flickering neon signs.
    Moving shopping carts.
    Interactive arcade machines.
    A food court and underground parking.

New zombies: Security Guard, Shopaholic and Mascot.
L2. 2026-12-15: use the blander mcp
L3. Started from locally cached v1.5.0 origin/main. Three independent multi-file units with disjoint edits run together. Parent owns shared integration and commits. Local editor 4.7.2; project declares 4.8. No version bump, publish or release changes.
L4. T1–T3 isolated RED (missing district, storefront/cart/arcade and actors) → GREEN with Godot 4.7.2. Blender MCP execute_code confirmed 2 scenery kits and 3 articulated characters. T4 RED for district, profiles and stars; integrated mall, mall_interactions, mall_crew, mall_run, districts, campaign_waves, career, visual_lifecycle and zombiepedia passed. Risk: item 3 — shared map and rendering paths; independent verification due. Native preflight requires staged new assets.
L5. 2026-12-15: S1–S9 independently verified, including baseline compatibility for the seven previous maps. Integrated replay, real glass hits, all carts/arcade credits and legacy save probes. Vulkan smoke inspected 8 views; tuned camera cutaways, sign sizing, seating and indoor leaves. T4 touch RED: two rallies overwhelmed the starter loadout. Reduced wave-one guards to one, set guard HP to four, bounded campaign spawn interval. Updated older navigation, star-count and boss-health assumptions. Final suite: 116/116 scripts + 5/5 touch previews exited 0 without errors; headless-only skips covered by rendered --fixed-fps 40 backdrop tests on desktop and touch and touch-preview district run. Both viewports reached wave two. Godot 4.8 editor not installed.
L6. Local units: T3 cast and calls, T1 geometry and parking, T2 interactive interiors, T4 campaign and regression coverage. ~1,788 authored lines including log before close. Risk item 3 shared routing/rendering. Native current candidate high; assessed per committed unit below. Revert units in reverse order to remove the district.
L7. T3 330220a (384 authored lines) assessed high: native heuristic matches “security” in security_guard.glb. Review consent pending for lineage review-26886a989ec4e268. T1,T2,T4 are in the working tree; no publishing. All task scratch removed.
L8. T3 review granted and acknowledged (review-26886a989ec4e268); 4 informational advisories, no correction required. Proceed to T1 from 330220a.
L9. T1 5fdb67d (531 authored lines; 915 total) assessed high via item 3, consent envelope medium for review-6a108d49295808e5. T2/T4 verified, uncommitted.
L10. T1 review granted and acknowledged (review-6a108d49295808e5); 3 informational advisories, no correction required. Proceed to T2 from 5fdb67d. T2 risk item 3: shared interiors and prop routing.
L11. T2 ac72f96 (472 authored lines; 1,387 total) assessed high via item 3, consent envelope medium for review-70b857b4cd9e1715. T4 verified in working tree, still uncommitted.
L12. T2 review granted and acknowledged (review-70b857b4cd9e1715); 2 informational advisories, no correction required. T4 risk item 3: campaign spawn timing and UI indexing shared by all districts. Integration is local only; launch from source and press Q once in the depot from Willow Park.
L13. T4 680e477 (409 authored lines; 1,796 total) assessed high via item 3, consent envelope medium for review-40e881f5dcbaab68. All implementation committed locally; only the final log update remains.
L14. T4 review granted and acknowledged (review-40e881f5dcbaab68); 3 informational test advisories, no correction required. All four units verified locally. No push, merge, release or change to the installed v1.5.0 game.
L15. 2026-12-15: I couple of things: remove the streen lights. They do not belong in a Mall. Also, we need much more shops, and interactive objects, movable objects. The level is very empty
L16. T5/T6 parallel independent shop and prop model, behavior and test units with disjoint files. T7 owns the layout and interaction seam after both. Estimate ~750 additional authored lines; local only, ask-on-risk.
L17. T5 1059ca6 (204 lines). Six Blender MCP boutiques; moved seating with the shop layout to avoid blocking GLARE. New store and pane counts failed first; godot --headless --path . -s tests/mall_interactions_test.gd passed with doors, sight lines and 15 panes. Risk: none (mall-only). Review medium under_budget; boundary remains a25d735.
L18. T6 c8f3095 (252 authored lines); included both lamp sources and power tests together. Missing movers and unwanted lamps failed first; tests/mall_movers_test.gd and tests/weather_test.gd passed headless. 42 new movable items, original carts retained. Risk: none (only map.mall branch changes to props; no other levels changed). Review medium under_budget.
L19. T7 d901675 (215 authored lines, 671 additional, 2,467 cumulative excluding generated metadata and task log). Headless tests/mall_density_test.gd failed on both kinds of streetlights and absent rewards before implementation and passed after. All 21 rewards reachable; tested pickup effects, once-per-run use and replay. Kept the shared pickup and interaction code unchanged. Risk: none. Review medium under_budget.
L20. Isolated Blender MCP exports and Godot imports succeeded. Integrated suite: all 117 scripts exited 0 with touch preview on the 5 touch scripts, including all 7 mall tests. The headless backdrop skip was covered graphically at fixed 40 fps on desktop and touch. Checked eight rendered viewpoints, raised the entrance marquee to clear the soda stand. Reran mall interactions, movers and density in the source checkout. All local; no publication requested.
