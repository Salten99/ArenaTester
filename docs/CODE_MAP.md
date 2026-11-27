# Code Map: how Arena Game works

A plain-language tour of the game's code: what each part does, how the parts talk to each other, and **why** they're built that way. Written 2026-11-24 for you, the developer. (`game/ARCHITECTURE.md` is the denser technical reference Claude reads; this is the one to learn from.)

Paths are inside `game/`. A reference like `player.gd:204` means "file player.gd, line 204"; clicking it in the editor takes you there.

---

## 1. Godot in five ideas

You need these to read anything else.

1. **Nodes and scenes.** Everything in Godot is a *node* (a light, a mesh, a camera, a timer). Nodes form a tree. A *scene* (`.tscn`) is a saved tree of nodes you can load as a whole.
2. **Scripts.** A `.gd` file (GDScript, Python-like) attached to a node gives it behaviour. `class_name Player` at the top gives the script a global name, so other scripts can say `Player` anywhere.
3. **The game loop.** Every frame Godot calls `_process(delta)` on every node; every physics tick (60 a second here) it calls `_physics_process(delta)`. `delta` is the seconds since the last call. Movement and combat run in `_physics_process`, so they're steady whatever the frame rate.
4. **Signals.** A node can *emit* a signal ("I died") and others *connect* to it, so the sender doesn't need to know who's listening. Example: the arena connects to `player.died` to show "Try again".
5. **Autoloads.** Scripts Godot creates once at startup and keeps forever, reachable by name from anywhere (like `Combat` or `GameData`). They're the game's global services.

**Why this project builds most things in code, not in scenes:** scenes here are nearly empty and scripts build the nodes. That makes everything plain text that Claude can read, edit and test without the editor, and the tests can build a whole arena headless.

---

## 2. The folders

```
game/
  data/          the game's tables as JSON: gods, abilities, weapons, races, units, statuses
  tuning/        combat_tuning.tres: every feel number, editable in the Inspector
  scenes/        start_menu (the main scene), endless_arena (Play), test_arena, tutorial_arena,
                 gladiator_arena (the arena's lights, sky and haze), main (a bare arena for tests)
  scripts/
    autoload/    the global services (section 4)
    arena/       the level and the waves
    player/      you: movement, input, camera, spells, grab and chain
    enemies/     enemy AI and the crowd's turn-taking
    combat/      damage, health, statuses, movesets, projectiles, effects, the tuning script
    visual/      models, animation, ragdolls, which model file to load
    ui/          menus and the HUD
  shaders/       small GPU programs: the arena floor, blood overlay, magma skin, ice snake
  models/        own/ (your models: they win), gen/ (generated stand-ins), free/ (free packs),
                 kaykit/ (the shared animations)
  tests/         test_runner.gd runs the suites tests_*.gd (arena, player, combat, spells, regressions; helpers in test_base.gd) and hand-run picture tools (*_shots)
tools/           run_tests.bat, Blender scripts that build stand-in models
docs/            this map, the Wayfinder plan
```

---

## 3. A run, from the menu to "Try again"

1. **Start menu** (`scripts/ui/start_menu.gd`). The main scene. It builds three buttons in code: **Tutorial**, **Play**, **Test**. Each loads a scene.
2. **Pick your god** (`scripts/ui/arena_menu.gd:35`, `open_loadout`). Play opens a chip per element; **Fight!** remembers your pick in `Flow` (an autoload, so it survives the scene reload) and restarts the arena with it.
3. **The arena builds itself** (`scripts/arena/arena.gd:31`, `_ready`), in this order:
   - `_prepare_run`: `Run.start_new(...)` records who you are this fight (god, starting weapon = fists, a random seed). The race is fixed to the dwarf (`START_RACE`); you never pick one.
   - `_build_level`: loads `gladiator_arena.tscn` (sun, sky, haze), the floor shader, magic motes and throwable barrels.
   - creates the **CrowdDirector** (who may attack you), the **Player** (with camera and input), the **WaveDirector** (spawning) and the **HUD**.
   - `EndlessArena` (`scripts/arena/endless_arena.gd`) is built **on top of** `Arena`: it adds waves, settings (Colosseum and the frozen ones), weapons on the floor, gates and bosses. That's *inheritance*: `EndlessArena extends Arena` gets everything Arena does and adds more. `TestArena` extends `EndlessArena` the same way.
4. **Waves** (`endless_arena.gd`, `wave_director.gd`):
   - `wave_units(index)` decides a wave's list: `(START_SIZE + GROWTH × wave) × COUNT_MULT` enemies, with archers every third slot, toughs and darters later, a large one every 4 waves and a boss every 5.
   - The WaveDirector keeps up to `ON_FIELD` (8) fighting, the rest wait in `reserve` and step in as others die (checked every 0.25 s). Every `RAMP_EVERY` (12 s) one more joins, so dawdling gets harder.
   - Enemy health = your warhammer light hit × the unit's `HITS_TO_KILL` × `HEALTH_MULT`. **Why:** health is measured in *your hits*, so a skeleton always takes about 3 whatever weapon you hold.
5. **Between waves** (`_on_wave_cleared`, `endless_arena.gd:611`): a health orb and a barrel drop, weapons are topped up, and after `WAVE_GAP` (5 s) the next wave comes. Every 5th wave an exit gate opens to the next setting.
6. **Death** (`arena.gd:190`): the player emits `died`; the arena logs it (`Playtest`), ends the run, and shows **Try again**, which reloads the scene. Since your god is remembered in `Flow`, you're straight back in.

---

## 4. The global services (autoloads)

| Name | What it does | Why it's global |
|---|---|---|
| `GameData` | Loads `data/*.json` and the tuning file; `GameData.god("forge_god")`, `GameData.tuning.move_speed` | Every system reads data; one loader means one truth |
| `Combat` | **The only place damage happens**: `Combat.deal(target, info)`. Also feedback, the game clock, the `killed` signal | One door for damage = statuses, shakes, kill counts can't be forgotten |
| `Run` | Who you are this fight (`Run.state`: god, weapon, seed) | Survives the arena rebuilding itself |
| `Flow` | Remembers the chosen god across scene reloads; sets the UI theme | Same |
| `RunRng` | The only randomness gameplay uses, seeded per fight | A seed makes a fight repeatable, so tests aren't flaky |
| `HitStop` | Freezes the game for a few milliseconds on impact | Must run on the real clock while game time is frozen |
| `Controls` | Registers every key binding in code; saves your rebinds | Rebinding works without the project settings |
| `Playtest` | The F11 overlay (time, deaths, kills, frame time) and a death log | Measuring how runs go |

(`DataCheck` isn't an autoload: it's a helper that cross-checks the JSON on load and in a test.)

---

## 5. You: the player

`scripts/player/player.gd` is the biggest script (~1,500 lines). It does five jobs, and is a candidate to split later.

**Input is separate from logic** (`player_input.gd` → `player_intent.gd`). Each physics tick, `PlayerInput.read()` turns keys and mouse into a `PlayerIntent`: a plain bag of wishes ("move this way", "light attack pressed", "light held"). The player only ever reads the intent, never the keyboard. **Why:** the tests can feed scripted intents and play the game without a keyboard, and rebinding keys can't break gameplay.

**A state machine.** The player is always in one `State` (enum near `player.gd:12`): FREE, LIGHT, HEAVY, CAST, DODGE, PARRY, GRAB, CHAIN, and so on. Each state decides what input is allowed and when it ends. **Why:** it stops impossible combos (dodging mid-cast) and makes "what's the player doing?" a one-word answer.

**Movement** (`_move`, around `player.gd:470`): walk/sprint speeds, ground acceleration (the weight you asked for), momentum from slides and wall jumps that fades, gravity heavier on the way down (`fall_gravity_mult`), wall runs, climbing, crouching. Every number is in the tuning file.

**Attacks.** The weapon in your hand brings a **moveset** (`combat/weapon_moveset.gd`): Fists, Heavy, Blade, Twin, Polearm. Each says how it swings, its combo, its heavy and its animations. **Why separate:** adding a weapon type is a new small class, not edits all over the player.

**Spells** (`ability_runner.gd`, `spells.gd`): your god's three abilities. `AbilityRunner` handles cooldowns and stamina; `Spells` holds what each one actually does (Magma Ball, Ring of Ice, Ice Snake...). Effects come from `ElementFx` and `UltimateFx`.

**Grab and chain** (`grabber.gd`, `chain.gd`): hold light attack. A minion in reach is grabbed (crush or hurl); farther off, the chain shoots out and hooks it (reel, yank, slam, swing, drag) or, on something too big, pulls you in for a drop kick. The chain also swings you round ring columns and slings you up walls.

**Camera** (`camera_rig.gd`): close third person over the right shoulder (T switches to first person); it kicks toward your blows.

---

## 6. A hit, from click to blood

Follow one light attack on a skeleton:

1. **Click.** `PlayerInput` sets `intent.light` (`player_input.gd:52`).
2. **Start the swing.** In FREE, `_start_light` (`player.gd:850`) enters State.LIGHT and plays the swing animation. A held click waits `grab_hold_time` first, in case you meant to grab.
3. **The strike frame.** The hit lands a quarter of the way into the swing (`light_windup_fraction` 0.25), when the animation's arm is fastest. **Why:** the damage feels attached to the motion, not to the click.
4. **Find targets.** `moveset.light_hit` looks in a 70° cone, as far as the weapon reaches (`enemies_in_arc`, `player.gd:1016`), using the crowd grid so it doesn't check every enemy.
5. **Build a `DamageInfo`** (`combat/damage_info.gd`): the amount, type (Physical/Fire...), kind (light/heavy/status), knockback, direction, hit-stop, shake, statuses. It's a parcel describing the blow.
6. **`Combat.deal(enemy, info)`** (`autoload/combat.gd:30`), the one door:
   - `enemy.take_hit` (health, knockback, lean, stagger);
   - element reactions (fire on frozen...);
   - a launch if the blow is big enough;
   - statuses (burning, chilled...);
   - feedback (step 8);
   - lightning chains to two more enemies at half damage;
   - the `killed` signal if it died.
7. **The enemy reacts** (`enemies/enemy.gd:1064`, `take_hit`): its `HealthComponent` loses HP (shield first); it flashes; it slides back; a spring leans its body the way it was hit (the weighty lean); its poise rises (break it and it can be finished); an attack it was winding up is cancelled (`hit_stagger`). At 0 HP `_on_died` turns it into a ragdoll or a pushed body and a blood pool.
8. **Feedback** (`Combat._feedback`, `combat.gd:120`): hit-stop (a tiny freeze), screen shake, a damage number, blood drops and stains, sparks on armour, a camera kick, the element's burst. There is **no sound yet**: that's open in the plan.

**Where the numbers come from:** feel (hit-stop, shake, knockback, windups, arcs) in `tuning/combat_tuning.tres`; weapon damage and speed in `data/weapons.json`.

---

## 7. Enemies

`scripts/enemies/enemy.gd` (~1,400 lines) is one script for every enemy; the unit's row in the data (`data/units`) says how strong, fast and big it is and what role it plays.

**States** (`enemy.gd:6`): CHASE → (in reach and allowed) WINDUP → STRIKE → RECOVER, or WAIT (circle you) when it isn't its turn. Hits send it to STAGGER or DOWN; FROZEN for ice; DEAD. Chargers have CHARGE_WIND → CHARGE.

**The telegraph.** WINDUP lasts `enemy_telegraph` (0.6 s) and tints the enemy so you can read it and dodge. **Why:** fair fights; a hit you can see coming is your fault, not the game's.

**Taking turns** (`crowd_director.gd`). An enemy must hold an **attack token** to wind up. Only `ATTACKERS` (4) melee tokens exist, plus a few for shooters; the rest circle. **Why:** forty enemies attacking at once is noise and instant death; turn-taking keeps a crowd readable and lets you fight many.

**Crowds.** Past the nearest 80, enemies skip collisions and animate cheaply. **Why:** speed with big waves.

---

## 8. Models and animation

- **`ModelRegistry`** (`visual/model_registry.gd`) answers "which file is this?". It looks in `models/own/` first (your art always wins), then generated, then free packs, then a capsule.
- **`CharacterModel`** (`visual/character_model.gd`, ~1,250 lines) loads a model, gives it the shared animations, attaches weapons, tints it, does ragdolls, and now the element skin and head ball.
- **One skeleton for all.** People models share the KayKit "Rig_Medium" bone names, so every animation works on every body. `CharacterModel` refits the animations to each body's proportions. **Why:** you can make a new body in Blender and it moves at once.
- **Upper/lower split.** While you move and attack, the legs play the run and the upper body plays the swing (two animation players).
- **Strike frames.** `CharacterModel.STRIKES` stores when each animation's blow lands, so the game can time hits to it.

---

## 9. Effects

- **`ElementFx`** (`combat/element_fx.gd`): each element's colours and particles: hits, kills, auras, trails, beams. Your own effect scenes can replace them (`play_own`).
- **`Vfx`** (`combat/vfx.gd`): blood, sparks, chunks, bursts. Mostly placeholder shapes for now.
- **`UltimateFx`**: the magic circle and the falling strike of every ultimate.
- **Shaders** (`shaders/`): `element_skin` draws the magma body's glowing cracks; `blood_overlay` the blood and hit flash.

---

## 10. Data and tuning: what you edit

| You want to change... | Edit |
|---|---|
| How it **feels** (speeds, gravity, hit-stop, knockback, windups, chain, lean...) | `game/tuning/combat_tuning.tres` in Godot's Inspector |
| A **god, ability, weapon, race or unit's stats** | `game/data/*.json` (by hand) |
| **Wave size, enemy health, attackers at once** | the constants at the top of `scripts/arena/endless_arena.gd` |
| A **model** | drop your `.glb` in `models/own/` with the expected name |

`combat_tuning.gd` declares each feel number with `@export` (that's what puts it in the Inspector) and a comment saying what it does; the `.tres` file stores your values.

---

## 11. The tests

- `tools\run_tests.bat` opens the game **headless** (no window) at a fixed 60 fps and runs `tests/test_runner.gd` (the suites in `tests/tests_*.gd`): about 100 test functions, 930+ checks, that really play the game: spawn enemies, swing, dodge, chain, run waves, and check what happened.
- It also fails if Godot prints an unexpected error.
- **Why it matters:** with a game this size, a change in one place (say, gravity) can quietly break another (the wall climb). The tests catch that in a couple of minutes. Every change ends with the tests passing.
- **Picture tools** (`tests/*_shots.tscn`) are run by hand in a window to photograph moves, clips or settings for checking looks.

---

## 12. Rules the code keeps

1. Input is separate from logic (`PlayerIntent`).
2. All damage goes through `Combat.deal`.
3. Gameplay randomness comes from `RunRng` (seeded).
4. Timers use game time (`Combat.now_msec()`), so hit-stop and pause freeze them too.
5. Data in JSON, feel in the tuning file, nothing magic hidden in code without a comment.
6. Scenes stay minimal; nodes are built in code.

---

## 13. Known rough edges

- `player.gd`, `enemy.gd`, `character_model.gd` and `spells.gd` each do several jobs; they'll be split, one at a time, right before we work in them.
- Race actives and race stat bonuses were removed (2026-11-24). A race id still picks which body file loads (always the dwarf's slot, which is your `player_body.glb`); races live on as enemy data.
- Most effects are placeholder shapes; there is no audio.
- Only the fire avatar has its skin; ice, storm and stone wait.
