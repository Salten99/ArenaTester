# Redesign the gods' magic
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: — · Blocked by: —

## Question

The spells look weak, feel weak, aren't fun to use, and come too rarely (user, 2026-11-25). For each of the 4 gods (Lord of the Forge, Warden of Winter, Storm Caller, Lord of Beasts), decide:
- What their 3 abilities should be: signature, movement and ultimate. Keep, rework or replace each one.
- What makes each one fun.
- Cooldowns and how often you cast.
- Whether there should be more than 3.

Start with Lord of the Forge, then use it as the template for the others.

## Candidate ideas (researched 2026-11-25; the user asked to add them all)

References: the Hades boons (an elemental dash, Tidal Dash, Mistral Dash), Spellbreak (delayed Lightning Strike zones, Flash Freeze, the stone fissure, element combos), Forspoken (movement as play), and Avatar's earthbending.

**Every god**
- An elemental dodge for each god. *Recommended first.*
- Every combo's 3rd hit bursts in your element.
- Shorter cooldowns, plus a charge meter that fills as you land hits and unlocks the ultimate.

**Lord of the Forge (fire)**
- Ember Dash: your dodge leaves a burning trail and sets alight whoever you pass.
- Rocket Jump: flame launches you up, and you slam down with a fire shockwave.
- Flame Uppercut: a heavy finisher launches them in a fire pillar, and you can follow them up.
- Overheat: landing hits charges your next heavy into a blast around you.

**Warden of Winter (ice)**
- Frost Dash: chills everything in your dash path; a second dash shatters what's chilled.
- Ice Rail: a frozen ramp forms under you as you sprint, so you can grind it and leap off.
- Flash Freeze zone: slows, then freezes; frozen enemies shatter under a heavy.
- Glacier Wall: blocks charges and gives you something to smash enemies into.

**Storm Caller (lightning)**
- Bolt Step: a short lightning teleport that damages whatever you pass through.
- Marked Strike: hits mark enemies, then lightning strikes every marked one.
- Electrified chain: a hooked enemy shocks everyone near it.
- Static Charge: sprinting builds a charge that your next hit releases.

**Lord of Beasts (stone)**
- Earth Surf: ride a slab across the ground, knocking enemies aside.
- Fissure Stomp: a crack races forward and launches everything in its path.
- Rock Armor: you resist knockback and your hits stagger more.
- Pillar Vault: launches you, or launches enemies.

## Built (2026-11-25/26, the user's rules)

The rules: **ultimates unchanged**; signatures kept but made better; everything else built into your existing actions, with no new keys. The code is `scripts/player/god_moves.gd`, and its values are under "God moves" in the tuning.

| God | Dodge | Combo finisher | Heavy / passive | E |
|---|---|---|---|---|
| Forge | Ember Dash | Flame Uppercut | Overheat (6 hits charge a heavy blast) | **Rocket Jump** (replaced Fire Lance) |
| Winter | Frost Dash (shatters the chilled) | Flash Freeze | Glacier Wall | Ice Slide (kept) |
| Storm | Bolt Step (1.6x dodge) | Marked Strike (light hits mark) | Static Charge (sprint 1.5 s); electrified chain | Lightning Beam (kept) |
| Beasts | Rock Armor (3 s) | Fissure Stomp | Pillar Vault | **Earth Surf** (replaced Stone Slab) |

**Signatures:**
- Cooldowns: Magma Ball 8→5.5 s, Thunder Crash 7→5 s, Ring of Ice 7→5 s, Stone Special 8→5.5 s.
- Damage: Ring of Ice 40→50, Stone Special 35→44.

**Not built:**
- The Ice Rail (Ice Slide already covers it).
- The charge meter (it would change the ultimates).
- New cast animations (they wait for the animation pack).

**Leftover:** the Fire Lance (Cone) code and the Stone Slab code no longer run. They could be deleted, or reused.

## Resolution (2026-12-18)

Taken over by the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Its question continues god by god, on top of the new world verbs and feedback kit, in [Lord of the Forge's spells on the new systems](32-forge-spells.md) (the template), then [Warden of Winter's](33-winter-spells.md), [Storm Caller's](34-storm-spells.md) and [Lord of Beasts'](35-beasts-spells.md). The candidate ideas above are their starting lists.
