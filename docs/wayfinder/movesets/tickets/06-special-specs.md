# E Special specs per god
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Infrastructure inventory, Slot data model

## Question

What exactly does each god's E Special do? Flame Lance is a 30 m aimed beam for 0.5 s; the icicle minigun comes from a circle; Thunder Clap is 5 chaining bolts over 15 m; Earth's aimed pillar launches enemies; Sand sends waves forward. Settle beam vs projectile, held vs one press, launch strength and starting numbers.

## Resolution

> Resolved by Claude on 2026-12-05 without grilling: the user asked for every ticket to be resolved and reported back. Each answer is the recommended option; review them in the report.

All of these are on **one press**, with the cooldown from the row. Where the row is blank, use the starting numbers below and write them into the JSON.

| God | E Special | Build | Starting numbers |
|---|---|---|---|
| Forge | **Flame Lance.** A circle opens at your chest and a flame beam fires out, 30 m, for 0.5 s, following your aim. Every enemy it touches is hit once and launched along the beam | AbilityRunner `_lance` (Beam), with no lunge for the Special (`lance_lunge_m` only for Storm today) and `fx/fire/forge_fire_lance.tscn` | 30 m, 0.8 m half-width, 35 damage, launch 1.2, 0.5 s, cooldown 7 s, Fire |
| Ice | **Icicle barrage.** A circle opens in front of you and fires a stream of icicles where you aim, like a minigun | `UltimateFx.circle` plus `Projectile` (it already flies and hits) | 20 icicles over 1.5 s, 25 m, 6 damage each, Ice status (a chill that stacks to a freeze), cooldown 8 s. You can move but not attack while it fires |
| Storm | **Thunder Clap.** A circle at your chest; 5 bolts arc out over 15 m, each locking onto the nearest enemy in front, then jumping on to one more nearby | the `Fan` bolts plus a nearest-enemy lock-on and one chain jump. With no target, a bolt fans straight ahead | 5 bolts, 15 m, 60° cone, 20 damage, a chain of 1 jump at 6 m and 60 % damage, launch 0.8, cooldown 7 s |
| Earth | **Stone pillar where you aim.** A pillar bursts up at the aimed spot and launches anyone on it | the Stone Pillar code at `_erupt_spot` (the aim the Q spikes already use) | 14 m reach, 2.5 m radius, 30 damage, launch 1.5, cooldown 6 s |
| Sand | **Sand waves.** Three waves of sand roll forward one after another, knocking enemies back | the `Rings` rolling ring, made into a 90° arc moving forward | 3 waves, 0.25 s apart, 10 m, 15 damage each, knockback 1.0, Sand status, cooldown 7 s |
