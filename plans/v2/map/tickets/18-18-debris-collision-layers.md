# Debris collision layers
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Falling debris: what it does to enemies
Needs from other branches: 29: Code architecture and health: when to split the big files (29-02)
Sources: 03-council findings (debris layer matrix); plans/wayfinder/tickets/19-breaking-rules.md (council requirement); modular-destruction PLAN.md section 2

## Question
Keep as built: the layers as they are today (chunks on layer 0, breakable pieces on the ragdoll layer). . Adopt the council's collision-layer matrix or change it? The council's proposal: a DEBRIS layer whose mask is ground, enemies and structures, with the player and ragdolls excluded. Today chunks use layer 0 and breakable pieces use the ragdoll layer; neither can hit an enemy.

## Facts it rests on
- Today's layers are in PLAN section 2 ("Debris sits on the ragdoll layer and only collides with the ground").
- The council's requirement (plans/wayfinder/tickets/19-breaking-rules.md, "From the council").

## Resolution
Closed 2026-12-21 (D324). "Take all five". The council's collision-layer matrix is adopted: a DEBRIS layer whose mask is ground, enemies and the player.
