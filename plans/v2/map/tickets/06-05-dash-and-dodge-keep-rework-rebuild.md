# Dash, dodge and the god dash rows
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: 10-09 Abilities per god and how often you cast (which god dash rows exist (Forge, Ice, Storm, Earth, Sand))
Sources: E1-player.md 1.4, 1.5; ledger D59 (dash is the dodge); movesets MAP and ticket 04 (dash specs); docs/archive/council (Ember Dash trail bug, ticket 01)

## Question
Keep as built (first option): dash stays on the side button with dodge i-frames and the perfect dodge window as built, and the god dash row effects as built today.

Which dash and dodge parts stay, change or go?
Parts: (a) dash on the side button (tap) or Ctrl, (b) dodge i-frames, (c) perfect dodge window and damage buff, (d) the god dash row effects (burning ground, ice slide, teleport, spikes, quicksand), (e) the dash slow on enemies and projectiles, (f) the dash ghost trail.
The user decides whether the god dash row effects stay in 2.0 at all, and which key does dash.

## Facts it rests on
- dodge_speed 21.5, dodge_duration 0.22, dodge_iframes 0.2, dodge_stamina_cost 15 (combat_tuning.gd 116-120).
- perfect_dodge_window 0.2 s, bonus 60%, buff 2 s (combat_tuning.gd 215-217).
- Dash slow: dash_slow_radius 3.0, dash_projectile_slow_scale 0.35, dash_enemy_slow_time 0.5, dash_enemy_slow_scale 0.5 (combat_tuning.gd 20-23).
- God dash damage 8 and radius 1.6 (combat_tuning.gd 222-224). Trail times in combat_tuning.gd 229-233.
- Dodge cancels a swing (E1 1.5).
- Ember Dash trail is visual only and does not burn enemies who walk in later (ticket 01, closed). Fix status unchecked.
- Whether the valley uses the god dash rows is unchecked (E1 1.4).

## Resolution
Closed 2026-12-21 (D356), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Dash, dodge i-frames, the perfect dodge window and the god dash rows stay as built.
