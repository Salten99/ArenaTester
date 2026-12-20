# Progression and meta: what counts across modes
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: none
Sources: 00-state/E2-world.md section 4 and question 2; 00-state/D-modes.md section 9 Q7; 00-state/E2-world.md item 11 (kills do not count for bestiary or jail on valley runs); 00-state/C-data.md section 7 item 8 (shelved rows still get unlock flags)

## Question
Keep as built (first option): each result counts where it counts today.

Which results count toward the profile, the codex, the bestiary and unlocks, in each mode? Choose for each result type: counts in every mode; counts only in the valley; counts only in the arena; counts nowhere.
- A run win (today: the valley's victory only).
- A run death (today: a valley custom battle loss counts; arena deaths do not, because the arena never ends its run on death).
- Kills in Play and Field Battle (today: not counted for the bestiary, and only Play kills unlock the cut Jail).
- Codex and bestiary entries from arena fights.

## Facts it rests on
- record_run (meta.gd:65) adds runs, then wins or deaths; Run.end is called from the arena only on victory (run.gd:188; E2-world.md section 4). Arena deaths do not reach the profile.
- The Council XI gate's three deaths: 0 recorded in either log (E2-world.md section 10).
- Bestiary is valley-only; the jail is arena-only (E2-world.md item 11).
- Shelved gods and races still get unlock flags by unlocked_at_start (meta.gd:27,30; C-data.md section 7 item 8).

## Resolution
Closed 2026-12-20 (D199). "Keep as built". What counts across modes, kept as built: wins, deaths (every valley death, D170) and the bestiary count in the valley only; Play and Field Battle add nothing to the profile or the bestiary.
