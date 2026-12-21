# Race stats and race columns: keep or remove
Type: grilling
Branch: 12 Races and the player's look
Status: closed
Blocked by: Do races exist in 2.0, and what do they do
Needs from other branches: 29-07 Code architecture and health: unread data columns and tables (the clear-out of unread tables); 29-04 Code architecture and health: feel numbers into the tuning file (the numbers-in-tuning rule)
Sources: plans/v2/00-state/C-data.md (races stat columns, section 3 items 2 and 5; race active columns); plans/v2/00-decisions-ledger.md D4, D106

## Question
Keep as built (first option): all stat and active-skill columns stay as they are today.

The race rows carry stat columns and active-skill columns that the code shows but does not apply. Decide for each group:
- Stat columns (hp, melee, missile, magic damage, attack speed, move speed, stamina): remove, or keep for display only, or keep and apply.
- Active-skill columns (active_name, active_description, active_bonus_damage, active_cooldown_s): remove, since race actives are dropped (D4), or keep.
- stat_total, which has no reader and is blank in all rows: remove, or keep.

## Facts it rests on
- The stat columns are read only in game/scripts/flow/run_director.gd:18-20 (labels) and :185 (display on the start screen) (C-data.md).
- stat_total has no reader and is blank in all 20 rows (C-data.md).
- Race actives are dropped (D4, HOLDS); the active columns are still in the data, and active_name and active_description are read (C-data.md "Contradiction with HANDOFF"; the read is unchecked).
- The same stat columns on the weapons table have no reader for weapon rows (C-data.md item 3).

## Resolution
Closed 2026-12-21 (D328). "Take all six". The race stat and active-skill columns are removed, since a race is a look only (D203); removed when the valley is built.
