# Falling debris: what it does to enemies
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: One hit: whole building or steps
Needs from other branches: 29: Code architecture and health: when to split the big files (29-02)
Sources: modular-destruction PLAN.md section 9 #2; 00-state/L-paper-trail.md (debris hurting enemies, branch 18); plans/wayfinder/tickets/19-breaking-rules.md (debris hurting enemies); 03-council findings (debris layer cannot hit enemies)

## Question
What does falling debris do to an enemy it hits: damage, knockdown, a crush kill, or nothing? If damage, what counts as a hit: mass times speed above an impulse threshold? Choose the effect per case (light rubble, heavy block, thrown piece).

## Facts it rests on
- Today debris sits on the ragdoll layer and collides only with the ground, so it cannot hit enemies (PLAN section 2, council finding).
- Heavy pieces can use contact_monitor with body_entered and check linear_velocity for impact speed; keep max_contacts_reported at 4 to 8 on many pieces (ticket 16, Answer "Hit detection").
- The council suggested damage and knockdown by mass times speed, with heavy blocks able to kill (PLAN section 9 #2, suggestion).

## Resolution
Closed 2026-12-21 (D303). "Take all six". Falling debris hurts an enemy by mass times speed over a threshold; heavy blocks knock enemies down; light rubble does nothing.
