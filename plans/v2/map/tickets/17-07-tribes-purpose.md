# What tribes do in 2.0
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: Valley mode content: earlier decisions; Which valley data rows are read at runtime
Needs from other branches: 15-08 Allies in valley fights and in Play (how tribe members fight beside you (allies and factions)); 14-06 Encounter families and their modes (the events that bring a tribe in)
Sources: ledger D81 (tribes never conquered; they join through events), D112 (villages), D103 and D120 (overtaken); 00-state/E2-world.md lines 14-15 (tribe_members.json 80 rows; evil_tribe.json has no unit rows), 97; 02-breadth.md (17: "decide what tribes are for")

## Question
What does a tribe give you in 2.0? Choose one or more:
- Keep as built: members who join your side, as valley tribes do today,
- members who join your side (and fight in your army),
- a place that trades or gives supplies,
- a reputation that changes the events around you,
- or nothing beyond the events that bring a tribe in (D81).
Also: are tribes kept as a valley feature only, or in the arena and field battle too?

## Facts it rests on
- Tribes join through events only (raid, siege, evil camp, champion's challenge): D81 (ledger, 2026-11-16).
- tribe_members.json: 80 rows of villagers and tribe members, with home_base_job and behavior_in_combat columns (E2-world.md line 97).
- evil_tribe.json holds 21 settings rows and no unit rows, though its name says tribe (E2-world.md lines 14-15; L-paper-trail C3).
- Villager cheer has no clip and no hook (audit 12-19 item 15, open, owned by branch 15).

## Resolution
Closed 2026-12-20 (D202). "Keep as built", "A place to trade". What a tribe gives you: as built, its people fight beside you in its village fights, it rides to the final battle as an ally, and events change how much it likes you; plus new, its village is a place to trade or get supplies. Tribes stay valley-only.
