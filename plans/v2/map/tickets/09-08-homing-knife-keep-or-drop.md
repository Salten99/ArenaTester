# Homing knife (V): keep, rework or drop
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: 09-02 List the weapon classes as the data has them
Needs from other branches: 08-12 Throwing your weapon (G): keep, rework or drop (the throw (G) rules)
Sources: E1-player.md 2.10; ledger D2 (kept), D3 (key overtaken by the merge)

## Question
Keep as built (first option): the homing knife stays on V, with its cone and range as built.

Does the homing knife stay, and on which key? Parts: the throw (V), the sure-target cone and range (sure_target 1871, sure_range 1863), the homing flight (homing_knife.gd 220 lines), and whether it works in the arena and the valley.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- throw_knife player.gd:1887; knife flight _update_thrown 1910; controls V (controls.gd).
- Knife tuning fields not checked (E1 2.10, 09-02).
- Knife appears in 2 test files; homing in 1.

## Resolution
Closed 2026-12-20 (D207). "Keep as built". Homing knife kept as built: V throws it in the arena and the valley; it seeks the nearest enemy in a cone (40 damage, 40 m range, 4 s cooldown) and is always carried.
