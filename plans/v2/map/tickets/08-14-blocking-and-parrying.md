# Blocking and parrying: who can parry, and whether blocking exists
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 09-03 Which classes stay in 2.0 and what each one is (the class list (only Guardian parries today))
Sources: E1-player.md 1.6 (parry_for_all flag unchecked); ledger D74, D101; brief item "blocking and parrying (if any)" (plan 5.1 branch 8)

## Question
Keep as built (first option): only the Guardian can parry, as built.

Who can parry, and does blocking exist at all? The user picks one: only the Guardian (as built), everyone (the parry_for_all flag), or the Guardian plus another class. Also: is there a block separate from the parry? Code found none in the parry notes (unchecked).

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- Parry on the dodge key for class Guardian only (player.gd:312-315; parries() 1255-1256).
- parry_window 0.25 (combat_tuning.gd:127), parry_duration 0.45 (T:129), parry_stamina_cost 15 (T:130), parry_stagger 1.4 (T:132), riposte_time 1.5, riposte_speed_pct 60, riposte_damage_pct 50 (T:134-136).
- parry_for_all variable at player.gd:1196 (default false). Whether any code sets it true: unchecked.
- Parry appears in 4 test files.

## Resolution
Closed 2026-12-21 (D284). "Take all five". Everyone can parry (the parry_for_all flag), since classes are gone (D204); there is no separate block.
