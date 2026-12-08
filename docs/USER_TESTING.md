# User testing

Everything that needs a person to play the game or judge how it feels. This is the only backlog for new human checks; do not add them to `TODO.md`.

- Open: not yet checked by a person.
- Reported: add the result and reproduction to `PLAYER_FEEDBACK.md`.
- Pass: remove the item here and update `IMPLEMENTED.md` if needed.
- Fail: record the report in `PLAYER_FEEDBACK.md`; the resulting agent work belongs in `TODO.md`.
- A focused launcher belongs in `verify/`; link it from the relevant item. Existing verdicts are in that kit, not repeated here.

## Correctness

- [ ] Trial-room parity: buttons1 turret sweep and button-fired shots, buttons7 moving targets, moln lightning, director alarm, w_raiders waves, doors and prizes. Automated checks passed turret fire/sweep, buttons1 completion and wave progression; buttons7 state after terminal travel still needs confirmation.

- [ ] Stable 24 + Surface continuous map: level walk both directions, 400 px drop up to the original Surface tunnel, outdoor backdrop/music, save/load and legacy-Surf migration, critical/overload restrictions: [V-01](../verify/V-01_begin_exit/README.md).
- [ ] Protectron jet over walls; `pole` alicorns in the talisman trial and mtn; `pole2` shield hit in a window. Only `pole2` was exercised on a spawned unit.
- [ ] Overload blocks travel: `hardinv 1`, heavy items, `land surf` from rbl shows `nocont2` (also covered at the seam in V-01).
- [ ] Boss HP bar in a real boss room.
- [ ] Enemy AI: speech bubbles on alert/damage/death; zebra fade, held-weapon alpha and NPC/pet/turret targeting under infravision; four throws then ramming; flyer standoff; `quiet 0..3` behavior.
- [ ] Destructible room borders: break concrete between horizontal and vertical neighbours, confirm holes/collision/art update and persist after room streaming or save/load. Outer-map and back-room borders must remain intact.

## First full run: begin to surf

- [ ] Tutorial quest arrows: appear on the prompted cabinet, wall, chest and terminals; visible above other art and unexplored fog; clear after interaction and stay cleared after room streaming and save/load.

One continuous run: water in the four rooms, terminals, four checkpoints, save / quit / load, a vendor, a crate, SATS, a grenade, both wheels. Use the open reports in `PLAYER_FEEDBACK.md` and existing `verify/` launchers for focused follow-ups.

- [ ] Y on a real rune lock and on an alarm mine; prompt glyphs for R3, Share, Y.
- [ ] Object drop shadows, indoor-door `comein`, alarm / robocell `active` frames, home-stable turrets, door autoclose, teleport spark burst.
- [ ] Combat and movement: lurk, crouch, dodge, amulet, telekinesis, rebar, stairs, PipBuck log.
- [ ] Enemy telekinesis grabbing the player (alicorn1–3, ghouls ss 2 / 7) and jumping free.
- [ ] Player rig: lurk, swim (armour on `body_plav`), alicorn death (`dieali`), menu / Load previews.
- [ ] Far-leg armour under the PipBuck: [V-04 jumpsuit armour](../verify/V-04_jumpsuit_armour/README.md).

## Controls and UI

- [ ] Esc, Tab and pad Start in play; synthetic Esc did not trigger.
- [ ] Sky-flight feel.

## Second full run

After the automated checks and every-land soak:

- [ ] Full run to an ending, controller only, in the base game.
- [ ] Shorter run in the DLC mode.

## Release

- [ ] Inspect `_trash/` before it is emptied (`_trash/unused`, `_trash/dead_code`, `_trash/pony_frames`, …).
- [ ] Smoke-test the exported Windows and Linux builds using `build/TESTER_GUIDE.md`.
