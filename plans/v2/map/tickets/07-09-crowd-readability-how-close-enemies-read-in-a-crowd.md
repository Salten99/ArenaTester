# Camera: crowd readability, how close enemies read in a crowd
Type: grilling
Branch: 07 Camera
Status: closed
Blocked by: Camera: earlier decisions
Needs from other branches: none
Sources: 13-05 Crowd touch limit: how many can reach you

## Question
How close do enemies read in a crowd from the camera, and at what distance does a crowd stop reading clearly? The user picks the distance.

## Facts it rests on
- Raised as an unlinked need in 13-05 ("how close enemies read in a crowd (fog, see 13.md)"); see plans/v2/map/fog/13.md

## Resolution
Closed 2026-12-20 (D184). "Keep as built". Crowd readability kept as built: Play opens in first person (T for third, camera 6.5 m behind); in the Colosseum enemies come in about 13-16 m out under very light fog, so the whole crowd reads clearly; in big battles units past 45 m (crowd_far_range) think and animate at half rate. Revisited with the camera recording (07-04).
