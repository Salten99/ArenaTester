# Weapon moves per class (weapon_moveset.gd): keep, rework or rebuild
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: 09-03 Which classes stay in 2.0 and what each one is
Needs from other branches: none
Informs: 21-04 Player attack clips for each moveset (the per-class weapon moves can be decided before the attack clips)
Informs: 08-10 Cleave: keep the freeze and clip-plane split, rebuild the ring question (the per-class weapon moves can be decided before the cleave rule)
Informs: 08-04 Heavy attack and heavy charge (the per-class weapon moves can be decided before the heavy rule)
Sources: E1-player.md 2.3; movesets MAP and tickets 04-08 (dash specs, double jump, special, signature, ultimate)

## Question
Keep as built (first option): each class keeps the moves the code gives it today.

Which per-class moves stay? The code has light_hit, heavy_hit, _swing, _smash_ahead, _smash_around and _base, and a match on weapon_class. The user says, per class, whether the light, heavy and special moves stay, change or go.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- weapon_moveset.gd: light_hit 47, heavy_hit 55, _swing 71, _smash_ahead 78, _smash_around 83, _base 91, match at 98; comment at 108 says swords have wide fast arcs and a dash-slash heavy (E1 2.3).
- One punch and one kick in the clip list (branch 21 answer).
- Moveset MAP and old tickets 04-08 name per-god specs, not per-weapon moves (L-paper-trail 2.2).

## Resolution
Closed 2026-12-20 (D205). "Keep each weapon's moves". Each weapon keeps its moves as built (weapon_moveset.gd), now chosen by weapon, not class: fists 3-hit combo and kick; warhammer ground slam with heavy knockback; sword and shield dash-slash; twin khopesh fast 5-hit combo and flurry; polearm long reach and sweep; bow pinning arrow; staff blast 8 m ahead. These moves are each weapon's effect under D204; the numbers are 09-04's.
