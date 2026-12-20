# List the weapon classes as the data has them
Type: task
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: none
Needs from other branches: none
Sources: E1-player.md 2.3 and 3.1 (only the Barbarian row read); weapons.json (class_name field); ledger D74 and D102 (four classes: Barbarian, Rogue, Guardian, Lancer)

## Question
Task (AFK): read game/data/weapons.json (every row, class_name and attack_category fields) and game/scripts/player (class and weapon_class functions), and report: each weapon id, its class_name, its attack_category, and which of the four classes (Barbarian, Rogue, Guardian, Lancer) map to which weapon. Also list the knife tuning fields used by homing_knife.gd (220 lines) and the bow and staff values used by fire_projectile (player.gd:1958) and fire_burst_bolt (2008). The user uses this list in 09-03.

## Facts it rests on
- Seven weapon rows (fists, warhammer, greatsword, twin_khopesh, naginata, bow, staff) with class names Fists, Heavy, Blade, Twin, Polearm, Ranged, Caster (E1 2.3 table).
- Only the warhammer row (class Barbarian) was read (E1 2.3, 3.1).
- Knife tuning fields not checked (E1 2.10). Bow and staff values come from the caller (E1 3.2).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
(Read-only check, 2026-12-19. Source: `game/data/weapons.json`, 7 rows.)

**Every weapon row**
| weapon_id | display name | weapon_class | attack_category | class_name | base dmg | attacks/s | range m | light combo |
|---|---|---|---|---|---|---|---|---|
| fists | Fists | Fists | Melee | (null) | 8 | 3.6 | 1.6 | 3 |
| warhammer | Warhammer | Heavy | Melee | Barbarian | 22 | 1.2 | 2.8 | 3 |
| greatsword | Sword and Shield | Blade | Melee | Guardian | 24 | 1.1 | 3.2 | 4 |
| twin_khopesh | Twin Khopesh | Twin | Melee | Rogue | 10 | 2.8 | 2.2 | 5 |
| naginata | Polearm | Polearm | Melee | Lancer | 19 | 1.3 | 3.8 | 4 |
| bow | Bow | Ranged | Missile | (null) | 13 | 2.0 | 35 | 3 |
| staff | Staff | Caster | Magic | (null) | 12 | 1.8 | 20 | 3 |

**Four classes -> weapon** (the data's `class_name` field): Barbarian = warhammer (Heavy); Guardian = greatsword, shown as "Sword and Shield" (Blade); Rogue = twin_khopesh (Twin); Lancer = naginata, shown as "Polearm" (Polearm). Fists, bow and staff carry no class_name. Note: E1's earlier note that only the Barbarian row was read is now covered: all seven rows read.

**Class modifier columns** (the percent columns on the class rows; all others null):
- Barbarian: hp +25, melee damage +15, magic damage -25, stamina -20.
- Guardian: hp +10, move speed -5, armor +20.
- Rogue: missile damage +20, attack speed +15, move speed +12, stealth +35.
- Lancer: hp -10, melee damage +5, stamina +20.
(Description strings for each are in the json `class_description`.)

**How code uses these fields**
- `Player.class_id()` returns the main weapon's `class_name` (`game/scripts/player/player.gd:1259-1261`); the only gameplay branch on it in player.gd is `parries()` = Guardian (`player.gd:1255-1256`); model/shield parts use it (`player.gd:180, 1518, 1791` via `ModelRegistry`).
- The moveset is chosen by `weapon_class` (not class_name): `WeaponMoveset.for_class()` (`scripts/combat/weapon_moveset.gd:95-106`): Ranged -> Ranged (Blowgun for races in `BLOWGUN_RACES`), Caster, Blade, Twin, Polearm, Fists; anything else (Heavy) -> the base `WeaponMoveset`. Set at `player.gd:172-173` (main default "Fists", side default "Ranged").
- `Player.weapon_class()` (`player.gd:194-195`, default "Heavy"); sidearm classes are `["Ranged","Caster"]` (`scripts/autoload/game_data.gd:157`, used :174, `player.gd:709`); Polearm is excluded from spin on throw (`player.gd:768`); Caster check at `player.gd:1865`. Cleave works for `["Blade","Twin","Heavy"]` (`scripts/combat/cleave.gd:10`).

**Knife tuning (HomingKnife, `scripts/combat/homing_knife.gd`, 220 lines)** reads only these `combat_tuning` fields (defaults in `scripts/combat/combat_tuning.gd`; no overrides in `tuning/combat_tuning.tres`):
- `knife_damage` 40 (:994), `knife_radius` 4.5 m (:997), `knife_speed` 20 m/s (:1003), `knife_range` 40 m (:1007, chase search, also used at `player.gd:1895`); `knife_cooldown` 4 s (:1000) is read by `player.gd:1903`, not by the knife file.
- Also read: `knockback_explosion` (7.0, :37) and `shake_explosion`.
- Constants in the file: `REACH` 0.7 m, `MAX_FLIGHT` 6 s; `STYLES` table of 16 damage types (Fire, Thorns, Blood, Poison, Death, Turn, Sand, Light, Dark, Ice, Drain, Water, Lightning, Air, Stone, Physical), each with throw clip, path, width, speed, spin and explosion name (lines 12-30). The knife speeds up as `knife_speed * (1 + time)` (line ~104). Damage is dealt as a "Missile" category hit so the Rogue's missile bonus counts (`homing_knife.gd:~139`). Thrown with G (`throw_knife`, `player.gd:1884-1904`).

**Bow and staff values** (callers of `fire_projectile` `player.gd:1958` and `fire_burst_bolt` `player.gd:2008`; all in `weapon_moveset.gd`):
- Bow (class Ranged): light shot speed 45 m/s, base damage = the weapon's `weapon_base_damage` (13), one arrow, or a 3-arrow spread at +/-0.15 rad on the combo finisher (:262-265); heavy shot speed 60 m/s, damage = base x `heavy_mult()`, no pierce (:268).
- Staff (class Caster): light bolt speed 30 m/s, damage = base (12), elemental, 1 bolt or 3 at 0.12 rad spacing on the finisher (:298-301); heavy = `fire_burst_bolt` with `BOLT_SPEED` 22 m/s, `BOLT_PULL` 45 deg/s, `BURST` radius 3 m (:304-306), damage = base x `heavy_mult()`; if the bolt can't spawn it bursts 8 m ahead (:320).
- Shared tunings read by `fire_projectile`: `heavy_charge_speed` 0.6 (:884), `missile_range` 75 m (:888, sets lifetime = range / speed), `missile_gravity` 5.0 (:990, Missile only), `aim_cone_missile_deg` 3 (:894), `aim_cone_magic_deg` 10 (:897), `cast_pull_deg` 240 (:906; arrows use 720); `spell_blast_radius` 2.5 and `spell_blast_pct` 50 (:917, :920) for Magic hits; `knockback_light`, `hitstop_light`, `hitstop_heavy`, `shake_heavy` (x0.6 for elemental shots).
