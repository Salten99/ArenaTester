# Element damage numbers: weapon share and weakness
Type: grilling
Branch: 11 Elements and status effects
Status: closed
Blocked by: none
Needs from other branches: none
Informs: 08-16 Damage, crit and the element share on hits (which elements exist can be decided before how a weapon hit reads)
Sources: plans/v2/00-state/E1-player.md 2.12 (element share) and 1.x (weakness); game/data/gods.json (dmg_element_pct, weak_element, weak_element_pct); plans/v2/00-state/C-data.md

## Question
Keep as built (first option): the 30% weapon share and the weakness table stay as they are in tuning today.

Two numbers set how much element each hit carries. Decide both:
- Weapon share: each weapon and fist hit adds a share of its damage in the god's element. The value is 0.3 (30%), in tuning. Keep 30%, or change it, and to what.
- Weakness: a god is weak to one element, and hits of that element do less damage to it. Each god's weakness is in the data (Forge weak to Ice at -15%, Warden weak to Fire, and so on). Keep the weakness table, change the value, or drop it.

## Facts it rests on
- element_hit_share is 0.3 in combat_tuning.gd (T:205); _element_hit is in player.gd (E1-player.md 2.12).
- The weakness percentage is read in game/scripts/player/player.gd:1145-1146.
- Every god row carries dmg_physical_pct and dmg_element_pct (for example Forge 10 and 20) (game/data/gods.json).
- Whether the weakness is applied to the enemy side or the player side is unchecked.

## Resolution
Closed 2026-12-20 (D208). "Drop the weakness table" (the 30% share was not changed). Element share kept: every weapon and fist hit adds 30% of its damage in the god's element (tuning). The god weakness table is dropped: elements have no weaknesses in 2.0. Cut when built (D187).
