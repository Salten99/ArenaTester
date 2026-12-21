# Playtesting and logging: arena deaths and the profile
Type: task
Branch: 34 Playtesting and logging
Status: closed
Blocked by: none
Needs from other branches: 04-02 save system and Quit (the profile and save design)
Sources: the Stage 2 question text for branch 34 ("arena deaths don't reach the profile"; not checked); 00-state/STATE.md section 6 ("arena results in the profile"); 00-state/N-bugs.md A19-16 (Play kills and the bestiary)

## Question
Confirm whether arena deaths and results reach the profile, and where. Output: a yes or no, with the file and line for each path, so the next ticket can decide whether they should.

## Facts it rests on
- The statement that arena deaths do not reach the profile is from the Stage 2 question text and is not checked against the code (unchecked).
- Play kills do not fill the bestiary today (`game/scripts/arena/arena.gd:473`) (00-state/N-bugs.md A19-16, LEFT).

## Resolution
Closed 2026-12-21 (D480), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". Claude checks how arena deaths reach the profile at build start (D199: they should not).
