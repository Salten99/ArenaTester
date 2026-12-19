# The other three elemental skins: colours and bodies
Type: prototype
Branch: 12 Races and the player's look
Status: open
Blocked by: The elemental avatar: the Fire skin in play
Needs from other branches: 20-04 Style guide: what it must fix (the style guide (colours and materials)); 21-14 Characters, creatures and animation: god body models (whether each god has its own body model, the body_<god>.glb slot)
Sources: docs/wayfinder/tickets/08-elemental-avatars.md ("the other three skins (ice, storm, stone) need the user's reaction"); plans/v2/00-state/L-paper-trail.md row 08

## Question
Ice (Warden of Winter), Lightning (Storm Caller) and Stone (Lord of Beasts) have no skin yet. Decide for each:
- its colours and glow;
- whether it uses the shared body (as Fire does now) or its own body file, body_<god>.glb, which the user would make;
- whether Sand (Dune Keeper) gets a skin too.

## Facts it rests on
- The four avatars share the user's player_body.glb on the KayKit Rig_Medium skeleton, so every animation works (ticket 08).
- The body_<god>.glb slot is planned and not built (ticket 08).
- Each god's theme colour is in game/data/gods.json (theme_color_hex): Forge #E0622B, and the others in the same file.

## Resolution
(empty until closed)
