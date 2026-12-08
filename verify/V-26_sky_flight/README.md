# V-26 — Sky-flight feel

**What is judged:** the feel of flight in an outdoor room: acceleration, damping, speed, turning and landing.

## Steps
1. `run.cmd`: starts outdoors with a flight effect active.
2. Fly horizontally, vertically and diagonally; reverse direction and release input at low and high speed.
3. Fly near the room/camera limits, then land and take off again.
4. Compare the original game if available. Judge feel, not only whether flight is technically possible.

## Pass criteria
Acceleration and damping are controllable, maximum speed matches the original, turning is responsive without oscillation, and camera/landing transitions remain stable.

## What to record
`VERDICT.md`, describing what felt too fast, slow, floaty or stiff. A short recording in `evidence/` is useful for comparison.

## On a FAIL
`godot/scripts/player.gd` `_sky_step`, its damping/speed constants and flight-effect handling. State the input sequence that makes the difference clearest.
