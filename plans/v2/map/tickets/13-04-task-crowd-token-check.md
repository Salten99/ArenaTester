# Crowd touch limit: check the code
Type: task
Branch: 13 Enemies and AI
Status: closed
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
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the answers to 1 to 4 go here with file:line)

## Findings
(Read-only check, 2026-12-19. No Godot run, no edits.)

**Correction to the ticket's premise first:** `MAX_TOUCHING` is not an attack-turn limit at all. It is a cap inside the push-apart code. `CrowdDirector.separation()` counts neighbours pressing against one unit and stops after `MAX_TOUCHING` (6) of them (`game/scripts/enemies/crowd_director.gd:87` the constant, `:119` the stop; comment "only the ones pressed right against it (user, 2026-11-12)"). It is per unit, and it only limits how many neighbours push that one unit. It has nothing to do with how many may attack the player. The attack limit is a different thing, below.

1. **Per token or total?** `MAX_TOUCHING`: per unit, as above (not a token). The attack tokens are `_holders` (`crowd_director.gd:7`), limit = `attacker_limit()` (`:12-13`: the director's `max_attackers` if above 0, else the tuning's `max_attackers` = 3, `combat_tuning.gd:490`). The endless arena sets it to `ATTACKERS` = 4 (`endless_arena.gd:39, 161`). When `max_attackers > 0`, `request_token()` (`:43-60`) counts melee holders and ranged holders separately: melee up to `max_attackers`; ranged up to `max_ranged_attackers` (tuning, default 1, `combat_tuning.gd:496`). So in the arena: up to 4 melee and 1 shooter hold a token at once, each limit its own total (not per enemy).
2. **Does `full()` count only melee?** Yes when `max_attackers > 0` (the arena case): `full()` (`:76-79`) returns whether non-ranged holders are >= `max_attackers`. When `max_attackers` is 0 it uses `attackers()` (all holders, ranged too) against `attacker_limit()`. Matches N row B13.
3. **Shooter in range, no token free: WAIT and stays?** Yes. In `enemy.gd` the order of the CHASE/WAIT branches is: kite back-off (shooter closer than `kite_near`), charge, then `dist <= reach + 0.2 and _attack_lock <= 0 and _may_attack()` (`:479`; `_may_attack` calls `request_token`, `:1210-1211`), then `elif is_ranged() and at_player and dist <= reach + 0.2` -> `state = State.WAIT`, `desired = Vector3.ZERO` (`:481-483`, comment "a shooter without a turn holds its range and waits for one (user, 2026-12-18)"). Only after that comes the melee wait-ring branch, which uses `director.full()` (`:484`). `is_ranged()` = unit `attack_range_m` > 5 (`:1206-1207`). Two edge facts: a shooter beyond `reach + 0.2` still chases (the hold applies only once in range); a shooter in range with `_attack_lock > 0` also falls to the WAIT branch even if a token was free.
4. **Is a test written?** Yes, contrary to the N row ("none is written"): `game/tests/tests_regressions.gd:~340-359` (added in d1045ed, "test fails on old code"): sets `max_ranged_attackers = 0` so no shooter gets a turn, spawns a shooter, waits 180 frames and checks `gap > 14.0` ("a shooter without a turn holds its range", line 359). Related token tests: `tests_arena.gd:537` (limit = ATTACKERS), `:550-557` (4 fighters granted, the next waits, a shooter gets in beside them, `full()` true), `tests_combat.gd:203-212` (never more than `max_attackers` attackers), `tests_regressions.gd:79-89` (a freed holder frees its slot).
5. **B13 "hold at range":** as built in code and covered by the test above. The N row's own caveat still stands: `full()` still counts melee only, which has no visible effect because a shooter at range reaches the WAIT branch first. The row's "test: none written" is out of date (a test exists). Nothing in the code contradicts "keep as built".

Other values from the ticket's facts, checked: `FULL_RATE_UNITS` 100 (`:89`), `MAX_STRIDE` 6 (`:91`), `RANK_EVERY` 8 (`:126`); `MAX_STRIDE`/`FULL_RATE_UNITS` set `Enemy.crowd_stride` at `:159`. `battle_size` / `crowd_full_fighters` lines not re-checked here.
