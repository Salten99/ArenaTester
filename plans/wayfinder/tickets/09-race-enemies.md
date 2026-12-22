# Orc and Minotaur as enemies
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

How do the Orc and Minotaur fight as enemies? Decide:
- Each one's role (brute, charger?).
- Its health and damage compared to the current pool.
- Which wave it first appears in.
- Whether it reuses the race player model and animations.

## Resolution (2026-11-24, with the user)

- **Orc:** `orc_axe_warrior`, which has a generated model and data. It's a **brute**: slow, hits hard, about 5 hits to kill.
  - It first appears in **wave 2**, as **every 6th enemy**.
- **Minotaur:** `minotaur_labrys_warrior`, which has a generated model and data. It's a **charger** like the berserker: it charges you from range, about 6 hits to kill.
  - It first appears in **wave 4**, the berserker's first wave.
  - The tough slots (every 5th enemy) alternate between berserker and minotaur.
- Both use the shared people skeleton and animations, so they need no new animation work.
- Not chosen: the orc hunter, shaman and cave troll, and the minotaur sling thrower, mystic and colossus. They stay hidden data.
- To build:
  - In `EndlessArena`: wave slots, an `HITS_TO_KILL` row for each, and the charger list (`Enemy.CHARGER` is one unit today).
  - The orc's slowness: its unit row, or a brute tweak.
