# V-17 — Enemy AI and visibility

**What is judged:** observable AI behaviour and visibility rules in short controlled encounters.

## Steps
1. `run.cmd`: alert a zebra, damage it and let it die. Check alert/damage/death speech, zebra fade and held-weapon alpha.
2. Toggle infravision with its spell. Check NPC, pet and turret targeting: hidden or friendly targets must not become invalid targets.
3. Use a throwing enemy. Confirm four throws before it switches to ramming.
4. Use a flyer. Confirm it keeps its intended standoff instead of constantly touching the player.
5. `run_quiet0.cmd`, `run_quiet1.cmd`, `run_quiet2.cmd`: compare none, movement/decisions, and senses. `run.cmd` restores full attacks.

## Pass criteria
Speech and fades occur at the right events, infravision targeting is valid, the throw/ram sequence and flyer spacing match the original, and each quiet level adds only its documented behaviour.

## What to record
`VERDICT.md`, with enemy id, quiet level and observed sequence for each case. Add video to `evidence/` for timing/targeting failures.

## On a FAIL
`godot/scripts/enemy.gd` and the relevant brain in `godot/scripts/units/`. State which of senses, decisions, movement or attacks differed.
