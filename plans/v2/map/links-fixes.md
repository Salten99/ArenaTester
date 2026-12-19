# Links fixes: loops and NO TICKET needs

Result: `check_links.py` prints `problems 0` and `cycles 0`.

## Job 1: weak edges moved to Informs (36 edges, 22 tickets)

Each row: the ticket that needed the other (from) and the ticket it now only informs (to). The `from` ticket can be asked before the `to` ticket is answered; the strong direction stays in Blocked by / Needs.

| From | To (now Informs) | Why |
|---|---|---|
| 04-02 Progression and meta: save system and Quit | 18-10 Destroyed things across save and reload | the save system can be decided before what survives a save |
| 17-10 Are caves and castles dungeons in 2.0 | 05-07 Score, failure and endings: what the run recap shows | whether dungeons exist does not need the recap display decided first |
| 23-10 Feedback kit: hit-stop, squash, shake and jolt | 08-07 Hit-stop: keep, change or drop | the feedback kit can be decided before the hit-stop keep/change/drop |
| 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or  | 08-04 Heavy attack and heavy charge | the per-class weapon moves can be decided before the heavy rule |
| 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or  | 08-10 Cleave: keep the freeze and clip-plane split, rebuild the ri | the per-class weapon moves can be decided before the cleave rule |
| 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or  | 21-04 Player attack clips for each moveset | the per-class weapon moves can be decided before the attack clips |
| 08-19 One pace for the world: time control | 24-10 Does a sound change with size, charge and phase? | the world pace can be decided before which sounds follow it |
| 18-20 World verbs spells call | 10-02 Lord of the Forge's spells on the new systems | the world verbs can be decided before the spell list that uses them |
| 18-20 World verbs spells call | 10-03 Warden of Winter's spells on the new systems | the world verbs can be decided before the spell list that uses them |
| 18-20 World verbs spells call | 10-04 Storm Caller's spells on the new systems | the world verbs can be decided before the spell list that uses them |
| 18-20 World verbs spells call | 10-05 Lord of Beasts' spells on the new systems | the world verbs can be decided before the spell list that uses them |
| 18-20 World verbs spells call | 10-06 Dune Keeper's spells on the new systems | the world verbs can be decided before the spell list that uses them |
| 11-04 Stacking, removal and chaining rules | 10-02 Lord of the Forge's spells on the new systems | the stacking rules can be decided before each god spell rule |
| 11-04 Stacking, removal and chaining rules | 10-03 Warden of Winter's spells on the new systems | the stacking rules can be decided before each god spell rule |
| 33-10 Production and workflow: Small Magic phase two, go or wait | 10-02 Lord of the Forge's spells on the new systems | the phase two go or stop can be decided before the per-god spell rework tickets |
| 33-10 Production and workflow: Small Magic phase two, go or wait | 10-03 Warden of Winter's spells on the new systems | the phase two go or stop can be decided before the per-god spell rework tickets |
| 33-10 Production and workflow: Small Magic phase two, go or wait | 10-04 Storm Caller's spells on the new systems | the phase two go or stop can be decided before the per-god spell rework tickets |
| 33-10 Production and workflow: Small Magic phase two, go or wait | 10-05 Lord of Beasts' spells on the new systems | the phase two go or stop can be decided before the per-god spell rework tickets |
| 33-10 Production and workflow: Small Magic phase two, go or wait | 10-06 Dune Keeper's spells on the new systems | the phase two go or stop can be decided before the per-god spell rework tickets |
| 10-09 Abilities per god and how often you cast | 27-03 Gamepad action map | the abilities per god can be decided before the gamepad layout of the ability slots |
| 16-03 What each 2.0 map is for, and its size and layout | 14-03 Arena wave mix and count | what each map is for can be decided before its wave mix |
| 16-03 What each 2.0 map is for, and its size and layout | 14-08 Bosses per arena setting and valley | what each map is for can be decided before its bosses |
| 14-06 Encounter families and their modes | 17-05 What barbarian camps are for in 2.0 | the encounter families can be decided before what camps are for |
| 14-06 Encounter families and their modes | 17-07 What tribes do in 2.0 | the encounter families can be decided before what tribes do |
| 15-08 Allies in valley fights and in Play | 14-12 Final battle of a valley run | allies across valley fights can be decided before the final battle |
| 17-12 Are the giant lake and floating islands in 2.0 | 19-10 Water and craters | whether a lake exists can be decided before its water level |
| 06-08 Climbing mossy walls and tower climbs | 17-09 Height of the tower climb gap | the climbing rules can be decided before the tower climb gap height |
| 09-11 Class signature moves: one per class | 08-08 Lunge: keep, rework or drop | the class signature moves can be decided before the lunge rule |
| 11-05 Element damage numbers: weapon share and weakness | 08-16 Damage, crit and the element share on hits | which elements exist can be decided before how a weapon hit reads |
| 32-02 Tools: the Sculta compiler | 28-10 Asset production plan: the blocked Round 3 weapon rebuild | the Sculta compiler decision can be made before the Round 3 rebuild |
| 28-02 Asset production plan: master asset list | 25-05 Where the music comes from | the master asset list can be decided before where the music comes from |
| 32-05 Tools: which tools 2.0 keeps | 30-05 Testing and quality: the hand-run scenes | which tools stay can be decided before which hand-run scenes stay |
| 26-04 What the settings screen holds | 23-08 Damage numbers and blood: cap, pool, setting, or none | the settings screen can be decided before the damage number and blood rules |
| 26-04 What the settings screen holds | 24-02 Sound buses and ducking | the settings screen can be decided before the sound bus layout |
| 28-12 Asset production plan: the route from Blender to Godot | 32-08 Tools: the Blender helper scripts for the user's own models | the route from Blender to Godot can be decided before which Blender scripts stay |
| 34-06 Playtesting and logging: who plays, how many runs, and when | 30-07 Testing and quality: the hands-on feel check | the playtest plan can be decided before one hands-on feel check |

## Job 2: NO TICKET needs (20 items in 19 tickets)

| Needed by | Need | What was done |
|---|---|---|
| 04-04 | whether shrines exist in 2.0, valley-only or any mode (17) | new 17-14 |
| 08-11 | grab and carry animations (21) | new 21-13 |
| 08-13 | chain animations, none in the clip list (21) | new 21-13 |
| 12-07 | whether each god has its own body model, the body_<god>.glb slot (21) | new 21-14 |
| 13-05 | how close enemies read in a crowd (07) | new 07-09 |
| 13-05 | how close a fight gets (08) | new 08-20 |
| 15-08 | which valley events bring people to a fight (17) | new 17-15 |
| 15-10 | which clip set the villagers use, cheer clip missing (21) | folded into 21-11 (Question line) |
| 17-04 | monster and encounter mix per region (14) | new 14-13 |
| 18-07 | enemy pathing and how enemies choose a route (13) | new 13-09 |
| 18-19 | the debris and rubble caps (31) | new 31-11 |
| 18-23 | enemy pathing, navigation owner not in any plan (13) | new 13-09 |
| 19-12 | enemy movement on soft ground (13) | new 13-09 |
| 20-10 | whether god shrines stay in valley mode (17) | new 17-14 |
| 21-11 | whether swimming and emotes stay in valley mode (17) | new 17-16 |
| 22-08 | whether destruction pieces use the ground shaders (18) | new 18-27 |
| 24-04 | which menu and HUD actions get a sound (26) | new 26-09 |
| 24-11 | wind sources in the world (19) | new 19-14 |
| 26-03 | fonts for the one UI look (20) | folded into 20-04 (Question line) |
| 26-07 | HUD update cost, unchecked (31) | folded into 31-10 (Question line) |

## New tickets (13)

- 07-09 Camera: crowd readability, how close enemies read in a crowd (grilling; Blocked by 07-01)
- 08-20 Core combat: melee spacing, how close a fight gets (grilling; Blocked by 08-01)
- 13-09 Enemies and AI: enemy pathing and movement (grilling; Blocked by 13-01)
- 14-13 Waves, encounters and bosses: monster and encounter mix per valley region (grilling; Blocked by 14-01)
- 17-14 Valley mode content: shrines in 2.0, valley only or any mode (grilling; Blocked by 17-01)
- 17-15 Valley mode content: valley events that bring people to a fight (grilling; Blocked by 17-01)
- 17-16 Valley mode content: swimming and emotes in valley mode, stay or go (grilling; Blocked by 17-01)
- 18-27 Destruction and modular building: ground shaders on destruction pieces (grilling; Blocked by 18-01)
- 19-14 Nature and environment: wind sources in the world (grilling; Blocked by 19-01)
- 21-13 Characters, creatures and animation: grab, carry and chain animations (grilling; Blocked by 21-01)
- 21-14 Characters, creatures and animation: god body models (grilling; Blocked by 21-01)
- 26-09 UI, HUD and menus: menu and HUD actions that get a sound (grilling; Blocked by 26-01)
- 31-11 Performance budgets: debris and rubble caps (grilling; Blocked by 31-01)
