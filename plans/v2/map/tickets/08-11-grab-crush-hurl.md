# Grab, crush and hurl: keep, rework or rebuild
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone
Needs from other branches: 13-07 Enemy reactions to hits (which enemies can be grabbed (enemy weights)); 21-13 Characters, creatures and animation: grab, carry and chain animations (grab and carry animations)
Sources: E1-player.md 2.8; audit B5 (held minion takes unscaled blows, UNVERIFIED: audit line 15, 82); council hard-coded list (audit-swarm.md:103)

## Question
Keep as built (first option): grab, squeeze, slam, crush, hurl and drop stay as they are today.

Which grab parts stay? Parts: the grab (hold Mouse left 0.3 s), squeeze, slam, crush, hurl, drop, the shields, the finisher on a broken enemy. Also: does a held enemy's blows get scaled (audit B5, not yet verified)?

## Facts it rests on
- grab_hold_time 0.3 s (player.gd:296-306). grab_reach 2.4, grab_arc_degrees 60 (combat_tuning.gd 672-673). crush_time 0.3 (T:675). hurl_speed 20, hurl_lift 3, hurl_burst_radius 3 (T:677-679). grab_move_factor 0.6 (T:681). large_carry_factor 0.5, large_throw_factor 0.6 (T:684-685). grab_clamp_time 0.08 (T:211).
- grabber.gd 264 lines: grab 88, update 113, squeeze_damage 149, slam 157, crush 192, hurl 222, drop 238, shields 247.
- Some hard-coded grab numbers are not in the tuning file (audit-swarm.md:103 list; which are moved is unchecked).
- Grab appears in 7 test files.

## Resolution
Closed 2026-12-21 (D337). "Take all five". Grab, squeeze, slam, crush, hurl and drop stay as built, with the shields and the finisher.
