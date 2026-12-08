# V-24 — Player rig animation

**What is judged:** player animation beyond the existing armour-specific V-04 check.

## Steps
1. `run_lurk.cmd`: lurk behind suitable small and large cover; watch entry, held frame and exit. V-11 covers stealth behaviour.
2. `run_swim.cmd`: enter deep water and swim in both directions. Equip armour and confirm it follows `body_plav` rather than a land pose.
3. `run_alicorn.cmd`: trigger alicorn death and inspect the complete `dieali` clip, final pose and respawn transition.
4. `run_menu.cmd`: inspect the main-menu pony and Load character previews; compare pose, equipment and animation with live play.

## Pass criteria
All clips use the intended body parts, anchors and armour, with no standing frame, doubled sprite or abrupt wrong pose. Previews match the saved character.

## What to record
`VERDICT.md`, with clip, armour and preview slot. Save failures to `evidence/`.

## On a FAIL
`godot/scripts/pony_puppet.gd`, `player.gd`, rig runtime and menu/load preview code. V-04 remains the dedicated far-leg armour check.
