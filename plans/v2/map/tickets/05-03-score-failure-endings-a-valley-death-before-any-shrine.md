# Score, failure and endings: a valley death before any shrine
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: does a death end a valley run
Needs from other branches: 17-06 Is there a home base in 2.0, and what is it for (whether the valley start has a shrine or a home base where the player wakes)
Sources: 00-state/D-modes.md Q2 and section 8 (no-shrine death reload); arena.gd:249-253; valley.gd:1062-1073

## Question
Keep as built (first option): reload the valley at its start, as the Try again button does today (option b).

If the player dies in the valley before any shrine exists, where do they go? Choose one:
- (a) back to the start screen (director);
- (b) reload the valley at its start, as today ("Try again");
- (c) wake at a fixed place (name the place: the user's word, or a place the user names);
- (d) another rule.

## Facts it rests on
- Today: "You fell." then Try again, which reloads the valley scene (arena.gd:249-253; valley.gd:1062-1073).
- The run state after that reload is unchecked (D-modes.md section 8).

## Resolution
Closed 2026-12-21 (D277). "A shrine will be a random chance event that would allow players to respawn from the shrine but it is not inherent every run". A shrine is a random-chance event, not part of every run: when a run has one, the player can respawn from it after a death; without one, a death ends the run (D170 otherwise holds). Refines D170 and D212.
