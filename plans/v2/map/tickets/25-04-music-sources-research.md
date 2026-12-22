# Music sources and licences
Type: research
Branch: 25 Music and voice
Status: closed
Blocked by: none
Needs from other branches: 28-08 where credits and licences are kept (licence and credits entry per music file)
Sources: plans/wayfinder/tickets/30-audio-buses-cues.md (Question bullet 4: ACE-Step 1.5, "check its terms for using its output in a release"); 00-state/J-audio.md section 9 question 4; 00-state/L-paper-trail.md (CREDITS.md licence check per model, D25)

## Question
Where can 2.0's music come from, and can each source be used in a released game? Report for each option: licence, whether output may be used commercially in a release, cost, and whether it runs on the user's PC.
Free and CC0 libraries only (D154). Generated music, ACE-Step included, is out; its findings below stay as record only.
Options to check:
- Free or CC0 music libraries (name the library and its licence).
- Paid libraries (report only; paid choices are not chosen here).

## Facts it rests on
- Generated music is out of the finished game (2c conflict ruling, the user, 2026-12-19); the ACE-Step findings below stay as record only.
- ACE-Step's MIT licence and PC-local running are stated in ticket 30 and are not yet checked against the repository (unchecked).
- Terms for the output of ACE-Step are not known (unchecked).
- The brief allows free online sources and Polyfork for models with licences checked (01-brief.md "Who does what"); this rule is written for models, and whether it covers music is unchecked.

## Findings
Checked on 2026-12-19. "Opened" = official page read with WebFetch. "Search" = seen only in search results, not opened.

**ACE-Step 1.5 (option 1)**

| Item | Finding | Evidence |
|---|---|---|
| Code licence | MIT: "This project is licensed under MIT" (opened). The LICENSE text itself was not read | Opened: https://github.com/ACE-Step/ACE-Step-1.5 |
| Output terms | The README does not say who owns output or whether commercial release is allowed. README asks users to verify originality, disclose AI use, get permissions for protected styles, and says the authors are not responsible for misuse | Opened: https://github.com/ACE-Step/ACE-Step-1.5 |
| Output commercial use (secondary) | A Hugging Face mirror states commercial use of generated music is allowed; AMD blog calls it free for commercial use under MIT. Not from the authors | Search: https://huggingface.co/AEmotionStudio/acestep-models/blob/main/checkpoints/README.md ; https://www.amd.com/en/blogs/2026/commercial-grade-ai-music-generation-on-amd-ryzen-ai-and-radeon-ace-step-1-5.html |
| Weights licence | A Hugging Face discussion says the weights repo has no licence file; MIT rests on the model-card tag. Qwen2.5-Omni-3B variant is listed as non-commercial research; 7B variant Apache-2.0 | Search: https://huggingface.co/ACE-Step/Ace-Step1.5/discussions/27 (not opened) |
| Runs on user's PC | Press and AMD pages say it runs locally on a mid-range gaming GPU. GPU requirements not read from the repo | Search: https://rits.shanghai.nyu.edu/ai/ace-step-1-5-open-source-music-generation-that-rivals-commercial-ai/ |
| Cost | Free (MIT) | Opened code licence above |

**Free or CC0 music libraries**

| Library | Licence and what it requires | Size | Fit (menu, arena, valley, field battle) | Evidence |
|---|---|---|---|---|
| Kenney Music Jingles | CC0, no credit | 85 files | Short jingles only, not loops | Search: https://kenney.nl/assets/music-jingles |
| OpenGameArt: JRPG Epic Rock Battle Theme #1 (HydroGene) | CC0, no credit required per listing. Intro, loop and full files | 1 track | Arena or boss fight | Search: https://opengameart.org/content/jrpg-epic-rock-battle-theme-1 |
| OpenGameArt: Heartfelt Battle (strings, piano, horn) | Listed CC0 per search; licence not opened | 1 track with intro/loop/outro | Field battle or valley | Search: https://opengameart.org/content/heartfelt-battle-loopable-fantasy-stringspianohorn |
| OpenGameArt: Boss Battle Music (SubspaceAudio) | Part of a 400-track loop pack; licence not checked | Pack of 400 | Arena | Search result only; the track's own page was not found in results |
| Incompetech (Kevin MacLeod) | Free use with credit: CC BY. Credit line: "Title Kevin MacLeod (incompetech.com)". A paid Standard Licence removes the credit (search summary; prices from a secondary site) | Not counted | Menu, arena, valley | Search: https://incompetech.com/music/royalty-free/faq.html (not opened) |
| Pixabay (music) | Free for commercial use; credit not required, "appreciated". No standalone sale or distribution. Content ID claims reported by a third-party blog for some tracks, not verified | Not counted | Menu, arena, valley | Opened: https://pixabay.com/service/license-summary/ ; Search: https://mubert.com/blog/pixabay-music-licence-content-id-claims (third-party) |
| Tallbeard Music Loop Bundle | Claims music waived of all copyright (itch.io page); licence not opened, may be a paid page | Not counted | Loops | Search: https://tallbeard.itch.io/music-loop-bundle |

**Paid libraries (report only, not chosen)**
- Artlist and AudioJungle appear in search results as paid SFX and music sources. Licence, price and size were not checked.

**Gaps**
- Music kinds needed: menu, arena, valley, field battle. No library above was confirmed to cover all four.
- Valley and menu music: only Incompetech, Pixabay and the Heartfelt track fit by name; none opened.

**Unconfirmed**
- ACE-Step output ownership and commercial release terms from the authors: not found.
- ACE-Step weights licence and bundled-model licences: HF discussion only.
- Pixabay music Content ID risk: third-party only.
- Track-level licence of every OpenGameArt entry listed above: search listings only.

## Resolution
Closed 2026-12-21: findings kept as the source list; answered by D448 (25-05: music comes from a free or CC0 library, licences checked). Generated music stays out.
Resolution options (for the user to pick; not an answer):
- A. Close on "none found" for any gap in the list above, with silence as the fallback.
- B. Close on "none found" for any gap, with the Kenney packs as the fallback.
