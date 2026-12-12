# Abandoned Carnival and The Ringmaster
Branch: feat/abandoned-carnival • Delivery: ask-on-risk, local only (~1,350 authored changes).
Baseline: 16343fa plus uncommitted v1.2 progression and depot work. Runner: isolated Godot 4 scripts and rendered checks.

## Specs
S1. “New district — Abandoned Carnival” / “A completely different atmosphere:” Select, play and replay a distinct fifth district.
S2. “Rotating Ferris wheel.” Verify animated movement and pause.
S3. “Haunted house.” Verify visible themed landmark.
S4. “Flickering carnival lights.” Verify timed variations.
S5. “Abandoned bumper cars.” Verify presence in district.
S6. “Food trucks and ticket booths.” Verify both types.
S7. “Creepy carnival music.” Verify district soundtrack and switching back.
S8. “Destructible attractions.” Verify damage, break, collision and replay.
S9. “New boss: The Ringmaster” / “A giant zombie clown who summons smaller clowns and charges across the arena.” Verify boss scale, summons, charge, defeat and guide.
Assumptions: extend existing campaign and Endless rotation, use the existing district lifecycle and career rewards.

## Tasks
- T1 S1–S6, S8 • delegated, verified • distinct fairground and breakable scenery. Risk item 3: traffic and district dispatch.
- T2 S9 • delegated, verified • original Ringmaster rig and guide. Risk item 3: cast and profile layout.
- T3 S7, S9 • delegated, verified • music and boss voice. Risk item 3: shared mixer.
- T4 S1–S9 • inline, verified • gameplay, boss AI, HUD, progression, regression checks and docs. Risk item 3: shared boss and movement paths.

## Log
L1. “lets continue with this:
### New district — Abandoned Carnival

A completely different atmosphere:

- Rotating Ferris wheel.
- Haunted house.
- Flickering carnival lights.
- Abandoned bumper cars.
- Food trucks and ticket booths.
- Creepy carnival music.
- Destructible attractions.

**New boss: The Ringmaster** — A giant zombie clown who summons smaller clowns and charges across the arena.”
L2. Independent substantial environment, art and audio units run together on disjoint surfaces with GPT-6.3-Astra. Parent owns gameplay integration. Preserve all earlier uncommitted features and avoid publishing.
L3. RED: missing district, fifth rating, rig, guide entry and music. GREEN: individual Carnival, cast, guide and audio scripts plus integrated Ringmaster, district progression, career, mission and sibling tests. Weather initially caught missing lanterns; added wired fairground lanterns and reran successfully. Moved barricades must clear before replay restores ride grid cells.
L4. Rendered Vulkan inspection: wheel reveal, street, landmarks, depot, career, guide and boss. Three synchronized 48-second layers and standalone laugh verified numerically. Native assessment high (item 3); full seam suite and independent check next.
L5. 48/49 scripts green initially; corrected the out-of-date Downtown rotation assertion to check Ringmaster then Gardener and reran successfully. All 12 sibling command comparisons matched. Independent S1–S9 probes passed, including original district comparisons and a four-district career save. Parent repeated the probe and added tests/carnival_run_test.gd; all 50 scripts now have passing results.
L6. Isolated the district from earlier local work. Isolated HUD initially lacked its mint color; included the constant and reran both affected scripts successfully. Isolated campaign, sound, cast, guide, weather, Downtown, progression and end-to-end checks passed. Career and mission extensions remain with those pre-existing untracked files. git diff --check clean.
L7. T1–T4 are a single gameplay unit: feat: open the Abandoned Carnival and face the Ringmaster. The fifth district indexes the fifth boss and wave table, and the cast must match the guide and voice table. Keep this release unit together despite the advisory line budget; revert it together to restore the previous rotation.
L8. T1–T4: df32007 on feat/abandoned-carnival, 1,303 authored changes excluding generated import and UID files. Committed-only assessment high (item 3); native review pending consent. No remote operations.
L9. User selected “1”. Native risk, readability and reliability review approved df32007; acknowledgement consumed. No blockers. Two advisory follow-ups: reject conflicting Blender export flags and avoid duplicating the district index in the mixer. No gameplay changes or publication during review.
