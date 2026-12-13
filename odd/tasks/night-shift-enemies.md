# Night shift — five new enemy types
Branch: feat/night-shift-enemies from e85d6d06d863ef36b012adbc52bf0349412e0e40. Delivery: local only, ask-on-risk, ~980 authored changes forecast, generated assets excluded.
Runner: isolated godot --headless --path . -s tests/<name>.gd, full tests/*.gd, rendered Godot smoke.
## Specs
S1. “Firefighter: Resistant to explosions.” Verify reduced explosions and ordinary direct damage.
S2. “Spider zombie: Crawls rapidly towards Granny.” Verify low moving pose and speed.
S3. “Magician: Teleports short distances.” Verify short, clear destinations, cooldown and cues.
S4. “Thief: Steals money and runs away.” Verify wallet floor, single theft, recovery, escape and wave completion.
S5. “Necromancer: Revives defeated zombies.” Verify fallen units, finite revivals, wave cleanup and spawn budget.
Assumptions: IDs 21–25 in request order. Campaign and Endless debut Spider W2, Firefighter and Thief W3, Magician and Necromancer W4. Firefighter takes one quarter of blast damage. Thief grabs up to $25 once; defeat within 10 seconds to recover it. Necromancer raises recent nearby ordinary enemies once, not bosses, Clowns, special cash carriers or other Necromancers. No repeat rewards.
## Tasks
- T1 S1–S5 • delegated, 2d2e7dc • independent Blender models, animations and cast tests.
- T2 S1–S5 • delegated, voices 2d2e7dc; guide ff00841 • independent Zombiepedia presentation, sounds and tests.
- T3 S1–S5 • inline, ff00841 • behavior, progression, campaign and Endless, gameplay tests, docs and verification.
## Log
L1. next:
### New enemies

- **Firefighter:** Resistant to explosions.
- **Spider zombie:** Crawls rapidly towards Granny.
- **Magician:** Teleports short distances.
- **Thief:** Steals money and runs away.
- **Necromancer:** Revives defeated zombies.
L2. Independent T1/T2 asset and presentation units run in parallel. Parent owns runtime integrations. Risk item 3: shared damage, campaign, death rewards and Endless gating; bounded changes to cash in play.
L3. T1 and T2 observed missing actors and profiles/calls first, then passed cast, night_cast, zombiepedia and audio checks. T3 night_shift_test.gd RED: missing roster; GREEN including blocked blink, exact recovery, interruptions and Clown capacity. Vulkan smoke verified Spider, Magician and Necromancer profiles and the five in Willow Park. Shared behavior assessed high (item 3).
L4. Preserved original pool indices after seeded Medic check failed in first pass (78/79). All 79 tests passed in isolation after the fix; independent probes met S1–S5 against baseline e85d6d0. Merged multi-Thief, Spider, raised Spider and original Walker probes into night_shift_test.gd; focused rerun passed. Rollback: revert runtime and guide together (guide reads the new stats), then actor/voice slots and their assets. About 990 authored changes; kept tests with behavior instead of splitting dependent roster updates.
L5. 2d2e7dc actor and voice assets: native medium, under_budget. Integrate the guide with the new runtime stats in the next unit.
L6. ff00841 completed T2/T3. Escalated shared-path review (item 3); user granted. All four lenses approved, acknowledgement consumed (review-f2e62f0155a128a7). Non-blocking follow-ups: assert both mirrored Spider legs move and check both sides of the Thief’s ten-second escape deadline. No correction requested. Local only.
