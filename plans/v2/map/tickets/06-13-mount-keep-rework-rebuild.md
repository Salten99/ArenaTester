# The mount: keep, rework or rebuild in the arena
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: 03-02 Modes and flow: which modes stay and what happens to the rest (which modes have the mount); 16-03 What each 2.0 map is for, and its size and layout (where mounts are used (roads, fields))
Sources: E1-player.md 6.4; ledger D2, D54, D104, D116; HANDOFF (kept from valley)

## Question
Keep as built (first option): the mount keeps every part it has today.

What parts of the mount stay in 2.0? Parts: riding (speeds, double jump, jump speed), attack force, absorb, headbutt, trample, companion, send away and come back (X), the mark, and the road speed bonus (D116). For each part: keep, rework or drop. Also: is the mount in the arena at all?

## Facts it rests on
- Mount code: mount.gd, 417 lines (ride 94, dismount 115, double_jump 157, attack_force 161, absorb 177, _headbutt 230, _trample 242, companion 268, send_away 288, order 297, come_back 321).
- Mount tuning: swim_mount_factor 1.5 (combat_tuning.gd 1072). Other mount tuning fields are unchecked (E1 unchecked list).
- Ledger D104 mounts are in (valley); D2 kept from the valley; D54 mount orders; D116 road speed 25% (Claude's suggestion inside the row, status UNCLEAR).

## Resolution
Closed 2026-12-21 (D293). "Take all seven". The mount keeps every part as built: riding, double jump, attack force, absorb, headbutt, trample, companion, send away and come back (X), the mark, the road speed bonus (D116).
