# The elemental avatar: the Fire skin in play
Type: prototype
Branch: 12 Races and the player's look
Status: closed
Blocked by: Do races exist in 2.0, and what do they do
Needs from other branches: 20-04 Style guide: what it must fix (the style guide's colours and materials for the skin)
Sources: plans/wayfinder/tickets/08-elemental-avatars.md ("The user should play the Forge god and react"); plans/v2/00-state/E1-player.md section 9

## Question
Keep as built (first option): the Fire skin stays as built (a dark crust with pulsing cracks).

The Fire skin was built as a prototype and has not been looked at in play. Play the Lord of the Forge with the magma skin and react. Decide: keep the skin as it is, change its look, or drop the skin and use the plain body.

The skin: a dark crust with glowing cracks that slowly pulse (game/shaders/element_skin.gdshader), set by CharacterModel.set_element_skin, called from Player.setup.

## Facts it rests on
- Only Fire has a skin; the other three keep the plain body until their colours are chosen (ticket 08).
- The element head ball stays (set_head_ball) (ticket 08).
- The skin shader was built and tested with the element-head test (ticket 08).

## Resolution
Closed 2026-12-21 (D384), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all five". The Fire skin stays (a dark crust with pulsing cracks).
