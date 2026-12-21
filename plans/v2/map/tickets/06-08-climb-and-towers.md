# Climbing mossy walls and tower climbs
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (which levels have climbable walls and towers)
Informs: 17-09 Height of the tower climb gap (the climbing rules can be decided before the tower climb gap height)
Sources: E1-player.md 1.9; ledger D95; HANDOFF.md (ArenaGame) lines 19-20 (tower climb gap); L-paper-trail HANDOFF row (branch 6, climb gap)

## Question
Keep as built (first option): climbing stays as built, and the tower gap stays at 4.3 m (the value in code today).

(The tower gap height itself, 3.6 m vs 4.3 m, is settled in 17-09 Height of the tower climb gap; this ticket is about how climbing works.)
Which climb rules stay? (a) Climb walls in group climbable at the climb speed, pop up at the top. (b) The tower climb gap: it changed from 3.6 m to 4.3 m with no user decision recorded. The user picks 3.6, 4.3, or another value.

## Facts it rests on
- climb_speed 5.0, climb_top_pop 3.0 (combat_tuning.gd 96-99). Code: arena_course.gd:10-30, endless_arena.gd:248.
- Climb appears in 4 test files. Arena only as far as checked (valley unchecked).
- HANDOFF.md (ArenaGame) lines 19-20: tower climb gap changed from 3.6 m to 4.3 m; ledger D95 says towers are climbs but has no decision on the gap.

## Resolution
Closed 2026-12-21 (D291). "Take all seven". Climbing stays as built: climbable walls at the climb speed, pop up at the top; the tower gap height is 17-09's.
