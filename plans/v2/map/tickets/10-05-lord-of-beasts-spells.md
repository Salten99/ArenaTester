# Lord of Beasts' spells on the new systems
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: 18-20 World verbs spells call (the world verbs, incl. the stone fissure and the pillar); 19-07 Ground types and how each digs (the terrain and digging the spells cut into)
Sources: plans/wayfinder/tickets/35-beasts-spells.md (Phase 2); plans/wayfinder/tickets/10-magic-redesign.md candidate list and "Built"; plans/wayfinder/movesets/tickets/05-double-jump-specs.md, 06-special-specs.md; plans/v2/00-state/E1-player.md 4.4

## Question
Keep as built (first option): each of the five slots keeps the spell it has in the game today (the names are listed below).

For Lord of Beasts, decide each of its five slots: keep, rework or replace, using the Forge template's choices. The slots, with the name each one has today:
- Signature (Q): Stone Special in the data and the build (cooldown 8 to 5.5 s, damage 35 to 44).
- Double Jump: Stone Pillar.
- Special (E): Earth Special in the data; Earth Surf (replaced Stone Slab) in the 2026-11-25 build.
- Dash: Spike Dash in the data; Rock Armor (3 s) in the 2026-11-25 build.
- Ultimate: Crushing Pillars (kept unchanged by the 2026-11-25 rule; see the ultimates ticket).

The candidate ideas are the starting list: Earth Surf (ride a slab across the ground, knocking enemies aside), Fissure Stomp (a crack races forward and launches what is in its path), Rock Armor (resist knockback, hits stagger more), Pillar Vault (launch yourself or enemies). Decide the world verbs each calls, charge and phases, cooldowns and cast rate.

## Facts it rests on
- The god's element is Stone, the game's id is animal_god, and the moveset map calls the same god "Earth" (game/data/gods.json; plans/v2/00-state/E1-player.md 4.1 and item in section 4.1). The name used in this ticket is the element as the game has it: Stone.
- Stone status: 4 s, one stack; Eruption reaction: Stone on a Fire enemy knocks it down (game/data/status_effects.json; E1-player.md 5.3).
- Passive: each enemy within 5 m gives +3% damage, up to +30% (game/data/gods.json).
- Decision D118 (2026-11-06): the Stone status knocks the enemy down (GodsGame, valley).

## Resolution
Closed 2026-12-21 (D376), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The Stone god (Lord of Beasts in data, D251) keeps the five spells it has today.
