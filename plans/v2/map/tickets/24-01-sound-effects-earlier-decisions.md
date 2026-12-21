# Sound effects: earlier decisions
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: none
Needs from other branches: none
Sources: ticket rule 1; 02-breadth.md branch 24 answer (Rebuild); 01-brief.md ("Sound and music: not the user's"); ledger D84, D87, X14; 00-state/J-audio.md section 1

## Question
Go through each earlier decision about sound and keep, change or drop it:
Keep as built: the decisions above stand as recorded, and the 12 sounds in `scripts/combat/sfx.gd` stay as they are.
- D84 (2026-11-01): Milestone 2 = "sound and an .exe a friend can finish". Overtaken by the 2.0 brief. Keep the sound part, or drop the old milestone wording?
- D87 (2026-11-05): "No sounds yet; sound stays in Milestone 2". Overtaken in part by Council XI (impact sound first). Old wording only: sound in 2.0 is already a yes (see Facts).
- X14: when sound comes in. Settled in ticket 24-08.
- The brief's line: sound and music are not the user's to make. Keep?
- Breadth answer: sound is a rebuild (a full sound plan). Keep?

## Facts it rests on
- Only one sound system exists: `scripts/combat/sfx.gd`, 12 named sounds, played from 5 call sites (J-audio.md section 1, 3).
- No bus layout file and no `[audio]` section in `project.godot`; everything plays on Master (J-audio.md section 1).
- No music file and no music player anywhere (J-audio.md section 1, 5).
- No player volume, mute or sound option in any menu (J-audio.md section 4).
- Council XI (2026-12-12) asked for impact sounds first; the verdict is advice, not a user yes (ledger D87).
- Sound is in 2.0 already (03-council.md, map fixes: wrong questions). It is not asked again.

## Resolution
Closed 2026-12-21 (D233). "Keep as built". Earlier sound decisions kept as built: sound is in 2.0 with a full sound plan; the user does not make the sounds; the old Milestone 2 wording (D84, D87) is dropped; the 12 sounds in sfx.gd stay until the plan replaces them.
