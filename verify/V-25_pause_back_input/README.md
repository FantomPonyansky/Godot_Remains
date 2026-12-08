# V-25 — Pause and back input

**What is judged:** keyboard and controller pause/back actions in live gameplay and opened UI screens.

## Steps
1. `run.cmd`: press Esc, then Tab, then controller Start during ordinary play. Test each separately.
2. Repeat with the PipBuck, inventory and a dialogue open; confirm the expected screen opens/closes without passing input to the game.
3. Switch between keyboard and pad and test the first press after each switch.

## Pass criteria
Each key/button opens or closes exactly the intended screen, once per press. The player does not move, attack or interact behind the UI. Synthetic Esc previously did not trigger, so this must be checked with physical input.

## What to record
`VERDICT.md`, with physical input device, starting screen and resulting screen. Include any swallowed or duplicated press.

## On a FAIL
`godot/scripts/` local input, UI navigation, travel/control blocking and PipBuck input handling.
