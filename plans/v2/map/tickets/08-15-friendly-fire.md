# Friendly fire: does your own side get hurt
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 15-08 Allies in valley fights and in Play (allies, the mount, companions and villagers in a fight)
Sources: brief item "friendly fire" (plan 5.1 branch 8); E1-player.md 6.4 (mount headbutt and trample)

## Question
Keep as built (first option): friendly fire stays as the code does it today (08-02 lists the parts).

Can the player hurt their own side? Parts: the mount's trample and headbutt on allies, your own blows on allies, the held minion (audit B5), thrown enemies on allies, and explosions. The user picks yes or no for each.

## Facts it rests on
- mount.gd _headbutt (230) and _trample (242); companion (268) (E1 6.4).
- Held minion takes unscaled enemy blows (audit B5, UNVERIFIED: audit line 15, 82).
- No friendly-fire rule is written in E1 (not checked for allies in code).

## Resolution
Closed 2026-12-21 (D285). "Take all five". Friendly fire stays as the code does it today.
