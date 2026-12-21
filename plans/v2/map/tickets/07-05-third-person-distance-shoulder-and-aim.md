# Third person: distance, shoulder, side, field of view and aim pitch
Type: grilling
Branch: 7 Camera
Status: closed
Blocked by: 07-04 Record the camera in first and third person, then react; 07-06 Lock-on: wanted in 2.0 or not (council fix: 07-06 comes before 07-05)
Needs from other branches: none
Sources: E1-player.md 1.13; ledger D50, D51

## Question
Keep as built (first option): the spring arm, shoulder, side, aim field of view and pitch stay with today's numbers.

Which third-person parts stay, change or go? Parts: spring arm distance, aim shoulder offset (over the right shoulder for bow, crossbow and spell weapon), side offset, aim field of view, the pitch range (D50: nearly straight up and down), and the slide camera offset.
The user picks keep, rework or rebuild for each.

## Facts it rests on
- aim_shoulder_offset 0.8 (combat_tuning.gd:624), aim_fov 58 (T:190), camera_side_deg 15 (T:627), camera_kick 0.2 (T:656), slide_camera_offset -0.6 (T:111).
- Spring arm and mouse look in camera_rig.gd (118 lines); pitch limits not read (unchecked).
- Aim anywhere, no homing spells (D50).

## Resolution
Closed 2026-12-21 (D363), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The third-person camera keeps today's distance, shoulder, side, FOV and aim pitch.
