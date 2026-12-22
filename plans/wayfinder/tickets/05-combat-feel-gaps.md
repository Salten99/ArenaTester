# What feels off in combat
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

After a playtest of the Colosseum, which parts of combat feel wrong or missing? Consider attacks, dodging, hit reactions, hit-stop, the camera during fights, and how enemies attack you. Rank them into the order of the combat-feel work.

## Resolution (2026-11-25, with the user)

**What's wrong:** after a while, combat feels **stagnant**. The player should **move more freely** and **hit harder**.

**What pins you down today:**
- Light attacks and spells cut you to 30% speed (`attack_move_factor` 0.3).
- Heavy attacks root you completely (factor 0).
- A dodge costs 25 of 100 stamina, and you can only dodge once an attack has ended.

**The work, in order** (each step is one build with its own commit and tests; values go in combat_tuning.tres):

1. **Move freely**
   - Move while swinging: light and cast at about 70% speed; heavies move slowly instead of rooting you.
   - Cancel any attack into a dodge.
   - Cheaper dodges: about 15 stamina instead of 25.
2. **Hit harder**
   - More damage, also making up the 8% lost with the dwarf bonus.
   - More knockback.
   - Bigger hit feel: hit-stop, shake and camera kick.
   - Swings cleave more of a crowd: a wider arc or reach.
3. **Lunge into hits:** each swing carries you a step toward the enemy you're hitting, so combos travel.
4. **Elemental hits on every weapon, fists included:** each hit deals bonus damage in your god's element and shows its burst. Fire burns, ice chills, lightning chains, stone staggers.

Changes already made today count toward this: movement weight and speed, gravity and fall, bigger waves, 4 attackers, and the orc and minotaur.

**Built (2026-11-25):**
1. **Move freely:** `attack_move_factor` 0.7, `heavy_move_factor` 0.35, dodge 15 stamina. Dodge-cancel already worked; a test now proves it.
2. **Hit harder:**
   - `weapon_damage_mult` 1.3 on weapon and fist hits (not spells).
   - Knockback ×1.35.
   - More hit-stop, shake and camera kick.
   - Arc half-angle 95° (was 70°); swing reach +0.9 m past the weapon's own length (was +0.4).
3. **Lunge:** a light swing carries you up to `hit_lunge_m` (1.6 m) toward the nearest enemy in the arc, stopping 1.3 m short.
4. **Elemental hits:** every weapon and fist hit adds `element_hit_share` (30%) of its damage in your god's element, with its burst and status.
