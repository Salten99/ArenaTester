# Core combat: melee spacing, how close a fight gets
Type: grilling
Branch: 08 Core combat
Status: closed
Blocked by: Core combat: earlier decisions
Needs from other branches: none
Sources: 13-05 Crowd touch limit: how many can reach you

## Question
How close does a fight get: at what distance do enemies and the player stand in a melee?

Keep as built (first option): the spacing the code gives today. The distance is not measured yet (a first step is to measure it).

Choose one spacing:
- (a) Close: enemies press in to about arm's reach of the player.
- (b) Medium: a short step is kept between the player and the enemies in a fight.
- (c) Far: enemies stand off, so a fight opens at a clear distance.

The user then sets the distance for the chosen option. Claude does not pick the distance.

## Facts it rests on
- Raised as an unlinked need in 13-05 ("how close a fight gets (core combat)")

## Resolution
Closed 2026-12-20 (D183). "Keep as built". Melee spacing kept as built: an enemy closes to its attack reach (attack_range_m + 0.4 x size, enemy.gd:457), about 2.4 m for basic foes, 2.6 m for the berserker, 3.6 m or more for the cyclops and troll. Retuned after the Play playtest if needed.
