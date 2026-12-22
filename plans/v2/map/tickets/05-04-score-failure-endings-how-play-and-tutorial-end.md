# Score, failure and endings: how Play and Tutorial end
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: earlier decisions
Needs from other branches: 14-03 Arena wave mix and count (count of waves, what ends the last wave, wave_sizes setting (location unchecked))
Sources: 00-state/D-modes.md section 4 (Play, Tutorial) and section 4 ("Victory"); arena.gd:521-540; ticket 06 (plans/wayfinder/tickets/06-run-loop.md, questions on restart and the death screen); 00-state/D-modes.md Q4 (no best score)

## Question
Keep as built (first option): Play is endless with death as the end and Try again after it; Tutorial ends with "Fight the waves", as today.

1. Play: is it endless with death as the only end (today's endless mode), or does clearing the last wave end the run with a win?
2. What happens after a Play death: Try again (restarts the arena), back to the start screen, or a recap screen first (the recap is in its own ticket)?
3. Tutorial: what ends it, and what does the player see next? Today it ends with "Fight the waves", and a death shows Try again.
4. Each end screen (Play and Tutorial) gives a one-line reason and a next button. The user words the reason line and picks the next button.

## Facts it rests on
- Play ends on death: "You fell." and Try again (arena.gd:249-253). Clearing all wave_sizes waves: "The arena is cleared!" (arena.gd:536-540; D-modes.md section 4). The wave_sizes value and location are unchecked (D-modes.md section 10).
- Play is described in code as an endless survival with a score of wave and kills (endless_arena.gd:3-4).

## Resolution
Closed 2026-12-21 (D278). "Take all five". Play ends at death and then offers Try again; Tutorial ends with 'Fight the waves'; end-screen reason lines stay as they read today.
