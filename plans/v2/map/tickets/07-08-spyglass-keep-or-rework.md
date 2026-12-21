# Spyglass (Z): keep, rework or drop
Type: grilling
Branch: 7 Camera
Status: closed
Blocked by: none
Needs from other branches: 04-03 Progression and meta: what counts across modes (whether the bestiary fills from arena kills and runs); 06-13 The mount: keep, rework or rebuild in the arena (mount orders through the spyglass)
Sources: E1-player.md 6.5 and audit item 16 (play kills do not fill the bestiary); ledger D2, D54, D97

## Question
Keep as built (first option): the spyglass stays with its zoom (12 degrees) and its 450 m identify range.

Does the spyglass stay? Parts: the narrow view (hold Z), its zoom (12 degrees), the identify range (450 m), the bestiary link, and the mount orders through it. Also: should arena kills and sightings fill the bestiary (audit item 16, left to the user)?

## Facts it rests on
- spyglass_fov 12 degrees, spyglass_range 450 m (combat_tuning.gd 909-913). Creatures go in the bestiary (meta.gd:50). Bestiary is valley only.
- Spyglass appears in 1 test file (thin).
- D97: bestiary of every creature discovered across runs (valley).

## Resolution
Closed 2026-12-21 (D327). "Take all six". The spyglass (hold Z) stays as built: 12-degree zoom, 450 m identify, bestiary link, mount orders; arena sightings stay out of the bestiary (D199).
