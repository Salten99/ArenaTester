# Progression and meta: save system and Quit
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: none
Informs: 18-10 Destroyed things across save and reload (the save system can be decided before what survives a save)
Sources: plans/modular-destruction/PLAN.md ("Save state (2.0 save system) to be decided", open, branch 4); plans/modular-destruction/01-council.md (save-state finding, open); L-paper-trail.md section 1.1 and 1.4; 00-state/D-modes.md section 6 and Q6; 00-state/E2-world.md section 4

## Question
Keep as built (first option): the valley saves at checkpoints, the arena modes never save, and Quit works as it does today.

1. Which modes save? Today: the valley saves at checkpoints; the arena modes never save. Choose for 2.0: (a) the same as today; (b) every mode saves; (c) only the valley saves, and arena modes say so.
2. What does Quit do? Today the start-menu Quit and the director's Quit do not save; closing the window in a valley run saves a checkpoint. Choose: Quit saves the valley run too; Quit does not save; or the choice is asked each time.
3. The 2.0 save system's shape: one save file, or one per mode; what is saved (run state, profile, options, jail, bestiary). Choose the shape.

## Facts it rests on
- Valley: user://run_save.json written at checkpoints; deleted at run end, on abandon and when a new run starts (save_system.gd:10; D-modes.md section 3).
- Profile: user://profile.json written at the valley's run end (meta.gd:65-82; D-modes.md section 3).
- Arena modes: Run.active = false, so nothing is written (D-modes.md section 4).
- Jail: user://jail.cfg (E2-world.md section 3).
- Quit paths (D-modes.md section 6); window close is Run.checkpoint("quit") (run.gd:166-168).
- The save state is listed as "to be decided" in the destruction plan (PLAN.md, branch 4).

## Resolution
Closed 2026-12-21 (D253). "Keep as built". Saving kept as built: only the valley saves (at checkpoints and when the window closes) plus the profile at a run's end; arena modes do not save; the menu Quit does not save.
