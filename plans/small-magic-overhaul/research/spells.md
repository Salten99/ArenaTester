# Small Magic: spell analysis for game-feel study

Source: `C:/Users/samue/AppData/Local/Temp/claude/s/951245203355/scratchpad/smallmagic_src/index-CWAOilRt.lines.js` (minified three.js bundle, read-only). Line numbers refer to that file. Names are minified; they are mapped below from the surrounding code and the spell's own comments (for example "The Cleave's seam", "cleave.js").

Coverage note: the cleave module (the most detailed one, with comments) is read in full. Time, singularity (the hole), explosion (the blast), tornado (the twister), colossus (the giant) and the arcana (starfall, seekers, dome) are read at the level of their hold/release logic and their constants. Frost, fire, wind and growth are read from the controller branches only. Where a detail was not traced, it is marked "not traced".

## 0. Architecture map

- **Spell book / list** (line 15947): `oC` is the spell array. Each entry has `key`, `name`, `colour`, `pour` (a ground-pour spell: frost and growth), `sides` (the polygon count used for the emblem and the selection wheel) and optional flags `sandbox` (colossus, only if the `?colossus` URL flag is set), `art:!1` (starfall, seekers, dome have no art).
- Keys: `sC` (line 15947) maps `Digit1..Digit0, Minus, Equal` to slots 0-11. Mouse wheel steps through the list (`h.addEventListener('wheel', ...)`). Slot changes go through `V(e)` (the select function), which cancels any in-progress spell of the old slot (`u.end()` for time, `s.cancel()` for explosion, `c.release()` for singularity, `l.release()` for tornado, `d.cancel()` for cleave, `f.clear()` for colossus).
- **Controller** `lC` (line 15948 onward). Its signature is `{world, air, fx, fire, staff, beam, ruin, blast, hole, twister, time, cleave, giant, camera, walker, dom, onSelect, boss}`. Its `update(t, h)` (about line 15990) runs one branch per spell key. `t` is the scaled frame time and `h` the real frame time. Every branch sets three shared values:
  - `se` the staff glow/brightness (the staff uniform `v.uSeal` and the light `se`)
  - `ce` the "circle" (the reticle or seal intensity)
  - `ue`/`le` the target point and its seal strength
  Cooldown is `N` (set to 2.5 to 3 after most big spells, 0.4 after a reset). A spell press is `A`, its "held" flag. `j` counts hold time (`j += t` while held, capped at 1.75 by the sub-timer) and `de = clamp((j-0.25)/1.1)` is the normalised charge used by fire and frost.
- **Spell feel bus**: `o?.(name, payload)` (the `heard` hook) is how the spells speak to the audio layer. It appears as `heard:(e,t)=>U?.(e,t)` (line 15974) and in the arcana as `c.heard?.('fireThrow', {charge})`, `'windThrow'`, `'fireBurst'`. The audio side is at line 16503 onward (for example `else if(e===\`cleave\`){if(t.what===\`draw\`){...H(\`glint\`,...)`), and the time-stop side at 16572 (`t===\`stop\``) which plays stop, back and go cues.
- **Pace** (the global time scale): at line 18886 the controller multiplies the paces of every module together: `n = jO.pace * vO.pace * yO.pace * xO.pace * wO.pace * CO.pace`. The last few are the world (`jO`), the cleave (`vO`... see below), the singularity (`yO`), the time stop (`xO`), the explosion (`wO`) and the colossus (`CO`). Everything that moves in the world is multiplied by `n` (line 18889 `YD.update(e*(wO?.pace??1),a)`). That is the whole slow-motion system: each spell returns a pace of 0 to 1, and the product decides how fast the world runs.
- **Camera** and **shake** are combined at line 18886 too: `r = xO.back` (the time-rewind amount) and `i = qD.fov + yO.fov + ... + 9*sin(pi*min(1, GO.t/kT.dash.takes))` (the FOV sum, with a small kick from the dash).

## 1. Cleave (line 18297 to 18446, controller hooks at 16003 and 18694)

This is the spell the user singled out ("the slice mechanic"). It is the richest in feel, so it gets the most detail.

### 1.1 Constants (line 18296)

```
cE = 95       reach (world units from the eye to the far end of the cut)
lE = 6        distance the cut's line is drawn in front of the eye (the drawing plane)
uE = 0.078    half-width of the seam ribbon
dE = 0.07     minimum sweep (radians) before a release counts as a strike
fE = 1/30     one "frame" of the write animation (30 frames per second)
pE.write = 3 frames, duo = 5, flash = 6, dark = 10, flash2 = 11, back = 13, still = 14, rings = 14 (all times in frames)
mE = 1.2      seam glow duration (seconds)
hE = 0.45     glow fade time
gE = 0.07     glow base
_E = 0.9      flare duration
vE = 0.16     floor of the pace after the strike
yE = 0.8      start of the recovery curve (seconds)
bE = 0.45     length of the recovery curve
xE = 14, SE = 15  FOV pulls (aim and strike)
```

### 1.2 Input pattern: hold, aim, draw, release

The cleave is the only spell that uses a **hold-and-sweep** pattern, with three phases:

1. **Aim (`C === 'aim'`)**. Pressing the button while the spell is idle starts aim (line 18422 in `hold`). The camera stops moving, and `H` (the steer offset) is set to zero. `steer(dx, dy)` is only allowed in aim and draw (line 18417). It clamps the offset to 0.92 of the horizontal half-FOV and 0.88 of the vertical half-FOV (`r*0.92` and `n*0.88`). The reticle is a glow sprite (`re`, a radial gradient with a small cross, lines 18407 to 18420) placed `lE = 6` units ahead of the eye. `pace` during aim is `1 - 0.95*min(1, ae/0.22)^0.6`: time falls to about 5 percent speed within 0.22 seconds (`ae` is the time since aim began). The `focus` value (`N.focus`) rises to 0.62 over 0.2 seconds, which the shader uses to darken and focus the scene.

2. **Draw (`C === 'draw'`)**. A second press (while in aim) starts the draw (line 18422: `r && C==='aim' && (C='draw', ...)`). The start direction is stored in `m`, and the line is recorded as an array `q` of unit vectors. While the button is held, every frame adds a point if the angle has changed by more than 0.006 rad (about 0.34 degrees), up to 400 points. The line is drawn in world space as a ribbon (`J(uE)`, a 65-segment strip, see 18375 to 18385). The `charge` getter is `min(1, |sweep|/0.8)`. The sweep `T` is the signed angle the line has covered from its start.

   Draw keeps time nearly frozen: `pace` during draw is the same formula as aim. The staff glows at `se = 1.1 + 0.8*charge` and sparks come off the staff (`n.spawn({kind:3, ...})`, 30 per second times the charge).

3. **Release (`C === 'strike'`)**. Releasing the button with `|T| >= dE` (0.07 rad) commits the cut. Otherwise the spell cancels to aim (`C='aim'`, sound `cancel`). On commit (line 18422) `C` becomes `'strike'`, `w = 0` (strike time) and the sound `release` is sent with the span. Note that `hold` also accepts a `strike()` call from outside (line 18440) so that Colossus can trigger it through the same path.

### 1.3 The strike timeline (`w` = strike time, seconds; the `pE` marks are in frames)

| Time (frames) | Seconds | What happens |
|---|---|---|
| 0 to 3 (`write`) | 0 to 0.1 | Seam written: `N.circle=1`, `N.written = w/(write - 0.5*fE)`. The seam ribbon draws itself from the start to the end of the sweep (`uSurge` is the charge front). The pace is `0` (line 18438 `C==='strike'&&w<pE.duo ? 0`), so time is fully frozen. |
| 3 to 5 (`duo`) | 0.1 to 0.167 | Still frozen (pace 0). Circle state 2. |
| 5 to 6 (`flash`) | 0.167 to 0.2 | Pace 0.3 (`w < pE.still`). `N.mode=2`, a flash of light. |
| 6 to 10 (`dark`) | 0.2 to 0.33 | Pace recovers gently. `N.mode=3` (darkness). The cut is applied at 5 frames (`n >= pE.duo && !D` calls `fe()`, the world cut, line 18438). |
| 10 to 11 (`flash2`) | 0.33 to 0.37 | `N.mode=2` again, `N.k = 1.1`. |
| 11 to 13 (`back`) | 0.37 to 0.43 | `N.mode=4` (the "back" or reveal state), with `N.k` 0.35 or 0.72. |
| 13 to 14 (`rings`) | 0.43 to 0.47 | Rings: `ne(1)` (the `ee` power list) is called once `P` is less than zero, starting the ring burst. |
| 14 + 0.4 seconds | 0.47 to 0.87 | `C = 'idle'` (line 18440). |

Pace after the strike (the getter, line 18421): `j >= 0 && j < 1.25 ? vE + 0.84*((j-yE)/bE)^2 : 1`, where `j` is the post-strike timer (reset to 0 by the controller, and cleared at 1.75 seconds). So the world's speed comes back on a curve: 0.16 at the start, then rising quadratically to full speed.

### 1.4 The cut itself (`fe()`, line 18384 to 18392)

When the strike passes the duo frame, `fe()` runs once:

- It sets the shader uniforms of the seam: `uCut` (the cutting plane, normal `i` and offset), `uCutO` (origin and reach 95), `uCutA` and `uCutB` (the two edge directions of the sweep), and `E = mE = 1.2` (glow timer), `F = 1` (haze).
- It finds the reach from the aim point (`t.aim(g, a, cE)`), clamps it to 9 to 55 units (`l = min(55, max(9, hit or dist))`), and writes the rings' origin and the seam's centre (`N.C`, `N.M`, `N.D`).
- It calls `n.cleave({eye, n, e1, e2, theta, reach, slide})` on the world (the world's `cleave`, line 15218). That returns `{welds, pieces, trees}`: the counts of mesh faces welded, pieces split off, and trees cut. These go into `le` (the stats), which the rest of the game reads.
- It scans 121 sample points along the sweep (`ue(e/120, b)`), keeps the ones below the horizon (`b.y <= -0.002`), and asks `t.aim` for ground hits. Each ground hit: `t.mark(...)` (a scorch/cut mark, radius 0.35 + 0.004*dist), plus three grass chips (`kind:4`, colour `[0.42,0.6,0.16]`, gravity -4), plus one dust puff (`kind:3`, colour `[1,0.85,0.5]`). Every third sample gets this (`e%3==0`).
- It collects the ground samples `S` and calls `t.gash(w, 1.2, 1.5)` (terrain gash), and when there are more than one, `n.heave(...)` on every fourth point (sods 1, clods 2, power 0.5). So the ground physically lifts along the cut.
- If the world has no cap (`t.cap` returns false) the cut is also applied as digs. `ce` is set to a hit record `{what:'hit', welds, pieces, trees, ground, p}`. The controller reads this on the next frame and sends the `hit` sound (`o?.('cleave', ce)` at line 18438, when `n >= pE.dark`).

### 1.5 The rings and the "eye" (`B()`, `V()`, lines 18355 to 18372)

`B()` (called when `P >= 0.1`, the burst) snapshots the trees within 170 units of the cut centre (`R.trees`, each with its distance) and calls `n.flatten(R, 13)` (terrain flatten). `V(e)` runs the ring each frame:

- The ring radius grows as `R.R += (45 + 330*exp(-3.2*age))*e`. So it starts at 375 units per second and slows to 45 units per second. The strength is `R.P = max(0, 1 - R.R/190)`, and the ring dies at 190 units.
- Trees: a tree inside the radius is shaken (`tree.shake = 1`) and bent for 1.6 seconds weighted by how close it is. Tree clumps are thrown outward as leaves: 70 to 260 per tree, velocity 22 to 62 units per second.
- The ring carries dust (`kind:2`, 1.1 by 4.6 size, alpha 0.2, drag 1.3, 45 percent of the time per particle) and grass streaks (`kind:4`, colour green, gravity -5). The count per frame is `260*(R-i)/3*(R/20+0.5)*(0.35+0.65*P)`, capped at 170.
- The **eye** (the moment the ring first reaches the camera, `R.eye`) fires `ne(4.2*e)` (a big power pulse in the `ee` list), `I = 2.4*e` (camera shake) and `L = 1` (a jolt). `e` is clamped between 0.4 and 1, and falls with distance from the eye.
- `n.puff(R, i, R.R, 42, 120)` is a call into the world for dust.

Shake and jolt: `I` (the shake amplitude) decays with `exp(-1.7*t)`, `L` (the jolt) with `exp(-5*t)`, and the jolt is a random vector (`G`) updated 30 times a second (lines 18394 to 18396). The spell also contributes `B` (the "shake" getter `get shake(){return I}`) to the camera. The flare (`F`) decays at 0.7 per second; `N.haze = F*F`.

### 1.6 Hit on the duel opponent (line 18694, boss `W`)

`cleave()` on the duel boss (the `W` object in the duel setup, around line 18690) hits when the boss is within 55 units, in front of the walker (`n.dot(i) > 0.6`, a 53-degree cone), and it applies `W.hit(e, 2, 260, 'cleave')`: 2 damage, flash 260 (the impact power used for the flash). `hit(e,t,n,r)` (line 18689) subtracts `n` from the boss's `hp`, sets its `flash` to `min(1, flash + min(0.6, n/60))`, and sets a slow of 0.6 for `frost` or `hole` and a stagger of 0.7 for `wind`. Cleave does not set slow or stagger.

### 1.7 Visuals and audio

- **Seam**: a shader ribbon (`f` material, lines 18297 to 18350). The body is `mix(0.08, 1, smoothstep(0,0.32,u))`, a bead pattern `pow(0.5+0.5*sin(u*30-uT*34), 10)` runs toward the staff, a white heart and a gold rim, and a shade rim of 0.6. The surge (`uSurge`) makes the part of the seam behind the charge front thin and white-hot (`col*3.2`).
- **Runes**: `uCount` = `max(4, round(|T|/(uE*2.6)))` runes along the line, sampled from the rune atlas (`tRunes`, a 8 by 4 grid) and lit at `uFlare`.
- **Staff**: staff glow is `se` (1.1 + 0.8*charge in draw, 1.6 at strike, 1.1 in aim). The staff tip gets `ce` (0.25 aim, 0.3 draw, 1 strike).
- **Sparks**: in draw, `kind:3` particles, rate 30 * h per second, lifetime 0.25 to 0.45 s, size [0.06, 0.02], colour warm white.
- **Sounds**: `o?.('cleave', {what:'aim'})` (aim starts), `{what:'draw'}` (draw starts), `{what:'release', span}` (commit), `{what:'cancel'}`, and the hit payload `ce`. The audio side (line 16503) handles `draw` with a "glint" (a short high sound, gain 0.3, rate 1.05) which is stopped at the release.
- **Rings**: a separate ring shader (`re`) on the sheet, plus `ne(...)` pulses (`ee` power list, decaying with `exp(-5.5*t)`, drives the `glare` light).
- **Time stop cue**: the cleave's time stop is the same freeze as the Time spell. The stop is not drawn by the cleave module itself.

### 1.8 Summary of cleave timings

- Aim to draw: at least 0.07 rad of sweep (`dE`). Full charge at 0.8 rad (`charge` reaches 1).
- Time frozen (pace 0) from release until 0.1 s (`w < duo`), then 0.3 pace until 0.2 s, then the recovery curve over 0.45 s.
- Cut applied at 0.167 s.
- Ring starts at 0.43 s, a burst at 0.1 s (`P` cycle).
- Cooldown: `N` is not set by the cleave itself; the reset happens on release, and the controller sets `P = 1.5`, `N = 0.9` on strike (line 16010: `P=1.5, N=.9`).

## 2. Time (line 16628 to 16800)

### 2.1 Input

- **Press** (`hold(e,...)` rising edge, line 16768): when idle, `Ee(n, r)` starts it. It records the walker's position and the camera's eye, scatters 900 motes around the centre within 1.2 to 23 units (`le`/`ue` buffers), and sets phase `still`. The shader `J` draws the motes as points (`uTall = 720`, size `720*(0.03+0.06*seed^2)/max(0.6, depth)`).
- **Hold**: while held, `te` (hold timer) grows by `t`. After 0.22 s of holding (0.5 s if it was started from a new press, `ne`) the phase becomes `back` and the replay starts (`Te.push('back')`, sound `back`).
- **Release**: if the phase was `back` it goes to `still` (no replay). If it was `still` with nothing to replay and no `re`, `oe()` (the "go" action) runs, playing `go`.
- **Press again** while holding `back` (the `end()` method) lets it go early.

### 2.2 What it does

- Time is frozen (`pace` getter returns `+(V === 'idle')`, so 1 when idle and 0 otherwise). Every module multiplies its pace by this, so the whole world stops.
- The Time spell keeps a **history** of the world: `g` is a list of entries with `t` (time) and `dt` (step). `after(e)` (line 16779) records a new entry every `1/mC` = 1/30 second (`mC = 30`, the history rate). The cap of the history is `hC = 14e7` bytes (`bytes` getter).
- In `back`, `U` (the rewind speed) is `0.6 + 2.6*min(1, G/3.5)^1.5`, so the rewind accelerates over 3.5 seconds of holding. It steps back through the history at that rate (`b -= t`), replays `ie(e,H)` to interpolate, and pops entries that have been passed (`ae(g.pop())`).
- `forget(e=2.5)` clears the history (`g = []`), with `x = e`. The `end()` path plays `go`.
- Visuals: the screen goes dark (`ye*0.86`, which fades at 9/s in and 3.5/s out) with a tint `[0.4+0.2c, 0.47+0.02c, 0.62-0.32c]` (blue, turning gold when rewinding: `Ce` fades toward 1 in `back`). `Se` is a white flash of 0.35 that decays at 4/s. `xe` is a shock ring that expands at 150 units/s and stops at 90 units (`shockR`, `shockP`). `_e` (wave) goes from 0 to 9 at 3.4/s, with the ring pulse at 1.5. `ge` (ink) is set to 0.09 at the start and decays at 1/s, used as an ink-spread shader term. `he` (streak) becomes 0.5+0.17*U during rewind.
- `fe` ("hands") decays by `I*1.15`, `pe` (spin) grows at `I*0.1`, `me` (ripple) grows at 0.75 in rewind. These drive the motes' orbit and the ripple shader.
- Sounds: `heard()` returns a queue of `stop`, `back`, `still`, `go`.

### 2.3 Feel notes

- The freeze is total (pace 0) but the camera and HUD keep moving (`pace` is only multiplied into the world update). That is why the time stop reads as "the world stopped while you move".
- The rewind is not a reverse of time for the player: the player's own movement is not rewound (the controller only clears the spell's own projectile arrays `T`, `E`, `re.reset()` at phase `back`, line 15999).

## 3. Explosion (`blast`, line 15380 to 15560)

### 3.1 Input: hold until it goes off by itself

- Press with `A && N <= 0 && !s.busy`: the staff aims a point 45 units out along the look direction (or the hit point). If that point is closer than 16 units, it is pushed to 16. Then `s.begin(t)` (phase `gather`). The spell fires on its own with `s.gather(t)` returning true, which happens when `C` (the charge) reaches its cap. So the player does not release; the spell is cast once the charge is full.
- `s.cancel()` (line 15990 release path) if the button is let go before the gather finishes.
- `s.charge` (0 to 1) feeds the staff glow: `se = 2.4 + 0.4*sin(...)`, `ce = 0.4 + 0.6*charge`, `v.uSeal.value.z = 4 + 8*charge`.

### 3.2 Constants (line 15389)

```
jS = [3.5, 7.5, 11.5, 16, 21, 27]   stacking heights of the six "rings" of the blast
MS = [9, 4.8, 7.2, 3.8, 11.5, 3]    radii of each ring
NS = [3, 4, 6, 5, 8, 3]             segment counts per ring
PS = 27                             top height (last of jS)
FS = 2.8                            base radius of the gather rings
IS = 0.25                           duration of the fall lag (seconds)
```

### 3.3 Phases

- **gather** (`S === 'gather'`): `C` rises and the six rings are shown stacked (`i = 4 + 8*C` is the column width, `5 + 3*C` the height). It sends `kind:7` sparks inward, `kind:1` ember streaks inward (`c(20+130*C)`), `kind:3` ember dust at ground height and, once `C` is near full, a double flash of `kind:6` (orange then white). Light: `p.set(...)` with power `0.6*C*C` and a point of light `x` of power `0.55*C` (radius 45). Shake `A = 0.1*C*C*o` (scaled by distance from the player: `o = max(0, 1 - dist/110)`).
- **fall** (`S === 'fall'`): the rings drop onto the centre over `IS = 0.25` seconds (`w += e`). Each ring's offset is `(w - (1 - jS[t]/PS)*IS)/0.12`, so the top ring lands first. On landing (`e > 0`), each ring flashes white (`s = 1`), brightens and expands by `1 + 0.6*e`. `L()` (line 15545 region) is called when `w >= 0.25`, the actual detonation, which also gives the impact light (`x`, radius 45, power 0.55). The fall dust and ember streaks are emitted per frame.
- **boom** (`S === 'boom'`): `E` (boom time) and `T` (its frame clock). The first 0.14 seconds have a sharp shake `j = 0.04`, flipping sign at 0.07 s (`k = ±1`). After that `j = 1 - 0.96*exp(-5*(T-0.14))` (a long fade). The fireball is `l = 2 + 12*(1-exp(-3.5E)) + 0.9E` (height of the fireball), `v = 0.45*l + 3.6*max(E-0.35,0)^1.15` (rise). The blast wave `M` expands at `60*exp(-0.9E)+12` units per second and dies at 90 units; `N = max(0, 1 - M/90)` is its strength and it is sent to the terrain as `uShock` (radius M, strength 2.6N).
- **Trees**: as the wave reaches each tree (`b` list, within 44 units of the centre), trees within 13 units burn and go frost-free (`frost=0`, `burnt=0.7`, `burning=1`, and `I(i, 130, true)` i.e. fully fell and burn); trees between 13 and 44 units are shaken (`shake=1`) and set alight if within 24 units (`r.kindle(i)`).
- **Aftermath**: dust rain (`kind:2`, colour dark brown-grey at alpha 0.5, 9 per frame for 2.2 to 3.7 s), dark soot `kind:2` between 4.5 and 16 seconds, and grass streaks flung outward. Then `S = 'idle'` at `E > 16`.
- `busy` is `fall || (boom && E < 7)`; `shake` is `A`; `brand` is the scorch mark for 8 seconds after the blast.

### 3.4 Damage and feel

- Damage to the world: trees, grass and the terrain shock. Damage to the duel boss is not applied by the explosion branch itself (no `_.hit` call in the explosion path of the controller at line 16016-16022; the controller only drives `s` and the light). Not traced further: whether the shock wave reaches the boss through `R`/`uShock` in the world. Treat the explosion as an environment spell in this build.
- Feel: a three-stage build (gather with stacking rings and inward sparks, fall with per-ring lag, boom with a 0.14 s sharp shake and a long decaying shake), a light flash that lasts 0.2 s, and the pace is `j`, the boom's own slow-motion (`get pace(){return j}`, where `j` is 0.04 at the start of boom then recovers to 1 by 0.14 s).

## 4. Singularity (the "hole", line 15562 to 15656)

### 4.1 Input: hold to open, release to shut

- Press (`!R && (R || !c.busy)`): `c.begin(t, p.position)` (line 15640) places the centre `b` at the aim point raised by `RS = 13` units (`b.copy(e).setY(e.y + RS)`), sets the phase to `open` and tilts the hole's disc to face the walker (the tilt angle is `max(-0.6, min(0, 0.13 - atan2(dy, dist)))`).
- Hold: `hold(e)` adds `e` to `A` and returns true once `A >= HS = 11` (line 15642). So the hole needs 11 seconds of holding before the controller treats it as "grip" and lets it be released with effect. While it is open, `_.hit(c.centre, c.reach*0.7, 60*t, 'hole')` runs every frame (60 damage per second times the scaled dt, radius 0.7 times reach), and it sets the hole's slow tag so that enemies get the 0.6 slow (`_.hit` `r === 'hole'` gives `C.slow = 0.6`, line 18689).
- Release: `c.release()` sets phase `shut` (line 15642), `M = 0`, `I = F` (radius at shut). The controller sets `N = 3` (cooldown) and `P = 1.3`.
- Cap: `grip` is `D` (0 to 1) and `closing` is `O` (the shut progress).

### 4.2 Constants

```
RS = 13      height of the centre above the aim point
zS = 2.7     not traced in detail (a radius scale)
BS = 1.35    not traced in detail (a power scale)
VS = 4.4     reach = radius * VS (the damage radius is 4.4 times the visual radius)
HS = 11      hold time before the grip takes (seconds)
US = 0.55    not traced in detail (a blur/closing rate)
GS = 34      not traced in detail (a tree-bending radius, distance check `Math.hypot(...) < 40`)
```

### 4.3 Effects

- The hole draws in what is near: the terrain gravity well (`o.uHole` in the world, not traced), the `ground` value `x` (the ground height), and a light (`S`, `light:S`) with `power` and `radius`.
- `burst` phase: the hole throws out (`k === 'burst'`), with `shockR = W` and `shockP = G`, and it gives back the shape it pulled up. On burst, `power` goes to 0 (`get power(){return k==='burst'?0:L}`).
- Trees within 40 units are shaken and "treeChanged" (line 15657 region: `n.shake = 1`).
- Sounds: the controller sends the hold and release through the `heard` path. Not traced in detail.
- `fov` (`H`) and `blur` (`U`) are visual: the FOV pulls in during the hold and the image blurs toward the centre (`get blur`, `get fov`).

Feel: the spell is a 11-second commitment with a visible build-up (the grip) and a shut-and-throw. The slow (0.6) on the boss while it is open is the only direct gameplay effect on enemies.

## 5. Tornado (`twister`, line 15590 to 15656 and controller line 16000 to 16002)

### 5.1 Input

- Press `A && N <= 0 && (z || !l.busy)`: aim the staff. The whirl's anchor `n` is the aim point, 40 units out if nothing is hit, or the tree distance, and at least 16 units from the player (`Math.hypot(...) < 16` is pushed out to 16 units along the look direction). The ground height is sampled. `z || (z = true, l.begin(n))` starts it (phase `gather`/`live`).
- `l.steer(n, t)` moves the whirl's anchor with the staff's aim. It returns true when the whirl has reached the steer limit, which calls `l.release()` and sets `N = 2.5`.
- Hold (`z`): while `z` is true, `l.down` and `_.hit(l.base, 9, 45*t, 'twister')` (9 radius, 45 damage per second times dt). The staff glow is `se = 1.2 + 0.15*sin(12*now)`, `ce = 0.25`, the seal is on at 8 (`v.uSeal.value.z = 8`).
- Release (`else` branch): `z = false`, `l.release()`, `N = 2.5`.

### 5.2 What it does

- The whirl is a moving column that is steered by the staff. It sucks up trees (`clumps`) and grass in its path and carries them around. The damage is 45 per second within 9 units of its base while it is "down" (touching the ground).
- Not traced: the exact particle systems in `WS` (lines 15590 to 15650 and the `FE` module at 18447 for the visual column). The `WS` module has its own `hold` (`begin(e)` and `steer(e,t)`) and the visual constants `C = { pull: 0, swirl: 0.8, kill: 1, range: 36 }` (line 15606). So the whirl pulls within 36 units, with a swirl of 0.8 and a kill factor of 1.

### 5.3 Feel

- Tornado's time-slow: none in its own pace. It only sets `j = 0` and the staff glow.
- The cooldown after release is 2.5 seconds.

## 6. Colossus (`giant`, line 15800 to 15850 and 18447 to 18587)

- Sandbox only: the spell is filtered out unless the `?colossus` URL flag is set (`.filter(e=>e.key!==\`colossus\`||aC)`, line 15947).
- Hold: `f.hold(A && (N <= 0 || f.busy), m.feet, m.yaw)`. The giant begins in phase `gather` (`begin(e)` at line 15836), then `grows` (a height ramp, `O`), `strikes` and `lifts`. The release sets `E = 'lift'` (line 15836 `release`).
- Charge: `f.charge > 0` gives `se = 1.3 + 1.3*charge`, `ce = 0.35 + 0.65*charge`. `f.aiming` sets the seal to 5.5. `f.kick > 1.5` gives `P = 1.7`, `N = 3.2` (the kick shake and cooldown).
- Strike: `f.phase === 'strike'` gives `se = 2.6`, `ce = 1`.
- Feel: the giant's flashes (`B` / `V` flashes) and a "mark" (`G`), with fire and frost levels (`P`, `F`). Full details not traced.

## 7. Arcana: Starfall, Seekers, Fire Dome (line 15864 to 15946)

The arcana module `iC` owns three spells: `tC = ['starfall', 'seekers', 'dome']`. It is built with `{world, fx, fire, ruin, camera, walker, burst, melt, hooks}`. Hooks are `hit`, `touch`, `target`, `dome`, `heard`.

### 7.1 Starfall (charge a circle, release to drop a star)

- Hold: `g.t` (the charge timer) grows by `dt`. The circle's position is the aim point (`g.point`), or 40 units ahead if nothing is hit (`a.none || a.tree`). The hold returns `{power: 1.3 + 1.7*e, circle: 0.35 + 0.65*e, seal: 0.5 + 0.5*e, target, sealZ: 2.2 + 4*e}` where `e = clamp((g.t - 0.15)/1)`. So the staff glow and the seal grow with the hold.
- Release (`g.t > 0`): if the circle had been placed (`g.has && g.t > 0.1`), `b(e)` spawns the star, which falls from 70 units above at a random angle. Its `T = 1.15` seconds, and `big = 0.9 + 0.7*e`. The return value is `{cooldown: 2.6, kick: 1.2}`.
- Impact (`x(e)`): calls `o(i, e.big)` (the burst, which is the controller's `te` fire burst, see below), `r.blast(m, 7.5, 2.2)` (a small explosion), `n.scorch(...)` (a scorch), 46 dust/ember particles (`kind:0`, size 0.6 to 1.4, drag 3), then `c.hit(i, a+2.5, 150+120*big, 'starfall')`, with `a = 1.5 + 2.3*big`. So starfall deals 150 to 270 damage in a radius of about 4 to 7.5 units. `y` (the shake) is set to 1.

### 7.2 Seekers (charge a cloud of small stars, release to fan them out)

- Hold: `_.aim` tracks the point; `_.t` grows; `n = (30 + 40*e)*r` particles per frame, which are `kind:3` stars orbiting the staff tip (radius 0.12 to 0.3). Returns `{power: 1.2 + 1.2*e, circle: 0.3 + 0.5*e}`.
- Release: `S(e, t, n)` spawns `r = 3 + floor(e*3.4)` seekers (3 to 6). Each seeker `f` has a random age `s` in 0 to 6 and a velocity `c` (10 units along the view direction, plus a sine spread of 15 units sideways and a cos spread of 6 plus alternating 4). The `heard('windThrow')` cue is sent at charge 0.3.
- Each seeker `C(i)` (its burst on impact or when it expires): 26 sparks (`kind:1`, gold, gravity -9, size 0.04), 8 white puffs (`kind:0`, 0.35 to 0.8), 1 flame (`kind:6`, 1.6 by 3.2, alpha 0.6) and `c.hit(a, 2.8, 48, 'seeker')`. So each seeker does 48 damage in a 2.8 radius. `y` (shake) is raised to 0.12. The seekers curl in on the eye's aim (`_.aim` / the eye direction, not traced further).
- Cooldown: the return from release is `{cooldown: 2.6, kick: 1.2}` for starfall; seekers' own cooldown is not traced.

### 7.3 Fire Dome (a shield of flame for 6.5 seconds)

- Cast `w()` (called on press, no hold): `v.dome = {x, z, y, t: 0, life: 6.5, R: 8.5, burn: 0, rune: 0}`. A ring of 40 white-to-flame particles at radius 8.5 is spawned (`kind:0`, life 0.7, size 0.7 by 1.6, drag 1). `heard('fireThrow', {charge: 0.4})`. Shake `y = 0.35`.
- Duration 6.5 seconds. While it lasts it burns anything inside 8.5 units (the controller's `dome` branch at line 15990 region and the `g.dome` burn: `n.ignite(...)`, every 0.3 seconds, and `c.hit(p, o.R, 55*e*i, 'dome')`, the damage is 55 per second scaled). It also stops things thrown at the player (the hook `dome`, `C.shield = e` on the duel side at line 18696: `dome(e){C.shield=e}`).
- Returns `{cooldown: 2.6, kick: 1.2}`? No: the dome's own return is not traced. `busy` counts the dome as active (`+!!v.dome`).

## 8. Starfall, Seekers and Dome are arcana; Fire, Frost, Wind, Growth are the element spells

### 8.1 Fire (controller line 16022 to 16028 and `ee`/`te` at 15900)

- Tap (not held, `j == 0`): nothing; a hold starts the charge.
- Hold: `de` (normalised charge) grows. While held the staff glow is `se = 1.3 + 1.7*de`, `ce = 0.35 + 0.65*de`, and a stream of `kind:0` sparks at the staff tip, 24 + 50*de per second. When the ground is hit, the seal target is set (`le = 0.5 + 0.5*de`, seal 1.5 to 4.9).
- Release (`j > 0`): `ee(de, q)` throws the fireball. Its velocity is `36 - 12*de` (speed), a lob (`s.y += o/i*1.6`) so it arcs. `P = 0.6 + 0.6*de` (kick), `N = 0.25` (short cooldown). The fireball is in a list `T` (`{p, v, life, big}`) and is updated elsewhere.
- Impact `te(t, i)` (`fireBurst`): `_.hit(t, 1.5 + 2.3*i + 1, 38 + 62*i, 'fire')` (damage 38 to 100 with radius 3.8 to 5.8). Flame: `70 + 150*i` particles (`kind:0`, size 0.5 to 1.1 scaled by i, life 0.35 to 0.9), 40 + 90*i sparks, 7 + 9*i smoke puffs (`kind:2`, colour dark when not water, wind 1). Two flashes (`kind:6` orange and white). Light `D` (power 1, radius 10 to 20). `o.blast(t, 1.7 + 2.1*i, 1 + 0.9*i)` (the explosion's blast, a smaller one). It ignites the ground (`r.ignite`) and kindles trees within 1.5 + 1.5*i (`r.kindle`).
- Feel: the damage and light scale with the charge; tap is weak, full hold is a big burst.

### 8.2 Frost (`pour`: a continuous stream)

- Hold (`A`): `se = 2.2 + 0.3*sin(14t)`, `ce = 0.7`. The stream is 200 * dt particles per second travelling along the aim, 16 to 22 units, in four kinds (`kind:1` 36%, `kind:3` 24%, `kind:6` 20%, `kind:2` 20%).
- Ground hit (`ue` within `ie`, which is 17 for frost): `e.mark(...)` (ice mark), `_.hit(ue, a, 16*t, 'frost')` (16 damage per second, radius `a` = 1.2 + 4.3*(1 - exp(-0.55*j))). `r.quench(...)` puts out fire and sends mist. Trees within `a*0.7` gain frost (`r.frost += t*0.35`, or 0.7 for the aimed tree).
- Feel: the frost stream grows its radius with hold time.

### 8.3 Wind (`K`, the throw)

- Charge `de`: `se = 1.3 + 1.7*de` etc. The stream is 40*dt*(0.4+de) small `kind:5` streaks at the staff tip (the "air" stream).
- Release: `K(de)` throws the gust. `E.push({x, z, dx, dz, t: 0, life: 1.1 + 0.8e, wide: 4.5 + 4.5e, speed: 22, hit: Set})`. It is a wall of air travelling 22 units per second, with a width `wide` and `hit` set (each enemy hit once). `P = 0.5 + 0.5e` kick, `N = 0.3` cooldown. 26 `kind:5` streaks at 26 units per second are spawned.
- Not traced: the wind's damage and stagger (the `hit` tag `'wind'` gives a stagger of 0.7 on the boss, line 18689), and the wind's own module.

### 8.4 Growth (`pour`)

- Hold: a green stream and, on the ground, `r.quench` and a pour of life. The growth stream spawns `kind:5` (light sparks) and `kind:3` (pollen). It also heals the player; the heal is `heal(e)` (on the duel side at line 18694, `C.you = min(c.you, C.you + e)`). Growth on frost or burnt ground unfreezes it and grows flowers (not traced in full).

## 9. The staff, the beam and the tip

- **Staff tip** `S`: `i.tip(p, S)` (line 15967) puts the staff's visible tip point in world space each frame. Sparks and the controller's aim origin use it.
- **Beam** `a` (the `beam` argument): `_O` (line 18849). Not traced in full, but it is the tendril that connects the staff tip to the aim point while a spell is held. The controller passes it into the spell modules as `beam`.
- **Staff glow** uniforms: `v.uSeal.value.z` (the seal size, read by the shader in the aim ring), `se` (power, which the bloom uses), `ce` (circle, the ring intensity). `t.uSeal` ramps in and out; the same channel is reset to 0 by `V(e)` (the select).

## 10. Spell selection UI

- **Sides polygons**: each spell has a number of sides (`sides`), which is used for its emblem. The emblem is drawn by `SC(e)` (line 16786 region) as an SVG (viewBox -12 -12 24 24) with the paths in `xC[key]`. The path set is per spell, for example fire (a flame), frost (a six-spoke snowflake), wind (three curls), growth (a sprout), explosion (eight spokes and a dot), singularity (a dark disc with thin arcs), time (hourglass), cleave (a diagonal line with a curved stroke).
- **Colours**: each spell has `colour` in `oC` (fire `#ff7a1c`, frost `#9fe6ff`, wind `#dffff0`, growth `#7dff5a`, explosion `#ff4a1c`, singularity `#a06bff`, tornado `#8fe0e4`, time `#ffd98a`, cleave `#fff1c9`, colossus `#ffd27a`, starfall `#ffb347`, seekers `#ffe97a`, dome `#ff5a2a`). The UI uses it as `--c`.
- **Spell book** `ZE` (line 18640): a sheet with a grid of cards (`class="card" data-i`), each with `style="--c: colour"` and the emblem.
- **Descriptions** `YE` (line 18639): short plain-text lines per spell, for example `cleave`: "Hold and sweep a line across the view; let go and time stops, then everything the line crossed comes apart." Each one is the design text to copy for the description of a new spell.
- **Digit keys** `sC` and the number labels `XE` (line 18640): `1`..`0`, `-`, `=`.
- **Hints** (line 18943): help text lists the controls, for example `Cleave: time stops; draw the line, let go to cut`.

## 11. Player movement, camera and boss

- **Walker** (`walker`, `YD`): updated with `YD.update(e*(wO?.pace??1), a)` (line 18889). The walker moves at the scaled dt, so it is slowed by the spells' paces. Movement flags are cleared while the cleave is locked (`CO?.locked` sets move to 0; the cleave's own `locked` getter is `aim || draw`).
- **Dash / double jump / dash up**: the walker's controls (`kT.dash.takes`, the dash timing constant; `GO.t` the dash time) feed the FOV kick at line 18886 (`9*sin(pi*min(1, GO.t/takes))`). Not traced further (the walker module is outside the spell code).
- **Camera**: `JD` is the camera rig; `V` switches views (not traced). The camera FOV is the sum of the spell FOVs (`qD.fov + yO.fov + ...`), so the singularity and the cleave's FOV pulls stack with the base FOV.
- **Boss / duel opponent**: the duel is `UD` (line 17891, `set:'duel'`) with an opponent object `W`/`C`: `hit(e,t,n,r)` (18689) subtracts damage, sets the flash and tags a slow (frost, hole) or stagger (wind); `touch(e,t)` (18690) and `target()` (18692) return the aim point at the body's height `y+5.8`; `dome(e)` sets the shield; `heal(e)` (18694) adds to the player's own hp `C.you`. The boss is a full humanoid (`l` group, `_`) with a head, arms and feet (lines 18660 to 18690). Spells hit it through the hooks: `_?.hit(point, radius, damage, tag)`, which the controller passes as `boss`.
- **Duel-specific**: `cleave()` on the boss (18694) hits within 55 units and inside a 53-degree cone, for 2 damage (small, because the boss's hit points are large; the impact is the flash).

## 12. Ten feel techniques, with numbers

1. **Pace multiplication (the time-slow system)**. Each spell returns a pace from 0 to 1; the world multiplies them together (line 18886). Cleave aim: pace drops to about 0.05 in 0.22 s (`1 - 0.95*min(1, t/0.22)^0.6`). Cleave strike: pace 0 for 0.1 s, 0.3 until 0.2 s, then `0.16 + 0.84*((t-0.8)/0.45)^2`.
2. **Hit-stop by freezing the world, not the player**. Pace 0 during the cut's first 3 frames (0.1 s). The player still turns the camera (the camera is not in the pace product), which makes the freeze feel like "time stopped for everything but you".
3. **Anticipation by phase**. Aim, then draw, then strike, each with its own light, sparks and staff glow (aim `se` 1.1 at `ce` 0.25; draw `se` 1.1 + 0.8*charge; strike `se` 1.6). A player sees the power build before the commit.
4. **Charge as a continuous value**. `charge = min(1, |sweep|/0.8)` (cleave), `de = clamp((j-0.25)/1.1)` (fire, frost, wind, growth). The glow, spark rate, seal size and damage all read the same value, so the feedback is coherent.
5. **Shake and jolt as two separate channels**. Shake `I` decays by `exp(-1.7t)`; jolt `L` decays by `exp(-5t)` and is a random vector re-rolled 30 times per second (`G`, lines 18394 to 18396). The shake is used for the big pulse and the jolt for a crisp hit.
6. **Shock ring with a power curve**. The cleave ring expands fast then slows: `R += (45 + 330*exp(-3.2*age))*dt`, reaching 190 units. The explosion's wave slows the same way: `60*exp(-0.9E) + 12`. The ring's own particles scale with its remaining strength `P`.
7. **Staged explosion build**. The explosion's build (gather, fall, boom) has a `j` pace of 0.04 at the first 0.14 s of boom, then a 0.96 decay to 1 over about 0.2 s, which gives a sudden hit-stop and a long recovery. Its six stacked rings land one after another (lag of `(1 - jS[t]/27)*0.25` seconds per ring).
8. **Time-stop rewind with a visual language**. Screen tint shifts blue to gold while rewinding; ink spread (`ge` 0.09 decaying 1/s); a white flash of 0.35 (decays 4/s); a shock ring at 150 units/s, stopping at 90; motes of 900 points that orbit and twinkle (`uTall` 720). Rewind speed ramps `0.6 + 2.6*min(1, G/3.5)^1.5`.
9. **Stacked FOV kicks**. The camera's FOV is the sum of the spells' FOVs (cleave pulls 14 to 15 units on aim and strike, singularity's `fov`, dash kick up to 9 units). Aim feels like a zoom because the FOV pulls in while the pace drops.
10. **Light and seal as one value**. Each spell writes a seal radius into the shader (`uSeal.z` 1.5 to 8) and a light (`D`, `O`, `x`, power 0.55 to 4). Starfall's seal grows from 2.2 to 6.2 with hold; cleave's sits at 8 for the tornado and 1.1 for aim. The seal, the staff glow and the light come from the same charge, so they always agree.

Bonus technique: **heard-hook cues carry payloads**. `o?.('cleave', {what:'draw'})` and `{what:'release', span}` let the audio layer react to the phase and to the size of the commit, with a glint that stops on release. The same hook has `fireThrow {charge}` and `fireBurst {p, big, water}`, so sounds are tied to the charge, not fixed.

## 13. Gaps and what was not traced

- The exact behaviour of `WS` (tornado's column particles, the `steer` function and its damage radius at 36 units). The `FE` (colossus visual) module at 18447 and the giant's hold logic are only partly read.
- The singularity's visual shader (`o.uHole`) and the constants `zS`, `BS`, `US`, `GS`.
- The wind stream's damage on enemies (only the boss stagger tag is known).
- The explosion's damage to enemies (the explosion path only touches the terrain and trees in this build; the enemies' damage, if any, is in the world's shock uniform).
- The walker and camera modules (dash, double jump, dash up, the V view switch) are outside the spell code and not traced.
- The sound list (the cues' exact sample names): only the event names and payloads are known from the controller. The cue table is at line 16503 onward.

## 14. Files produced

- This report: `C:/Users/samue/AppData/Local/Temp/claude/s/951245203355/scratchpad/analysis/spells.md`
