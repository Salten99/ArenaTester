# Ride ultimates (Frost Serpent, Sand Demon)
Type: wayfinder:prototype (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Dash and double-jump input

## Question

How does riding feel? Settle the camera, speed, turning and duration, how you get off, the spectral crocodile head, and how the tornado flings enemies. Prototype the WASD steering on the existing Ice Snake to react to.

## Resolution

> Resolved by Claude on 2026-12-05 without grilling: the user asked for every ticket to be resolved and reported back. Each answer is the recommended option; review them in the report.

- **Steering:** WASD steers the ride relative to the camera, the way you walk. The mouse turns the camera. Attacks, the dash and the jump are locked, and the ride ends after its time (Serpent 5 s, Demon 6 s). There's no early exit.
- **Frost Serpent:** `Spells._snake_ride` today follows its own path. Swap the path for steering: a forward speed of 14 m/s with a turn rate of 180°/s, toward the WASD direction. With no key held it keeps going straight. Freezes on touch and shatters kills, as now. The camera stays on you, pulled back 2 m.
- **Sand Demon:** you stand in a tornado you steer (UltimateFx's Sand funnel, made to follow you and no longer wandering). Speed 10 m/s. Enemies within 4 m are pulled in, spun round and flung out upward in a random direction, 8 damage every 0.4 s, with the Sand status. A spectral sand crocodile head forms above you and snaps every 1.5 s at the nearest enemy (25 damage); its look is a code placeholder until you make the model.
- **Prototype:** the first build step for this slot is to make the Ice Snake steerable, so the feel can be tried before the tornado reuses it.
