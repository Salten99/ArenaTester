# Check the camera's starting view before deciding the default
Type: task
Branch: 7 Camera
Status: closed
Blocked by: none
Needs from other branches: none
Sources: E1-player.md 1.13 (default view UNCHECKED; ledger D51 says the arena opens in first person)

## Question
Task (AFK): read the rest of camera_rig.gd _ready (lines after 30-35) and the arena scene setup, and report what view the arena starts in (first or third person) and what the T key does at lines 60-61. Also list every place that sets first_person. The user then decides the default in 07-03.

## Facts it rests on
- first_person default is false at camera_rig.gd:30 (E1 1.13). The rest of _ready was not read.
- The T key toggles first person (camera_rig.gd:60-61).
- Ledger D51 says the arena opens in first person (UNCLEAR for 2.0).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
(Read-only check, 2026-12-19. Facts only.)
- **The arena opens in first person.** `CameraRig.first_person` defaults to false (`game/scripts/player/camera_rig.gd:30`), but `EndlessArena._begin()` sets `camera_rig.first_person = true` at `game/scripts/arena/endless_arena.gd:157`, with the comment "FightQuest's view (user, 2026-11-19); T switches back". `_begin` queues wave 0 just before it (line 156). So Play starts in first person. Test (`TestArena`) is built on `EndlessArena`, so it follows the same path (`scripts/arena/test_arena.gd:2` extends EndlessArena; no override of first_person found).
- A test pins it: `tests/tests_arena.gd:524` checks "the arena starts in first person". `tests/tests_combat.gd:1322-1325` checks the first-person setter (body layer left out, then set back to false).
- **T key:** `camera_view` is bound to KEY_T (`scripts/autoload/controls.gd:9`; reserved, cannot be rebound: `tests/tests_arena.gd:253`). In `CameraRig._unhandled_input`, `camera_view` pressed does `first_person = not first_person` (`camera_rig.gd:60-61`). It is a plain toggle, no other effect.
- What the setter does (`camera_rig.gd:30-37`): first person sets the spring arm length to 0, moves the camera 0.3 m ahead (`FIRST_PERSON_AHEAD`, line 45), and removes `BODY_LAYER` (layer 11) from the camera's cull mask so only held items show; third person restores `distance`, camera z 0 and the layer.
- **Everything that sets or reads `first_person`** (all of `game/scripts`, tests excluded):
  - Sets: `endless_arena.gd:157` (true at arena start); `camera_rig.gd:61` (T toggle); the setter itself `camera_rig.gd:30-37`.
  - Reads: `camera_rig.gd:76` (aim shoulder offset only in third person), `camera_rig.gd:88` (the side-yaw `camera_side_deg` only in third person), `mount.gd:415` (mount code skips when first person), `player.gd:604` and `player.gd:666-667` (`_first_person()` helper: true only if the rig is the current camera, `first_person` is true and its target is the player).
  - No scene (.tscn) or .tres sets it. `valley/valley.gd` and `valley/opening_clip.gd` reference camera_rig but not `first_person` (grep).
- Ledger D51 ("arena opens in first person") matches the code.
