# Paper fights
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions
Needs from other branches: none
Sources: 00-state/L-paper-trail.md section 1.2 (open, branch 15: "fights decided on paper at range"); 00-state/E2-world.md sections 3 and 9 and question 11.1; git grep read-only on claude/festive-meitner-b5a1be (commit f9bab48)

## Question
Do far clashes fought "on paper" come back into the 2.0 field battle? In paper fights, two regiments far from the player stop fighting man by man and lose men by a rate, so the battle at range is decided without the player. The choices are: bring paper fights back with the festive numbers; bring them back with new numbers the user gives; drop them; or other.

## Facts it rests on
- The festive branch has the feature: `paper_range := 70.0`, `paper_contact := 10.0`, `paper_kill_rate := 0.05` (`game/scripts/combat/combat_tuning.gd:665-667` on `claude/festive-meitner-b5a1be`, checked with git grep, read-only, 2026-12-19). The logic is in `field_battle.gd:280-301` on that branch.
- valley-mode has no paper code: `paper_contact`, `paper_range` and `paper_kill_rate` have 0 hits in `game/scripts` (E2 section 3 and section 9).
- The festive base is a 400 m square field (`FIELD := 400.0`); valley-mode is 160 m by 700 m (`field_battle.gd:48-49`) (E2 section 9). The paper design was written for the square.
- The paper fight is the main feature missing from valley-mode (E2 section 9).

## Resolution
Closed 2026-12-21 (D257). "Bring it back, numbers re-fitted". Paper fights come back to Field Battle, ported from claude/festive-meitner-b5a1be (field_battle.gd 280-301), with range, contact and kill rate as tuning numbers re-fitted for the 160 by 700 m field; the user tunes them. Built when Field Battle is built (D187).
