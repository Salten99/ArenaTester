# Damage, crit and the element share on hits
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 11-05 Element damage numbers: weapon share and weakness (which elements exist and how they react); 10-01 Gods and magic: earlier decisions (the god's element rule)
Sources: E1-player.md 2.12; ledger D41 (blood and element colour); L-paper-trail (audit item 6 fixed)

## Question
Keep as built (first option): crit, the damage multiplier and the element share stay with today's numbers.

Which damage parts stay? Parts: base crit chance 5%, crit damage 150%, the weapon damage multiplier 1.3, the element share (30% of each hit in the god's element), and whether crit applies to burning ground the same way (audit item 6, fixed). The user picks keep or change per number.

## Facts it rests on
- base_crit_chance 5 (combat_tuning.gd:282), base_crit_damage 150 (T:283), weapon_damage_mult 1.3 (T:197), element_hit_share 0.3 (T:205).
- One roll_crit serves blows and burning ground (docs/archive/AUDIT_2026-12-19.md item 6, FIXED).
- Code: hit_targets player.gd:1015, make_hit 1151, roll_crit 1159, _element_hit 1058.

## Resolution
Closed 2026-12-20 (D209). "Keep as built". Damage rules kept as built: 5% base crit chance, crits do 150%, weapon damage multiplier 1.3, burning ground crits like any hit; all tunable in the tuning file.
