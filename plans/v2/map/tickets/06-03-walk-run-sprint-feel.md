# Walk, run, sprint and acceleration: keep, rework or rebuild
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: none
Sources: E1-player.md section 1.1; L-paper-trail ticket 31; 00-decisions-ledger D15 (feel numbers in the tuning file)

## Question
Keep as built (first option): walk, sprint and stamina numbers stay as they are in combat_tuning today.

Which part of ground movement stays as it is, is reworked, or is rebuilt?
Parts: walk speed, sprint speed (Shift), acceleration and friction, momentum decay, crouch speed, sprint stamina cost, sprint stamina recovery.
For each part the user picks keep, rework or rebuild.

## Facts it rests on
- move_speed 5.0, sprint_speed 13.0, ground_accel 70, max_speed 40, ground_friction 32, momentum_decay 1.5, crouch_speed 2.9 (combat_tuning.gd lines 50-109, E1 1.1).
- Sprint costs 12 stamina per second, recovery 25% (combat_tuning.gd 142, 148).
- Walking has no recorded bug. Test file game/tests/tests_player.gd has sprint cases (not read line by line).
- Council swarm lists hard-coded feel numbers in player.gd as a risk (docs/archive/council/audit-swarm-2026-12-18.md:61). Not checked which numbers.

## Resolution
Closed 2026-12-21 (D354), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Walk, sprint and stamina keep today's numbers.
