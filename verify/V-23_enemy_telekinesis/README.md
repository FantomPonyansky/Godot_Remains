# V-23 — Enemy telekinesis grabs the player

**What is judged:** hostile alicorn and ghoul telekinesis, including escaping by jumping.

## Steps
1. `run_alicorn.cmd`: let alicorn1 grab you with telekinesis. Repeat with alicorn2 and alicorn3 using the console `spawn` command.
2. While held, jump repeatedly to break free. Confirm the hold has a readable start/end and does not persist afterward.
3. `run_ghoul.cmd`: starts with `zombie2`; use `spawn zombie7` for the other ss 2 / 7 ghoul variant. Let each grab you and jump free again.

## Pass criteria
The intended enemies can grab the player, movement is constrained as in the original, jumping frees the player, and no control/camera/levitation state remains stuck.

## What to record
`VERDICT.md`, with exact enemy id/variant and whether escape succeeded. A short recording in `evidence/` is preferred for failures.

## On a FAIL
`godot/scripts/units/` alicorn and ghoul brains, `godot/scripts/player.gd` telekinesis/grab handling.
