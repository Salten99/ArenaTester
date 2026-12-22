# Looping sounds and distance sound
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: How many sounds play at once; When sound comes in (X14)
Needs from other branches: 19-13 Fire in the arena (fire sources); 19-14 Nature and environment: wind sources in the world (wind sources in the world); 25-02 Music for four places (music loops)
Sources: plans/wayfinder/tickets/30-audio-buses-cues.md (Question bullet 3; council "Phase 1 ... loops and distance delay are Phase 2"); 00-state/J-audio.md section 7 and section 8 (loop flag unchecked)

## Question
Which sounds loop in 2.0, and does distance change how a sound is heard (delay and muffling)?
Keep as built: no sound loops, and distance changes volume only, as today.
Decide:
1. Which loops: fire, wind, crowd, others the world branch lists.
2. Whether distance adds delay and muffling, or only volume (today: volume only).
3. Whether loops are part of 2.0 or Phase 2 after the first release build.

## Facts it rests on
- Today the 3D sound uses distance attenuation only; no reverb, delay or muffling (`sfx.gd:61`, `unit_size = 8.0`; J-audio.md section 3).
- No looping sound exists. The import loop flag of each `.ogg` is unchecked (J-audio.md section 7, 8).

## Resolution
Closed 2026-12-21 (D445), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Wind sources (D264) loop; distance lowers volume and muffles.
