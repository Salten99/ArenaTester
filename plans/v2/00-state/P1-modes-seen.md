# Lane P part 1: modes as seen

Checked on branch valley-mode, base commit 8fdcb77, 2026-12-19. Lane P captured the scene behind each start-menu button, in a Godot window (not headless), with a scratch script in `%TEMP%\shot.gd` (not in the repo). One PNG per mode, 1920x1080, 240 frames after load.

## Summary
1. The start menu has 6 mode buttons plus Controls and Quit: Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail (`game/scripts/ui/start_menu.gd:20`).
2. All 7 scenes captured without a script error, parse error or crash (logs `%TEMP%\shot_01..07.log`: 3 lines each, no ERROR).
3. Field Battle is a map list (its buttons are behind a click, not driven here); the capture is the battle scene itself, with the element chooser open.
4. The Pantheon Valley start screen still lists Fists as a starting weapon ("Fists · Fists + Bow"), which HANDOFF.md still lists as an open question.
5. Not driven: clicks (menus, element choice, Fight!, map list), so the in-battle screens after the first one were not seen.

## Facts (with sources)

### How each mode is reached
Source: `game/scripts/ui/start_menu.gd` line 20 (button list), lines 27-33 (map buttons), 56-58 (`open`), 62-63 (`open_map`).
| Button | Opens (from the constant) | Scene file | Captured as |
|---|---|---|---|
| Pantheon Valley | `Flow.DIRECTOR` (`scripts/flow/...`, const at line 13) | `scenes/run_director.tscn` | `02_pantheon_valley_director.png` |
| Tutorial | `TutorialArena.SCENE` | `scenes/tutorial_arena.tscn` | `03_tutorial.png` |
| Play | `TutorialArena.ENDLESS_SCENE` | `scenes/endless_arena.tscn` | `04_play_endless.png` |
| Field Battle | opens the map list, then `FieldBattle.SCENE` with `FieldBattle.map` set (`start_menu.gd:27-33, 62-63`) | `scenes/field_battle.tscn` | `05_field_battle.png` (default map, no list) |
| Test | `TestArena.SCENE` | `scenes/test_arena.tscn` | `06_test_arena.png` |
| Jail | `MuseumArena.MUSEUM_SCENE` | `scenes/museum_arena.tscn` | `07_jail_museum.png` |
| (not a button) | `scenes/start_menu.tscn` itself | `scenes/start_menu.tscn` | `01_start_menu.png` (the menu) |

- `scenes/gladiator_arena.tscn` is not a menu mode. It is the default `world_scene` of `Arena` (`game/scripts/arena/arena.gd:14`), so every arena-based mode builds on it. Not captured as its own mode.
- `scenes/main.tscn` and `scenes/valley.tscn` exist. Not captured (not reached from the menu; not checked where they are used).
- The Field Battle map list: `FieldBattle.MAPS` (its contents not read here; unchecked).
- Pantheon Valley's own screens after "Start Run" (race, weapon, god, run) were not driven.

### What each capture shows
- **01 start menu**: title "Pantheon Valley 2.0"; buttons Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, Controls, Quit. (`shots/01_start_menu.png`)
- **02 Pantheon Valley (run director)**: "PANTHEON VALLEY" start screen. Choose your people: a Dwarf ("recommended"), stats (Health +25%, Melee +10%, Move speed -5%, Stamina +20%), passive "Sturdy" marked "(not in the game yet)", active "To the Stone Mother", mount Ram, homeland High Caledon. Run length: Short (20-30 min) or Full (60-90 min). Class row: Fists · Fists + Bow (selected), Barbarian · Warhammer + Staff, Guardian · Sword and Shield + Staff, Rogue · Twin Khopesh + Bow, Lancer · Polearm + Bow. Buttons: Start Run, Practice arena, Custom battle, Bestiary, Controls, Quit. Text: "Your god answers your call once you reach your village." (`shots/02_pantheon_valley_director.png`). No FPS line.
- **03 Tutorial**: arena view, step "1/9 Chain: aim at a skeleton out of reach and hold Mouse Left. The chain hooks it." HUD: boss bar "Lord of the Forge 400 / 400", "48 FPS", "attackers 2 / 3", "seed 270284557", "GOD MODE". Bottom: "[Q] Fireball ready [E] Flame Lance ready [R] Dragons of the Forge ready Fists: walk over a weapon to take it". (`shots/03_tutorial.png`)
- **04 Play (endless)**: a choose-your-element dialog over a wooded arena. Elements: Fire (Lord of the Forge, selected), Sand (Dune Keeper), Ice (Warden of Winter), Lightning (Storm Caller), Stone (Lord of Beasts). Buttons: Fight!, Tutorial. HUD top: "Lord of the Forge 400 / 400". No FPS line. (`shots/04_play_endless.png`)
- **05 Field Battle**: the same element dialog over the arena with the "Get ready · 0 enemies" label; HUD "Lord of the Forge 400/400". (`shots/05_field_battle.png`). Note: this is the element chooser of the arena, shown before the battle; the map list was not driven.
- **06 Test arena**: "Practice · 0 enemies" label, no dialog, "60 FPS", "attackers 0/3", "seed 270307458", "GOD MODE"; a hammer and a few props visible. (`shots/06_test_arena.png`)
- **07 Jail (museum)**: cells with bars, floating "?" marks above the cells; "60 FPS", "attackers 0/3", "seed 270316093", "GOD MODE". (`shots/07_jail_museum.png`)

### Console output
- Each run log (`%TEMP%\shot_0N_*.log`) has 3 lines: the Godot banner, "Vulkan 1.4.341 - Forward+ - Using Device #0: NVIDIA GeForce RTX 5060 Ti", and the SHOT_OK line. No ERROR, WARNING, SCRIPT or parse lines.
- Logs were searched for error|warning|parse|script|null: no hits.

## Gaps
- Clicks not driven: Field Battle map list, Controls, Quit, Fight!, Start Run, Practice arena, Custom battle, Bestiary, the Tutorial button in the element chooser.
- One frame per mode, after 240 frames (about 4 s at 60 FPS). Nothing after the first few seconds of play was seen.
- Test arena and Jail were not compared to the tests' own expectations.
- Not checked: whether the element chooser in 04 and 05 is the expected first screen of Play and Field Battle (it is what the scene shows on load, per `start_menu.gd:49-51`, which resets `Arena.loadout_picked`).

## Contradictions with docs
- `HANDOFF.md` open question: "Fists show up in the valley's starting-weapon pick (5 choices). Drop them there?" Screenshot 02 still shows Fists as the first of five classes. The question is still open (fact, not a decision).
- `HANDOFF.md`: "The valley's own animation picks ... were removed". Not checked in this lane.
- `CLAUDE.md` line 9 says the main scene has "(Tutorial, Play, Test)". The menu also has Pantheon Valley, Field Battle and Jail (`start_menu.gd:20`), which CLAUDE.md does not mention. The menu title is "Pantheon Valley 2.0", as the plan's Part 1.3 says.

## Unchecked
- Field Battle map list contents (`FieldBattle.MAPS`).
- Whether `scenes/main.tscn` and `scenes/valley.tscn` are reachable or dead.
- Anything after the first screen of each mode.
- Whether any mode's end state (death, win, exit) works (out of Lane P part 1's scope).

## Questions for the user
1. Should Lane P part 2 drive every button and record each screen (menus, element pick, map list, run start), including Quit and Controls?
2. The Fists choice in the valley's class row: keep it, or drop it? (Open question in HANDOFF; not answered here.)
3. "Sturdy" is marked "(not in the game yet)" on the valley start screen: is that a planned gap for 2.0 or a note to clear? (Not answered here.)
