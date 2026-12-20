# Which maps 2.0 ships
Type: grilling
Branch: 16 Levels and maps
Status: closed
Blocked by: Levels and maps: earlier decisions
Needs from other branches: 03-02 Modes and flow: which modes stay and what happens to the rest (which maps each mode uses (the three modes and the Test tool))
Sources: 00-state/E2-world.md lines 55-66 (arena settings, field battle map); 00-state/L-paper-trail.md (16 Levels and maps, plan item 16 "which maps exist"); 00-plan-for-the-plan.md Part 5.1 item 16

## Question
Which maps exist in 2.0? Keep as built: every map that exists today stays. . Choose from the maps that exist today, then say yes or no to each:
- Colosseum (arena setting, boss human_hired_ogre)
- Western Town (arena setting)
- Fantasy Forest (arena setting)
- Medieval Castle (arena setting)
- Field battle map (one of the two sizes in the field battle size ticket)
- Valley (its own ticket in branch 17; listed here only so the list is complete)
- Test arena (developer tool only, per the brief)

## Facts it rests on
- Four arena settings exist, each with its own roster and boss (E2-world.md line 55-56; endless_arena.gd:60-79, unchecked against the current file).
- The Colosseum is the main arena today (modular-destruction PLAN.md section 9 #12).
- The brief keeps Test as a developer-only tool (01-brief.md "Scope in").
- The arena's settings have no reader in the valley data tables; the settings themselves are in code (E2-world.md line 55).

## Resolution
Closed 2026-12-20 (D177). The user: "Colosseum only, All 5 field battle maps, Valley and Test arena". 2.0 ships the Colosseum as the only arena setting (Western Town, Fantasy Forest and Medieval Castle are cut), all 5 field battle maps (River Valley, Open Plain, Mountain Pass, Burning Village, Beach), the Valley, and the Test arena as a developer tool. The cut settings leave the code when the Play piece is built.
