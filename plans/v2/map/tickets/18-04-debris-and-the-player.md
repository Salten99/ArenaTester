# Debris and the player
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Falling debris: what it does to enemies
Needs from other branches: none
Sources: modular-destruction PLAN.md section 9 #3 (council rule: debris you cannot see should not hurt you)

## Question
Does debris ever hurt the player? Choose: never; only big pieces; or always, as with enemies. If only some, which pieces.

## Facts it rests on
- The plan's suggestion is "no", following the earlier council rule about debris you cannot see (PLAN section 9 #3, suggestion, not a decision).
- The player's collision layer is excluded from the debris mask in the council's proposed matrix (ticket "Debris collision layers").

## Resolution
Closed 2026-12-21 (D321). "Take all five". Debris hurts the player only when it is a big piece.
