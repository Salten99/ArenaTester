# Plan: Pantheon Valley as a mode of the Arena Game

Decided by the user, 2026-12-18:
- **The Arena Game is the whole game.** Its latest mechanics, characters, assets and data win everywhere.
- **Pantheon Valley becomes one mode** on the start screen (exploring the valley, encounters, runs, saves),
  next to Endless, Tutorial, Field Battle, Test and Jail.
- Kept from the valley (user, earlier): Mount (X), Spyglass (Z), homing knife (V), bow/staff sidearm switch (C, wheel).
  Race active skills dropped.
- The earlier attempt (Pantheon Valley's `arena-merge` branch) went the other way; it stays there as a reference.
  Its player.gd (arena player + valley features) is reused here.

Work happens on the `valley-mode` branch of ArenaGame.

## Steps
1. Copy the valley's own files (38 scripts and scenes: valley/, world/, flow/, run/, meta, save, mount, gifts,
   level system, bestiary, homing knife) and the valley-only data tables and assets.
2. Hook them into the arena's code, adding only what the valley needs:
   - Player: the `arena-merge` player (mount, sidearm, spyglass, knife, gifts, swimming, gliding).
   - Enemies: the arena enemy, plus friendly and hostile teams for the valley's warriors.
   - Arena: the valley's encounter fights on top of the arena's Arena.
   - Run, Flow, HUD: the valley's run, save and offers alongside the arena's modes.
3. Data: arena rows win; valley-only tables, rows and columns are added.
4. Start screen: a Pantheon Valley button opens the valley's own start (race, god, run).
5. Tests: the valley's tests run beside the arena's; all must pass.
6. Commit on `valley-mode`; merge into main only with the user's approval.
