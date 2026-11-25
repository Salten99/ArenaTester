# Free animation packs for our rig
Type: wayfinder:research (AFK) · Status: closed · Assignee: — · Blocked by: —

## Question

Which free animation packs give better melee attacks (combos, kicks, heavy swings, weapon-specific moves), spell casting, and enemy hit, stagger, knockdown and death reactions? The game uses the KayKit Rig_Medium humanoid skeleton. Retargeting already exists: `anim_retarget.gd` handles Quaternius UAL, and `retarget_human.gd` handles the Human Throwing pack.

For each candidate pack, report:
- Its license.
- What it contains.
- Whether it fits our retarget tools.
- Where to get it.

Rank them for the user to download.

## Resolution

Researched 2026-11-25. "Unverified" means the page I opened did not show it.

**1. KayKit Character Animations (the pack we already use).** CC0. FBX and GLTF. Made for Rig_Medium (100+ clips), so it needs no retarget at all. Its page lists categories: melee (one-handed, two-handed, unarmed, dual wield, blocking), magic and spellcasting, getting hit, death and spawn. It does not name clips, so a get-up or a knockdown is unverified. Look in our copy before downloading anything else. KayKit has no newer animation-only pack (its other packs are characters and environments). https://kaylousberg.itch.io/kaykit-character-animations

**2. Quaternius Universal Animation Library 2.** CC0. FBX, GLB and Blend. Page says "melee and armed combos" with 3 and 4 hit combos split into single hits with recoveries, plus full combos. It also has parkour, farming and zombie moves. Clip names, kicks, spells and hit reactions are unverified (the page links an animation viewer). Same skeleton family as UAL 1, so `anim_retarget.gd` should handle it. https://quaternius.com/packs/universalanimationlibrary2.html

**3. Human Melee Animations FREE (kevdev).** Name-your-own-price ($0 allowed). The page shows **no license text**, so ask the author before you ship with it. Godot and Unity downloads plus Blender sources. The free version has 94 files: one each of take damage, death, right-hand, left-hand, two-handed, polearm and shield attack, plus idles and run sets. A user reports it works in Godot with a bone map, so a new name map is needed. https://kevdev.itch.io/human-melee-animatons-free

**4. Mixamo.** Large set of sword, punch, kick, cast, hit, knockdown, get-up and death clips. FBX. Needs a free Adobe account. Retarget it with a Mixamo-to-Rig_Medium bone map (`mixamorig:Hips` and so on). License: free in games, but you may not redistribute the raw files. I could not open Adobe's FAQ (403 error), so that license summary is **unverified** and comes from general knowledge. https://www.mixamo.com

**Also checked:**
- Quaternius UAL 1: CC0, FBX, GLB and Blend. Page says combat, guns, 8-way movement, death and emotes. We already use it. https://quaternius.com/packs/universalanimationlibrary.html
- Kenney Animated Characters: CC0, but it only has basic movement clips. Clip list unverified. https://kenney.nl/assets/animated-characters-1
- MoCap Online free sword pack: FBX and more, but license and clip list are not on the page. Skipped. https://mocaponline.itch.io/free-3d-sword-animation-pack

**Suggestion:** first check what our KayKit pack already has. Then add UAL 2 for combos. Use Mixamo for kicks, knockdown and get-up if both lack them.

**Checked in our own copy (2026-11-25):** we already have the full KayKit set, so it adds nothing new.

What it has:
- **Melee:** 1H chop, jump chop, two slices and a stab; 2H chop, slice, spin, spinning and stab; dual-wield chop, slice and stab; blocks.
- **Unarmed:** only **one punch and one kick**.
- **Magic:** raise, shoot, spellcasting, long spellcasting, summon.
- **Reactions:** only **Hit_A, Hit_B, Death_A and Death_B**. There's **no stagger, knockdown or get-up**.

So the real gaps are unarmed combos, heavy and finisher variety, and enemy reactions. **Quaternius UAL 2** (CC0, our retarget tool already handles UAL) is the next pick. Mixamo covers the most but needs an Adobe account and a new bone map.
