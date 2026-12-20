# What barbarian camps are for in 2.0
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: Which valley data rows are read at runtime
Needs from other branches: 14-06 Encounter families and their modes (camp fights as encounters); 05-02 Score, failure and endings: does a death end a valley run (whether a camp counts as a run end)
Sources: 00-state/C-data.md lines 10, 94, 131 (barbarian_camps has no reader); ledger D76, D77 (shrine beside every camp; falling wakes you at the last shrine, your camp's until then); 00-state/E2-world.md lines 156-158 (encounter rows: clear camp, camp purge); 02-breadth.md (17: "decide what camps are for")

## Question
What is a barbarian camp for in 2.0? The four camp types today are raider outpost, war camp, beast den and stronghold. Choose what a camp does:
- Keep as built: a fight that a run must clear, as the encounter rows say,
- a fight that a run must clear (as the encounter rows say),
- a place you respawn at (as D77 says, with a shrine beside every camp),
- a source of loot, followers or a region's progress,
- or cut: no camps in 2.0.
The choice decides whether barbarian_camps.json is kept, reworked or removed.

## Facts it rests on
- The table barbarian_camps.json has 4 rows and no code reader (C-data.md line 10, 94).
- Encounter rows use camps: "clear camp" and "camp purge" (E2-world.md lines 156-158).
- D77: shrines beside every village, camp included (ledger D77, 2026-11-19).

## Resolution
Closed 2026-12-20 (D218). "Wire the 4 camp types". Barbarian camps: the 4 camp types in barbarian_camps.json (raider outpost, war camp, beast den, stronghold) are wired in as real, different camps; camps stay clear-camp fights (Tribe Missions) that give supplies and a tribe's thanks. Built with the valley (D187); what makes each type different is for the valley build's tickets.
