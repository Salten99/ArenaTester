# Factions and tribes
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions; Army and villager rows in use: check at runtime
Needs from other branches: 17-05 What barbarian camps are for in 2.0 + 17-06 Is there a home base in 2.0, and what is it for + 17-07 What tribes do in 2.0 (what camps, home base and tribes are for); 02-03 World, setting and tone: names and titles (the naming rule for factions (no invented names))
Sources: 00-state/E2-world.md section 6 (diplomacy); 00-state/C-data.md sections 1, 3 and 7 item 5; 00-decisions-ledger.md D81, D103

## Question
What is a faction for in 2.0, and does your reputation with it change anything? The choices are: Keep as built: factions join through events only (D81), as today; factions join through events only (D81), with reputation deciding which events open; reputation does nothing; factions are fights only; or other. The faction list itself is a question for branch 17 and the user's naming rules.

## Facts it rests on
- D81 (holds): tribes are never conquered; they join through events (raid, siege, evil camp, champion challenge). It replaces the earlier "turn on the tribe" and "three ways" ideas (D103 overtaken).
- Diplomacy reputation runs from -35 to +70 (`scripts/world/diplomacy.gd`, E2 section 6). A19-2 (a wronged tribe never becomes an ally) is fixed (N row A19-2).
- `data/tribe_members.json` has 80 rows; `data/evil_tribe.json` has 21 settings and no unit rows (C-data section 1; the dark god's name is typed in code, not read from that file, C-data section 7 item 1).
- Two `tribe_members` columns have no literal reader (C-data section 3) (task ticket).

## Resolution
Closed 2026-12-21 (D300). "Take all five". Factions join through events (D81); reputation decides which events and trade open (D202).
