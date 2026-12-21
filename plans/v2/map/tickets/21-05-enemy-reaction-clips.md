# Enemy hit, stagger, knockdown and get-up clips
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: 21-03 UAL clips: in the game, or dropped
Needs from other branches: 13-03 Enemy roles in a fight (the enemy roles, which decide how many reactions each needs)
Sources: old ticket 14 (enemy reaction animations, open, blocked by 12); lane G sections 7, 9, 12 (question 1)

## Question
Keep as built: the reaction clips the enemies use today. . Which clips do enemies use when hit, staggered, knocked down, launched and getting up? How do they mix with the hit-lean spring and with ragdolls? Also: is `Spawn_Ground` kept as the get-up (it is used as a stand-in today), or is a real get-up clip chosen?

## Facts it rests on
- Enemy reaction clips today: `Hit_A`, `Hit_B`, `Death_A`, `Death_B` (lane G section 9).
- No stagger, knockdown or get-up clip in KayKit; `Spawn_Ground` stands in for get-up (`character_model.gd` line 1277).
- Hit-lean spring: hips 0.15, spine 0.35, chest 0.5 (`character_model.gd` line 220).
- Humanoid ragdoll: 12 capsules; `MAX_RAGDOLLS` = 10 (`character_model.gd` lines 30-38).
- Animals and monsters tumble as one body, not ragdoll bones (`beast_model.gd` line 132).

## Resolution
Closed 2026-12-21 (D296). "Take all seven". Enemies keep their hit, stagger, knockdown, launch and get-up clips as built.
