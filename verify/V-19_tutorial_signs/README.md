# V-19 — Tutorial quest arrows

**What is judged:** the tutorial's quest arrows appear on the intended objects, ignore fog, and clear permanently after use.

## Steps
1. `run.cmd`: follow the tutorial prompts normally. Check the cabinet, wooden wall, ceiling container, chest, both terminals and station as their arrows appear.
2. Watch at least one arrow while its object is behind other art and at least one in unexplored/dark fog.
3. Complete each prompted interaction. Its arrow must stop appearing.
4. Leave the room far enough to stream it out and return; cleared arrows must stay cleared.
5. Save, quit and reload; repeat the persistence check.

## Pass criteria
Every prompted target receives an arrow, drawn above all objects and unexplored fog. Interaction clears it; room streaming and save/load never restore a cleared arrow.

## What to record
`VERDICT.md`, with tutorial target/prompt, fog state and which persistence check was performed. Save `evidence/V-19_fog.png` and any failure.

## On a FAIL
`godot/scripts/map/interact_signs.gd`, `godot/scripts/land_props.gd` target lookup, `godot/scripts/map/land_memory.gd`, `godot/scripts/units/unit_fx.gd` overlay.
