# V-14 — Protectron and alicorn special moves

**What is judged:** three special movement/defence behaviours in their intended encounters.

## Steps
1. `run_protectron.cmd`: approach the protectron near a wall. Confirm its jet carries it over the wall, with sensible flame, movement and landing.
2. `run_talisman.cmd`: approach the pole alicorns. Confirm they use the pole behaviour rather than ordinary ground movement.
3. `run_mtn.cmd`: find the pole alicorn encounter and repeat the check.
4. `run_shield.cmd`: attack the pole2 alicorn only while its shield window is open. Confirm hits outside the window are blocked and hits inside register.

## Pass criteria
The jet clears walls; pole alicorns behave correctly in both encounters; pole2 has a readable, functional shield opening. Pole2 has previously only been exercised on a spawned unit.

## What to record
`VERDICT.md`, naming the encounter, attack used and shield timing. Record video in `evidence/` for movement or timing failures.

## On a FAIL
`godot/scripts/units/` protectron and alicorn brains. Include whether this was an authored encounter or a console-spawned unit.
