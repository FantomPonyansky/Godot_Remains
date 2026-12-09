# V-27 — Exported-build smoke test

**What is judged:** the exported Windows and Linux packages, not a full playthrough and not running from the Godot editor.

## Steps
1. `run_windows.cmd` on Windows, or `run_linux.cmd` on Linux. Use the shipped export and its pck/patches; do not substitute the project launcher.
2. Start a new game, move and interact, open/close the PipBuck, then save and quit.
3. Continue the save and confirm the same character, land and inventory.
4. Check one combat encounter and one land transition. Inspect the log for missing resources or script errors.

## Pass criteria
Both available exports launch without editor dependencies, basic play and UI work, saves round-trip, and no missing asset/script error appears. Record each OS separately in the verdict.

## What to record
`VERDICT.md`, with OS, build/patch version and result per platform. Attach relevant logs or screenshots in `evidence/`.

## On a FAIL
Follow `build/TESTER_GUIDE.md`. Include executable name, patch stack, first failing action and the complete error line.
