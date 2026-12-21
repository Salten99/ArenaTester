# Mini bosses and giant animals
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions; Bosses per arena setting and valley
Needs from other branches: none
Sources: 00-decisions-ledger.md D89, D115; 00-state/E2-world.md section 2

## Question
Which enemies are mini bosses in 2.0, and what makes one? The choices are: Keep as built: giant animals as mini bosses in the valley, about one pack in six (D115); giant animals only (as the valley does today, about one pack in six); the end of a valley fight only (D89); both; or other.

## Facts it rests on
- D115 (valley, holds): giant animals are mini bosses, about one pack in six (GodsGame DECISIONS line 349, ledger D115).
- D89 (ledger, UNCLEAR for 2.0): a valley fight ends in a mini boss.
- `giant_xp_mult := 10.0` multiplies a giant's XP reward (`combat_tuning.gd:1188`, `enemy.gd:1783`) (E2 section 2).

## Resolution
Closed 2026-12-21 (D316). "Take all six". Giant animals stay the mini bosses, about one pack in six (D115).
