# Progression and meta: unlocks between runs
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Progression and meta: what counts across modes
Needs from other branches: 12-03 Which races stay in the data (which races are unlocked at start in 2.0; races.unlocked_at_start drives unlocking, unlock_condition blank in all 20 rows)
Sources: ledger D133 (UNCLEAR; out of the old demo); 00-state/C-data.md section 3 (unlock columns) and section 7 item 8; L-paper-trail.md 2.1 (ticket 06 open); plans/v2/00-plan-for-the-plan.md 5.1 branch 4 ("unlocks between runs (ruled out in the old map, open again for 2.0)")

## Question
Keep as built (first option): today's unlocks stay (option a).

Do unlocks between runs exist in 2.0? Choose one:
- (a) keep today's unlocks (gods, races, codex and bestiary entries kept in the profile);
- (b) keep unlocks only for the kept gods and races (shelved rows get no unlock);
- (c) no unlocks between runs; every run starts from the same state;
- (d) another rule (the user's words).

## Facts it rests on
- D133 (ledger): "Progression or unlocks between runs, and a Steam release" were out of the old demo (MAP.md out of scope); UNCLEAR for 2.0.
- meta.gd:27,30 unlock by unlocked_at_start without checking the shelved lists (C-data.md section 7 item 8); consequence not traced (unchecked).
- races.unlock_condition is blank in all 20 rows; unlocked_at_start drives unlocking (C-data.md section 3).

## Resolution
Closed 2026-12-20 (D220). "Keep as built". Unlocks between runs kept as built: the profile keeps gods, races, codex and bestiary entries across runs.
