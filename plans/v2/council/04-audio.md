# Seat 4: Audio designer

## 1. Top risks
1. **Sound is a 12-ticket grilling run (24-01 to 24-12) plus six music tickets (25-01 to 25-06).** Each asks the user a fresh question, and each answer opens more. Mitigation: merge 24-02, 24-03, 24-10 and 24-11 into one "cue contract" ticket. Merge 24-12 into 24-04.
2. **Sourcing may never close.** 24-05 found no stone, sand, roar or ambience set, and no music library confirmed for all four places (menu, arena, valley, field battle). Mitigation: let 24-05 and 25-04 close with "none found: Kenney substitute, or silence", and set a fixed pick date.
3. **Rebuild scope for 5-10 hours a week.** Breadth answer 24 is "Rebuild, a full sound plan." Mitigation: 2.0 gets a minimal pass: a bus layout, the 12 existing sounds, and one list of new events. Everything else goes to a later release.
4. **Generated sound and music still in the research.** D154 bans them, yet 25-04 and 25-05 still rate ACE-Step. Mitigation: close 25-04 as "out" now, since it has no blockers.

## 2. Missing or wrong decisions
- **24-01** asks "confirm that sound is in 2.0". The breadth answer already says yes. It should ask only what changed.
- **25-01** asks the same about music (breadth answer "Yes, music"). Same fix.
- **24-04** links UI sounds to "NO TICKET" in `map/links-24-34.md`. The index has 26-09 (menu and HUD actions that get a sound). Relink. Unchecked: 26-09 file not opened.
- **24-11** links wind to "NO TICKET". Ticket 19-14 (wind sources) exists. Relink.
- **Missing: sound file rules** (format, loop flag, loudness, length, import settings). Only mentioned as unchecked in 24-11. Add one ticket.
- **Missing: what happens with no music or a missing file.** Game should stay playable in silence. Add to 25-02.
- **24-06** keeps the `sounds/own/` override as an option. The user does not make sound, and the override is untested. Rule it out for 2.0.
- **Fog 24** lists weapon, spell, enemy, footstep, UI and field-battle sounds as unticketed. Each needs a home or a "not in 2.0" line.

## 3. Assumptions I'd challenge
- "Every event gets a sound" (24-04 lists about 13 groups). Most are silent today and need no sound to ship.
- "Sound comes in before combat feel" (24-08). D155 says build order only, so 24-08 should just pick a rule, such as "each sound lands with its feature."
- "Crowd swells once a wave" (24-12). A council idea, not a user decision. Could be a single default in the tuning file.
- "Music ducks under sound" (24-02). Unproven. Cut from 2.0 unless the user asks.

## 4. Recommendations
1. Close **24-07** now. It has no blockers and only needs the cloth pack name and licence.
2. Close **25-04** and **25-05** as "generated music out" (D154). Re-scope 25-04 to free libraries only.
3. Merge the 24 grilling into three tickets: **24-01** (keep or drop the old decisions), **24-04 plus 24-12** (events and crowd rule), and **24-08 plus 24-02** (timing and buses).
4. Reduce 25 to one music question per place: **25-02** and **25-03** become one "music for four places" ticket with a "none" option.
5. Fix the two "NO TICKET" links (24-04, 24-11) and the missing file-rules ticket.
6. Set 24-05 and 25-04 to close on "none found" for any gap, with a silence fallback.

## 5. What I'd rule out
- Generated sound or music (D154).
- Voices and barks (breadth answer 25).
- The `sounds/own/` override for 2.0.
- Loops, distance delay and reverb sends, unless the world branch (19-13, 19-14) needs them for a shipped feature.
- Music layers that react to waves (25-06) before any music is in the game.

*Checked against the ticket files, link tables and fog 24/25. Unchecked: the content of 26-09, Freesound and OpenGameArt licences (search results only, per 24-05 and 25-04), and the valley loading and win/lose screens named in 25-02.*
