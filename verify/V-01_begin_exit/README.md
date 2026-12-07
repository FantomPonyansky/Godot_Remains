# V-01 — Stable 24 and Surface are one map

**What is judged:** the shared 42-room Begin/Surface land, walking both ways through the old exit, the new level connector, the original travel restrictions, and save/load across the seam.

## Steps
1. `run.cmd`. You start healthy a few cells left of the exit in room 3,2. Walk right into the new arrival tunnel without teleporting. There must be no loading screen, scene rebuild, ladder or height change.
2. Continue to the right end of the connector and walk back left into the Stable. Both directions are on the same floor.
3. Walk right to the connector's far end and fall through the ceiling opening into the original Surface arrival tunnel below (400 px). No fall damage should occur. Walk right through the tunnel into the original Surface route.
4. Cross the seam again. The stable's indoor backdrop must change to the outdoor sky and dark clouds; room lighting and music should follow the room options.
5. Save on the Surface side, quit, and load. You must resume in the shared Begin land at the saved position. Repeat on the stable side. If you have an older save made in `surf`, load it too: opened/broken doors, drops and explored map should survive.
6. `run_critical.cmd`. Same exit, head at 1 hit point. Walk right into the exit. Then open the console (`~`), type `heal`, close it, and try again.
7. `run_overload.cmd`. Same exit with hard-inventory overload. Walk right.

## Pass criteria
- **PASS:** healthy travel is continuous and level in both directions; the 400 px drop into the original upper tunnel is safe and traversable; no loading screen or teleport occurs. The outdoor backdrop and room options apply. Saves resume at the right place and old Surf memory survives. Critical health shows `nocont` and blocks the exit until healed; overload shows `nocont2`.
- **FAIL:** a wall, physics trap or invisible boundary blocks either direction; the game rebuilds the land; backdrop/music stay wrong; migration loses world state; either restriction is bypassed.

## What to record
`VERDICT.md`, plus screenshots of the seam from both sides and any failure. Do not record a verdict based only on a debug `tp`: that bypasses the walkability check.
