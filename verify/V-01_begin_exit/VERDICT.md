# V-01 — automated verdict

2026-12-06. Human play check is still open; these are automated checks only.

- `merge_begin_surf.py --check`: merged `rooms_begin.json` is reproducible from its two pristine sources and regenerates collision/visual data.
- Layout revised at the user's request: 41 rooms, no ladder. A new connector at (4,2) matches the Stable floor. Surf's original first room is moved to (5,1), above the next Surface room; its left end opens down into the connector. The 400 px drop is safe because the original has no ordinary fall damage.
- Live game-scene probe: 41 rooms, full map 32640 × 5000 px, connector and relocated arrival, Surface fog room, and indoor → outdoor → indoor backdrop switching.
- Migration: legacy Surf entities, doors, fog, drops and ghosts use the relocated arrival cell; active player coordinates follow it too.
- `python tools/run_checks.py --only compile_all,boot_game,save_roundtrip,save_roundtrip_story,save_migrate`: all five passed; each full round-trip 5134 / 5134; migration 10 / 10.
- `test_begin_surf_migration.gd`: `BEGIN_SURF_MIGRATION_OK`, including the relocated arrival room.
- 2026-12-08: the former exit no longer applies critical-organ or overload travel restrictions. `test_tutorial_organs.gd` verifies the original medical floors and no organ failure before the first camp visit, then normal organ failure afterward (11 / 11). `compile_all` and `boot_game` passed. Updated manual critical/overload walking checks remain open.

The human route and visual/feel checks in `README.md` remain to be played.
