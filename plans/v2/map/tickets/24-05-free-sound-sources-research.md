# Free sound sources for stone, sand, crowd, spells and UI
Type: research
Branch: 24 Sound effects
Status: closed
Blocked by: none
Needs from other branches: none
Sources: ticket 30 "From the council" ("source one stone set and one sand set; Kenney's impacts are plates and metal"); ticket 30 Question bullet 3 (new sounds for destruction); 00-state/J-audio.md section 2 and section 8

## Question
Which free sound packs cover the sounds 2.0 needs and do not already exist in the game? For each pack, report: what it covers, its licence, and whether it can be used in a released game.
Needed categories:
- One stone set (crack, rubble, slide) and one sand set (the council asks for both).
- Crowd (ambience, cheer, roar).
- Spell sounds (fire, ice, lightning, earth, sand).
- UI clicks and small chimes.
- Music is out of this ticket (see branch 25).

## Facts it rests on
- Kenney Impact Sounds (CC0) is the only impact pack in use: plates, metal, wood, bell, punch, soft, tin (J-audio.md section 2). Kenney has no stone or sand set in the current folder (checked: prefixes listed in section 2).
- Licence of the Kenney packs: CC0 (`game/sounds/kenney/LICENSE_impact_sounds.txt`, `LICENSE_rpg_audio.txt`).
- Licence of any other pack: unchecked. This ticket is to check it.

## Findings
Checked on 2026-12-19. "Opened" = official page read with WebFetch. "Search" = seen only in search results, not opened; treat as unconfirmed until read.

**Packs and licences**

| Source | Covers | Licence and what it requires | Size | Needed kind covered? | Evidence |
|---|---|---|---|---|---|
| Kenney Impact Sounds | Impacts: tags "impact", "foley" only; categories not listed on page | CC0, no credit required (credit not required, author may not be claimed) | 130 assets on page (count of files not stated) | Hits only. No stone, sand or crowd | Opened: https://kenney.nl/assets/impact-sounds ; Search: https://freesound.org/help/faq/ (CC0 terms) |
| Kenney RPG Audio | Foley, footsteps, weapons. OpenGameArt tags a "cloth" set | CC0, no credit required | 50 assets | Cloth/foley possible. No stone, sand, crowd or spell | Opened: https://www.kenney.nl/assets/rpg-audio ; Search: https://opengameart.org/comment/27200 |
| Kenney Interface Sounds | UI clicks and interface sounds | CC0 (per Godot port and GitHub mirror) | Not checked | UI clicks: yes, probably. Chimes: not confirmed | Search: https://github.com/Calinou/kenney-interface-sounds ; https://kenney.nl/assets/interface-sounds (not opened) |
| Kenney Music Jingles | Short music jingles | CC0 | 85 files | Music-jingle use only (see branch 25) | Search: https://kenney.nl/assets/music-jingles |
| Freesound (per file) | Crowd cheer, sand walking clip, others | Per file: CC0 (no credit), CC BY (credit required), CC BY-NC (no commercial use), Sampling+ retired | Large, varies by file | Crowd cheer: CC0 clip found (Search: https://freesound.org/s/324892). Sand: one walking-on-sand clip whose uploader asks for credit despite a CC0 listing (Search: https://freesound.org/people/FlatHill/sounds/324756/). Stone: none found | Opened licence terms: https://freesound.org/help/faq/ |
| Pixabay (sound and music) | Sound effects and music, general | Free for commercial use; credit not required, credit "appreciated". No standalone sale or distribution of content; no trademarked material for commercial goods | Not checked | Not checked per category | Opened: https://pixabay.com/service/license-summary/ ; Search: https://pixabay.com/service/terms/ |
| lentikula "FreeCC0 Basic Spell Impacts SFX" | Spell impacts: lightning, fire, ice, water (5 each) | CC0, no credit | 20 spells, 48 kHz 24-bit WAV | Fire, ice, lightning: yes. Earth and sand: not in pack | Search: https://lentikula.itch.io/freecc0-basic-spell-impacts-sfx (not opened) |
| JC Sounds Fantasy SFX Vol 1 | Fantasy sounds incl. fire, ice, electric | CC BY 4.0: credit required | Not checked | Spells: yes, with credit | Search: https://opengameart.org/content/jc-sounds-fantasy-sfx-pack-vol-1 |
| Magic Spell SFX Soundpack (thesoundrack) | Lightning, ice packs; pay-what-you-want | Licence not stated in results | Not checked | Unknown | Search: https://thesoundrack.itch.io/freemagicspellsfx |

**Gaps (checked, nothing found)**
- Stone set (crack, rubble, slide): no Kenney stone set; no Freesound file tagged stone in the search. Not found.
- Sand set: no dedicated sand pack found; one Freesound clip only (above).
- Crowd ambience and roar: only a CC0 cheer clip found. A roar and an ambience loop are not found. ElevenLabs sound generator has a crowd page (https://elevenlabs.io/sound-effects/crowd), commercial service, licence not checked.
- Earth and sand spell sounds: not found in any free pack seen.

**Conflicts found**
- Local licence files say Impact Sounds were created 19-12-2019 with 50 files used by the game (J-audio section 2). The Kenney page lists 130 assets; the pack's file count was not confirmed.
- Freesound: CC0 listing vs uploader's credit request on the sand clip.

**Unconfirmed**
- Kenney Interface Sounds and lentikula pack: licence and file list from search results, not opened.
- Pixabay per-category counts and whether its Content ID claims apply to sound effects: not checked.

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
Resolution options (for the user to pick; not an answer):
- A. Close on "none found" for any gap in the list above, with silence as the fallback.
- B. Close on "none found" for any gap, with the Kenney packs as the fallback.
