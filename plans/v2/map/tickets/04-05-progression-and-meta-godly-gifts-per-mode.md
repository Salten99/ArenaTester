# Progression and meta: godly gifts per mode
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: 10-01 Gods and magic: earlier decisions (which gods (and so which gifts) exist in 2.0)
Sources: 00-state/C-data.md section 2 (godly_gifts 94 rows; duo_godly_gifts 20 rows; both read by arena and valley code); ledger D79 (food drops and godly gifts)

## Question
Keep as built (first option): gifts are earned as they are today and all 94 gift rows stay.

1. How is a godly gift earned in each mode: from kills, from shrines, from events, or another way? Choose per mode.
2. Do the duo godly gifts (20 rows, two gods together) stay in 2.0? Keep, cut, or keep only with gods that are kept.
3. Which gift rows stay? (The 94 rows include gifts for shelved gods.) Keep all, or keep only the rows for the five kept gods.

## Facts it rests on
- godly_gifts: 94 rows, read by arena.gd, game_data.gd, godly_gift_manager.gd and others (C-data.md section 2).
- duo_godly_gifts: 20 rows, read by arena/arena.gd:553 and godly_gift_manager.gd (C-data.md section 2).
- Stage 2 answer for branch 4: keep gifts.

## Resolution
Closed 2026-12-21 (D288). "Take all three". Godly gifts are earned as today; only the gift rows for the five kept gods stay, plus the duo gifts between them; the rest are cut when built (D187).
