# V-16 — Boss HP bar

**What is judged:** the boss health bar in a real boss arena, not a console-spawned ordinary enemy.

## Steps
1. `run.cmd`: enters a boss arena with god mode enabled.
2. Approach until the fight starts. Watch the bar appear and identify the boss.
3. Damage the boss, allow it to heal or change phase if applicable, then defeat it.

## Pass criteria
The correct boss name and HP bar appear at fight start, track actual health and phase changes, and disappear when the fight ends. It does not cover essential HUD elements.

## What to record
`VERDICT.md`, with boss id, arena and each phase checked. Save `evidence/V-16_boss_bar.png` or a recording of a failure.

## On a FAIL
`godot/scripts/` boss brain and boss HUD code. Include current/max HP and whether the bar was absent, stale or wrongly labelled.
