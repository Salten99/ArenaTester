# Music for four places
Type: grilling
Branch: 25 Music and voice
Status: closed
Blocked by: Music and voice: earlier decisions
Needs from other branches: 03-02 which modes stay and what happens to the rest (modes 2.0 keeps); 20-03 Look prototype: the same scene in 2-3 looks (the look the music should match); 20-04 Style guide: what it must fix (art direction); 22-05 Warm grade and arena lighting: before and after (materials and grade)
Sources: 25-03 Music style for each place (merged here); 02-breadth.md branch 25 answer ("Music for menus and modes"); 01-brief.md scope in and out; 00-state/J-audio.md section 5; 00-state/D-modes.md section 1 (start menu buttons)

## Question
Four places get music: the menus, Pantheon Valley (its menus and the bestiary), Play with its Tutorial, and Field Battle. For each place, the user picks one of 2-3 short sample tracks (played in a test scene), or picks none. The game stays playable with no music.
Choices per place:
- A. One of the sample tracks, picked by the user.
- B. None.
- C. Something else (the user states it).
Decide also: one shared track for all menus, or one per mode.
The user also says whether the final battle, the loading screen, and the win and lose screens get music.

## Facts it rests on
- The start menu has the buttons Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, Controls and Quit (`scripts/ui/start_menu.gd:20-37`; D-modes section 1).
- The brief keeps Pantheon Valley, Play with its Tutorial, and Field Battle; Test stays developer-only; Jail, Practice and Custom battle are out (01-brief.md).
- No music exists anywhere in the code (J-audio.md section 5).
- The field battle is meant to feel like a big army battle, played as one soldier on the ground (ledger D92). The look is picked by prototype (brief).

## Resolution
Closed 2026-12-21 (D447), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". For each of the four places, the user picks from 2-3 sample tracks when sound comes in.
