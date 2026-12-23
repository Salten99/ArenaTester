# Lane J: audio

Base commit 8fdcb77 (branch valley-mode). Read-only. Facts carry a file:line source. Anything not read is **unchecked**. Ticket: `plans/wayfinder/tickets/30-audio-buses-cues.md`.

## 1. Summary

- All sound today is one system: `scripts/combat/sfx.gd` (`class_name Sfx`), 12 named sounds, played from 5 call sites.
- Files: 54 `.ogg` files in `game/sounds/kenney/` (Kenney, CC0) plus 2 licence text files. No `sounds/own/` folder exists yet.
- Bus layout: **none**. There is no `default_bus_layout.tres`, no `[audio]` section in `project.godot`. Everything plays on Godot's default "Master" bus.
- Music: **none** (no music file, no music player found).
- Volume settings: one tuning value (`sfx_volume_db` = -4.0). No player-facing volume, mute or sound option exists in any menu.
- Silent events: most of the game. Only swings, parries, chain hooks, weapon hits on a body, and kills make sound.
- No UI sounds at all.

## 2. Files and licences

| Item | Count | Source / licence | Evidence |
|---|---|---|---|
| Impact Sounds (Kenney) | 10 prefixes x 5 variants = 50 `.ogg` | Kenney, CC0 ("Impact Sounds (1.0)", created 19-12-2019) | `game/sounds/kenney/LICENSE_impact_sounds.txt` |
| Cloth sounds | 4 `.ogg` (`cloth1..cloth4`) | Expected to be from Kenney RPG Audio (CC0). **Origin unchecked**: the file names do not say which pack. | `sfx.gd` line 27 uses prefix `cloth`; no licence line for them beyond the RPG licence file |
| RPG Audio (Kenney) | licence only | CC0 | `game/sounds/kenney/LICENSE_rpg_audio.txt` |
| `.import` files | one per `.ogg` | Godot import metadata | 110 files in the folder in total |

Prefixes present (from `ls game/sounds/kenney`): impactBell_heavy, impactMetal_heavy, impactMetal_light, impactPlate_heavy, impactPlate_medium, impactPunch_heavy, impactPunch_medium, impactSoft_heavy, impactTin_medium, impactWood_heavy, cloth.

Licence risk: none found. Both licences are CC0. The `sfx.gd` header (line 1-4) credits Kenney and says "licenses beside them". Looping settings and import flags of each file: **unchecked**.

## 3. Sounds in code

`scripts/combat/sfx.gd`:
- `PER_FRAME = 6` (line 14): at most six new sounds start per frame.
- `SOUNDS` (lines 17-30): name, prefix, variant count, pitch.

| Name | File prefix | Variants | Pitch | Played from |
|---|---|---|---|---|
| fists_light | impactPunch_medium | 5 | 1.0 | `combat.gd:201` via `hit_name` (class Fists) |
| fists_heavy | impactPunch_heavy | 5 | 0.9 | same |
| blunt_light | impactPlate_medium | 5 | 1.0 | same (class Heavy, default) |
| blunt_heavy | impactPlate_heavy | 5 | 0.9 | same |
| blade_light | impactMetal_light | 5 | 1.0 | same (Blade, Twin, Polearm) |
| blade_heavy | impactMetal_heavy | 5 | 0.9 | same |
| swing | cloth | 4 | 1.1 | `player.gd:935` |
| swing_heavy | cloth | 4 | 0.75 | `player.gd:974`, `player.gd:990` |
| chain_hook | impactTin_medium | 5 | 1.0 | `chain.gd:194` |
| slam | impactSoft_heavy | 5 | 0.85 | a hit's own sound: `chain.gd:492` (chain slam), `enemy.gd:1164` (body into ground or wall) |
| kill | impactWood_heavy | 5 | 0.8 | `combat.gd:203` (kill) |
| parry | impactBell_heavy | 5 | 1.0 | `player.gd:1287` (parry, +2 dB) |

Call sites (grep of `Sfx.` across `game/scripts` and `game/scenes`, excluding `sfx.gd`): `combat.gd:198, 201, 203`, `chain.gd:194`, `player.gd:935, 974, 990, 1287`. A hit's sound comes from `combat.gd:192-203`: the hit's own sound if it names one, otherwise the weapon class sound, +3 dB for a heavy hit.

Mechanics (from `sfx.gd`):
- Each play creates a new `AudioStreamPlayer3D` (line 56) at the hit point, parented to `Vfx._root()`, freed on `finished` (line 63). **No pool.** Ticket 27 asks for a voice pool.
- Pitch is randomised by `sfx_pitch_jitter` (line 59).
- `process_mode = ALWAYS` so hit-stop does not swallow the thud (line 62).
- `unit_size = 8.0` (line 61). Distance attenuation only; no reverb, no delay, no muffling.
- Test hooks: `Sfx.last`, `Sfx.counts` (lines 38-39).
- Files are loaded once and cached (`_cache`, lines 105-114).

## 4. Volume and tuning

- `combat_tuning.gd:847-848`: `sfx_volume_db` = -4.0, range -40 to 12. Every sound.
- `combat_tuning.gd:849-850`: `sfx_pitch_jitter` = 0.08, range 0 to 0.3.
- Heavy blows add 3 dB (`combat.gd:201`); parry adds 2 dB (`player.gd:1287`).
- No master, music or SFX bus volume, no mute, no player setting. Checked: no "volume", "mute" or "sound" option in `scripts/ui/*.gd`.

## 5. Silent events (grep result)

The grep for `Sfx.play` and `AudioStreamPlayer` over all `.gd` and `.tscn` found the call sites in section 3 and nothing else. These files contain **no** sound call at all: `scripts/player/spells.gd`, `god_moves.gd`, `ability_runner.gd`, `witch_circle.gd`, `fire_dragon.gd`, `projectile.gd`, `homing_knife.gd`, `throwable.gd`, `grabber.gd`, `mount.gd`, `cleave.gd`, `breakable.gd`, `hazard.gd`, `enemy.gd` (except `slam`), `crowd_director.gd`, `far_crowd.gd`, `wave_director.gd`, `field_battle.gd`, `ballista.gd`, `arena_hazard.gd`, `weapon_pickup.gd`, `weapon_rack.gd`, all `scripts/ui/*.gd`, `scripts/valley/*`, `scripts/flow/*`.

Events with **no sound** (from the call-site grep):

| Area | Events with no sound |
|---|---|
| Hits per weapon | Every hit that goes through `combat.gd:192-203` gets one class sound (Fists, Heavy, Blade, Twin, Polearm), heavier if the blow is heavy. **Unchecked:** which hit paths bypass `combat.gd` (for example a breakable or a structure, `breakable.gd` has no `Sfx` call of its own), and whether a block or a shield hit has its own sound (none found). |
| Movement | Footsteps, jump, land, double jump, sprint, dodge, slide, dash, climb, ledge, swim, glide, mount, dismount: none. |
| Spells and abilities | Every spell cast, charge, impact, ultimate (fire, ice, storm, beasts, Light, Dark), signature, special, god moves: none. The Ice Snake and quicksand have no sound. |
| Throws and grabs | Throwing knife, thrown weapon, homing knife, grab, throw of a body: none. (The chain hook has one.) |
| Enemies | Attack wind-ups, enemy hits on the player, deaths (except through `kill` on a kill), charges, rams, items thrown, roars: none. Hit on the player: none (`player.gd` has no sound on damage taken except parry). |
| Crowd | No crowd sound at all: no ambience, no cheer, no roar. `crowd_director.gd` and `far_crowd.gd` are silent. |
| Destruction | Breakables, Cleave cut, structure fall, rubble, chunks and armour pieces (`vfx.gd` chunks and armour): none. |
| Field battle | Army, horns, morale, routs: none (`field_battle.gd`). |
| Waves and game flow | Wave start and clear, level-up, boss arrival, death, restart, run end: none. |
| Pickups | Weapon pickup, potion, food, loot, shrine, gift: none. |
| UI | Menu clicks, buttons, level-up choice, controls rebind, help toggle: none. No `AudioStreamPlayer` in any UI file. |
| Valley | Encounters, camps, tribes, world events, the compass: none. |
| Music | None anywhere. Council XI (2026-12-12) asked for impact sounds first, which is done for hits only. |

## 6. Contradictions

1. `sfx.gd` line 2 header says "Kenney's CC0 Impact Sounds and RPG Audio". The `SOUNDS` table uses only the impact prefixes and `cloth`. The RPG pack is named only through the cloth files, whose origin is unchecked.
2. `sfx.gd` line 9 says the user's own folder wins (`sounds/own/`). That folder does not exist yet, so the override is untested (the `art_checklist.gd:36` reference is to the same folder).
3. The `slam` sound is used for two different things: a chain slam (`chain.gd:492`) and a body hitting a surface (`enemy.gd:1164`). Intended or not: unchecked.

## 7. Gaps (nothing covers these today)

- No bus layout (no Music, SFX, UI or Voice buses). Ticket 30 proposes one.
- No music, no ambience, no crowd, no UI sounds.
- No sound pool for 3D voices (ticket 27). Each hit creates a player node.
- No player volume or mute. No accessibility sound option (no subtitles for sound cues, no visual cue for hits).
- No looping sound (fire, wind, crowd): the import loop flag is **unchecked**.
- No stealing rule when all voices are busy (the `PER_FRAME` cap of 6 drops extra sounds silently at `sfx.gd:50-53`).

## 8. Unchecked list

- Import settings of each `.ogg` (loop, compression, sample rate).
- Origin of the four `cloth` files.
- Whether `AudioServer` has any bus other than Master at runtime (no layout file found; default assumed).
- Whether any sound plays through a `.tscn` node (grep found none).
- Measured cost of `AudioStreamPlayer3D` creation per hit (Lane I).
- Whether the export keeps the `.ogg` files (export filter in `export_presets.cfg` takes all resources).
- Loudness of each file (no meter was run).

## 9. Questions for the user (unanswered)

1. Which first: a Music bus, an SFX bus, a UI bus? Ticket 30 asks the same; not decided here.
2. Should a player volume setting (master, music, sfx) be planned for 2.0?
3. Do you want any UI sounds (click, level-up, choice) in 2.0, or hold them?
4. Music yes or no for 2.0? If yes, which source (the ticket names ACE-Step 1.5 as one option; its licence is unchecked here)?
5. Which silent event matters most first: spells, footsteps, enemy hits on the player, or the crowd?
