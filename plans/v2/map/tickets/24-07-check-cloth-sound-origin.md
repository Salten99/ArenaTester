# Check where the four cloth sounds came from
Type: task
Branch: 24 Sound effects
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/J-audio.md section 2 (origin unchecked) and section 6 item 1; `scripts/combat/sfx.gd` line 1-4 and line 27

## Question
The swing sound uses four files named `cloth1` to `cloth4`. Which pack are they from, and what is its licence? Report the answer as a fact (file, pack name, licence file or page). Do not change any file.

## Facts it rests on
- `sfx.gd` header credits Kenney's Impact Sounds and RPG Audio (`sfx.gd:2`). The `SOUNDS` table uses the `cloth` prefix for `swing` (`sfx.gd:27`).
- The licence folder has `LICENSE_rpg_audio.txt` and `LICENSE_impact_sounds.txt` only. No file names the cloth pack (J-audio.md section 2).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Checked 2026-12-19, read only.
- The four files are `game/sounds/kenney/cloth1.ogg` to `cloth4.ogg` (each with a `.import`). `sfx.gd:27-28` plays them for `swing` and `swing_heavy`.
- **Nothing in the repo names their pack.** The two licence files beside them are `LICENSE_rpg_audio.txt` ("RPG Audio by Kenney Vleugels (Kenney.nl)", CC0) and `LICENSE_impact_sounds.txt` ("Impact Sounds (1.0)", Kenney, CC0). No file, commit message or `.ogg` header text confirms which one. `.import` files hold only import settings.
- The names `cloth1..4` do not follow the Impact Sounds scheme (`impact<Material>_<weight>_00N`, which the other 10 prefixes in `sfx.gd:19-30` use); they follow the `name1..n` scheme the `sfx.gd:17` comment attributes to the RPG pack. So the file naming points to RPG Audio (CC0). This is an inference from names, not a recorded source.
- Added to git in commit `b1aa44a` ("Impact sounds (Kenney CC0 Impact Sounds + RPG Audio in sounds/kenney)..."), the same commit as the licence files; no per-file record.
- Not checked: the original Kenney RPG Audio download (not on this PC's repo; no network check done).
