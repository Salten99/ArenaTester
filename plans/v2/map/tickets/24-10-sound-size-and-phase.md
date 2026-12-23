# Does a sound change with size, charge and phase?
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: Sound effects: earlier decisions
Needs from other branches: 08-04 Heavy attack and heavy charge (charge and cut sizes); 10-09 Abilities per god and how often you cast (spell phases)
Sources: plans/wayfinder/tickets/30-audio-buses-cues.md (Question bullet 2, "the cue contract")

## Question
Should a sound get extra information from the hit or spell that causes it (charge, size, phase), so a bigger cut sounds bigger? Choices:
- Keep as built: each event plays one fixed sound with random pitch jitter, as today.
- A. No: each event plays one fixed sound.
- B. Volume and pitch change with the payload only.
- C. Different sound files for small, medium and large.
- D. Something else (the user states it).
If B or C: which payload values are passed (charge, size, phase, other).

## Facts it rests on
- Each sound plays with a random pitch jitter (`sfx_pitch_jitter` = 0.08, `combat_tuning.gd:849-850`) and a per-sound pitch and dB (`sfx.gd:17-30`). No size or charge is passed today (J-audio.md section 3, 4).
- A heavy hit adds 3 dB (`combat.gd:201`); a parry adds 2 dB (`player.gd:1287`) (J-audio.md section 4).

## Resolution
Closed 2026-12-21 (D444), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Pitch and volume scale with size and charge.
