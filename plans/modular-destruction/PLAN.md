# PLAN: modular, destructible assets and terrain

Made 2026-12-19. This widens the destruction part of the [Small Magic overhaul](../small-magic-overhaul/PLAN.md) from "one Colosseum section" to **every building, prop and patch of ground** in the arena, the field battles and the valley. The ideas come from studying Small Magic ([research](../small-magic-overhaul/research/destruction.md)); the code is written fresh in GDScript, nothing is copied.

It doesn't replace tickets 17–21 and 28 in `plans/wayfinder/tickets`. It gives them one shared shape, so each ticket builds a piece of the same system.

**Council (2026-12-19):** the record is [01-council.md](01-council.md). It found the valley ground is not a pure formula and is already tiled; it also found navigation and save state missing, and proposed splitting the map tool out (the user kept it in). The fixes are in sections 2, 6.2, 8, 9 and 10, and the [For the 2.0 plan](#for-the-20-plan) section is new.

## End goal (user, 2026-12-19)

**Whole maps built from modular pieces**, so the environment and the terrain break and dig like Small Magic's. That means:
- **no generated assets (user, 2026-12-19):** you make the individual modular pieces (blocks, beams, planks, tiles, trims) by hand. The tools only *place* them: the builder layers your pieces into structures, and the map tool places structures on maps. No generated buildings, props or whole models are shipped in the end. The rule covers every generated model (people, weapons, creatures and trees too), but today's generated models **stay for now**, until replaced. Models from Polyfork or free online sources are fine (licence checked); only script-generated models are out;
- every building, wall, bridge, tower and set piece on a map is a structure of 0.5 m blocks, beams and tiles;
- every patch of ground can be dug, cratered and trenched;
- trees fell, props smash, rubble stays where it lands;
- the map is made with tools: the sketch tool for structures, the map tool (section 4.7) for terrain and placing everything.

Single buildings and the Colosseum (steps 1–8) are the way there, not the goal. Every step below is judged by whether it moves a whole map closer.

**Gate:** Council XI still applies. Grilling, research and prototypes in the Test arena can start now. Converting the real levels waits for the three recorded runs to death.

---

## 1. What makes Small Magic's destruction feel good

In plain terms:

1. **Everything is built from blocks.** A cottage is a few hundred boxes: stone courses, timber beams, roof tiles. Nothing is one big mesh that breaks in a canned way.
2. **Blocks know what holds them up.** Neighbouring blocks are joined, and the ground holds the bottom row. Knock out the bottom of a wall and what's above falls. Hit the top and only the top comes off.
3. **Materials behave differently.** Stone is heavy and snaps; timber bends a bit and holds; tiles slide off. Each material has its own weight, strength, sound and dust colour.
4. **Sleeping until touched.** A building costs nothing until a spell reaches it. Only the part that's hit "wakes up" and runs physics.
5. **One hit doesn't level everything.** After a break, the blocks around it are held firm for a few seconds, then go back to normal strength. Collapses happen in steps you can see.
6. **Spells speak one language.** Every spell calls the same few world actions (blast, fling, heave, cleave, twist, orbit, hang). That is why every new spell breaks things for free.
7. **The ground digs too.** The floor is a height grid. Explosions leave craters with a raised lip, sword cuts leave trenches, and clods of earth fly.

The one thing we copy differently: Small Magic uses a GPU physics engine with breakable joints. We use Jolt, and Jolt can't tell us how hard a joint is pulled. So we use a **support graph** instead (already chosen in the overhaul): our own code tracks what rests on what, and decides what falls. That's cheaper and easier to control than joints.

---

## 2. What we have today

| Thing | How it breaks now | File |
|---|---|---|
| Barrels, crates, hay, carts, stands, amphorae | Swapped for a pre-broken model (`<name>_broken.glb`); the pieces fly off, lie 5 s, shrink away | `scripts/combat/breakable.gd` |
| Valley buildings (all races' houses, towers, gates…) | At the first hit, the mesh is sliced into 2.4 m cubes by triangle. Big buildings lose the cubes you hit; small ones come down after a few hits. At most 10 fly, the rest shrink | `breakable.gd` (`attach_building`) |
| Trees, rocks, props under Cleave | Split in two along the cut with a clip shader, at most 6 live halves | `scripts/combat/cleave.gd` |
| Colosseum walls and seats | Don't break. Each ring is one body and one mesh, built in code | `endless_arena.gd` `_ring_wall` |
| Field battle fort, towers, village houses | Don't break. Plain boxes built in code | `field_battle.gd` `_build_fort`, `_build_village` |
| Field battle ground | Doesn't change. A height grid (`HeightMapShape3D`, 1 m cells) | `field_battle.gd` `_build_ground` |
| Valley ground | Doesn't change. Already split into tiles, each with concave (exact) collision (`valley_world.gd`, tiles of cells). Its height comes from `ValleyTerrain.height()`, which reads per-run flats and lakes, so it is not a pure formula (council, 2026-12-19). The 250 m chunk is the plant chunk (`PLANT_CHUNK`), not the ground's | `scripts/valley/valley_world.gd`, `valley_terrain.gd` |

What's good to keep:
- The **way** small solid props break (a swap for a pre-broken model) already works; Small Magic doesn't do it better. The props themselves and their broken versions are generated today (`models/gen/world`, made by Pantheon Valley's `make_props.py`), so under the no-generated-assets rule they get replaced by your own models.
- The building slicer means every valley building breaks today. Those buildings are generated, so the slicer is only a stand-in: it goes away with the last generated building.

What's missing:
- **Nothing knows what holds what up.** A building loses the bits you hit, but the roof never falls when you knock out a wall.
- **Pieces can't hurt enemies.** Debris sits on the ragdoll layer and only collides with the ground (council finding).
- **No budget.** Each system has its own cap (10 flying, 6 halves, 5 s). Nothing counts the total.
- **The ground never changes.**

---

## 3. The shape of the system

Four parts, each usable on its own:

```
 Blender kit ──► import step ──► Structure (pieces + support graph) ──┐
                                                                     ├──► World verbs ◄── spells, swings, Cleave, thrown things
 Height grid (diggable ground) ──────────────────────────────────────┘          │
                                                                                 ▼
                                                                   Debris budget (one place counts everything)
```

### 3.1 Two kinds of breakable things

| Kind | For | How it breaks |
|---|---|---|
| **Built** | Anything made of courses, beams or tiles: walls, houses, towers, gates, pillars, the Colosseum podium, the fort, barricades, watchtowers | A Structure: blocks + support graph (section 5) |
| **Solid** | Things with no inner structure: barrels, crates, amphorae, statues, rocks, carts | A pre-broken model swap, as today (`Breakable.smash`), moved onto the debris budget and the debris layer. Both the whole and the broken model are yours (no generated props) |

Rule of thumb: if you'd build it in real life from many parts, it's **Built**. If you'd carve or cast it, it's **Solid**.

### 3.2 Why not voxels (tiny cubes for everything)

- The proper Godot voxel tool (Zylann's [godot_voxel](https://github.com/Zylann/godot_voxel)) needs a custom-built Godot. Its plug-in version still "has too many problems" by its own docs ([getting the module](https://voxel-tools.readthedocs.io/en/latest/getting_the_module/)). We'd lose the stock 4.7 editor and every engine update would mean a rebuild.
- Voxels look blocky up close. Our camera is close third-person.
- Small Magic doesn't use voxels either: blocks for buildings, a height grid for the ground.

So: **blocks + height grid**. Tunnels and overhangs in the ground are out of scope.

---

## 4. The asset side: how you make modular models

This is the part that changes how you work in Blender, so it's the first thing to settle (ticket 18).

### 4.1 A kit, not a model

Instead of one house mesh, you make a **kit** of reusable pieces per style, then assemble buildings from them:

- **The physics piece is a 0.5 m block (user, 2026-12-19).** Real bricks would be about 6,000 per small house, far too many bodies. So a brick block is 0.5 m and its model shows 4 to 8 bricks (bevelled, painted); when it breaks, brick-sized chips fly as particles, which cost almost nothing. Half blocks (0.25 m) fill gaps and offsets. Beams and planks are longer (1 to 2 m) but just as thin; roof tiles are about 0.5 m.
- **Per material, a few block sizes on a shared grid.** For example stone: `block_1x0.5x0.5`, `block_0.5x0.5x0.5`, `quoin` (corner stone), `band` (a course-line stone). Timber: `beam_2m`, `post`, `plank`. Roof: `tile`, `ridge`.
- **One grid unit for all kits** (0.25 m, half a block), so pieces line up and the support finder can see which faces touch.
- **Pieces may be bevelled and painted**, but each piece's collision is one box. That's what keeps hundreds of pieces cheap.
- Wall patterns that look built, not stacked: every other course shifted half a block, quoins at corners, a band every few courses. Small Magic does exactly this; it's the biggest single reason its walls look real.

### 4.2 Assembling a building

Three ways, all making the same file:

1. **In Blender (for set pieces you care about).** You place kit pieces as **linked duplicates** (Alt+D) and export one `.glb`. Each object's name says its material, like `stone.block.012` or `timber.beam.003`. Optional custom properties: `anchor=1` (bolted to the ground, never falls) and `living=1` (never breaks, for example a gate's iron frame).
2. **Sketched in the editor (most buildings).** The sketch tool (section 4.6) lays out a building from a drawn outline using the builder below.
3. **In code (for repeated things).** A builder that lays courses, like Small Magic's wall builder: `wall(material, from, to, height, openings)`, `roof(...)`, `floor(...)`. It fits the Colosseum rings, the field battle walls and the valley's villages, where nothing is hand-placed today. Code decides only where pieces go; every piece is one of your kit models.

All three produce the same thing: a **structure file** (`game/data/structures/<name>.json` or a `.tres`; ticket 18 picks one) listing each piece: kit mesh, transform, material, flags.

### 4.3 The import step

A small tool reads a kit-assembled `.glb` and writes the structure file. It's run once per building. It:
- reads each object's name → material and kit mesh;
- snaps positions to the grid and warns about pieces that float or overlap;
- finds touching faces → the support graph (section 5.2), saved in the file so the game doesn't compute it at load;
- finds pieces touching the ground → anchors.

A test checks every structure file: no floating pieces at the start, every piece reaches the ground, the piece count is within the budget.

### 4.4 Materials table

One data file, `game/data/materials.json` (tunable without code):

| Field | Meaning | Example: stone / timber / tile |
|---|---|---|
| `density` | weight per m³, sets how hard it hits | 2.4 / 0.65 / 1.9 |
| `toughness` | how much force breaks a piece loose | high / medium / low |
| `holds` | how much weight a piece can carry before it gives | high / medium / none |
| `sound` | which rubble sound set | stone / wood / tile |
| `dust` | dust puff colour | grey / brown / red |
| `chips` | chips a breaking piece throws (particles, not bodies) | 3 / 2 / 1 |

Small Magic's numbers are in the research file as a starting point; ours get tuned in play.

### 4.5 Drawing many pieces cheaply

- **Standing pieces:** one `MultiMesh` per kit mesh per structure. A `MultiMesh` draws hundreds of copies of one mesh in a single call. A 400-piece house is maybe 10 draws, not 400.
- **Standing collision:** one `StaticBody3D` per structure with one box per piece. A box shape is the cheapest Jolt has.
- **Loose pieces:** a real `RigidBody3D` (a physics object that falls and tumbles) only while moving. The piece's copy in the MultiMesh is hidden, and a body is taken from a **pool** (made in advance, so no frame stalls making nodes; the bench ticket showed node creation is today's main hitch).
- **Settled rubble:** frozen back into a static "rubble" MultiMesh and a static box. It still stops you and enemies but costs no physics.

### 4.6 The sketch tool

A Godot editor plugin (scripts that run inside the editor), so you draw buildings where you already work, and the builder fills them with kit pieces.

**What you do:**
1. Add a **Structure Sketch** node to a scene and click out the **floor outline** on the 0.25 m grid. Corners can be any angle; curved walls are a row of short straight ones.
2. Set the **wall height** (in courses) and the **floors** (each floor adds joists and a plank floor at that height).
3. Click a wall to add a **door, window or arch**: drag its width and height.
4. Pick a **roof**: flat, gable (two slopes) or hip (four slopes), its pitch and overhang. Or none, for a ruin or a wall.
5. Pick a **material per part**: walls (stone, brick, plaster on timber frame), corners, frame, floor, roof.
6. Optional extras on the outline: **pillars** at points, **buttresses**, a **parapet** on top, **stairs** between two points.

**What the tool does:**
- **Live preview:** the building rebuilds from kit pieces each time you change something, with the piece count shown (red when over the budget for one structure).
- **Builder rules**, the way a builder would lay it:
  - courses offset by half a block every other row, corner stones (quoins) interlocking at corners, a band course every few rows;
  - a lintel beam or an arch over every opening, so the wall above has something to rest on;
  - timber frames: posts at corners and beside openings, a sill and a top plate, braces;
  - floors: joists resting on the walls, planks on the joists;
  - roofs: rafters from wall plate to ridge, battens across, tiles in overlapping rows, a ridge row on top.
- **Checks:** warns about anything that wouldn't stand (an opening wider than its lintel, a floor with nothing under it).
- **Smash button:** plays the Test arena with this building and a blast where you click.
- **Saves** the structure file (pieces, materials, support graph, anchors). The game never runs the builder; it only loads files, so load time stays short.

**Reuse:**
- The same builder is called from code for buildings laid out by code (the Colosseum rings, field battle walls, valley villages), so there's one set of rules. They're still made of your pieces.
- A saved sketch can be reopened and changed; the structure file is rebuilt from it. The sketch itself (outline, openings, choices) is stored next to it as a small file.
- A sketch can be turned 90°, mirrored, and given a different material set, so one house sketch serves several races.

**Effort, roughly:** wall and opening rules first (the core, needed anyway), floors, then roofs (the fiddliest: angles and overlapping tiles), then the drawing handles and preview.

### 4.7 From buildings to maps: the map tool

The sketch tool grows into a map tool, also inside the Godot editor:
- **Terrain:** sculpt the height grid with brushes (raise, lower, flatten, smooth, noise) and paint ground types (grass, sand, earth, stone, road). Ground type sets how it digs and what flies up.
- **Structures:** drop saved sketches onto the map, or sketch them in place. Each sits on the ground and gets anchors where it touches.
- **Linked structures:** walls between towers, bridges between banks, a town wall around a village: sketched as one line, built as connected structures that hold each other up.
- **Scatter:** trees, rocks, bushes and props painted with a brush, as today's MultiMesh plants are.
- **Water:** a water level per area (river, lake, sea).
- **Saves** one map file: the height grid, ground types, the structures, the scatter. The game loads it like the field battle builds its maps today.

The existing maps (Colosseum, the field battle's river and beach) are the first to be re-made in it; code-built maps like the valley use the same pieces through code.

---

## 5. The runtime side: how a structure breaks

### 5.1 Piece states

```
 standing ──hit or lost support──► loose (RigidBody3D from the pool)
                                      │
                       slows down     ▼
                                   settled rubble (static, can be climbed and shot through gaps)
                                      │
                 budget full / wave ends
                                      ▼
                       faded (small bits) or rebuilt (in the wave gap, if section 9 #4 says so)
```

### 5.2 The support graph

- Each piece lists the pieces it **rests on** (touching faces below or at its sides) and which pieces rest on it. Found by the import step, stored in the structure file.
- Anchored pieces (touching the ground or marked `anchor`) hold everything above them.
- When a piece is removed, we walk outward from its neighbours: **can each one still reach an anchor through standing pieces?** Any group that can't, falls.
- This runs **only when something is removed**, never every frame (council rule). It's a simple search over a few hundred pieces: well under a millisecond.
- Released pieces go into a **queue**, 10–20 woken per physics tick, so a whole wall coming down spreads over a few frames instead of one big stall.
- **Hold-then-rearm** (from Small Magic): after a break, pieces within two steps of it are held firm for a short time, then their strength returns. The time is a feel number and goes in `game/tuning/combat_tuning.tres` (council, 2026-12-19; starting value in section 9 #16). A heavy blow takes a chunk; it doesn't drop the whole house in one frame. Whether a full collapse should ever happen from one hit is a gameplay decision (section 9).
- **Weight overload (optional, later):** a piece carrying more than its material's `holds` breaks too. That makes a damaged pillar give after a delay. Start without it; add it if collapses feel too stable.

### 5.3 What knocks a piece loose

Every hit gets turned into **force at a point with a radius**:
- swings: weapon force at the impact point, small radius;
- spells: their own force and radius through the world verbs;
- thrown things and debris: mass × speed when they land;
- enemies thrown into walls (`Enemy.throw`, the chain): their speed on impact. Throwing a troll through a wall is exactly the kind of moment this is for.

A piece breaks loose when the force at its distance passes its material's toughness. Small Magic has no hit points per piece, only force; we do the same.

### 5.4 Debris that hurts

- A new **DEBRIS physics layer**. It collides with the ground, structures and enemies, but **not ragdolls**, and **not you** as the suggested start (section 9 #3).
- Heavy loose pieces report contacts (only 4–8 each, as the Jolt facts ticket advises). A hit counts when mass × speed passes a threshold; damage and knockdown scale with it.
- What debris does to enemies (damage, stagger, crush) is a gameplay choice (section 9).

### 5.5 One budget

A single `Debris` place counts everything and enforces caps:
- live loose pieces, settled rubble, Cleave halves, solid-prop shards, chips, ragdolls;
- when a cap is full, the oldest small rubble fades first, then pieces crumble in place instead of flying (today's "at most 10 fly" rule, moved here).

The numbers come from the bench (ticket 17): the worst case, everything at once, at 60 fps on your PC. `Breakable`, `Cleave` and `Vfx.chunk` all switch to asking this budget.

### 5.6 Sound

One rubble emitter per structure, louder with the energy of what's falling, never one sound per piece (council rule). Material sets the sound family.

---

## 6. Terrain: ground that digs

Ticket 28 covers the Colosseum sand; here it's widened to every floor.

### 6.1 How

- The ground is a **height grid** we can change: a grid of numbers, one height per cell. The field battle already uses one for collision (`HeightMapShape3D`, 1 m cells); the arena sand and valley would get one too.
- A **dig** lowers cells in a bowl with a raised lip and some noise (craters). A **gash** does the same along a line (trenches, Cleave scars). A **heave** throws up clods (pooled bodies) and turf chips (particles).
- The look comes from a **floor shader** that reads a height image and a "bared" image. Dug cells show earth or wet sand instead of grass, with no new mesh per dig.
- **Collision** is updated **at most once per frame**, batched, and only for the patch that changed. Jolt rebuilds the whole height shape on each update, so each diggable area is cut into tiles (say 32 × 32 m) and only touched tiles are rebuilt.

### 6.2 Where

| Place | Ground | Plan |
|---|---|---|
| Colosseum pit | Flat sand | One 0.5 m grid over the pit (about 121 × 121 cells). The first target. |
| Field battles | Already a 1 m height grid | Cut into tiles, add a 0.5 m grid near the fight, and the shader |
| Map-tool maps | The map's own height grid | Diggable everywhere: 0.5 m cells, 32 m tiles. A 256 m map (Small Magic's size) is 512 × 512 cells, about 1 MB: fine to keep whole. |
| Valley | About 2 × 4 km. Its height comes from `ValleyTerrain.height()`, which also reads per-run flats and lakes (not a pure formula) | Diggable everywhere too, but stored as **edits only**. This works only if the generated flats and lakes are **deterministic from the run's seed and saved with it**; a test regenerates one area twice and compares heights before any edit code. A dig saves just the cells it changed, per 32 m tile. Ground tiles already exist (`valley_world.gd`), so the job is to rebuild touched tiles from formula + edits. A whole 0.5 m grid of the valley would be about 165 MB, so storing only edits is what makes it possible. Whether a valley dig changes real collision or only looks right is open (section 9 #13). |

### 6.3 What the ground affects

- Enemies and you walk on the new shape; crater edges slow you a little (a gameplay choice).
- **Structures standing on dug ground get their support checked again**: dig under a wall and it falls.
- Water: on the river map, a crater next to the river could fill. Later, and only if wanted.
- Smoothing back between waves in the arena. On maps and in the valley, whether craters last (for the run, for good, or fade) is a gameplay choice; storing edits makes any of them possible.

---

## 7. Trees and plants

- Cleave already splits trees. Add the **scripted fall** from Small Magic: a hit or a blast tips the tree over with an eased fall and a bounce, dust where it lands, then the trunk turns into one or two log bodies. That's much cheaper than simulating it from the start.
- Trees in the valley are `MultiMesh` copies by chunk. A felled tree hides its copy and becomes a real node, like loose pieces do.
- Burning trees and regrowth belong to the fire ticket (29), not this plan.

---

## 8. Build order

Each step ends with something you can try in the Test arena, a test in `tools\run_tests.bat`, and a commit.

| # | Step | What you get | Tickets |
|---|---|---|---|
| 0 | **Settle the open decisions** (section 9), as a grilling session | A clear spec | 18, 19 |
| 0b | **Budget stub (council)** | The bench needs the caps, so a stub budget with named caps (no rules yet) comes first. Step 2 fills it in. | 17 |
| 1 | **The bench** | A test scene that drops N pieces with 8 enemies fighting and reports worst frame and 95th-percentile frame. The budget numbers. | 17 |
| 2 | **Materials file + debris layer + budget** | One place that counts everything. `Breakable`, `Cleave` and chunks moved onto it. Debris can hit enemies. No visible change yet, except debris now bonks enemies. | 19, 21 |
| 3 | **Structure, built in code** | A Structure node: pieces in MultiMeshes, one static body, the support graph, the release queue, pooled bodies, settled rubble. Proven on **one pillar** and **one wall stretch** in the Test arena. | 18, 20 |
| 4 | **The sketch tool** | The editor plugin: draw an outline, add openings, pick roof and materials, live preview, smash button, save. Walls and openings first, then floors, then roofs. Until your kit exists (step 6) it uses plain grey test boxes, for tests and the bench only; they never ship. The step 3 pillar and wall are re-made with it. | new: sketch tool |
| 5 | **World verbs** | `blast`, `fling`, `heave`, `cleave`, `hang` called by swings, spells, Cleave and thrown enemies. Every existing spell now breaks structures. | 21 |
| 6 | **Your first kit** | You model a small stone, brick, timber and tile kit of 0.5 m blocks in Blender. A sketched house is built from it, and the import step turns one hand-assembled house into a structure file too. It stands and breaks in the Test arena. | new: kit import |
| 7 | **Diggable sand** | The pit's height grid, the floor shader, craters and trenches. Walls on dug sand lose support. | 28 |
| 8 | **The Colosseum** | The podium wall and the four columns rebuilt as structures with the code builder. Rebuilt in the wave gap if section 9 #4 says so. Outer stands stay solid (overhaul rule). | 20 |
| 9 | **The map tool** | Terrain sculpting and painting, placing sketches, linked walls and bridges, scatter, water, one map file. The Colosseum is re-made in it. Stays in this plan (user, 2026-12-19), after steps 1–8. | new: map tool |
| 10 | **Field battles** | The river and beach maps re-made in the map tool: fort, towers, village and bridge as structures, diggable everywhere. Checked with 400 soldiers. | new |
| 11 | **The valley** | Determinism test first (same seed, same ground). Then tiles rebuilt from formula + saved edits, diggable everywhere. Buildings sketched from your kit replace today's generated ones race by race; the generated buildings and the slicer are removed once the last is replaced. | new |
| 12 | **Polish** | Weight overload, the scripted tree fall, rubble sound per structure, dust and chips per material. | 19, 30 |

Steps 1–5 are the core. If the bench (step 1) says 60 fps can't hold at a small size, the plan shrinks (fewer, bigger pieces; fewer structures awake at once), not the frame budget.

---

## 9. Decisions that are yours (not made here)

These change how the game plays, so they're left open. Each has a suggested starting point to argue with.

| # | Question | Suggested start |
|---|---|---|
| 1 | Can one hit ever bring a whole building down, or always in steps? | Steps: hold-then-rearm; a big spell can take a lot, but not all at once |
| 2 | What does falling debris do to enemies: damage, knockdown, crush kill? | Damage and knockdown by mass × speed; heavy blocks can kill |
| 3 | Does debris ever hurt you? | Suggested: no (earlier council's rule that debris you can't see shouldn't hurt you) |
| 4 | Do arena structures rebuild between waves, or does the arena stay wrecked for the run? | Rebuild in the 5 s wave gap (council) |
| 5 | Can your swings break stone, or only spells and heavy weapons? | Swings chip timber and tiles; stone needs heavy weapons, spells or thrown enemies |
| 6 | Do enemies path around rubble, climb it, or smash through? | Walk around; large enemies push through timber |
| 7 | Which structures go in the pit (shrine, watchtower, barricades) and what are they for? | Ticket 20 |
| 8 | Within one run, does a map or the valley stay wrecked when you come back to a place? | Craters: yes, they're cheap to store. Broken buildings: reset when the area unloads, for now (saving every piece is a big job) |
| 9 | Do craters slow movement? | A little on the rim, not in the bowl |
| 10 | ~~Piece size~~ | **Decided (user, 2026-12-19):** 0.5 m blocks showing bricks, 0.25 m grid |
| 11 | Structure files as JSON (like the rest of the game data) or Godot resources | JSON, to match `game/data` |
| 12 | Which map is the first one built fully from pieces? ~~Is the map tool its own plan?~~ | The Colosseum (small, already the main game), then a field battle map. **Map tool decided (user, 2026-12-19):** it stays part of this plan and the 2.0 plan, not split out (the council had suggested splitting it) |
| 13 | Does a valley dig change real collision, or only look right? | Cosmetic first in the valley; real collision only in the arena and field battles (council) |
| 14 | Do enemies re-path around fresh rubble and dug ground? When? | Re-path after the rubble settles, not on each piece (council). How navigation data is rebuilt is still open |
| 15 | Are destroyed structures and craters kept across a save and reload? | Not in the first version: reset with the area (council) |
| 16 | How long is hold-then-rearm? | 3 s to start, in `combat_tuning.tres` (council; the earlier 3–4 s was a guess) |
| 17 | What is the first playable moment for each part of the plan? | The Colosseum pillar (smallest, already the main game), named in the 2.0 section |

---

## 10. Risks

1. **Too many bodies at once.** Mitigated by sleeping structures, the release queue, pooled bodies, frozen rubble and one budget. The bench decides the caps before any level is converted.
2. **Making nodes mid-fight causes hitches** (already measured: up to 67 ms). Everything that appears in a fight comes from a pool.
3. **Kits are a lot of modelling, and with no generated stand-ins your pieces are on the critical path:** nothing ships as a structure until its pieces exist. Start with one small kit (stone, brick, timber, tile, as step 6) so steps 3–8 aren't waiting; Polyfork or free kits can fill gaps. Today's generated buildings and the slicer stay only until they're replaced.
4. **Rubble blocks paths and the crowd system.** Settled rubble is static collision, so enemy steering sees it. Big piles in a gate are tested with the field battle's 400 soldiers (step 10).
4a. **Navigation goes stale.** Dug ground and new rubble change where enemies can walk, and this plan does not yet say how navigation data is rebuilt (section 9 #14, step 3 and step 7).
4b. **Save state.** Craters, rubble and broken pieces are lost on reload unless the save format says what is kept (section 9 #8, #15).
5. **Climbing, ledges and the chain's catch points on things that break.** Ledge anchors and climbable groups move with their piece, or are removed when it falls (ticket 20).
6. **The valley is huge.** Only buildings near the player are live structures. Far ones are drawn as one merged mesh of their pieces, and turn into a live structure when you get close.
7. **Feel doesn't arrive.** Prove one pillar against a reference clip from Small Magic before converting anything else.

---

## For the 2.0 plan

This plan is one part of the larger 2.0 plan. This section says what it needs from other systems, what it gives them, and its own gate and milestones.

**Needs from other systems**
- **World clock** (overhaul ticket 15): destruction debris and rubble must slow with the world's pace, not with the camera.
- **Budget and feedback** (overhaul tickets 24 and 17): one master budget and its caps. Step 0b is the stub this plan needs.
- **Combat and spells** (overhaul ticket 21, world verbs): the blast, fling, heave, cleave and hang calls. This plan's step 5 builds them.
- **Navigation** (enemy pathing): a way to rebuild walk data after dig and rubble settle. Not yet owned by any plan.
- **Save** (2.0 save system): to be decided. This plan assumes destroyed things reset with their area (section 9 #15).
- **The user's modelling time:** the kit (step 6) is the critical path for real buildings.

**Gives other systems**
- A destructible structure format (JSON, `game/data/structures/`) and the import step.
- A support graph that runs on events, with a release queue.
- The materials file (`game/data/materials.json`).
- A debris layer that can hit enemies.
- One map tool (step 9), part of this plan.
- Diggable ground: the arena pit first, then field battles, then the valley.

**Its gate and milestones**
- **Gate:** Council XI applies. Research and prototypes in the Test arena can go ahead. Converting real levels waits for three recorded runs to death.
- **Milestone A (core, steps 1–5):** bench, budget, one pillar and one wall in code, the sketch tool for walls and openings, world verbs. Every spell breaks a structure.
- **Milestone B (kit and pit, steps 6–8):** the first kit (stone, brick, timber, tile), sand digging, and the Colosseum podium rebuilt. Playable in the arena.
- **Milestone C (maps and field battles, steps 9–10):** the map tool, then the field battle maps at 400 soldiers.
- **Milestone D (valley, step 11):** determinism test first, then diggable tiles.
- **Step 12 (polish)** is not on the 2.0 critical path.

**Its first playable moment:** the Colosseum pillar in the Test arena (section 9 #17).

## Sources

- Small Magic analysis: [research/destruction.md](../small-magic-overhaul/research/destruction.md)
- Jolt and Godot facts: [ticket 16](../../plans/wayfinder/tickets/16-jolt-destruction-facts.md)
- Voxel tools status: [godot_voxel](https://github.com/Zylann/godot_voxel), [getting the module](https://voxel-tools.readthedocs.io/en/latest/getting_the_module/)
- Pre-fractured props as an alternative for solid things (not needed; ours already work): [Godot Destruction plugin listing](https://godotassetlibrary.com/asset/a6MYmD/destruction), [ChunkOut](https://superhivemarket.com/products/chunkout/docs)
