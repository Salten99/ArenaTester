# Where the game's sounds come from
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: Free sound sources for stone, sand, crowd, spells and UI
Needs from other branches: 28-02 master asset list (which sound entries go on the asset list)
Sources: 01-brief.md ("Sound and music: not the user's. Where they come from is a ticket in the audio branches"); ticket 30 Question (Kenney or your own); 00-state/J-audio.md section 2 and section 6 item 2

## Question
Where do 2.0's sounds come from?
Keep as built: the Kenney packs stay the sound source.
Choices to pick from (any mix):
- Kenney packs only (CC0), plus any new pack that the research found.
- Other free packs with a licence the research checked.

Decide also: whether a sound file must be on the credits list (CREDITS.md), and who records it.

## Facts it rests on
- No generated assets of any kind in the finished game, sound included (2c conflict ruling, the user, 2026-12-19).
- `sfx.gd` says the user's `sounds/own/` folder wins over Kenney. That folder does not exist; the override is untested (J-audio.md section 6 item 2).
- 01-brief.md: sound is not the user's to make; where it comes from is a ticket here.
- Small Magic brief rules out code-made sound (ledger row on scope out, "not a D-row").

## Resolution
Closed 2026-12-21 (D441), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The Kenney packs stay as a sound source, plus other CC0 packs.
