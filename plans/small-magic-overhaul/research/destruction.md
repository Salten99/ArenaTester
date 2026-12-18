# Small Magic: destruction system analysis

Sources (read-only, untrusted): `index-CWAOilRt.lines.js` (main bundle, ~19k lines; the game code is roughly lines 9500-16900, the rest is three.js and Jolt-style library code), `voxel-BcC6z-Mk.lines.js` (shared GPU physics library chunk, not voxel terrain), `raycast-upVBO-W-.lines.js` (GPU raycast compute shaders). Names are minified; meanings below are inferred from behaviour and the English comments.

Line numbers are for `index-CWAOilRt.lines.js` unless marked otherwise.

---

## 0. Architecture in one paragraph

The game is a WebGPU build. Physics is a GPU rigid-body solver (an AVBD-style "augmented vertex block descent" solver, see section 7) with breakable joints. Every structure piece is a physics body; neighbouring pieces are joined by joints ("welds") that carry a break threshold. Most of the world is not simulated: bodies are kept "fixed" (kinematic-like, frozen) until a spell or a nearby event wakes their cluster. Spells do not run their own physics. They call a small set of world-level verbs (`blast`, `fling`, `heave`, `cleave`, `orbit`, `twist`, `hang`, `release`, `cut`, `block`, `ray`, `touches`) on a `ruin` object, and that object wakes clusters, cuts welds, applies impulses or scripts motion. Fire, frost and the terrain dig are a separate grid simulation that writes into textures.

---

## 1. How structures are defined

### 1.1 Material table (`wg`, line 9615)

Each material has `density`, `friction`, `sound`, `hardness` (0-3), `dust` (colour) and `worth`:

| material | density | friction | hardness | worth |
|---|---|---|---|---|
| timber | 0.65 | 0.65 | 1 | 1 |
| board | 0.55 | 0.6 | 0 | 1 |
| brick | 1.9 | 0.75 | 1 | 1 |
| stone | 2.4 | 0.8 | 2 | 1 |
| glass | 2.5 | 0.4 | 0 | 0.3 |
| steel | 7.8 | 0.45 | 2 | 1 |
| tile | 1.9 | 0.7 | 0 | 0.6 |
| plaster | 1.3 | 0.7 | 0 | 1 |
| ground | 0 (static) | 0.9 | 3 | 0 |
| earth | 1.5 | 0.95 | 0 | 0 |

`worth` is a score weight (probably for the scoring of destruction), `hardness` is only used for fracture feel.

### 1.2 The builder (`Hg`, lines ~9640-9700)

`Hg` is the structure builder class. It stores `pieces[]` and `welds[]`:

- `box(mat, pos, size, opts)` pushes a piece `{id, mat, size, pos, rot, role, group, member, fixed, manual, seed, shade, density}`. `rot` defaults to the identity quaternion `Dg=[0,0,0,1]`. A piece that has an explicit rotation is `manual` (it is not auto-welded).
- `span(mat, a, b)` makes a box from two corners.
- `member(...)` builds a row of pieces along a line (a beam, a wall course or a rafter). Along-axis neighbours are welded in order. For a diagonal member it creates rotated boxes (`Ag` builds the rotation from a direction).
- `weld(a, b, at, kind)` adds a weld. Two fixed pieces are never welded. Gable boards and weatherboards at different depths are not welded. If no kind is given it is chosen by `Eg` (below).
- `autoWeld()` (line ~9665) is the generic neighbour finder. It welds large fixed pieces (longest side > 20) to the pieces resting on their top face, then builds a spatial hash (cell size 1 m, tolerance `Og = 0.012`) and patches every pair that shares a cell with `patch()`. `patch()` finds the overlapping face on one axis (overlap >= `kg = 0.02` on the other two axes, a thin overlap of about 0.012 on one axis counts as a face contact) and places the weld at the centre of the contact.

### 1.3 Weld kind (`Eg`, line ~9622)

The kind of a weld is decided by the two materials and whether both pieces belong to the same member:

- ground on either side -> `footing`
- same member: steel -> `rivet`, otherwise `grain` (wood grain along a beam)
- glass on either side -> `putty`
- steel-steel -> `rivet`; steel with anything else -> `bolt`
- stone-stone -> `stonework`
- masonry (brick, stone, plaster) with masonry -> `mortar`; masonry with a non-masonry -> `nogging`
- board or tile with anything -> `nail`
- everything else -> `joinery`

### 1.4 Structures

The map has four built structures, defined in `Gg`, `Kg` and `Xg` (lines ~9680-9800):

- `keep` (x -22, z 19.9), `cottage` (x -10, z 30.3), `mill` (x 22.5, z 20.9), `abbey` (x 27, z 42). Each has a half-size `hx/hz`, a `fall` value and a group (`west` for the first two).
- The generator `Xg` builds a `ground` footing box, then stone walls with `c(...)` (course-based masonry with quoins and bands, `courses`, `H`, `openings`), `l(...)` (ashlar courses that offset every other row), `foot(...)` (stone footings on a 1.25 m grid), and a timber-framed or plaster gable roof: rafters as `member` lines of `timber` purlins, `tile` roof tiles on a grid, and a `ridge` piece. Tile-to-rafter welds use `weldToAny` with a 0.02 tolerance.
- Walls in the `keep`/`cottage` use `quoin` roles at corners and `band` roles at course lines. Roles (`ashlar`, `quoin`, `band`, `gable`, `cladding`, `purlin`, `ridge`, `tile`) are used for the look and for some weld rules, not for physics.

So the "structures" are: a stone keep, a stone-walled cottage with timber roof, a mill, and an abbey. There are no shrines or towers as such, though the `keep` and `abbey` are tall.

### 1.5 Weld break thresholds (`Tg`, line ~9616, and the solver setup ~14700)

The table `Tg` gives per weld kind:

| kind | margin | floor | pull | yieldMargin | yieldFloor | bend |
|---|---|---|---|---|---|---|
| living | 1e5 | 1e5 | no | | | |
| grain | 6 | 90 | no | 1.5 | 4 | 0.2 |
| joinery | 6 | 70 | no | 1.3 | 2.5 | 0.26 |
| mortar | 3 | 40 | yes | | | |
| nogging | 2.5 | 30 | yes | | | |
| putty | 2.5 | 30 | yes | | | |
| nail | 3 | 60 | yes | | | |
| rivet | 3 | 60 | yes | 1.5 | 2 | 1.2 |
| bolt | 6 | 40 | no | 1.4 | 2 | 0.7 |
| footing | 6 | 80 | yes | | | |
| tie | 2.5 | 2 | yes | | | |
| stonework | 4 | 60 | yes | | | |

Meaning:
- `pull: true` means the joint is weak in tension (it can be pulled apart, the strength is compared with the linear load). `pull: false` means it is only broken by bending or shear loads (`loadAng`).
- `yieldMargin`/`yieldFloor`/`bend` define plastic behaviour. Timber and steel bend before they break: the joint yields at `yieldForce` and bends up to `bend` radians before it fails. Mortar and nails have no yield, they just snap.
- `living` welds never break (a 1e5 threshold), used for things that must stay.

The break strength is computed in `arm()` (line ~14633, after the 90-step settle and a load measurement). For each weld:

- `loadLin` and `loadAng` are the peak joint loads measured while the structure settles under gravity (`SS = 90` steps, `CS = 30` steps for the gravity ramp; `wS = [60, 75, 90]` are sample points).
- Effective mass `d` and lever-arm term `f` come from the masses of the non-fixed pieces (`yS = 9.81`).
- `h = f / (sum of squared size sums)`: a rotational-inertia-like term.
- `g = floor * S * (pull ? max(d, h) : h)` and the final strength is `max(g, margin * S * loadAng)`.
- `S` is the global strength multiplier, default `0.6` (from `ES.build(h, d, {strength: .6, density: 1, friction: 1})`, line ~14736).

So a weld is never weaker than its floor times the global strength, and it is also never weaker than `margin` times the load it carried while standing. This means the structure is built to survive its own weight, and the weld thresholds scale with the global multiplier. The user-tunable hooks are `tuning.strength` and `tuning.rules[kind]`.

---

## 2. Piece lifecycle

Three layers exist: a visual instance (`E.instanceMatrix`), a physics body (`_.bodies`, the Jolt-like solver) and a "cluster" (`je`).

### 2.1 Frozen (sleeping) and clusters

- `Pe()` (line ~14918) builds clusters with union-find. Two pieces are in the same cluster if they are joined by a live joint and neither is fixed (ground).
- Each cluster `je[i]` = `{ks, lo, hi, live}`. `ks` are the piece indices. `lo/hi` are the axis-aligned bounds of all pieces, each padded by `0.6 * max(size)`. The bounds are the wake volume.
- `Me` lists only clusters with 6 or more pieces (`ks.length >= 6`). Small clusters are never frozen as a group.
- Pieces start with `setFixed(true)` (frozen) at the moment the cluster is built and then no longer simulated. Their position is just their stored pose `I`/`L`.

### 2.2 Woken

- `Le(x, y, z, r)` (line ~14945) tests a sphere against each cluster's box. Any non-live cluster overlapping the sphere is passed to `Fe`.
- `Fe(cluster)` (line ~14937): sets `live = true`, calls `setFixed(false)` on every piece (except those held by a `R` override, see 2.4), collects all their welds, and calls `_.recall(welds)` to restore the saved joint state (see 2.5).
- `Re()` wakes every cluster (used by `rouseAll`).
- `wake(i)` in the joint solver gives a body a small downward impulse `-mass * 0.15` when one of its joints breaks, so neighbours get a shove.

### 2.3 Loose and settled

- Once awake, a piece is a normal rigid body. `Ue()` (line ~14952) copies the body pose into `I`/`L` each frame, and writes only changed instances to the GPU: a pose counts as changed if position moved more than `2e-5` or rotation changed more than `2e-5` (sum of absolute differences). Changed instances are flushed with `addUpdateRange`, so only a contiguous range is uploaded.
- Settled is not an explicit state. A cluster that goes quiet is re-frozen by `Ie()` (line ~14939, the "sleep" function). It first keeps the joint state of the live clusters (`keep`), then recomputes clusters with `Pe()` and calls `setFixed(true)` on every piece of every cluster marked not live.

### 2.4 Held and special states

- `R[n]` is a per-piece override `{p, q}`. A piece with `R[n]` set is scripted (see 3) and is not in the physics step. `setFixed(false)` is used only when the piece is released.
- `Y` is a flag set by a fresh break that defers the cluster re-freeze (`Y && e>0 && _.renew()`). `Ae = 1.6` is a time window after a break.
- `ye`/`ve` form a timer: after a break, `ve = 4 + ye` seconds; when it runs out, `_.rearm(350)` restores up to 350 joints per frame (see 2.6).

### 2.5 Keep, recall, first, renew (the joint memory)

The solver holds one joint record per weld, 40 floats (`slot*40`). Several snapshots exist:

- `first`: taken once, the first time `keep()` is called (after the initial settle). It is the "as built" joint state.
- `kept`: the latest saved state of joints in clusters that are live. `keep(set)` copies from `readJoints()` for the given welds only (or all of them if no set).
- `recall(welds)` (line ~14661) writes `kept` back into the GPU joint buffer for the given welds. It is called by `Fe` when a cluster wakes, so a wall that was asleep wakes with the same bend, plastic offset and stored force it had when it went to sleep.
- `renew()` (line ~14672) restores all joints to `first` (the as-built state) and calls `rearm()`. It is used by the reset path (`Y` / `renew` in the update loop, 15024-15026). This is the "start the structure again" operation.
- `Ie()` calls `keep` before re-freezing, so `kept` is always the freshest sleep state.

### 2.6 Mending, holdAbout and rearm

- After a break, `markBroken(j)` removes the joint and wakes both pieces (`this.wake`). `broken` counts broken welds and `order` keeps the break order (used by the time rewind and the memory API).
- `remake(j)` / `reweld(j)` (line ~14646-14655): a broken weld can be re-created if both pieces are within 0.25 m of where the weld was. `reweld` does this when a joint is wanted again. `remakeAll()` tries every broken weld.
- `holdAbout()` (line ~14678): when a weld breaks, every weld within two hops of the broken one (`weldsOf` neighbours) gets `breakForce = Infinity`, `breakOnPull = false`, `yieldForce = Infinity`, `breakBend = Infinity`. The new break is "mended" in the sense that the neighbourhood is held rigid for a while. These welds are pushed onto `mending`.
- `rearm(n)` (line ~14690): restores up to `n` mending welds to their real strength, the original `breakForce`, `breakOnPull`, `yieldForce`, `breakBend`. It is called with `350` per frame after the timer `ve` runs out. So the hold lasts a few seconds, then the structure is returned to its real thresholds, one batch of welds at a time.
- `cut(j)` (line ~14695) removes a joint permanently and wakes both ends. `release(piece)` cuts all of a piece's welds.

Summary of the lifecycle:
frozen (fixed, pose stored) -> woken (`Fe`: setFixed false, `recall` joints) -> loose (solver integrates, joints can break, `markBroken` + `wake`) -> held (`holdAbout`: neighbours made rigid for ~4 s) -> rearmed (`rearm(350)` in batches) -> settled -> re-frozen (`Ie`: `keep` joints, `Pe` clusters, `setFixed(true)`). `renew()` (the reset) puts every joint back to the as-built `first` state.

"Reset the meadow" (the R key, `reset()` menu item, line ~18943) calls the reset path that uses `renew`, `rearm` and rebuilds the whole structure. The spell and tree states are also reset via `reset()` at 15015/15048.

---

## 3. How spells damage structures

All world-level verbs are methods on the object returned by the structure module (the `ruin` object, lines ~14900-15300). Spells call them from the casting code around lines 15499-16030.

### 3.1 Verbs

| verb | line | what it does |
|---|---|---|
| `blast(pos, R, power)` | 15128 | Wakes clusters within `R+3`. Trees within the radius: if `o > .5` (close) the tree is launched with `me()` (the scripted fall), else `J()` nudges it. Pieces: `release` and `applyImpulse` with force scaled by `o` (closeness) and `power`, plus an angular impulse. |
| `fling(pos, ...)` | 15278 | Wakes within 17 m. Pieces in a cone or sphere are released and given an impulse along the direction, with random spin. |
| `heave(x, z, R, {sods, clods, power, up})` | 15024 | Ground-throwing. Spawns `sods` (large debris, kind 11/12) and `clods` (small). Each sod is given an impulse outward and up, and a height `T` drawn from `5+6(1-f)`. The pieces are placed at the terrain height (`t.ground`) minus the dig depth. |
| `cleave(...)` | 15218 | The sword cut. Takes a cutting plane (eye point, normal `n`, `e1`, `e2` axes, angle `theta`, reach `c`, slide `l`). Clusters whose bounds straddle the plane are woken (`Fe`). Every weld whose midpoint is inside the cut slab is cut with `cut()`. Pieces on each side are split: those on the "back" side are scripted (`hang` style) with a small rotation about the cut line, and the rest fall. Debris: each cut piece drops a grit particle with 30% probability. |
| `orbit(...)` | ~15020 | Wind and singularity. Pieces are scripted with `pe()` (kinematic move) along a circle around a centre `c0`, with angular speed `(1+7i)/rho^1.5`, radius `r*rho`, a random tilt, and a `T` eased-in timer. Once the move finishes the piece is released. |
| `twist(...)` | ~15060 | The tornado. Pieces are scripted up a helix: height `hh` from 0 to `top` (`H*(.42+.3*rand)`), radius `(r0 + (r1-r0)*c^1.8)*rho+1.5`, oscillating lean. At top they are released with a throw velocity `e*0.6 + wind*6`. |
| `hang(...)` | 15036 | "Hold for a moment": pieces are scripted (`R[k]`) for a short time and then handed back to physics with the current velocity. Used for the cleave's back side and for the grab. |
| `release(piece)` | 14699 | Cuts all welds of a piece. |
| `block(e)` | ~15097 | Pushes a moving object (the player) out of the footprint of an unmanaged piece. Tested in plan view with a 0.3 m margin and a height band. |
| `ray(origin, dir, max)` | 15110 | Slab test against each piece's oriented box. Returns the nearest hit distance. |
| `touches(pos, r)` | 15125 | Sphere-box overlap test. |
| `mark`, `hit` | 14900s | Called by `hit(point, radius, force, kind)` to deliver a damage impulse to pieces inside a radius. |

The `pe(...)` helper (line ~14930) moves a scripted piece to a target pose and sets its velocity from the change between steps, so the physics solver sees a moving object, not a teleport.

### 3.2 Per spell (from the casting code)

- **Explosion (fire blast / starfall / seekers).** Starfall (line 15865-15872): `r.blast(pos, 7.5, 2.2)` (blast radius 7.5 m, power 2.2), `r.scorch(x, z, a*1.2)` (burns the ground), `t.dig(x, z, 7.2, 2.7)` (crater), and `heave(x, z, 7.2, {sods: 26, clods: 56})` (ground flung up). The fire-ball throw (15499) uses `blast(pos, 17, 3.4)` and `heave(x, z, 7.2, {sods: 26, clods: 56})`. The seeker sparks use `blast(a, 1.5, .9)`.
- **Fire (the flames spell).** Burns trees and ground (see section 5 and 6). It does not damage piece welds directly. Pieces are not burned. The fire "thrown" (`ee(charge, pos)`, 15953) makes a flame stream that calls `ignite` and `kindle` on the fire grid, and `fan` pushes the flames sideways.
- **Frost.** `hit(ue, a, 16*t, 'frost')` (line 16032) applies a damage impulse in a radius. It also calls `r.quench(x, z, r)` which clears fire in the area, and sets `tree.frost` on trees (+0.7 for the struck tree, +0.35 for those nearby, 16052). Frost does not freeze pieces; the visual "frozen" look is only a colour change on pieces (the frost tint in the shader).
- **Wind (gust and tornado).** `fling` and `orbit` with a radius of 17 m for the gust (`K(e)` throws the wind, line 15986); the tornado uses `twist` with the wind cone. Trees in the cone are shaken (`r.shake = 1`, line 16114), not felled, unless `twist` lifts their pieces.
- **Singularity (black hole).** Uses `orbit` / `pull` (the `kind` "orbit" with `i` the pull strength, `(1-0.7i)` radius shrink). Pieces spiral inward. Visually a singularity bends light (shader 11394).
- **Growth (the "grow" spell).** Regrowth/growth is in `regrow` (line 12031): see section 6.
- **Time (rewind).** Snapshot based, section 4.
- **Colossus.** Uses `f.hold` and `f.kick`: a giant walker that strikes with `blast`/`hit` when it lands (`kick > 1.5` triggers a strike, line 16010).
- **Cleave (sword).** `_?.cleave()` at the strike phase of the draw, line 16010. The eye point and plane come from the swing direction.

### 3.3 Damage parameters that matter

- `blast(pos, R, power)`: launch `a = (7 + 12*o) * (0.6 + 0.8 rand)` at `o = closeness`. So a piece at the centre is thrown at about 19 m/s upward+outward, a piece at the edge at about 7 m/s, with a vertical 3-10 m/s.
- `fling`: impulse magnitude `(1.5 + 6f) * o * (0.6-1.3 rand)` horizontal and `(5+6(1-f))*o*s` vertical, where `f` is the radial fraction.
- `heave`: sods at `(1.5+6f)` horizontal and `(5+6(1-f))` vertical; clods at `(2+9l)` and `(6+9(1-l))`.
- Damage is not a health number. The game has no per-piece hit points; breakage is only by weld load.

---

## 4. Time rewind

Rewind is implemented as a delta-compressed ring buffer of world snapshots (`_C`, lines 16629-16700, with `mC = 30` fps-ish, `hC = 14e7` bytes budget, `gC = 3` frames between full scans).

Per snapshot `B(dt)` it records only changes:

- **Pieces:** for every piece whose position moved more than `4e-4` (sum) or rotation changed more than `4e-4` (sum), it stores old and new position and rotation (`n.a`, `n.b`, 7 floats per piece). Indices in `n.idx`.
- **Trees:** `d.trees()` returns per-tree state; any change in its signature adds an entry (600 bytes budgeted).
- **Big clusters:** `M[e].memory()` (the memory API of the sub-systems, e.g. the fire and ruin modules) is JSON-diffed; changes are 900 budget bytes each.
- **Bare ground:** `t.bared` (the dug-earth patch flag).
- **Fire:** cells whose `burnt/frost/burning/warm` changed are logged (80 bytes each, 16625 onward).
- **Fire grid cells (every 3rd frame):** `heat`, `fuel`, `reach` diffs over the N x N grid. Stored as Uint8/Float32 deltas, 36 bytes per cell.

Memory is accounted in `n.size`. The total of all snapshots (`_`) is kept under `hC` (140 MB). Older snapshots are dropped from the front (`g.shift()`) while the budget is exceeded.

Playback (`oe`, `ie`, `ae`):
- On rewind, the most recent snapshot is popped (`g.pop()`) and applied with `ae(e)`. Between two snapshots `ie(e, t)` interpolates piece positions with `a*(1-t) + b*t` and quaternions with a sign-corrected slerp-like blend. Trees interpolate `O`, `Q`, `strip`. Big clusters interpolate numeric fields (`big`).
- Interpolation uses `t`, the fraction through the step, and `n = 1-t`.
- Rewind only restores pose and fire/tree state. It does not restore the physics joints exactly: `recall(e.big[...])` restores cluster memory, but the weld buffer is not part of the delta. So a rewind can show a wall in its earlier pose while its welds are still in their broken state. This is a design limit to be aware of.

The rewind is cheap because most frames change few pieces: the sleeping clusters are not in the diff at all.

---

## 5. Debris and particles

### 5.1 Pools (`Ov`, line ~11990)

Three GPU instanced particle pools exist, each a class `Dv` with a fixed capacity:

- `n` = 9000 particles (kind 0, 1, 3, 5, 6 default), `r` = 5000 (kinds 2 and 4: dust and grit, no alpha-blend), `a` = 7000 ("quick", the `quick` flag, updated with its own dt).
- `spawn(e)` adds to a pool. If the total live count is above 5000 the spawn is dropped with probability 0.5; with `thin < 1` a fraction is dropped. So the budget is soft and degrades randomly.
- Particles are recycled in place (`add` writes into a ring/array); there is no pooling object per particle. Their `life` decreases each step, and dead ones are overwritten. `drag`, `grav`, `vx/vy/vz`, `spin` and `alpha` are per-particle attributes uploaded once and integrated on the GPU in the update pass.

### 5.2 Who spawns debris

- Falling trees: 34 dust puffs (kind 2) at the base, life 1.5-2.5 s (line 14931).
- Piece cut by a cleave: a grit puff with 30% probability (line 15268), size [.4, 1.8], colour of the piece material.
- Heave: each sod/clod is a body, so no particle is spawned; the splash is particle kind 12/11.
- Fire: an ember every `b(...)` call (`fire embers`, line 12027, probability `t*0.6` per cell per step).
- Starfall: sparks kind 0 with `vy 1-4`, life 0.5-1.
- Frost bite and gusts: kind 7 streaks, `drag 1.5`.

Particles are not persistent. There is no pile-up or fade beyond `life`.

---

## 6. Terrain: dig, gash, crater, grass, water

### 6.1 Grid

- The ground is a 512 x 512 height grid over a 256 m square (`_g = {x0:-128, z0:-128, size:256}`, line 9503), so each cell is 0.5 m. Grid data `g` is RGBA: R = height offset (`Y_` holds dig depth, 0..1.5), G/B = "bare" value (`X_`, 0..1 how much ground is exposed), A = grass amount (`alpha` byte, `grassAt` reads `g[...+3]/255`).
- The GPU uses textures `tHeight` and `tKind`; `needsUpdate` is set after each change. `Z_` flags whether any cell is dug.
- The fire grid is separate: `N = 256` cells over the same area (1 m cells), with arrays `heat`, `fuel`, `reach` (line 12029, `jv` at line ~12000).

### 6.2 Dig (`dig`, line ~10940)

`dig(x, z, r, a)` makes a crater of radius `r`, depth `a`. For each cell within `r*2.4` of the centre (the rim zone) it computes `x = dist/(r*(1 + 0.2*noise + 0.1*noise))` and:

- `S = -f * (1 - x^2.4) * (0.9 + 0.2*noise)` inside the crater (the bowl), plus a noisy rim lip `0.16 * (noise-0.5)*(1-x)`.
- A raised rim `a * exp(-((x-1.12)/0.2)^2)` (the lip).
- The cell's dig depth `Y_` is changed by `S` and clamped to `[-1.09 - v, 1.5]`.
- The bare value `X_` rises to at least `T` (a smoothstep of the rim), so the crater shows bare earth.
- Grass is removed where `M = smoothstep(0.15, 0.6, bare)`: `g[+2]` and `g[+3]` (green/alpha) are multiplied by `1-M`.
- Every changed cell is logged (`u.dug.c`, `u.was`) so the dig can be undone for rewind (`e.dug.was`), and a `bare` record is kept (`g.bares`).

### 6.3 Gash (line ~10961)

`gash(...)` is a long trench cut along a line, with a `lip` (default `0.16*n`) and a `small` parameter (default 2). Used for ploughing / a sword scar. Same bookkeeping as dig.

### 6.4 Bare patches

`bare(x, z, r)` (line ~10930) sets `g[+0]` (height?) and reduces the green channels inside a circle with falloff `1-(d/r)^2`. `unbare` undoes it.

### 6.5 Grass and regrowth

- `regrow(x, z, r, rate)` (line 12031): cells with `u[e] == 0` (no fire) regain grass at rate `r*(1-(t/n)^2)` per step: `g[+0] -= rate*255` and `m[e] = uNow + 4` (a timer). Burnt cells are restored.
- `scorch(x, z, r)` (line 12036-ish): sets the cell to burnt (`g[+0] = 255`, grass 0), `fuel = f*0.12`, `heat = 0.9`, and adds it to the active set.
- `grassAt(x, z)` gives the grass amount at a point; `dugAt` gives the dig depth; `ground(x,z)` gives the height. Spawners test `grassAt > .2` to choose dust colour.

### 6.6 Water

Water is a separate shading term and `t.water`/`e.water` (line 16090, `Math.max(e.ground(...), e.water)`). Ground under water is treated as at the water level for placing debris. The shaders handle frost and "bubbles" on water (10754-10765).

---

## 7. Trees

### 7.1 Representation

Trees are an array `te` of records `{id, x, z, y, h, r, clumps, parts, kind, burnt, frost, burning, warm, shake}` (line 10538). Each tree has:

- `clumps`: foliage blobs `[x, y, z, radius]` (used for collision with `aim`, `touches`, and as cover).
- `parts`: physics parts, indexes into a part table `oe` (cap ~9000, `se = 9e3`). A part is `{kind: 'trunk' | ..., a, b, rest, rot0, id, ...}`. Trunks are segments of a curve `le()` built from `u_(p_(...))` with `amount` and `grain`; the curve is sampled at 80 points (`o.getPointAt(e/80)`).
- A state machine: `stand` -> `fall` -> `lying` -> `logs` (`me`, `ue`), and the `treesDown` count is the number in `!== stand`.

### 7.2 Felling

The fell path is `de(...)`, `me(...)`, and the state update at lines 15060-15087:

- `cleave` and `blast` pass trees to the scripted fall: `me(tree, velocityFn)` sets state `fall` with a pivot, a max angle, a lift (`i.lift`), and a lean direction. The fall is animated with `a^2.4` easing and then a bounce `exp(-5o)|sin(10o)|`.
- On impact (`i.hit`), the tree's `strip` (how much bark/leaves are shed) jumps, 34 dust puffs are spawned along the trunk, and a 150 N-ish force pushes each part.
- When the tree reaches `lying`, every trunk part becomes a physics body (`setFixed(false)`) and the clumps are removed (`clumps.length = 0`), so it becomes "logs" (`state logs`). The part `n.k` (body index) is set to `V[n.k] = 1`.
- A tree can be "cut" with `cut(...)` (the stump), which keeps a `stump` set so the base stays.

### 7.3 Fire and burn

Fire is per-tree and per-cell (section 5 of this report and the fire sim at 12000-12030):

- `burning` (0..1), `burnt` (0..1, char), `frost` (0..1), `warm` (accumulated heat).
- A tree ignites when its neighbour cells' heat is above 0.6 for a while: `warm += t` while the max heat around the trunk is >0.6, else `warm -= t*0.5`. When `warm > 1.6`, `burning = 1`.
- While burning: `burnt += dt/11` (a tree chars over ~11 s), with a 60%-per-second chance per step of dropping an ember at a random point within `0.8 * r`. Frost above 0.5 extinguishes it.
- At `burnt = 1`, `burning` decays by `t*0.4`.
- Leaves shed in order: the shader (10263-10281) uses `burnt` to drop the outer leaves first.

### 7.4 Regrowth

Trees do not regrow as objects. The tree state is reset via `reset()` (line 15048) and `renew()` (the "Reset the meadow" path). The ground regrows grass through `regrow` (section 6.5). There is no tree regeneration timer found in the source; the regrowth is only of grass.

---

## 8. Fire grid

The fire simulation (`jv`, lines ~11990-12070) is a 256 x 256 grid with arrays `heat, fuel, reach, active (set), kind`:

- `ignite(x, z, r, power)` adds heat and fuel. `kindle(tree)` sets `burning = 1` on a tree (if not burnt >0.9 and not frosted >0.5).
- Each step, active cells spread heat to the 8 neighbours (`kv` = 8 directions), with `fuel` consumed. `fan(x, z, dx, dz, r)` pushes the fire along the wind (wind direction `n*t` from the fan call, line 11977).
- Cells with `heat > 0` are added to `active` and to the snapshot set (section 4). Cells with `u[e] > .1 && random < r*a` spawn an ember via `s.push`.
- `quench(x, z, r)` zeroes heat and fuel in the disc and removes them from the active set. Returns the count.
- `near(x, z, r)` returns a 0-1 measure of fire nearby, used for the crackle sound level (`Pe` in the audio, line 16495).
- `lamps()` returns up to two light positions for fire glow.

Fire does not touch the physics: it changes trees and ground grass/char only. Pieces (walls) do not burn.

---

## 9. Performance tricks

- **Fixed-size pools** for particles (9000/5000/7000) with random thinning above 5000 live particles.
- **Cluster freezing:** only awake clusters are simulated. Frozen clusters cost nothing per step and are not uploaded.
- **Dirty-range upload:** `Ue()` writes only changed instances; `addUpdateRange` uploads contiguous ranges. Thresholds of `2e-5` avoid churn from settled bodies.
- **Joint memory:** `keep`/`recall` avoid re-solving a wall when it wakes; `renew` is a single bulk write.
- **Throttled joint readback:** `readJoints()` is only called when `jointsWanted` (a breakable joint exists); the break check runs on a read result, not every frame.
- **Batch rearm:** `rearm(350)` per frame instead of all at once.
- **Time budget:** the rewind ring is capped at 140 MB; snapshots are taken every 3rd frame for the fire grid and every step for pieces (only changed ones).
- **Fire grid cadence:** `gC = 3` frames between full fire-grid diffs.
- **Spatial hash** for welding (`autoWeld`, cell = 1 m) so structure build is O(n).
- **Settling:** a structure is built by running the solver for up to 1200 settle passes with a progress callback (`Raising the walls`, line ~14736), then loads are recorded, then the joint strengths are armed. This happens once at load, not during play.
- **Tree fall** is scripted (`me`) rather than simulated until it lands, so the fall is cheap and predictable.
- **Level of detail:** the `LOD` class in the bundle is three.js's built-in (line 844); the game does not appear to have its own LOD for pieces. Tree clumps are culled by `burnt > 0.9`.
- **Instancing:** all pieces are one `InstancedMesh` (`E.instanceMatrix`), with a `E.count` set to the piece count.
- **Speed clamp:** `h.maxSubsteps = 2` and `iterations: 12`, `dt = 1/60` (line 14736), so the solver runs at most 2 substeps per frame.

---

## 10. GPU solver (the `voxel` module)

`voxel-BcC6z-Mk.lines.js` is a shared WebGPU chunk imported by the main bundle (and by `raycast-upVBO-W-` and the SDF bridge). It is not voxel terrain. It contains:

- **WGSL constraint solver** for an AVBD-style (augmented vertex block descent) 2D and 3D rigid-body solver. Comments say "Shared by every 2D module (layout.ts)" and "(avbd3d/gpu/layout.ts)".
- **Joints:** `T_JOINT = 1`, `T_SPRING = 2`, `T_MOTOR = 3`. Each joint row has a penalty `pen` (stiffness parameter k), dual variable `lam`, and `stiff` (material stiffness). `PENALTY_MIN = 1`, `PENALTY_MAX = 1e9`, `HARD = 1e30` marks a hard constraint row.
- **Fracture:** a joint row whose force `lam` exceeds its `fracture` threshold is disabled. The relevant code (solver, around line 13570-13600 of the main bundle) reads `lamLin.w` (the linear fracture slot) and `lamAng`. `fractureLinear` selects whether the linear limit is an absolute force or a fraction.
- **Yield (plastic bend):** when an angle lock is asked to carry more than `yieldForce` but less than fracture, the bend becomes the new rest (`rest` updated), the carried force is clipped to yield, and the joint keeps bending. This is what makes timber and steel bend before breaking (`breakBend` caps how far). Section 1.5 lists the per-kind values.
- **Colouring:** `C_NUM_COLORS`, `MAX_COLORS = 64`, `COLOR_WG = 256`. Constraints are graph-coloured so that same-colour constraints can be solved in parallel (`hash32` is the priority, the same as the CPU colouring). An overflow list handles constraints that do not fit.
- **Contacts:** box-box contact by SAT (separating axis) and clipping, with `MAX_CONTACTS` manifold points, feature-keyed for warm starts. `COLLISION_MARGIN = 0.0005`. `STICK_THRESH = 0.01` is the static-friction threshold.
- **Sphere, sail and SDF shapes:** `SHAPE_SPHERE`, `SHAPE_SAIL`, and an SDF contact for rolling analytic bodies.
- **Pivot floor:** `PIVOT_FLOOR` sets a minimum for LDLT pivots.

Why it matters for destruction: the GPU solver does the fracture and yield decisions in the constraint step, so the CPU only sees broken flags (readback in `readJoints`), keeping the per-frame work on the GPU.

`raycast-upVBO-W-.lines.js` is a GPU ray-cast compute shader: `nearest` and `owner` passes over all bodies, using `atomicMin` on the hit distance bits and then an owner pass. It is used for aiming (line 15110 `ray` has a CPU version too).

---

## 11. The voxel module, in one line

It is the shared physics/GPU library (AVBD solver, contacts, colouring, joints with fracture and yield, SDF shapes, raycast helpers). Nothing in it is a voxel grid. The game's own "grid" for terrain and fire is the 512x512 height/cover texture and the 256x256 fire grid described above.

---

## 12. Key constants (quick reference)

- Piece/weld: `Og = 0.012` (weld tolerance), `kg = 0.02` (min face overlap), global weld strength `0.6`, dt `1/60`, max substeps 2, iterations 12, gravity ramp 30 steps, settle 90 steps.
- Clusters: min 6 pieces to freeze as a group, wake pad `0.6 * max(size)`.
- Holds: `holdAbout` two-hop hold, `ve = 4 + ye` seconds, `rearm(350)` per frame, `Ae = 1.6`.
- Joint memory: 40 floats per joint.
- Terrain: 512 cells, 256 m, 0.5 m per cell; `dig` rim zone 2.4 r; grass cutoff `smoothstep(0.15, 0.6)`.
- Fire: 256 cells, 1 m per cell; tree char `dt/11`; ignite warm threshold 0.6 then 1.6.
- Particles: pools 9000 / 5000 / 7000, soft drop above 5000 live.
- Rewind: budget 140 MB, snapshot change threshold `4e-4`, fire diff every 3 frames, 30 (mC).
- Blast launch: `7 + 12*closeness` m/s outward, 3-10 m/s up; starfall `blast(7.5, 2.2)` plus `heave(7.2, 26 sods, 56 clods)`; fireball `blast(17, 3.4)`.

---

## 13. Ideas to borrow (for Arena Game)

1. **Weld-based structures with a load-derived break strength.** Measure each joint's load during a settle and set its break threshold relative to it (`max(floor, margin*load)`). This gives walls that stand under their own weight and break only under extra force.
2. **Cluster sleep with bounds.** Group connected loose pieces, freeze whole clusters, and wake them when a sphere touches their box. Save the joint state on sleep and restore it on wake.
3. **Scripted-then-release motion.** `blast`, `orbit`, `twist` and `cleave` move pieces with a kinematic script and hand them to physics with the current velocity. This gives spell-shaped motion that still ends in real physics.
4. **Hold-then-rearm.** After a break, neighbours are made rigid for a few seconds and then strengthened back in batches. This stops one hit from cascading through the whole structure.
5. **Delta snapshots for rewind.** Record only changed pieces and changed grid cells, with a byte budget.
6. **Grid for fire and dig.** A small heat/fuel grid and a height grid with cheap per-cell updates work well and are cheap to rewind.
7. **Soft particle caps.** Drop spawns randomly above a live count instead of hard-capping.

Caveats for porting: the game uses a WebGPU physics solver with a 60 Hz fixed step, so the ideas map to Godot's Jolt physics as joints (`Generic6DOFJoint3D` with a break threshold via `ProcessJoint`-style checks) and sleeping bodies (`can_sleep`/`sleeping`). Godot does not give the same GPU joint-buffer access, so the "keep/recall" joint memory would need to be re-implemented by saving joint parameters in GDScript.

---

## 14. Gaps and limits

- The GPU joint buffer and the rewind do not share state: rewind restores poses and fire/tree state, not weld break states.
- Tree regrowth is not implemented as an object process; only grass regrows.
- The `ruin` object's `hit` function that applies damage impulses is only partly read; the exact radius and force fall-off curve were not traced line by line.
- Line numbers near 15300-15500 (the spell visual code) and the full colossus body were not read in depth.
