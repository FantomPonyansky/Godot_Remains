# V-18 — Destructible room borders

**What is judged:** shared concrete borders break correctly while map and isolated-room boundaries remain intact.

## Steps
1. `run.cmd`: use the supplied weapons to break a concrete wall between horizontal neighbouring rooms. Repeat at a vertical neighbour.
2. Walk/shoot through both openings; confirm collision, wall art and the room connection update.
3. Leave the rooms far enough to stream them out, return, and confirm the same holes remain.
4. Save, quit and reload; confirm the holes still remain.
5. Try the outer map boundary and a back-room boundary. These must stay intact.

## Pass criteria
Only eligible shared concrete breaks. Holes have correct art and collision, survive streaming and save/load; outer-map and back-room borders remain indestructible.

## What to record
`VERDICT.md`, with room addresses, wall side and whether failure occurred before/after streaming or loading. Add before/after screenshots to `evidence/`.

## On a FAIL
`godot/scripts/map/room_flags.gd`, `godot/scripts/wall_span.gd`, `godot/scripts/map/land_memory.gd` broken-wall records.
