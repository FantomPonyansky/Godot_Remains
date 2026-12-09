# V-21 — Object shadows and animations

**What is judged:** small visual object behaviours that are easy to miss in a broad playthrough.

## Steps
1. `run.cmd`: inspect object drop shadows indoors and outdoors; they must remain attached and use the intended shape/opacity.
2. Use an indoor door and watch `comein`; leave it and watch automatic closing.
3. Activate an alarm and a robocell; inspect their `active` frames and return to idle after deactivation where applicable.
4. `run_turrets.cmd`: observe the home-stable turrets and their animation/attack behaviour.
5. `run_teleport.cmd`: use the checkpoint teleport and watch the spark burst at departure and arrival.

## Pass criteria
Shadows, door transitions, alarm/robocell states, stable turrets and teleport sparks all appear at the right time, with correct layering and no stuck frame.

## What to record
`VERDICT.md`, naming the object and animation. Save screenshots or short recordings to `evidence/`.

## On a FAIL
`godot/scripts/map/obj_art.gd`, `door_art.gd`, `land_props.gd`, checkpoint and stable-turret code. Identify the exact missing/stuck frame.
