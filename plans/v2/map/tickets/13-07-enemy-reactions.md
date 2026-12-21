# Enemy reactions to hits
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemy roster for 2.0; Enemy roles in a fight
Needs from other branches: 21-05 Enemy hit, stagger, knockdown and get-up clips (which reaction clips exist or are made for stagger, knockdown and get-up)
Sources: 00-state/G-animation.md sections 1, 9 and 10 ("Gaps"); 00-state/E2-world.md section 1; 00-decisions-ledger.md D55, D118; L-paper-trail.md section 2.1 (old ticket 14, open)

## Question
For each enemy type kept in the roster, what does a hit do to it: no reaction, a flinch, a stagger, a knockback, a knockdown, or a launch? Bosses and champions are a separate question (D55: they stand firm). Options per type: Keep as built (the reaction each enemy type gets in the code today); or one of no reaction, a flinch, a stagger, a knockback, a knockdown or a launch, picked by the user for each type.

## Facts it rests on
- Enemy reactions in the game are only `Hit_A`, `Hit_B`, `Death_A` and `Death_B` for people (G section 9).
- No stagger, knockdown or get-up clip exists in the KayKit clips. `Spawn_Ground` stands in for get-up (G sections 1 and 9).
- Enemy poise: light 30, heavy 70, ability 50 (`scripts/enemies/enemy.gd:97`). Shield arc 0.35 (`enemy.gd:98`). (E2 section 1)
- Ragdoll lasts 3.5 s (`enemy.gd:63`). Animals and monsters tumble as one solid body (G section 7).
- D55: heavy attacks and magic launch enemies; bosses and champions stand firm (ledger D55).
- D118: a Stone status knocks the enemy down (ledger D118, valley).

## Resolution
Closed 2026-12-21 (D315). "Take all six". Each enemy keeps the hit reactions it has today; bosses and champions stand firm (D55).
