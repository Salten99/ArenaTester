# Audio buses and sound cues
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: —
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

Decide:
- The bus layout: reverb, echo, music ducking, distance delay and muffling.
- The cue contract: sounds get a payload (charge, size, phase), so a bigger cut sounds bigger.
- Loops for fire, wind and the crowd.
- Which new sounds destruction and Cleave need (stone crack, rubble, slide, glint), from Kenney or your own.
- Music, added 2026-12-18 (the game has none yet): whether tracks come in layers (drums, brass, choir) that rise with the wave number and the enemy count, and drop out on death. One source to judge is ACE-Step 1.5 (github.com/ACE-Music/ACE-Step-1.5, MIT, runs on your own PC), which generates music; check its terms for using its output in a release. This is generated music, not the code-made sound the brief rules out.

## From the council (2026-12-18)

- **Council requirements:** name the buses (Master, SFX, World, Player, Music, reverb send, echo send) and the ducking (a sidechain compressor). Fix `Sfx`: pool its players, count only sounds that play, give cues a priority. Set a voice budget per cue class. Source one stone set and one sand set (Kenney's impacts are plates and metal). Rate-limit crowd swells to one a wave. Phase 1 is the buses and these fixes; loops and distance delay are Phase 2.
