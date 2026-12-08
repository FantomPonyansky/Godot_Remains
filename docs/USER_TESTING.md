# User testing

Everything that needs a person to play the game or judge how it feels. This is the only backlog for new human checks; do not add them to `TODO.md`.

- Open: not yet checked by a person.
- Reported: add the result and reproduction to `PLAYER_FEEDBACK.md`.
- Pass: remove the item here and update `IMPLEMENTED.md` if needed.
- Fail: record the report in `PLAYER_FEEDBACK.md`; the resulting agent work belongs in `TODO.md`.
- Every check has a dedicated `verify/V-num_*` folder with focused steps and a verdict. Alternate launchers cover related scenarios of the same check.
- Full-game runs are not required. Keep human checks short and independent; automated suites cover broad regression passes.

## World and objects

- [ ] [V-01](../verify/V-01_begin_exit/README.md): Stable 24 + Surface continuous map: walk both directions, the 400 px drop, outdoor backdrop/music, save/load and legacy-Surf migration, critical/overload restrictions.
- [ ] [V-13](../verify/V-13_trial_rooms/README.md): all 31 non-boss trials, each with its own launcher and verdict row. Covers puzzle routes, buttons, hazards, platforms, water, combat encounters, terminal travel, quest updates, doors and unique rewards. Automated checks cover some mechanisms but do not replace the per-room play checks.
- [ ] [V-14](../verify/V-14_enemy_special_moves/README.md): protectron jet over walls; `pole` alicorns in the talisman trial and mtn; `pole2` shield hit window. Only `pole2` was previously exercised on a spawned unit.
- [ ] [V-15](../verify/V-15_overload_travel/README.md): `hardinv 1`, heavy items, `land surf` from rbl shows `nocont2`; travel works after dropping weight.
- [ ] [V-16](../verify/V-16_boss_hp_bar/README.md): boss HP bar in a real boss room.
- [ ] [V-17](../verify/V-17_enemy_ai/README.md): speech bubbles on alert/damage/death; zebra fade, held-weapon alpha and NPC/pet/turret targeting under infravision; four throws then ramming; flyer standoff; `quiet 0..3` behavior.
- [ ] [V-18](../verify/V-18_room_borders/README.md): break concrete between horizontal and vertical neighbours; confirm holes/collision/art persist after room streaming and save/load. Outer-map and back-room borders must remain intact.
- [ ] [V-19](../verify/V-19_tutorial_signs/README.md): tutorial arrows on the prompted cabinet, wall, chest and terminals; visible above objects and unexplored fog; cleared after interaction and persistent after streaming and save/load.
- [ ] [V-20](../verify/V-20_gamepad_actions/README.md): Y on a rune lock and alarm mine; R3, Share and Y prompt glyphs and tap/hold actions.
- [ ] [V-21](../verify/V-21_object_animations/README.md): object drop shadows, indoor-door `comein`, alarm / robocell `active` frames, home-stable turrets, door autoclose, teleport spark burst.

## Characters and controls

- [ ] [V-02](../verify/V-02_terminals/README.md): terminal use point and access-terminal hack.
- [ ] [V-04](../verify/V-04_jumpsuit_armour/README.md): far-leg armour under the PipBuck.
- [ ] [V-11](../verify/V-11_lurk/README.md): lurking behind cover, visual layers and enemy detection.
- [ ] [V-22](../verify/V-22_combat_movement/README.md): crouch, dodge, amulet, telekinesis, rebar, stairs and PipBuck log.
- [ ] [V-23](../verify/V-23_enemy_telekinesis/README.md): enemy telekinesis grabbing the player (alicorn1–3, ghouls ss 2 / 7) and jumping free.
- [ ] [V-24](../verify/V-24_player_rig/README.md): player rig lurk, swim with armour on `body_plav`, alicorn death (`dieali`), and menu / Load previews.
- [ ] [V-25](../verify/V-25_pause_back_input/README.md): physical Esc, Tab and pad Start in play and UI; synthetic Esc did not trigger.
- [ ] [V-26](../verify/V-26_sky_flight/README.md): sky-flight acceleration, damping, speed, turning and landing.

## Release

- [ ] [V-27](../verify/V-27_export_smoke/README.md): smoke-test the exported Windows and Linux builds using `build/TESTER_GUIDE.md`.
