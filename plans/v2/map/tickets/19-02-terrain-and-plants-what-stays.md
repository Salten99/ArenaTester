# Terrain and plants: what stays
Type: grilling
Branch: 19 Nature and environment
Status: closed
Blocked by: Nature and environment: earlier decisions
Needs from other branches: none
Sources: modular-destruction PLAN.md section 7 (trees), section 6 (terrain), section 4.7 (scatter, water); 00-state/E2-world.md lines 138-140 (props, Cleave, trees and rocks), 292 (destruction facts)

## Question
Which of today's terrain and plants stay in 2.0, and which change? Keep as built: each item below as it is in the game today. . Go through each item: keep, change or drop.
- Valley ground: tiles of concave collision (valley_world.gd).
- Valley plants: MultiMesh copies by chunk (trees and bushes).
- Trees and rocks cut by Cleave (scripts/combat/cleave.gd).
- Grass fields (valley grass_field.gd) and throwable field.
- Field battle height grid (HeightMapShape3D, 1 m cells).
- Water: river and fords on the field battle map; the lake in the valley.
- Scatter painted with the map tool (planned, not built).

## Facts it rests on
- Trees in the valley are MultiMesh copies by chunk (PLAN section 7).
- Cleave splits trees, props and rocks in two (max 6 live halves; E2-world.md line 140).
- The field battle ground is a 1 m height grid with HeightMapShape3D (PLAN section 2).
- Valley ground is already tiled with concave collision (PLAN section 2).

## Resolution
Closed 2026-12-21 (D263). "Take all four". Terrain and plants kept as built: tiled valley ground, chunked trees and bushes, Cleave-cut trees and rocks, grass fields, the Field Battle height grid, river, fords and the valley lake; map-tool scatter is built with the map tool.
