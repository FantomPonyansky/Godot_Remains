# V-22 — Combat and movement interactions

**What is judged:** a compact set of core movement, magic and combat interactions, with the PipBuck log visible.

## Steps
1. `run.cmd`: crouch and dodge on flat ground and near a crate; use amulet and telekinesis on suitable objects.
2. Perform rebar/melee attacks at close range; inspect hit response and animation.
3. Climb stairs and ladders in both directions, including at a wall and hatch.
4. Open the PipBuck log and confirm combat, item and interaction messages are readable and correctly coloured.
5. Lurk behaviour has its own dedicated check: V-11. Record only regressions here and use V-11 for its full verdict.

## Pass criteria
Each action starts and ends cleanly, animations/layers remain correct, no unintended repeated action occurs, and the log records the expected events.

## What to record
`VERDICT.md`, naming input, target and room for any failure. Add screenshots of the log or animation to `evidence/`.

## On a FAIL
`godot/scripts/player.gd`, `held_prop.gd`, `player_melee.gd`, `stair_slope.gd`, and PipBuck log code.
