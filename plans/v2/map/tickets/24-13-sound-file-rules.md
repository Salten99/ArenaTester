# Sound file rules
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: Where the game's sounds come from
Needs from other branches: 28-11 Naming and folders (the folder rule for sound files)
Sources: 03-council.md (seat 4, Audio: missing tickets, sound file rules)

## Question
Which rules does every sound file in 2.0 follow?
Keep as built: the files stay `.ogg`, with the import settings they have today.
Decide:
1. File format and sample rate.
2. Loudness target. The number for each file goes in the tuning file; it is not set here.
3. Longest length allowed for a one-shot sound.
4. Whether a loop flag is set on import (see "Looping sounds and distance sound").
5. Where each file and its licence entry are kept (see 28-08 Where credits and licences are kept).

## Facts it rests on
- The sounds are `.ogg` files; `sfx.gd` maps 12 names to them (J-audio.md sections 2 and 3).
- The import loop flag of each `.ogg` is unchecked (J-audio.md sections 7 and 8).
- Kenney licence files are in `game/sounds/kenney/` (00-state/F-art.md section 5).

## Resolution
Closed 2026-12-21 (D446), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Sound files stay .ogg, as today.
