# Enemies and AI: enemy pathing and movement
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemies and AI: earlier decisions
Needs from other branches: none
Sources: 18-07 Enemy paths around rubble; 18-23 Navigation rebuild after digging and rubble; 19-12 Dug sand and quicksand

## Question
How do enemies choose a route to the player, and how do they move around rubble, dug ground and soft ground? Which system owns navigation? Choices: Keep as built: the current navigation as it runs today; keep the current navigation, rebuild it, or other.

## Facts it rests on
- Navigation owner is not in any plan (18-23-navigation-rebuild.md)
- Raised as an unlinked need in 18-07, 18-23 and 19-12 (enemy pathing, navigation, enemy movement on soft ground)

## Resolution
Closed 2026-12-21 (D254). "Rebuild with navigation". Enemy movement is rebuilt with real navigation when maps and destruction are built: pathing that updates as rubble falls and ground is dug (with 18-23). Today enemies steer straight at the player.
