# V-15 — Overload blocks travel

**What is judged:** hard-inventory overload prevents travel to a non-base land and gives the original message.

## Steps
1. `run.cmd`: starts in the base with hard inventory enabled and enough weight to overload you.
2. Open the console (`~`) and enter `land surf`.
3. Drop or stash enough equipment to leave overload, then try `land surf` again.

## Pass criteria
While overloaded, travel is refused and `nocont2` is shown. After returning below the limit, travel works normally. The base itself remains accessible under the original rule.

## What to record
`VERDICT.md`, with the shown weight/limits, exact message and whether travel occurred. Screenshot a wrong result in `evidence/`.

## On a FAIL
`godot/scripts/inventory.gd` `speed_shtr`, `godot/scripts/autoload/travel.gd`, and `game.gd` travel rules. V-01 separately covers the Stable/Surface seam.
