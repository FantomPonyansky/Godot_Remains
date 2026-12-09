# V-20 — Gamepad interaction actions and glyphs

**What is judged:** real controller actions on contextual objects, and the glyphs shown for them.

## Steps
1. `run.cmd`: connect a controller before launch. At a rune/reboot/alarm object, tap Y and confirm the contextual crack action. At an ordinary object, Y must retain its normal reload behaviour.
2. At an alarm mine, use Y and confirm the intended contextual interaction and prompt.
3. Tap R3 for quick healing; hold R3 for a quick magic potion. Use Share for the armour ability.
4. Check the on-screen glyphs for Y, R3 and Share after switching between keyboard and controller. The first controller press must both switch glyphs and perform its action.

## Pass criteria
Every action occurs once with the correct tap/hold distinction. Prompts match the active pad and actual action; no first press is swallowed.

## What to record
`VERDICT.md`, with controller model, object, action and glyph shown. Save a screenshot of an incorrect prompt in `evidence/`.

## On a FAIL
`godot/scripts/` input bindings, pad gestures, prompts and player interaction code. Include whether the object was a rune, reboot, alarm or ordinary target.
