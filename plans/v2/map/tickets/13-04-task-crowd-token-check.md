# Crowd touch limit: check the code
Type: task
Branch: 13 Enemies and AI
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/E2-world.md section 1 ("unchecked whether this is per token or total"); 00-state/N-bugs.md rows B13 and "full()"

## Question
Read-only check (no Godot run, no edits). Answer these four questions from the code and record the answer in Resolution:
1. Is `MAX_TOUCHING` (value 6) a limit per token, or a total for the whole crowd? Read `scripts/enemies/crowd_director.gd` around line 43 (`request_token`), line 76 (`full()`) and line 87 (`MAX_TOUCHING`).
2. Does `full()` count only melee enemies? (N row B13 says yes.)
3. When a shooter is in range and no token is free, does it enter the WAIT state and stay at range? Read the ranged branch of `scripts/enemies/enemy.gd` near lines 481-484.
4. Is any test written that proves 3? (N row B13 says none is written.) Grep `game/tests` for the relevant names and list what you find.
5. Confirm or change B13 ("hold at range"): keep it as built, or change it.

## Facts it rests on
- `MAX_TOUCHING := 6` at most 6 touching the player at once (E2 section 1, `crowd_director.gd:87`).
- `FULL_RATE_UNITS := 100`, `MAX_STRIDE := 6`, `RANK_EVERY := 8` (E2 section 1, `crowd_director.gd:89, 91, 126`).
- `battle_size := 35` and `crowd_full_fighters := 80` (E2 section 1, `combat_tuning.gd:635, 785`).
- B13 decided "hold at range" on 2026-12-18 and fixed in d1045ed (N row B13).

## Resolution
(empty until closed; the answers to 1 to 4 go here with file:line)
