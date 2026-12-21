# Placeholder effects: which are replaced first
Type: grilling
Branch: 23 Visual effects
Status: closed
Blocked by: 23-02 Effect look follows the style guide
Needs from other branches: 10-02 Lord of the Forge's spells on the new systems + 10-03 Warden of Winter's spells on the new systems + 10-04 Storm Caller's spells on the new systems + 10-05 Lord of Beasts' spells on the new systems + 10-06 Dune Keeper's spells on the new systems (which spells each god has (the spells with the most effect work))
Sources: lane H section 5 (effects file table); lane H section 7 (gaps)

## Question
Keep as built: the placeholders in vfx.gd stay as they are today. . Which placeholder effects are replaced first? The current placeholders in `vfx.gd`: ring (TorusMesh, per call), burst (SphereMesh, per call), bolt (BoxMesh, per call), damage numbers (Label3D with tween), blood drops and stains (cached meshes), sparks, armour pieces, chunks, blood splat, blood pool, box, ghost after-image. And in `element_fx.gd` (621 lines) and `ultimate_fx.gd` (414 lines). The user chooses the order.

## Facts it rests on
- `vfx.gd` line numbers: ring 10, burst 24, bolt 43, damage 54, blood 78, stains 116, sparks 166, armour 196, chunks 242, blood splat 273, blood pool 291, box 310, ghost 342 (lane H section 5).
- No effect pool exists (lane H section 7).

## Resolution
Closed 2026-12-21 (D434), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Hit and Cleave placeholder effects are replaced first, then spells.
