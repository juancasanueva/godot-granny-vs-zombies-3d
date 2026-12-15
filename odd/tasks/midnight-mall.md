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
## Tasks
T1 S1,S2,S4,S7,S9 delegated: mall environment, elevation, circulation, signage + tests — 5fdb67d; verified, review approved and acknowledged
T2 S3,S5,S6,S9 delegated: interactive storefronts, cabinets, carts + tests — ac72f96; verified, review approved and acknowledged
T3 S8,S9 delegated: cast, actions, voices + tests — 330220a; verified, review approved and acknowledged
T4 S1–S9 inline: integrate campaign, controls, UI, records and documentation; verify seams — 680e477; verified, review approved and acknowledged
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
