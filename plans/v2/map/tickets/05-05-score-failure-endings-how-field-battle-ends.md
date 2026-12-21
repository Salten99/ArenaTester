# Score, failure and endings: how Field Battle ends
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: earlier decisions
Needs from other branches: 15-06 Morale, routs and the rally banner (what a field battle wins and loses on (the army rout; paper fights are not in valley-mode))
Sources: 00-state/D-modes.md section 2 and section 4 (Field Battle); field_battle.gd:506 and 516 (cited in D-modes); 00-state/E2-world.md section 2 (paper fights not in valley-mode)

## Question
Keep as built (first option): a battle ends with an end screen that offers Fight again and the arena menu, as today.

1. A battle ends on a win (the enemy army breaks) or a loss. Today the end screen offers only Fight again and the arena menu. What else does the end screen show? Choose: a recap, a result only, or Fight again only.
2. Does a lost battle end the mode or return the player to the battle map list? Choose one.
3. Each end screen (win and loss) gives a one-line reason and a next button. The user words the reason line and picks the next button.

## Facts it rests on
- Win or lose: Fight again (field_battle.gd:516); the battle screen has no other exit beyond the arena menu (D-modes.md section 2).
- Win: "Their army breaks ... You win" (field_battle.gd near 506; D-modes.md section 4).

## Resolution
Closed 2026-12-21 (D279). "Take all five". Field Battle's end screen stays as built: Fight again or the menu.
