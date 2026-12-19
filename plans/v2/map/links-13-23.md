# Links and conflicts for branches 13 to 23

Written by the stage 2c link pass. Covers the ticket files 13-01 to 23-12. Each Needs line names the exact ticket that decides it, or `NO TICKET` when no ticket in that branch decides it.

## Links

| Ticket | Needs (ticket ids) | What |
|---|---|---|
| 13-02 Enemy roster for 2.0 | 16-03; 03-02 | which map or setting each arena enemy roster is used on; which modes use which roster |
| 13-05 Crowd touch limit: how many can reach you | NO TICKET (07); NO TICKET (08) | how close enemies read in a crowd (fog, see 13.md); how close a fight gets (core combat) |
| 13-07 Enemy reactions to hits | 21-05 | which reaction clips exist or are made for stagger, knockdown and get-up |
| 13-08 Cleave and enemies: can an enemy be cut | 08-10 | Cleave's rules as a whole |
| 14-03 Arena wave mix and count | 13-03 | the enemy roles that fill each slot |
| 14-06 Encounter families and their modes | 17-05, 17-06, 17-07; 03-02 | what camps, home base and tribes are for; the three modes and where encounters sit in each |
| 14-08 Bosses per arena setting and valley | 16-02, 16-03 | which map each arena setting is played on |
| 14-10 Colossus: role and model | 20-03; 21-06; 28-02 | the chosen look, for the boss model; the rig it uses (stone humanoid); whether a model for it is on the asset list (generated models stay until replaced, D24) |
| 14-12 Final battle of a valley run | 05-02; 15-08 | what ends a valley run; which allies join the final battle |
| 15-04 Army composition in a field battle | 13-03 | the enemy roles, so each army type has a role |
| 15-05 Ally formation layout | 16-02, 16-03 | which field battle map or maps 2.0 has |
| 15-07 What the player can order in a field battle | 27-03 | the input map for any order key |
| 15-08 Allies in valley fights and in Play | 14-12; NO TICKET (17) | the final battle; which valley events bring people to a fight |
| 15-09 Factions and tribes | 17-05, 17-06, 17-07; 02-03 | what camps, home base and tribes are for; the naming rule for factions (no invented names) |
| 15-10 Villagers' cheer | NO TICKET (21) | which clip set the villagers use (the cheer clip is missing today) |
| 16-02 Which maps 2.0 ships | 03-02 | which maps each mode uses (the three modes and the Test tool) |
| 16-03 What each 2.0 map is for, and its size and layout | 14-03, 14-08 | each map's wave mix and boss |
| 16-04 Which map is the first built fully from pieces | 18-12; 18-25 | the structure format and the first kit (pieces made by the user); the first playable moment (Colosseum pillar in the Test arena) |
| 16-05 Field battle map size for 2.0 | 31-03 | frame budget for 400 soldiers on one map |
| 16-06 The level planner: keep it, replace it, or retire it | 32-06, 18-22 | the map tool's save format and the one-editor-plugin question |
| 17-04 Which of the 11 valley regions stay in 2.0 | 19-02; NO TICKET (14) | the terrain and plant set each region uses; the monster and encounter mix per region |
| 17-05 What barbarian camps are for in 2.0 | 14-06; 05-02 | camp fights as encounters; whether a camp counts as a run end |
| 17-06 Is there a home base in 2.0, and what is it for | 04-03; 03-02 | where build-ups and upgrades are kept (meta progression); which modes have a base |
| 17-07 What tribes do in 2.0 | 15-08; 14-06 | how tribe members fight beside you (allies and factions); the events that bring a tribe in |
| 17-09 Height of the tower climb gap | 06-04; 06-08 | the jump height the arena uses (traversal); the climb rule for towers |
| 17-10 Are caves and castles dungeons in 2.0 | 05-07 | whether a dungeon cleared is shown in the recap (19b item 9) |
| 17-11 How long a valley run is, and what ends it | 03-03; 05-04, 05-05 | the modes and their front door; how every mode ends and the recap |
| 17-12 Are the giant lake and floating islands in 2.0 | 19-10 | water (a lake's water level and what a dug crater does next to it) |
| 17-13 Villages: keep the D112 layout or change it | 19-02 | the village ground and its plants |
| 18-05 Arena structures after a wave | 14-02 | the wave gap length (WAVE_GAP, 5 s today) |
| 18-07 Enemy paths around rubble | NO TICKET (13) | enemy pathing and how enemies choose a route |
| 18-09 Craters and broken buildings inside a run | 04-02 | the 2.0 save system |
| 18-10 Destroyed things across save and reload | 04-02 | the 2.0 save system |
| 18-15 Drawing and collision of pieces | 31-03 | the piece count and draw budget |
| 18-19 Debris settling, freezing and fading | NO TICKET (31) | the debris and rubble caps |
| 18-20 World verbs spells call | 10-02, 10-03, 10-04, 10-05, 10-06; 08-19 | the spell list the verbs serve (blast, fling, heave, hang, cleave, orbit, twist); the world clock and pace (debris runs on world time) |
| 18-22 Sketch tool and map tool: one editor plugin or two | 32-05, 32-06 | the tools branch (one editor, the harness and feel lab) |
| 18-23 Navigation rebuild after digging and rubble | NO TICKET (13) | enemy pathing (the navigation owner is not in any plan) |
| 18-24 Valley digging: collision now or cosmetic first | 19-05 | Valley ground determinism check (a task; no edit code before it passes) |
| 18-25 Milestones A to D and the first playable moment | 08-04; 10-02 | the charged Cleave heavy; the Lord of the Forge spells (the first spells that must break a structure) |
| 18-26 Phase two: go or stop for destruction | 08-04; 10-02 | the charged Cleave heavy (ticket 22 in the old map); the Lord of the Forge's spells on the new systems |
| 19-03 Sand effects plan: go ahead as written | 10-06; 23-07 | the Dune Keeper's five sand moves (the god's kit); the effect budgets for puffs and grains |
| 19-04 The arena pit as a height grid | 18-26; 31-05 | Phase two go or stop (this pit is Phase 2 work); the budget for batched height updates |
| 19-05 Valley ground determinism check | 31-05 | the valley height cost (performance, if it fails the check) |
| 19-06 How long dug ground lasts | 17-11 | whether craters are part of the valley run |
| 19-07 Ground types and how each digs | 22-08 | the look of dug earth and wet sand (the floor shader) |
| 19-09 Felled trees: the scripted fall | 21-06 | the tree's fall animation is a prop, not a rig |
| 19-10 Water and craters | 17-12 | whether valleys have a lake and islands |
| 19-11 Arena pit: smooth back between waves or stay dug | 14-02, 14-04 | the wave gap (5 s today) and how waves start |
| 19-12 Dug sand and quicksand: effects on enemies | NO TICKET (13) | enemy movement on soft ground |
| 19-13 Fire in the arena | 18-16, 18-26; 10-02; 23-05 | breaking rules per piece and material, and Phase two go or stop; which spells set things on fire; fire effects |
| 20-07 Polyfork picks: copy into the game, and with which credit | 32-02 | the status of the Sculta compiler (decides whether the Sculta round 3 weapons can be built) |
| 20-08 Which models the user makes by hand | 28-02 | the asset list the user's time is planned against |
| 20-09 Replacing the stand-in models: order and who | 28-05, 28-03 | who makes each replacement and when |
| 20-10 Eighteen data names with no model file | NO TICKET (17); 12-06, 12-07 | whether the god shrines stay in valley mode (shrine_* rows); whether the element avatars keep a body slot per god |
| 21-04 Player attack clips for each moveset | 09-03, 09-05 | the weapon classes and movesets (Fists, Heavy, Blade, Twin, Polearm) and what each one needs |
| 21-05 Enemy hit, stagger, knockdown and get-up clips | 13-03 | the enemy roles, which decide how many reactions each needs |
| 21-06 Creature clip names and rigs | 14-03, 14-08 | the list of creatures in each wave and boss |
| 21-08 Colossus model: which, and who makes it | 14-08, 14-10; 20-08 | the boss is settled (the Colossus is a boss or a unit); who makes models by hand |
| 21-10 Air jump pose | 06-04, 06-05 | whether double jump and air dash exist in 2.0 |
| 21-11 Valley animation picks: restore or drop | NO TICKET (17) | whether swimming and emotes stay in valley mode |
| 21-12 Clip names for each god's specials and casts | 10-09 | each god's kit (the specials and casts each god has) |
| 22-02 The retro screen filter: default on or off, and kept or not | 27-04 | the control keys (the O toggle is in the controls) |
| 22-03 The sky and fog: one set for all modes, or three | 20-03 | the look chosen in the look prototype |
| 22-05 Warm grade and arena lighting: before and after | 20-03; 23-02 | the look chosen in 20-03; the readability rule (the cut glow and the hit flash must read with 40 enemies and the grade on) |
| 22-06 Colosseum post stack: which passes stay | 31-03 | the frame budget for each mode |
| 22-07 Element skin shader: keep, cheapen or drop | 12-06, 12-07 | whether the four elemental avatars stay in 2.0 and which of them get a skin |
| 22-08 Which shaders stay under the chosen look | 20-03; NO TICKET (18) | the chosen look (20-03); whether destruction pieces use the ground shaders |
| 23-02 Effect look: follows the style guide | 20-03, 20-04 | the chosen look (20-03) and the style guide (20-04) |
| 23-03 Placeholder effects: which are replaced first | 10-02, 10-03, 10-04, 10-05, 10-06 | which spells each god has (the spells with the most effect work) |
| 23-04 Three screen effects: shockwave, cut line, flash | 22-05; 31-03 | the warm grade; the frame cost budget at 1080p |
| 23-05 What a great fire spell and a great hit look like | 10-02 | the fire spell (Lord of the Forge) and its kit |
| 23-07 Pools for effects, labels, sounds and enemy bodies | 18-21, 31-05 | the measured budget for effects during a fight (the destruction bench, old ticket 17) |
| 23-08 Damage numbers and blood: cap, pool, setting, or none | 26-04 | the player controls for effects (a setting for gore or effect density, if any) |
| 23-10 Feedback kit: hit-stop, squash, shake and jolt | 08-07 | the core combat feel (hit-stop and hit pauses belong to combat) |
| 23-12 Fire in the sand arena | 18-02, 18-16; 18-26 | what knocks a piece loose and what happens after; the Phase 2 go or stop (the need as written names branch 33; see Conflicts) |

## Missing

| Need | Branch that should own it | What is missing |
|---|---|---|
| 13-05 | 07 | how close enemies read in a crowd (fog, see 13.md) |
| 13-05 | 08 | how close a fight gets (core combat) |
| 15-08 | 17 | which valley events bring people to a fight |
| 15-10 | 21 | which clip set the villagers use (the cheer clip is missing today) |
| 17-04 | 14 | the monster and encounter mix per region |
| 18-07 | 13 | enemy pathing and how enemies choose a route |
| 18-19 | 31 | the debris and rubble caps |
| 18-23 | 13 | enemy pathing (the navigation owner is not in any plan) |
| 19-12 | 13 | enemy movement on soft ground |
| 20-10 | 17 | whether the god shrines stay in valley mode (shrine_* rows) |
| 21-11 | 17 | whether swimming and emotes stay in valley mode |
| 22-08 | 18 | whether destruction pieces use the ground shaders |

## Conflicts

1. **Building before every ticket is closed (stop rule).** Brief "Limits": every ticket on the map is closed before 2.0 building starts. 18-25 (Milestones A to D and the first playable moment) plans building from step 1 and names the Colosseum pillar as the first playable moment; 16-04 asks which map is built first from pieces; 23-01 D86 says the first Cleave is built before the three recorded runs. These sit against the stop rule.
2. **Script-made models.** Brief "Who does what": script-generated models are out of the finished game, and today's stay until each is replaced (approved 2026-12-19). 20-06 asks whether script-made models are in or out of the no-generated-assets rule, so it reopens a point the brief settles.
3. **Wrong branch in a need.** 23-12 needs "33: the Phase 2 go or stop (old ticket 36)". Branch 33 has 33-10 "Small Magic phase two, go or wait"; the destruction Phase 2 decision is 18-26 "Phase two: go or stop for destruction". The link was written to 18-26; the branch number in the original need points at a different decision.
4. **Shelved-god data.** 20-10 lists eighteen data names with no model file, including shrine_* rows. The brief scopes out the 10 shelved gods. Whether any of the eighteen names belongs to a shelved god is not checked in these tickets.
