# Lord of the Forge's spells on the new systems
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Gods and magic: earlier decisions
Needs from other branches: 18-20 World verbs spells call (the world verbs every spell calls); 23-10 Feedback kit: hit-stop, squash, shake and jolt (the feedback kit: charge, shake, jolt, FOV)
Sources: plans/wayfinder/tickets/32-forge-spells.md (the template ticket); plans/wayfinder/tickets/10-magic-redesign.md candidate list and "Built"; plans/wayfinder/movesets/tickets/05-double-jump-specs.md, 06-special-specs.md; plans/small-magic-overhaul/02-map.md

## Question
Keep as built (first option): each of the five slots keeps the spell it has in the game today (the names are listed below).

For Lord of the Forge, decide each of its five slots: keep, rework or replace. The slots, with the name each one has today:
- Signature (Q): Fireball in the data; Magma Ball in the 2026-11-25 build.
- Double Jump: Rocket Jump.
- Special (E): Flame Lance in the data and the moveset tickets; Rocket Jump in the 2026-11-25 build.
- Dash: Ember Dash.
- Ultimate: Dragons of the Forge (kept unchanged by the 2026-11-25 rule; see the ultimates ticket).

For each slot, also decide which world verbs it calls, its charge and phases, its cooldown and how often it can be cast. The candidate ideas are the starting list: Ember Dash (the dodge leaves a burning trail), Rocket Jump (flame launch, then a fire shockwave on the slam), Flame Uppercut (a heavy finisher that launches into a fire pillar), Overheat (landing hits charge the next heavy into a blast). This ticket is the template: the other four gods follow its choices.

## Facts it rests on
- The slot names differ between sources. The data (game/data/god_abilities.json) has Fireball as Signature, Rocket Jump as Double Jump and Flame Lance as Special. The 2026-11-25 build says Rocket Jump replaced Fire Lance in E (plans/wayfinder/tickets/10-magic-redesign.md "Built"). The code still has Fire Lance (Cone) and Stone Slab, which no longer run (same ticket, "Leftover").
- Forge's passive: every 3rd hit sets the target on Fire (game/data/gods.json).
- Forge has Fire at 20% element damage and is weak to Ice at -15% (game/data/gods.json; the weakness is read at game/scripts/player/player.gd:1145-1146).
- Overheat is built as six hits charging a heavy blast (plans/wayfinder/tickets/10-magic-redesign.md "Built").
- The Fire status: 3 s, up to 5 stacks, 4 damage per tick (game/data/status_effects.json).

## Resolution
Closed 2026-12-21 (D373), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The Lord of the Forge keeps the five spells it has today.
