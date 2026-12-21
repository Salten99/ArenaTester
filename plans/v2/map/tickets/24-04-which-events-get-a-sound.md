# Which events get a sound in 2.0
Type: grilling
Branch: 24 Sound effects
Status: closed
Blocked by: Sound effects: earlier decisions
Needs from other branches: 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or rebuild (weapon hits); 10-09 Abilities per god and how often you cast (spells and gods); 13-02 Enemy roster for 2.0 (enemies); 06-03 Walk, run, sprint and acceleration: keep, rework or rebuild (movement); 18-16 Breaking rules per piece and material (destruction events); 15-04 Army composition in a field battle (army sounds); 26-09 UI, HUD and menus: menu and HUD actions that get a sound (UI sounds); 14-02 Wave tuning: check the readers and the stall path (wave and level flow); 09-09 Weapon pickups, racks and the potion key (H) (pickups)
Sources: 00-state/J-audio.md section 5 (silent events table) and section 6 (contradiction 3); breadth 24 answer; 03-council.md (seat 4; 24-12 merged here)

## Question
The game has sound for only some events. For each group below, does it get a sound in 2.0, and what does it sound like? (The sound sources are ticket 24-06; the timing is 24-08.)
Keep as built: the events that have a sound today keep it, and every other group stays silent.
Groups with no sound today:
- Hits per weapon class (has one class sound; which hit paths skip `combat.gd`, e.g. breakables, is unchecked).
- Movement: footsteps, jump, land, double jump, sprint, dodge, slide, dash, climb, ledge, swim, glide, mount, dismount.
- Spells and abilities: cast, charge, impact, ultimate, signature, special, god moves.
- Throws and grabs: throwing knife, thrown weapon, homing knife, grab, throw of a body.
- Enemies: attack wind-ups, enemy hits on the player, deaths, charges, rams, roars.
- Player taking damage (only parry has sound).
- Crowd: ambience, cheer, roar.
- Destruction: breakables, Cleave cut, structure fall, rubble, chunks.
- Field battle: army, horns, morale, routs.
- Waves and flow: wave start and clear, level-up, boss arrival, death, restart, run end.
- Pickups: weapon, potion, food, loot, shrine, gift.
- UI: clicks, buttons, choices, rebinding, help toggle.
- Valley: encounters, camps, tribes, world events, compass.

Also decide: the chain slam sound and the body-hits-ground sound share one file set (`slam`). Keep one sound for both, or two?

Crowd swell (merged from 24-12): is the rule at most one crowd swell per wave? Choices:
- A. Yes: at most one crowd swell per wave.
- B. No: crowd sound follows the crowd's size (state the rule).
- C. Something else.

## Facts it rests on
- Crowd: `crowd_director.gd` and `far_crowd.gd` are silent (J-audio.md section 5; from 24-12).
- Each group above has no sound call in the code (J-audio.md section 5, checked by grep of `Sfx.` and `AudioStreamPlayer`).
- `slam` is used for a chain slam (`chain.gd:492`) and a body hitting a surface (`enemy.gd:1164`) (J-audio.md section 6, item 3). Intent unchecked.

## Resolution
Closed 2026-12-21 (D440), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Today's sounds stay, and the sound plan adds hits, kills, parries and destruction.
