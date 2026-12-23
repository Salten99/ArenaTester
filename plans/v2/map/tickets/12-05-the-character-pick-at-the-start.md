# The character pick at the start
Type: grilling
Branch: 12 Races and the player's look
Status: closed
Blocked by: Do races exist in 2.0, and what do they do
Needs from other branches: 26-02 Which screens 2.0 has (the start screen and menu design)
Sources: plans/wayfinder/tickets/08-elemental-avatars.md ("how the avatar replaces race selection in the menu and the code"); plans/v2/00-decisions-ledger.md D73, D83, D102; plans/v2/00-state/E1-player.md section 4.1 ("the player already picks a god")

## Question
Keep as built (first option): the god only, with the element and a shared body, as the arena does today.

What does the player pick before a run in 2.0? Choose one:
- The god only (the arena today: a god and the element, the body is shared).
- The god and a class (four classes, the same for every race: D102).
- The god, a class and a race or body (only if races exist, see the race ticket).

## Facts it rests on
- Play always uses START_RACE "dwarf"; the player picks a god (plans/wayfinder/tickets/08-elemental-avatars.md, resolved 2026-11-24).
- The four classes are Barbarian, Rogue, Guardian and Lancer; the Guardian's parry was built (D101, D74).
- The valley start screen offers two picks, race and class; the god is chosen in the game (D73; the valley build, ArenaGame state unchecked).

## Resolution
Closed 2026-12-20 (D214). "God in Play; race in the valley". The pick before a run: Play keeps the god pick (its element, a shared body); the valley start keeps the race pick (a look only, D203) and drops the class pick (D204); the valley god is still picked in the game.
