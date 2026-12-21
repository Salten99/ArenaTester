# Reactions that need Water or Poison
Type: grilling
Branch: 11 Elements and status effects
Status: closed
Blocked by: Statuses of the shelved gods: drop or park
Needs from other branches: none
Sources: plans/v2/00-state/E1-player.md 5.3 (reactions); plans/v2/02-breadth.md row 11 ("keep the 5 elements and reactions"); plans/v2/00-state/N-bugs.md B2 question 2

## Question
Keep as built (first option): Water and Poison stay as the statuses that Freeze, Arc and Ignite use today.

Three of the five reactions name an element that is not one of the five kept elements:
- Freeze: Ice on a Water enemy (2 s frozen).
- Ignite: Fire on a Poison enemy (the poison explodes, 1.5x damage).
- Arc: Lightning on a Water or Ice enemy (chains to soaked enemies within the lightning jump radius).

The breadth answer keeps the five reactions. Decide how the three work in 2.0:
- keep Water and Poison as statuses only for these reactions;
- point each reaction at a kept element's status instead (say which);
- drop the reaction.

## Facts it rests on
- Reaction radii and damage are in element_reactions.gd (Shatter 3.0 m, Ignite 3.5 m, Eruption 3.0 m) (E1-player.md 5.3).
- Lightning jump radius is 6 (combat_tuning.gd, T:418) (E1-player.md 5.3).
- Water status: 6 s, one stack; Poison status: 6 s, three stacks, slows 20% (game/data/status_effects.json).
- Reaction damage uses the chain kind, so it never sets off another reaction (E1-player.md 5.3).

## Resolution
Closed 2026-12-21 (D382), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all five". Water and Poison stay as the statuses Freeze, Arc and Ignite use.
