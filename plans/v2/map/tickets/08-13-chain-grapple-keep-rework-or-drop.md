# The chain (grapple hook): keep, rework or drop
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone
Needs from other branches: 21-13 Characters, creatures and animation: grab, carry and chain animations (chain animations; none in the clip list, unchecked)
Sources: E1-player.md 2.11; audit B8 (wheel carries over on respawn, UNVERIFIED); ledger D2 (kept from valley? chain not named)

## Question
Keep as built (first option): the chain stays with all its parts as built today.

Which chain parts stay? Parts: the fire (light hold with no enemy in reach), target cone and range, reel in (wheel), the pull and yank, the swing, the fling, the wall slam, the kick. Also: does a wheel scroll while dead reel the chain on respawn (audit B8, not verified)?

## Facts it rests on
- chain.gd is 769 lines. find_target 77, fire 171, _pull_rope 352, _swing 428, _fling 460, _wall_slam 481, kick 559.
- chain_range 25, chain_cone_deg 20, chain_speed 130, chain_reel_speed 29, chain_yank_speed 40, chain_swing_max 60, chain_slam_min 14 (combat_tuning.gd 688-716).
- Chain appears in 4 test files. Valley vs arena status unchecked.

## Resolution
Closed 2026-12-21 (D370), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The chain (grapple hook) stays as built.
