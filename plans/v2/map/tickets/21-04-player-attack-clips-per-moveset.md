# Player attack clips for each moveset
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: 21-03 UAL clips: in the game, or dropped
Needs from other branches: 09-03 Which classes stay in 2.0 and what each one is + 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or rebuild (the weapon classes and movesets (Fists, Heavy, Blade, Twin, Polearm) and what each one needs)
Sources: old ticket 13 (player attack animations, open, blocked by 12); lane G sections 6, 9; movesets map (Ice double jump names none yet)

## Question
Which clips does each moveset use for its combo, heavy attack and finisher? And what does code add on top: lean into the swing, overshoot, squash, follow-through? Clips exist today as follows, Keep as built: each moveset plays the clips listed here, as it does today. . so the user chooses from these plus any added in 21-03:
- Unarmed: one punch (`Melee_Unarmed_Attack_Punch_A`), one kick (`Melee_Unarmed_Attack_Kick`); no combo.
- One-handed: chop, jump chop, slice diagonal, slice horizontal, stab.
- Two-handed: chop, slice, spin, spinning, stab.
- Dual-wield: chop, slice, stab.
- Blocks: block, block attack, block hit.

## Facts it rests on
- Clip list: lane G section 3, `Rig_Medium_CombatMelee.glb`, 21 clips.
- Strike timing table `STRIKES` at `game/scripts/visual/character_model.gd` lines 681-690 (lane G section 4).

## Resolution
Closed 2026-12-21 (D295). "Take all seven". Each weapon keeps the attack clips it plays today.
