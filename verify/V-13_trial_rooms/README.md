# V-13 — All 31 trial rooms

**What is judged:** every non-boss trial's intended route, distinctive mechanism, completion and rewards. Run one room at a time. This is not a combat-difficulty benchmark or a full-game run. Boss arenas and enemy special moves have their own checks.

Each launcher starts in its trial with `god 1`. Read the room's `termh` hint when present. Complete the intended route; do not teleport past the mechanism being tested. Record a result for every numbered row in `VERDICT.md`.

## Plant
1. `run_labirint.cmd` — **labirint:** navigate the dark maze, including one-block passages using up + left/right. Remembered geometry stays dim while unseen geometry and units stay hidden. Find the safe and exit.
2. `run_buttons1.cmd` — **buttons1:** watch the turret sweep; shoot every red button and confirm button-fired shots, completion, doors and prize.
3. `run_radioactive.cmd` — **radioactive:** cross the radioactive zone using its doors/buttons and available protection. Radiation sources, water, traps and the ultradash reward work.
4. `run_buttons2.cmd` — **buttons2:** activate both outer buttons within the timed window; the upper button opens the side routes. Reach the central safe.
5. `run_buttons3.cmd` — **buttons3:** throw explosives to press all red buttons; S.A.T.S. aiming and throw strength work. Reach the glycerol prize.
6. `run_sliv.cmd` — **sliv:** swim the radioactive-water route, use the button/detonator and reach the tool reward. Fish, water and explosives behave correctly.
7. `run_tower2.cmd` — **tower2:** use the room's crates, buttons and moving platform to reach the calipers at the top. The platform carries the player without clipping or leaving them behind.

## Sewer
8. `run_slimes.cmd` — **slimes:** reach the end without stepping on slime; acid, spikes, water and the bong safe work. A chemical-protection suit reduces acid damage.
9. `run_tower1.cmd` — **tower1:** use boxes to climb to the upper passage without levitation. Obtain the bolt cutter and reach the safe.
10. `run_camp.cmd` — **camp:** entering starts Velvet's dialogue and advances `storyFind`. Use the camp interaction for the follow-up dialogue, then collect the diary.

## Stable
11. `run_doors.cmd` — **doors:** read the number behind the box and use its binary representation to set the seven switches. Every switch toggles its own door combination; open all armoured doors and reach the cryo reward.
12. `run_buttons4.cmd` — **buttons4:** activate each of the six buttons using its required damage type; the trap/mine route and emerald reward work.
13. `run_lift.cmd` — **lift:** gain sufficient falling speed to overcome the anti-gravity lift; hatches, water/electricity and the mint reward work.
14. `run_platform.cmd` — **platform:** ride the moving platforms and use the button route. Timings, carrying and laser/water hazards work; reach the pipe weapon.
15. `run_digger.cmd` — **digger:** explore the dug-out combat room, fight its creatures and find the sapphire safe. Enemy spawns do not block completion.
16. `run_tech.cmd` — **tech:** find the passage through the technical-compartment maze using its buttons/platforms. Electrical hazards and terminals work; reach the oscilloscope.
17. `run_data.cmd` — **data:** use terminals and doors, including locked/mined terminals and security. `collectData` advances on entry; retrieve the EQD data and pass card.
18. `run_floating.cmd` — **floating:** navigate muddy water, fix mechanisms and use the buttons/terminals. Only live sight reveals units; remembered geometry stays dim. Reach the glycerol.
19. `run_lasertag.cmd` — **lasertag:** avoid or disarm laser traps, use the buttons/lift and enemy spawns, and reach the ruby. Leaving closes the intended doors.

## Mane
20. `run_away.cmd` — **away:** the alarm starts the alicorn encounter; defeat it. Touching the safe moves it, plays its dialogue and opens the reward route.
21. `run_buttons5.cmd` — **buttons5:** activate all four buttons over the bottomless room. Explosions, electricity and the grenade reward work.
22. `run_speed.cmd` — **speed:** press the button, run to the other side before the door closes and reach the cigars. The timed reset leaves the puzzle retryable.

## Canterlot
23. `run_buttons6.cmd` — **buttons6:** shoot all six buttons quickly enough for them to glow simultaneously. The hatch/door route and safe work.
24. `run_jump.cmd` — **jump:** complete the jumping/slime route without levitation or teleport powers; the higher-jump reward and safe are reachable.
25. `run_sphera.cmd` — **sphera:** interact with the dark spheres to traverse the room; the moving platform and skill-point reward work.
26. `run_zaput.cmd` — **zaput:** reach the top within the time limit; the reversed-left/right effect works without making the route impossible. Reach the safe.
27. `run_talisman.cmd` — **talisman:** fight the alicorn encounter, use the button/platform route and retrieve the talisman. V-14 separately judges pole/shield combat moves.
28. `run_sttech.cmd` — **sttech:** clear the necros/ghoul encounter, use the terminal dialogue and advance both `hydroPon` stages. Retrieve the terminal's reward.

## Enclave
29. `run_buttons7.cmd` — **buttons7:** light all six moving targets simultaneously. Use the access terminal, leave through it and return; target and room state remain correct.
30. `run_electro.cmd` — **electro:** turn off the electric fence before touching metal floors, stairs, beams or doors. Use the panel/button/door route and reach the reward.
31. `run_moln.cmd` — **moln:** observe the lightning warning, cycle and hit area, then pass through the discharges and reach the prize.

## Pass criteria
All **31 trials** have a recorded result. Each intended mechanism is visible, reacts correctly and can be completed. Doors, moving objects, hazards, quest updates and unique rewards work. No incorrect input, terminal travel or room exit permanently makes a trial unwinnable.

## What to record
`VERDICT.md`: check off each numbered trial with PASS/FAIL/PARTIAL. For a failure name the launcher, room and exact step. Add screenshots or a short recording to `evidence/`.

## On a FAIL
Identify the trial id and owning trial/object script; include the last console response and whether the failure followed terminal travel. Do not mark the set PASS when any individual room is untested.
