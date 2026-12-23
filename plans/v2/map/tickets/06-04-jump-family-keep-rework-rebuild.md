# Jump, charged jump, fall gravity and double jump
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: none
Sources: E1-player.md 1.2, 1.3; ledger D53, D58, D60; L-paper-trail ticket 31 and docs/archive/AUDIT_2026-12-19b.md item 6 (air jump pose); movesets tickets 03 and 05

## Question
Keep as built (first option): the jump family stays as built, with double jump height 13.0 (the value in code).

Which jump parts stay, change or go?
Parts: (a) ground jump with charge (hold Space up to a cap), (b) fall gravity heavier on the way down, (c) double jump once per airtime (Space twice), (d) the double jump height, (e) the air jump pose, (f) the jump buffer and short hop on early release.
Double jump height: 13.0 (combat_tuning.gd 276, code name double_jump_up) or the 12 the old ticket names (double_jump_velocity). The user picks one number.

## Facts it rests on
- Jump numbers: gravity 20, fall_gravity_mult 1.8, jump_velocity_base 9.5, jump_speed_scale 0.25, jump_velocity_max 22, jump_charge_time 2.0, jump_charge_max 1.3 (combat_tuning.gd 59-66, 185-188).
- double_jump_up 13.0 (combat_tuning.gd:276, used at god_moves.gd:92). The name double_jump_velocity does not exist in code (E1 1.3).
- The once-per-airtime flag named in the old ticket was not found by grep (E1 1.3). How the rule is enforced is unchecked.
- Jump buffer and early-release hop: planned in old ticket 31; not confirmed in code (E1 1.2, unchecked).

## Resolution
Closed 2026-12-21 (D355), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The jump family stays as built (double jump 13.0).
