# Which shaders stay under the chosen look
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: 22-05 Warm grade and arena lighting: before and after
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the chosen look (20-03)); 18-27 Destruction and modular building: ground shaders on destruction pieces (whether destruction pieces use the ground shaders)
Sources: lane H section 2 (ten shaders, two materials); lane H section 6

## Question
Ten shaders and two materials exist. For each, Keep as built: each shader as it is today; ; keep, change or drop under the chosen look:
- `arena_ground.gdshader` (arena ground with grass and stone pictures, uses `laid.gdshaderinc`)
- `ground.gdshader` (valley ground)
- `blood_overlay.gdshader` (blood patches, one extra draw per overlaid model)
- `cleave_half.gdshader` (Cleave's cut plane)
- `element_skin.gdshader` (see 22-07)
- `far_crowd.gdshader` (distant soldiers, one draw per kind)
- `ice_snake_skin.gdshader` (Ice Snake skin, used by `spells.gd`)
- `quicksand.gdshader`
- `retro_screen.gdshader` (see 22-02)
- `laid.gdshaderinc` (include, used by two shaders)
- Materials: `arena_ground.tres` and `ice_snake_skin.tres`.

## Facts it rests on
- Users of each shader: lane H section 2 table.
- Whether `blood_overlay` runs on every enemy is unchecked (lane H section 2).

## Resolution
Closed 2026-12-21 (D432), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Which shaders stay is decided after the look prototype; all stay until then.
