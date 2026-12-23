# Where the combat numbers live: the tuning file or the code
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 29-04 Code architecture and health: feel numbers into the tuning file (the code health rules (the file layout))
Sources: E1-player.md section 5.3 and the coverage summary; ledger D15 (feel numbers go in combat_tuning.tres); CLAUDE.md "Feel numbers belong in combat_tuning.tres"; docs/archive/council/audit-swarm-2026-12-18.md:61

## Question
Keep as built (first option): the numbers stay where they are in code today.

The rule says every feel number goes in the tuning file, but some are typed in code: the element reaction constants (3.0, 3.5, 3.0 at element_reactions.gd:14-16) and damage multipliers (1.5, 0.9, 0.5, 0.4 at :31-72), plus numbers in grabber, chain, player and camera_rig. Does 2.0 move all of them now, or only the combat ones? The user decides the rule's scope.

## Facts it rests on
- element_reactions.gd:14-16 and :31-72 hold typed numbers (E1 5.3, FACT).
- Council swarm lists feel numbers in player.gd, grabber.gd, chain.gd, camera_rig.gd (audit-swarm.md:61, 103).
- game/tuning/combat_tuning.tres holds no values (only a script reference) (E1 section 0, FACT). The numbers are @export defaults in combat_tuning.gd.

## Resolution
Closed 2026-12-21 (D287). "Take both". Answered by D273 (duplicate): numbers move into combat_tuning.tres one system at a time as each is built.
