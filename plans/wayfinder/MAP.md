# Wayfinder map: Arena Game demo

Label: `wayfinder:map`. Tracker: local markdown. Each ticket is a file in `plans/wayfinder/tickets/`.
A ticket's header lists its type, status (open/closed), assignee (the claim) and blocked-by.
**Frontier** = open tickets with no assignee whose blockers are all closed.

## Destination

A free **itch.io demo**: one polished **Colosseum** arena, a start menu with only Tutorial and Play, a trimmed and polished roster, waves that ramp up, a score, a death screen and restart. The map is done when nothing is left to decide before building that.

## Notes

- Arena Game is its own game and a learning project. It is not a testbed for Pantheon Valley.
- Combat feel comes first.
- The user wants thorough, plain-language "what and why" explanations. Claude writes the code and placeholder models; the user will replace the art later.
- Cleanup: junk now. Split a big file (player.gd, enemy.gd, character_model.gd, spells.gd) only right before working in it.
- Override: the Task tickets "Clear the junk" and "Write the code map" may carry out their work, because the user asked for both.
- Every resolution follows the project's CLAUDE.md: run tests, tuning values go in combat_tuning.tres, commit each step.
- **Small Magic overhaul (2026-12-18):** a branch of this map, tickets 15-36, plus 40-42 (effect warm-up, physics interpolation, the feel lab), added 2026-12-18 from a frame-time probe. It brings in destructible structures, Cleave, the spell feel and the warm look studied from Small Magic. Entry point: [PLAN.md](../../plans/small-magic-overhaul/PLAN.md). It took over Redesign the gods' magic and Effects look and feel. **Gate:** grilling, research and prototype tickets may go ahead now; no build work starts until the playtest log shows three recorded runs to death (Council XI). Two phases: Phase 2 runs only if [Phase 2: go or stop](tickets/36-phase-two-go.md) says so.

## Decisions so far

- Charting grilling (2026-11-24): this is a standalone learning game aiming for an itch.io demo. It uses one Colosseum arena; town, forest and castle are kept but frozen; the menu shows Tutorial and Play, with Test for development only; the roster is trimmed and polished; tickets live in markdown.
- [How to ship to itch.io](tickets/07-itch-export.md): Windows download first (web would force the Compatibility renderer). Upload a zip; use butler later. Keep Test out with export filters and a `demo` feature tag.
- [Roster inventory](tickets/01-roster-inventory.md): 4 playable gods, 16 races, fists + 6 weapons, 9 Play enemies (the ogre boss has no model; most effects are placeholders).
- [Pick the demo roster](tickets/02-pick-roster.md): all 4 gods; the player is an elemental avatar of the chosen god; race actives are removed; Orc and Minotaur become enemies; melee weapons only; 8 current enemies stay, the ogre is cut.
- [Elemental avatar look and feel](tickets/08-elemental-avatars.md): one shared body with a skin shader per element, aura and head ball; Fire magma skin prototyped; a per-god body slot comes later.
- [Clear the junk](tickets/03-clear-junk.md): screenshots moved to gitignored shots/, the dragon preview and the unused building code deleted, valley comments and the finished rework plan removed; gladiator_arena.tscn is kept because it's in use.
- [Write the code map](tickets/04-code-map.md): docs/CODE_MAP.md, a plain-language guide to how the game works and why.
- [Orc and Minotaur as enemies](tickets/09-race-enemies.md): the orc axe warrior is a brute from wave 2 (1 in 6); the minotaur labrys warrior is a charger from wave 4, sharing the tough slots with the berserker.
- [What feels off in combat](tickets/05-combat-feel-gaps.md): combat goes stagnant. Build in order: (1) move freely: move while swinging, dodge-cancel, cheaper dodge; (2) hit harder: damage, knockback, hit feel, cleave; (3) lunge into hits; (4) elemental hits on every weapon.
- [Free animation packs for our rig](tickets/12-animation-sources.md): our KayKit copy is complete but thin (1 punch, 1 kick, 2 hit reactions, no stagger or knockdown); next is Quaternius UAL 2 (CC0, existing retarget), then Mixamo.
- [Godot and Jolt facts for mass destruction](tickets/16-jolt-destruction-facts.md): no published body-count or heightfield benchmarks, so the bench must measure; Jolt joints report no forces (supports the support graph); frozen pieces use FREEZE_MODE_STATIC; debris hits via contact_monitor + speed check; the height grid reassigns map_data once per dig; the screen pass is a CompositorEffect; particles as a MultiMesh pool.

## Not yet specified

- **Splitting the big files:** the order and how far to split. This depends on which areas combat-feel work touches first.
- **Hiding content in the demo build:** how to hide the Test arena, the frozen settings and the cut roster (export presets, a demo flag, or data). It depends on the roster pick and the export research.
- **The other three skins and the per-god body slot:** ice, storm and stone looks, after the user reacts to the fire skin.
- **Arena ambience:** the crowd, light and atmosphere. This follows the effects style.
- **Art handoff:** how the user's own models will replace the placeholders, once references arrive.
- **Tutorial content:** what the tutorial must teach once the roster and controls are settled.

## Out of scope

- Time rewind, Small Magic's duels and boss, physics joints between pieces, code-made sound, and breaking the outer stands: ruled out by the [overhaul brief](../../plans/small-magic-overhaul/01-brief.md).

- Race actives and playable races: removed from the game (code removed 2026-11-24), see [Pick the demo roster](tickets/02-pick-roster.md).
- Guns (Revolver, Rifle) in the demo.

- Moving systems back to Pantheon Valley, which is a separate project.
- Polishing the town, forest and castle settings before the demo.
- Progression or unlocks between runs, and a Steam release.
