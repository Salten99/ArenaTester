# Do races exist in 2.0, and what do they do
Type: grilling
Branch: 12 Races and the player's look
Status: closed
Blocked by: Races and the player's look: earlier decisions
Needs from other branches: 17-07 What tribes do in 2.0 (whether tribes are of a race and what a tribe's race does)
Sources: plans/v2/00-state/L-paper-trail.md (races OPEN for branch 12: docs/RACE_UPGRADES_PLAN.md, docs/RACE_REFERENCES.md, docs/EXPANSION_PROPOSAL.md); plans/v2/00-state/C-data.md; plans/v2/00-state/E1-player.md (gliding, section 9 "angel or bird")

## Question
Keep as built (first option): a race sets the body model only; its stats show but do not apply (D106), as built.

Pick what a race is in 2.0:
- No races: the player is a god's avatar and the look comes from the god and the element.
- A look only: a race sets the body model and nothing else.
- A look and a passive, like the valley's old race passives (the passives were dropped with race actives, D4; say whether passives come back).
- A race that also changes stats (stats are display-only today, D106).

## Facts it rests on
- races.json has 20 rows; 16 load, 4 shelved (C-data.md; game/data/races.json).
- Each god's default_race is a column in gods.json (dwarf for Forge, gnoll for Lord of Beasts, macaque for Warden, bird for Storm Caller, minotaur for Dune Keeper). It is read in the valley generator and the data check (game/scripts/world/valley_generator.gd:157-162; game/scripts/autoload/data_check.gd:19), not in the arena.
- Gliding is granted to two races only; whether either of them stays in the data is unchecked (E1-player.md section 9).
- docs/EXPANSION_PROPOSAL.md proposes 10 races and 10 gods with animal forms; it is a proposal, not a decision (L-paper-trail).

## Resolution
Closed 2026-12-20 (D203). The user: "Keep as built: a look only". A race in 2.0 is a look only: it sets the body model and nothing else; tribes keep their races. The race stats shown but never applied come off the valley start screen when the valley is built (D187).
