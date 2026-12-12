# Five new enemies
Branch: feat/new-enemies • Delivery: ask-on-risk, local only (~950 authored lines estimated).
Baseline: 3f815f9 plus previously approved uncommitted v1.2 work. Tests: isolated Godot 4 scripts and rendered checks.

## Specs
S1. “**Clown** — Moves erratically and splits into smaller zombies.” Verify non-straight movement and one generation of smaller enemies on defeat.
S2. “**Screamer** — Attracts nearby hordes.” Verify a local call rallies enemies, with a limited radius and duration.
S3. “**Burrower** — Disappears underground and resurfaces near Granny.” Verify temporary underground state, nearby warning and safe reentry.
S4. “**Medic** — Heals nearby zombies.” Verify only nearby injured allies recover, up to their health cap.
S5. “**Mime** — Creates invisible barriers.” Verify movement is blocked briefly, with feedback on contact and cleanup on death.
Assumptions: use the existing 3D cast, sound, Zombiepedia and scheduled waves in both modes. Keep the four district bosses and existing encounter slots.

## Tasks
- T1 S1–S5 • delegated, component complete • Blender models and rigs. new_cast_test.gd RED missing actors → GREEN; 14 old assets unchanged.
- T2 S1–S5 • delegated, component complete • profiles and voices. zombiepedia_test.gd and audio_test.gd RED → GREEN; parent reran with final cast.
- T3 S5 • delegated, component complete • invisible barrier. mime_wall_test.gd RED missing script and diagonal crossing → GREEN.
- T4 S1–S5 • inline, verified • behavior, wave selection, integration, regression tests and docs. Risk item 3: shared enemy loop, targeting and hero movement.

## Log
L1. “lets continue with this:
### New enemies

- **Clown** — Moves erratically and splits into smaller zombies.
- **Screamer** — Attracts nearby hordes.
- **Burrower** — Disappears underground and resurfaces near Granny.
- **Medic** — Heals nearby zombies.
- **Mime** — Creates invisible barriers.”
L2. Work from the locally tested depot build. Keep previous uncommitted work intact and separate. Independent workers use the user's selected GPT-6.3-Astra.
L3. New behavior test failed on missing kinds before integration, then passed. Initial playthrough won wave 5. Parent reran cast, wall, profiles, audio, horde, specialists and Endless checks after main import. Native assessment high (shared contracts).
L4. T1–T4 form one local work unit: feat: add five new zombie encounters to campaign and Endless. The existing guide and audio checks require a complete matching cast, and each portrait consumes the corresponding live stats. Keep the roster together despite the advisory line budget. Revert the unit together to restore the prior 13 enemies.
L5. 45/45 isolated Godot scripts passed, including a wave-five win with 100 HP; 14 baseline comparisons matched. Inspected Vulkan portraits in wide and tall layouts and the street. Independent probes passed all S1–S5 and the parent rerun. Added their wave-15 boss, aim, recovery, fractional health and movement checks to tests/new_enemies_test.gd.
L6. godot --headless --path . -s tests/new_enemies_test.gd passed with and without the earlier uncommitted changes. The isolated candidate also passed cast, wall, audio, guide and playthrough checks. git diff --check clean. Native review assessment follows the local commit; no publication requested.
L7. T1–T4: 16343fa on feat/new-enemies, 1,010 authored changes excluding generated import and UID files. Committed-only assessment: high, review due (item 3); prior local features excluded. Native review pending consent.
L8. User selected “1”. Native risk, readability and reliability review approved 16343fa; acknowledgement consumed. No blockers. Follow-ups only: resolve simultaneous angled Mime walls in both orders and share the miniature Clown health cap across spawning and healing. Nothing published.
