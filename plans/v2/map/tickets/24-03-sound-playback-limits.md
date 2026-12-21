# How many sounds play at once
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: Sound effects: earlier decisions
Needs from other branches: none
Sources: ticket 30 "From the council" (pool players, count only sounds that play, priority, voice budget per cue class); 00-state/J-audio.md section 3 and section 7; 00-state/L-paper-trail.md council finding on Sfx

## Question
When many sounds start at once, which ones play, and which are dropped?
Keep as built: at most six new sounds start per frame, and the extras are dropped without a count.
Decide:
1. The voice budget: how many sounds each cue class may have playing at once (classes to be set in tickets 24-04 and 24-08).
2. The priority order when the budget is full (for example, a kill or a parry before footsteps). Which class wins?
3. Whether a dropped sound is counted, so tests and the playtest log can see it.

## Facts it rests on
- Each play creates a new 3D player at the hit point and frees it when done; there is no pool (`sfx.gd:56` and `sfx.gd:63`; J-audio.md section 3).
- At most six new sounds start per frame; extras are dropped without a count (`sfx.gd:14`, `sfx.gd:50-53`).
- Council asks: pool the players, count only sounds that play, give cues a priority, set a voice budget per cue class (ticket 30).

## Resolution
Closed 2026-12-21 (D269). "Take all three". At most 6 new sounds start per frame, as today; dropped sounds are counted so tests and the playtest log can see them; priority classes come with the sound plan (24-04, 24-08).
