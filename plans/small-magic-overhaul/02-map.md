# Map: the Small Magic overhaul

Stage 2 of deep-plan. The map is a branch of the demo's wayfinder map: [docs/wayfinder/MAP.md](../../docs/wayfinder/MAP.md). The tickets are files 15–36 and 40–42 in [docs/wayfinder/tickets/](../../docs/wayfinder/tickets/). The destination, scope and notes come from [01-brief.md](01-brief.md).

## Frontier (open, nothing blocking, unclaimed), in order
1. [One pace for the world: time control](../../docs/wayfinder/tickets/15-pace-time-control.md) (prototype)
2. [The feedback kit: charge, shake, jolt, FOV](../../docs/wayfinder/tickets/24-feedback-kit.md) (grilling)
3. [The warm grade and arena lighting](../../docs/wayfinder/tickets/26-warm-grade.md) (prototype)
4. [Audio buses and sound cues](../../docs/wayfinder/tickets/30-audio-buses-cues.md) (grilling)
5. [The destruction bench: a measured budget](../../docs/wayfinder/tickets/17-destruction-bench.md) (task)
6. [How a structure is described](../../docs/wayfinder/tickets/18-structure-format.md) (grilling)
7. [The full-screen spell pass](../../docs/wayfinder/tickets/25-spell-post-pass.md) (prototype)
8. [The sand floor as a height grid](../../docs/wayfinder/tickets/28-sand-floor.md) (prototype)
9. [Smooth motion on fast monitors: physics interpolation](../../docs/wayfinder/tickets/41-physics-interpolation.md) (prototype, added 2026-12-18)
10. [A feel lab: Claude plays the running game](../../docs/wayfinder/tickets/42-feel-lab.md) (grilling, added 2026-12-18)

Resolved: [Godot and Jolt facts for mass destruction](../../docs/wayfinder/tickets/16-jolt-destruction-facts.md) (research, 2026-12-18).

## Blocked, and by what
| Ticket | Waits on |
|---|---|
| [What knocks a piece loose, and what happens after](../../docs/wayfinder/tickets/19-breaking-rules.md) | How a structure is described |
| [The breakable Colosseum and its new set pieces](../../docs/wayfinder/tickets/20-colosseum-breakables.md) | How a structure is described |
| [Particle pools and a soft cap](../../docs/wayfinder/tickets/27-particle-pools.md) | The destruction bench |
| [Warm up every effect while the arena loads](../../docs/wayfinder/tickets/40-effect-warmup.md) | Particle pools |
| [The world verbs every spell calls](../../docs/wayfinder/tickets/21-world-verbs.md) | What knocks a piece loose |
| [Fire in the arena](../../docs/wayfinder/tickets/29-arena-fire.md) | What knocks a piece loose |
| [Movement feel bits](../../docs/wayfinder/tickets/31-movement-feel.md) | The feedback kit |
| [Cleave: the blades' charged heavy](../../docs/wayfinder/tickets/22-cleave.md) | One pace for the world; The world verbs |
| [What Cleave does to an enemy](../../docs/wayfinder/tickets/23-cutting-enemies.md) | Cleave |
| [Lord of the Forge's spells on the new systems](../../docs/wayfinder/tickets/32-forge-spells.md) | The world verbs; The feedback kit |
| [Phase 2: go or stop](../../docs/wayfinder/tickets/36-phase-two-go.md) | The bench; Cleave; Lord of the Forge's spells |
| [Warden of Winter's](../../docs/wayfinder/tickets/33-winter-spells.md), [Storm Caller's](../../docs/wayfinder/tickets/34-storm-spells.md), [Lord of Beasts'](../../docs/wayfinder/tickets/35-beasts-spells.md) spells | Lord of the Forge's spells |

The tickets fall into three tracks that meet at Cleave and the gods' spells:

```
Time:         One pace ───────────────────────────────┐
Destruction:  Jolt facts ─┬─ Bench ── Particle pools  ├─ Cleave ── Cutting enemies
                          ├─ Structure format ─┬─ Breaking rules ─┬─ World verbs ─┤
                          │                    └─ Breakable Colosseum            │
                          │                                     └─ Fire          │
                          ├─ Spell post pass                                     │
                          └─ Sand floor                                          │
Feel/look:    Feedback kit ──┬─ Movement feel                                    │
              Warm grade     └───────────────────────────── Forge spells ── Winter, Storm, Beasts
              Audio buses
```

**Phases:** Phase 2 holds the sand floor, fire in the arena and the other three gods' spells; they go ahead only if Phase 2: go or stop says so. Every other ticket is Phase 1.

## Fog: not yet specified
- **Who rebuilds, and how it looks.** Workers, magic, the crowd's cheering, or plain rising? This depends on the breaking rules and the run loop ("Shape of a demo run").
- **Destruction in the score.** Whether breaking things scores (Small Magic gives each material a "worth"). This depends on "Shape of a demo run".
- **Teaching Cleave and destruction in the tutorial.** This follows the Cleave prototype.
- **The crowd reacting** to collapses and big cuts (cheers, flinches). This follows the audio and the breakable Colosseum.
- **The quality setting:** low and high presets for pieces, particles and the screen pass. This follows the bench.
- **Splitting the big files** (`spells.gd`, `player.gd`, `enemy.gd`) before the work lands in them. This is already demo-map fog, now with the order these tickets give.

## Out of scope
- Time rewind; Small Magic's online duels and boss; physics joints between pieces; code-made sound; retuning movement speeds and distances; outer stands breaking; copying Small Magic's code, art or names (see the [brief](01-brief.md)).
- Destruction in the frozen town, forest and castle settings and in the field battle (the demo is one Colosseum).
