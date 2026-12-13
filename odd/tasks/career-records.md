# Career statistics and personal records
Branch: feat/career-records from b62f10d9d4cbd00d642734281c47243211787d28. Local only, ask-on-risk, ~490 authored changes forecast.
Runner: isolated godot --headless --path . -s tests/<name>.gd, tests/*.gd and rendered Career smoke.
## Specs
S1. “Total playtime.” Sum active campaign and Endless gameplay across runs. Exclude menus, pauses and falling after death.
S2. “Zombies defeated by type.” Show all 25 Zombiepedia kinds; follow credited defeat rules, keep old lifetime totals.
S3. “Favorite equipment.” Assume most successful attack activations per gear, one charge per volley or sweep. No invented favorite before use.
S4. “Longest survival.” Best active duration of one run, not the sum of waves or multiple runs.
S5. “District completion percentages.” Assume highest number of campaign waves cleared in one run divided by district wave count. Prior star-rated wins count as complete. Endless must not change this.
S6. “Personal bests.” Include best single-run kills and score, campaign district best scores and existing Endless best scores and waves. Keep records through checkpoint/reload and reset with progress.
## Tasks
- T1 S1–S6 • inline, verified ab75e0c • career records, compatibility, gameplay hooks and tests.
- T2 S1–S6 • inline, verified ab75e0c • dedicated Career pages, controls, documentation and visual verification.
## Log
L1. next:
### Statistics and records

- Total playtime.
- Zombies defeated by type.
- Favorite equipment.
- Longest survival.
- District completion percentages.
- Personal bests.
L2. Shared Career integration: T2 consumes T1's read model; no independent writer surfaces. Risk items 1 and 3: career.cfg data and shared gameplay checkpoints. Use existing career boundaries; do not reconstruct untracked historical counters.
L3. T1 RED: missing Career records. GREEN: career_records, career, stations and progress_reset. Verified old totals, attack-level use, per-type defeats, both game modes, campaign progress, bounded active time, repeated saves, reload and malformed record protection. Records use a new optional section in the existing career.cfg.
L4. T2 RED missing tabs and imprecise clock, then GREEN Career controls and duration checks. Inspected empty and populated Records, Overview and Zombies in Godot Vulkan; adjusted achievement header spacing. All 84 isolated headless scripts passed without warnings or errors. Independent verification pending.
L5. Independent check S1–S6 found S5 at 80% after quitting in overtime. Moved campaign clearance to the last enemy, keeping existing victory timing. Independent recheck: 100%, 4 rewarded waves, 115 XP, 0 wins or stars. All 85 headless scripts clean; extra reward assertions passed. Keep the integrated save, UI and cross-boundary probe in one commit so the regression test has both surfaces.
L6. ab75e0c: 518 authored changed lines. High risk (profile data); review granted, four lenses approved, acknowledgement consumed. Both advisory test gaps checked in an isolated Vulkan run: actual portrait atlas created then freed on Esc; post-checkpoint final scores reloaded after victory (12100) and defeat (24200). No publishing requested.
