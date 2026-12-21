# Cleave: keep the freeze and clip-plane split, rebuild the ring question
Type: prototype
Branch: 8 Core combat
Status: closed
Blocked by: 08-19 One pace for the world: time control, 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone; 08-07 Hit-stop: keep, change or drop
Needs from other branches: 09-03 Which classes stay in 2.0 and what each one is (which weapon can cleave (blade only?)); 23-04 Three screen effects: shockwave, cut line, flash (the cut effect)
Sources: L-paper-trail ticket 22 (Cleave, OPEN, gate lifted D86); ticket 15 (pace, OPEN, D85 gate); small-magic 03-council (Cleave collides with the rebuilt heavy); E1-player.md 2.4

## Question
Keep as built (first option): the Cleave stays as built, with its ring and values as the code has them today.

First a prototype: a cleave in the test arena with the current values (aim scale 0.05, freeze 0.1 s, reach 9, width 1.2, damage 2.5x, tilt, half life 8, glow), and the same with the ring removed. The user says which feels right. Then the grilling decides: keep the world freeze and the clip-plane split (council 2026-12-18), drop the ring (council), and decide whether the Cleave is the charged blade heavy only.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- cleave_aim_scale 0.05 (combat_tuning.gd:171), cleave_freeze 0.1 (T:173), cleave_reach 9 (T:175), cleave_width 1.2 (T:176), cleave_damage_mult 2.5 (T:178), cleave_tilt_per_px 0.25 (T:180), cleave_half_life 8 (T:182), cleave_glow (T:183).
- cleave.gd is 235 lines; cleave_released at player.gd:985. Whether the ring code is gone: unchecked (08-02).
- Cleave appears in 3 test files.

## Resolution
Closed 2026-12-21 (D369), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Cleave stays as built, ring included.
