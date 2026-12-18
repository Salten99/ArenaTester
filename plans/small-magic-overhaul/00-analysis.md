# Small Magic, taken apart: what's worth bringing to the Arena Game

Written 2026-12-18. Source: the browser build served at play.smallmagic.app. The fan page says this build is version 2.2.1, the last one released under MIT, but the bundle carries no licence text. **We reuse ideas and techniques, written fresh in GDScript and Godot shaders, never its code or art.**

Detailed reports with line numbers into the bundle: [research/destruction.md](research/destruction.md), [research/spells.md](research/spells.md), [research/arena_inventory.md](research/arena_inventory.md). The visuals, audio, camera and movement findings are summarized below (those two agents reported inline).

---

## 1. The big picture: why it feels so good

Small Magic gets its effect from five habits, not from one technology:

1. **The world is made of real pieces.** Every house is hundreds of boxes held together by breakable joints. A spell doesn't play a "house breaks" animation: it breaks joints, and the house falls the way it would.
2. **Spells talk to the world through a few verbs.** `blast`, `fling`, `heave`, `cleave`, `orbit`, `twist`, `hang`. Each spell is "charge, then call verbs", so every spell gets destruction for free.
3. **Time is a dial.** Each spell reports a *pace* from 0 to 1, and the world runs at the product of all of them. Aiming Cleave drops the world to 5% speed. The strike freezes it at 0 for a tenth of a second. Then it eases back.
4. **One value drives everything.** A spell's *charge* sets its staff glow, spark rate, magic-circle size, light, sound and damage together, so the feedback always agrees with itself.
5. **One full-screen pass does most of the look.** Shockwave ripple, black-hole lensing, Cleave's colour flips, bloom, warm tone curve and vignette all run in a single post shader. Each spell just sets a few numbers on it.

---

## 2. Destruction

### How a building is made
- **Materials** each have a density and friction: timber, board, brick, stone, glass, steel, tile, plaster, earth.
- **A builder** lays boxes as wall courses (stone rows, offset every other row), corner stones, timber beams, rafters and roof tiles. Four buildings sit in the meadow: a keep, a cottage, a mill and an abbey.
- **Welds:** neighbouring boxes that touch face to face are joined. The weld type comes from the two materials: mortar (masonry to masonry), nail (boards, tiles), grain (along one beam), bolt and rivet (steel), footing (to the ground).
- **Break strength is measured, not guessed.** At load, the building settles under gravity for 90 physics steps and every weld's load is recorded. Each weld's strength becomes `max(floor × 0.6, margin × measured load)`. So a building always holds its own weight, and breaks only under extra force.
- **Timber and steel bend before they break** (they "yield" up to a set angle). Mortar and nails just snap.

### Keeping it cheap
- **Frozen clusters.** Connected pieces are grouped into clusters with a bounding box. A cluster stays frozen (not simulated at all) until something touches its box. A standing house costs nothing.
- **Joint memory.** When a cluster goes back to sleep, its joint state is saved. When it wakes, the state is restored, so a cracked wall wakes as cracked.
- **Hold, then rearm.** When a weld breaks, every weld within two hops is made unbreakable for about 4 s, then restored 350 a frame. One hit can't chain-react through the whole building.
- **One draw call.** All boxes are one instanced mesh, and only pieces that moved are re-uploaded.
- **Soft particle cap.** Above 5000 live particles, half of new spawns are dropped at random rather than all being cut.

### The verbs spells call
| Verb | What it does |
|---|---|
| `blast(pos, R, power)` | Wakes clusters, releases pieces, throws them at 7–19 m/s outward by closeness, fells near trees |
| `fling` | A cone or sphere push with spin (wind) |
| `heave(x, z, R, sods, clods)` | Throws chunks of ground (turf and clods) up out of the earth |
| `orbit` / `twist` | Scripts pieces round a centre (black hole) or up a helix (tornado), then hands them to physics with their current speed |
| `hang` | Holds pieces still for a moment, then releases them (Cleave's slide) |
| `cleave(plane, fan)` | Cuts welds across a fan-shaped plane, splits boxes, fells trees (detail in section 3) |

**Scripted, then physics** is the key trick. A tornado can't be simulated convincingly, so the pieces are *moved* along a helix and then let go with their speed. The motion looks designed, and the landing is real.

### Ground, fire, trees
- **Ground:** a 512×512 height grid over 256 m (0.5 m cells). `dig` makes a crater with a noisy raised lip and bare earth. `gash` carves a trench along a line. `scorch` burns grass. Grass regrows over time.
- **Fire:** a separate 256×256 heat and fuel grid that spreads to 8 neighbours and follows the wind. Frost puts it out. **Fire never touches buildings**, only grass and trees.
- **Trees** stand, fall (a scripted fall with a bounce), lie, then become physics logs. They char over about 11 s while burning, shedding outer leaves first.

### Rewind (the Time spell)
- 30 snapshots a second.
- It stores **only what changed** (moved pieces, changed fire cells, tree states), within a 140 MB budget.
- Rewinding plays them backwards with blending.
- Limit: it doesn't restore broken welds, so a rewound wall can stand in place while its joints stay broken.

---

## 3. Cleave, the slice (the one you liked)

**Input:** press to aim. Time falls to 5% within 0.22 s and the view narrows. Press again and sweep the view: the sweep is recorded as up to 400 directions. Let go:
- under 0.07 rad (about 4°) of sweep, it cancels;
- otherwise it strikes. Full charge comes at 0.8 rad (about 46°).

**The strike (all times from release):**

| Time | What happens |
|---|---|
| 0–0.1 s | World frozen (pace 0). The seam writes itself along the line with runes. |
| 0.167 s | **The cut is applied** to the world. |
| 0.17–0.43 s | Screen beats: indigo and gold, white flash, dark with gold edges, then back to normal. A brief glitch jitter. |
| 0.43 s | A ring bursts out at 375 m/s, slowing to 45 m/s, out to 190 m. It shakes trees and throws leaves and dust. |
| After | Pace recovers on a curve from 0.16 to 1 over about 0.45 s. |

**What the cut does to the world:**
1. **Wake** every cluster whose box straddles the plane inside the fan.
2. **Cut every weld** whose two ends are on opposite sides of the plane, within 3 m of it, with its midpoint in the fan. This is the real destruction.
3. **Split boxes the plane passes through**, without cutting any mesh:
   - the box is drawn twice, each copy with a clip plane in the shader that hides the wrong half;
   - the inside seen through the cut is drawn as a flat cap;
   - the second half rides on the nearest box on its side.
4. **Glow:** cut faces glow orange-white, fading over about 1.4 s, and travel with the piece.
5. **Slide:** pieces above the cut are held still, slid up to 2.4 m along the cut over 0.2 s (eased), and handed back to physics at 1 s with a set velocity and spin.
6. **Trees** crossed by the fan are felled at the exact cut height.
7. **Ground** under the fan gets a trench (`gash`), turf thrown up, grass chips and sparks.

**Against the boss:** hits if it's within 55 m and in front of you (a 53° cone). In the boss fight that's 260 damage, about 4–5 cuts to kill it on Normal.

---

## 4. The other spells (feel numbers)

| Spell | Input | Feel highlights |
|---|---|---|
| **Fire** | hold to charge, release to throw | Charge `(hold − 0.25 s) / 1.1 s`. Lobbed ball, speed 36→24 m/s with charge. Burst 38–100 damage, 3.8–5.8 m radius. Up to 220 flame particles, two flashes, a light, a small `blast`, lights grass and trees. Cooldown 0.25 s. |
| **Frost** | hold: a stream | 200 particles/s in 4 kinds. Radius grows with hold `1.2 + 4.3 × (1 − e^(−0.55t))`. 16 damage/s. Puts out fire and frosts trees. |
| **Wind** | hold, release | A wall of air at 22 m/s, 4.5–9 m wide; each enemy is hit once and staggered. |
| **Growth** | hold: a stream | Heals you, regrows burnt ground, grows flowers. |
| **Explosion** | hold until it fires itself | Gather (stacked rings, sparks drawn in, a light swelling) → six rings fall in 0.25 s, top ring first → boom: a 0.14 s sharp shake flipping sign at 0.07 s, then a long decay. A shock wave out to 90 m, trees burn within 13 m. |
| **Singularity** | hold to open, release to shut | Centre 13 m above the aim point, 60 damage/s, slows the boss. Lens distortion, pieces spiral in. On release it bursts and throws everything out. |
| **Tornado** | hold and steer with the staff | Pulls within 36 m, 45 damage/s near its base, lifts pieces up a helix. |
| **Time** | press: stop; hold: rewind; press: let go | World pace 0. The screen tint goes blue, then gold while rewinding. Rewind speeds up `0.6 + 2.6 × (hold/3.5)^1.5`. 900 floating motes. |
| **Starfall** | hold to grow a circle, release | A star falls from 70 m over 1.15 s. 150–270 damage in 4–7.5 m, crater, turf thrown. |
| **Seekers** | hold, release | 3–6 homing stars, 48 damage each. |
| **Fire Dome** | tap | 6.5 s ring of fire, 8.5 m radius, burns inside and blocks shots. |

### The ten feel techniques worth copying
1. **Pace product** for time-slow: each source gives 0–1 and the world multiplies them.
2. **Freeze the world, not you.** During pace 0 the camera still turns.
3. **Phased anticipation** (aim → draw → strike), each phase with its own glow, sparks and sound.
4. **Charge as one number** feeding glow, sparks, circle size, light, sound and damage.
5. **Shake and jolt as separate channels:** shake decays `e^(−1.7t)` (big rumble), jolt decays `e^(−5t)` with a random direction re-rolled 30 times a second (crisp hit).
6. **Shock rings that start fast and slow down:** `speed = 45 + 330 × e^(−3.2t)`.
7. **Staged explosions:** gather, fall, boom, with a 0.14 s hit-stop inside the boom.
8. **FOV kicks add up:** aim pulls the FOV in by 14–15°, a dash kicks it up to 9°.
9. **Light, circle and glow from one value**, so they never disagree.
10. **Sound cues carry a payload** (`{what: "release", span}`, `{charge}`), so a bigger cut sounds bigger.

---

## 5. Looks

- **One post shader, in order:**
  1. shockwave ring (bends the image, splits the red channel slightly)
  2. black-hole lensing (depth-aware, with a bright rim and violet halo)
  3. Cleave's line and its colour modes
  4. glitch
  5. rewind smear
  6. sun shafts over open sky
  7. cheap bloom (from blurred copies of the frame)
  8. heat tint
  9. time-stop desaturation with a gold wave edge
  10. "blaze"
  11. **its own tone curve** (a soft highlight rolloff, saturation ×1.16, deeper darks)
  12. ink mode
  13. vignette
- **Palette:** warm sun (#fff0d2), blue-violet sky and shade, haze with a warm glow toward the sun. Magic is **gold and indigo**.
- **Lighting is simple:** sun + sky fill + up to 4 point "lamps", and distance fog that glows on the sun side. No fancy global illumination; the grade does the work.
- **Grass:** an instanced meadow; colour from three noise layers (dry and lush patches); wind gusts; spells push it (shock rings, the hole, the tornado). A 512×512 "ground state" texture stores burnt, frost, burning and shake per cell, with ragged edges.
- **Particles:**
  - CPU-simulated, drawn as instanced quads;
  - 3 pools (9000 glowing, 5000 dust and debris, 7000 quick);
  - kinds: flash puff, spark streak, dust, short spark, leaf/debris chip, mote, glow sprite, ring spark;
  - support for drag, gravity, wind, a vortex (tornado) and an attractor (black hole).
- **Magic circles** are drawn in a shader from polygons and a rune atlas, not from textures.

## 6. Audio, camera, movement

- **Audio is mostly made in code** (WebAudio oscillators and noise), with optional recordings layered on top:
  - a master compressor and soft clipper, a 3.2 s generated reverb and a 0.71 s echo;
  - distant sounds pan, get duller, and explosions arrive late by distance (speed of sound);
  - loops follow the world: wind, birds, fire crackle when near flames, ice hiss;
  - a heartbeat thump speeds up with intensity;
  - three music tracks that duck under big moments.
- **Camera:**
  - third person 3.3 m behind, 0.62 m right;
  - first-person bob tied to stride;
  - FOV is the base plus each spell's own offset;
  - shake is the sum of every source, each decaying on its own.
- **Movement:**
  - walk 4.2, sprint 6.6;
  - jump 6.4 with a short hop when released early (gravity ×2.4) and one air jump;
  - dash 7.5 m in 0.5 s, upward dash 5.4 m, 1.8 s cooldown, ending in a 6 m/s carry;
  - 0.12 s jump buffer.
- **Boss (Cinder Colossus):** 700/1100/1600 HP by difficulty. It throws balls, slams the ground, rains fire, and enrages below 50%.

---

## 7. What the Arena Game has today (from the inventory)

| Area | Arena Game now | Gap vs Small Magic |
|---|---|---|
| Arena geometry | Static boxes built in code (`_box`, `_ring_wall`, `_house`) | Nothing in the arena can break |
| Destruction | 5 prop kinds swap to pre-made Blender chunks (`breakable.gd`), uncapped | No joints, no structural collapse, no cutting |
| Ground | Flat box / plane | No height grid, digging, scorching or regrowth |
| Physics | Jolt, clean layers (world, player, enemies, ragdoll, chain) | Ready for it, but Godot's Jolt joints don't report the forces on them |
| Spells | 55 abilities, 14 gods, 16 shapes, one dispatcher (`Spells.cast`) | Spells don't push the world; no shared verbs |
| Time | `HitStop` drives `Engine.time_scale`; `slow()` exists but nothing calls it | No pace product, no player-exempt slow |
| VFX | CPU particles (`ElementFx`), magic circles (`UltimateFx`), 6 object shaders, glow + fog | No full-screen spell pass, no GPU particles, no unified grade |
| Camera | Trauma shake (squared), `kick()` | No separate jolt channel, no FOV kicks |
| Audio | Kenney samples via `Sfx`, 6 per frame | No buses, reverb, distance delay, loops or cue payloads |

---

## 8. What carries over, ranked by payoff ÷ cost

| # | Idea | Payoff | Cost | Notes for Godot |
|---|---|---|---|---|
| 1 | **Pace product + freeze-the-world** time control | Very high | Low | A `Pace` autoload multiplies sources. Either drive `Engine.time_scale` and have the player use unscaled time, or give the world its own delta. Grows out of `HitStop`. |
| 2 | **Charge as one value** + phased spells (aim, draw, strike) | High | Low–medium | Fits `AbilityRunner`; glow, circle, light, sound and damage all read `charge`. |
| 3 | **Shake + jolt channels, FOV kicks** | High | Low | Extend `camera_rig.gd`. Numbers go in tuning. |
| 4 | **Full-screen spell pass** (shockwave, cut line, flash, vignette, grade) | High | Medium | A full-screen quad with `hint_screen_texture` and `hint_depth_texture`, or a CompositorEffect. |
| 5 | **Destructible arena structures** (box pieces, frozen until hit, collapse when unsupported) | Very high | High | See the choice below. Render with MultiMesh, simulate with RigidBody3D or PhysicsServer3D. |
| 6 | **World verbs** (`blast`, `fling`, `heave`, `hang`, `orbit`, `twist`, `cleave`) | High | Medium | One `Ruin` API that every spell calls. Also fixes the uncapped `Breakable` pieces. |
| 7 | **Cleave** (plane cut with a clip-plane shader + cap + slide) | Very high (it's what you liked) | Medium | Needs #1, #5 and #6. The clip plane goes in MultiMesh custom data; caps via back faces drawn flat. |
| 8 | **Ground height grid** (craters, trenches, scorch, sand) | High in a sand arena | Medium–high | A HeightMapShape3D + mesh shader reading a height image. The collision update cost needs a prototype. |
| 9 | **Audio buses + cue payloads + distance delay** | High | Low–medium | Reverb bus, layered samples, loops. Skip code-made synthesis (too slow in GDScript). |
| 10 | **Fire grid** spreading on grass | Medium | Medium | Only where there's grass (field battle, forest). The sand Colosseum has little to burn. |
| 11 | **GPU particle pools** with a soft cap | Medium | Medium | GPUParticles3D or a MultiMesh particle pool, to replace the busy CPU spots. |
| 12 | **Time rewind** | Medium | High | Delta snapshots. Probably later. |

### The one big technical choice: how buildings break
- **(a) Joints, like Small Magic.** Boxes joined by Jolt joints that break under force. Most realistic, but Godot's Jolt doesn't tell us the force on a joint, so we'd have to guess it from how far the joint stretches. It's also slower, and the headless tests would be shakier.
- **(b) Support graph.** Boxes stay frozen and are linked in a graph of who rests on whom. A spell damages or knocks out pieces in its area. Then a quick search finds every piece no longer connected to the ground, and those unfreeze and fall as real physics. Cheap, predictable and easy to test. It gives the same "the top half slides off" moment for Cleave, because the graph links crossing the cut plane are the ones removed.
- **Recommendation: (b)** first. It gets 90% of the look for a fraction of the risk, and joints can be added later for bendy timber.

### Watch-outs
- **Council XI (2026-12-11)** said to freeze new features until three recorded runs to death. This overhaul conflicts with that, so it's a decision to make, not to assume.
- **Arena scale:** the Colosseum is 60 m × 1.25. Cleave's 95 m reach and 190 m ring need scaling down.
- **Who it hits:** Small Magic is mostly a sandbox with one boss. The Arena has 8 enemies on the field, so every verb also needs to hit, knock back and ragdoll enemies.
- **Performance:** no performance target exists yet (wayfinder fog). Hundreds of live rigid bodies plus 8 enemies plus ragdolls needs a measured budget.
