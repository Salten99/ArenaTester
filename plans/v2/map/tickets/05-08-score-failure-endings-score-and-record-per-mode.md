# Score, failure and endings: score and record per mode
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Progression and meta: what counts across modes; Score, failure and endings: how Play and Tutorial end
Needs from other branches: none
Sources: 02-breadth.md (branch 5: "a record of how you did"); 00-state/D-modes.md Q4 and section 5 (Play shows wave and kills, no best score, no high-score logic found, unchecked); plans/v2/00-plan-for-the-plan.md 5.1 branch 5 (score, high scores, achievements)

## Question
Keep as built (first option): Play shows wave and kills, nothing else scores, and no best score is kept, as today.

1. What is the score in each mode? Today Play shows wave and kills, and nothing else scores. Choose what counts for each mode (the user's words).
2. What record is kept for each mode? Choose any: best score; last result; count of runs; best wave; best time. Each record is kept per mode or in one list.
3. Where is the record kept? In the profile, in its own file, or not kept.

## Facts it rests on
- Play shows wave and kills only (endless_arena.gd:3-4; D-modes.md section 5). No best score is saved (D-modes Q4).
- No high-score logic was found by reading (D-modes.md section 10; unchecked by grep).
- Arena results do not reach the profile (run.gd end() returns early when inactive; D-modes.md section 4).

## Resolution
Closed 2026-12-21 (D326). "Take all six". Play shows wave and kills, as today; no best score is kept.
