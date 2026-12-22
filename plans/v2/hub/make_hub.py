"""Writes hub.json, the list the Build hub panel shows. It keeps the status already in hub.json.
Change a status in hub.json itself; add or reword parts here, then run this. It fails if one of the
plan's 34 areas has no part, or a decision number isn't in the ledger."""
import json, pathlib, re

HERE = pathlib.Path(__file__).parent
# (piece, name, planned weeks, [(title, who, what, areas, decisions)]) in build order (D476)
PIECES = [
("0", "Before building", "3-6 weeks", [
 ("Merge valley-mode into main", "Claude", "One branch to build from.", [33], [477]),
 ("Look prototype", "Both", "Pick the look of 2.0 from pictures: smooth, painted colours.", [20], [416, 481, 483]),
 ("Warm grade in the Colosseum", "Claude", "Golden sun and blue-purple shadows in the real arena.", [22], [482]),
 ("Sample fire spell and hit", "Both", "One great fire spell and one great hit, made for the warm light. Also shows whether the haze is too strong and whether the light should follow each god's colours.", [23, 10], [436, 432]),
 ("Menu and HUD look", "Both", "Pictures of the menus and HUD in the chosen look, for you to pick from.", [26], [450]),
 ("Destruction bench", "Claude", "A test scene that measures how many breaking pieces the game can handle.", [18, 31], [402, 398]),
 ("Smoother movement test", "Claude", "Try physics interpolation in a small scene.", [31], [469]),
 ("Three recordings", "You", "Record movement, the camera and hit-stop in a horde. Claude sets it up and turns your notes into tasks.", [6, 7, 8], [353, 362, 367]),
 ("Revisit the provisional answers", "Both", "Go back over the answers that waited on the prototypes and recordings.", [33], [187]),
 ("Master asset list", "Claude", "Every model, sound and track 2.0 needs, and where each comes from.", [28], [457, 458, 461]),
 ("Import rules and a checker", "Claude", "Size, face count and texture rules, tested on every import.", [20, 28], [421, 422]),
 ("One-minute smoke test", "Claude", "Loads each mode and plays one fight.", [30], [465]),
 ("Code and tool checks", "Claude", "The agent harness, the Blender helper scripts, and how arena deaths reach the profile.", [32, 34], [473, 474, 480]),
 ("Delete the generated models", "Both", "Removes 1,092 stand-in models and the scripts that made them. Things will look broken until each is replaced, so Claude shows you the list and asks first.", [28, 32], [240, 248, 470, 471]),
]),
("1", "Play and its Tutorial", "12-24 weeks", [
 ("Weapons without classes", "Claude", "Fists and every weapon do the same damage per second, everyone can parry, and gods have no weaknesses.", [9, 8], [204, 205, 208, 210, 284]),
 ("Finding and throwing weapons", "Claude", "Pick weapons up from the ground, from enemies and out of walls; throw them; the homing knife, bow and staff.", [9], [206, 207, 216, 217, 221]),
 ("Movement", "Both", "Run, jump, dash, slide, wall run, climb and vault, tuned from your recording.", [6], [354, 355, 356, 357, 358, 359, 360]),
 ("Camera", "Both", "Third and first person, shake and kick, tuned from your recording.", [7], [294, 363, 364, 365]),
 ("Combat feel", "Both", "Light and heavy attacks, hit-stop, knockback, grabs, the chain and Cleave.", [8], [281, 282, 336, 337, 366, 368, 369, 370]),
 ("Colosseum pieces", "You", "Make the modular pieces the Colosseum is built from.", [16, 28], [391, 458, 459]),
 ("Rebuild the Colosseum", "Both", "Built from your pieces, starting with one breakable pillar. It is the only arena setting in 2.0.", [16], [177, 391, 397]),
 ("Destruction", "Claude", "Walls, floors and pillars break and fall in steps: milestones A to D of the destruction plan.", [18], [405, 261, 304, 347, 396, 399, 400]),
 ("Digging, sand and fire", "Claude", "Craters in the pit, sand effects, and timber that burns.", [19], [406, 407, 410, 411, 413, 414, 415]),
 ("Enemies that find their way", "Claude", "Real path-finding around rubble and craters.", [13], [254, 387, 403, 322]),
 ("Waves and bosses", "Both", "Wave sizes, the capped reserve, and a boss every 5th wave.", [14], [255, 256, 289]),
 ("Gods and spells", "Both", "Five gods with five spells and an ultimate each, and Small Magic phase two.", [10], [251, 373, 374, 375, 376, 377, 378, 379, 401, 478]),
 ("Elements and reactions", "Claude", "Fire, Ice, Lightning, Stone and Sand, and how they react together.", [11], [227, 273]),
 ("Player body and god looks", "You", "Your player body, then a skin per god in its element's colours.", [12, 21], [268, 385, 458]),
 ("Enemy, weapon and prop models", "Both", "Replace the stand-ins from Polyfork, free sources or your own models, kind by kind.", [28, 20], [306, 372, 419, 420, 460]),
 ("Animations", "Claude", "The clips for moves, casts and hits, and Polyfork fighters fitted to them.", [21], [245, 266, 423, 424, 425]),
 ("Effects", "Both", "You make the effects; Claude plays, sizes and times them in the game. Hit and Cleave first, then the spells.", [23], [487, 433, 434, 435, 437, 438, 439]),
 ("Sounds", "Claude", "Hits, kills, parries, breaking stone, spells, wind and menus.", [24], [440, 441, 442, 443, 444, 445, 270]),
 ("Settings screen", "Claude", "Volume, resolution, fullscreen, vsync, mouse sensitivity and damage numbers.", [26], [451]),
 ("HUD, start screen and help", "Both", "The in-fight HUD, the start screen, and a help screen for 2.0's controls.", [26, 27], [252, 453, 456]),
 ("Tutorial", "Both", "Teaches 2.0's moves and ends with 'Fight the waves'.", [3, 27], [278, 352]),
 ("Death, score and end screens", "Claude", "Play ends at death with Try again. Every run is logged with its result.", [5, 34], [278, 326, 334, 335]),
 ("Speed: 60 fps", "Claude", "Measure with a full horde, set caps, and split the crowd's work if needed.", [31], [312, 325, 468]),
 ("Clean up Play's code", "Claude", "Remove unread data and duplicates, fix this mode's bugs, and rewrite its docs.", [29], [246, 308, 332, 463, 464]),
 ("Playtest Play", "You", "Three runs, checked against the feel list.", [34, 1], [314, 466]),
]),
("2", "Pantheon Valley", "14-30 weeks", [
 ("A straight start", "Claude", "No opening clip and no home base. Pick a race, which is a look only.", [2, 4, 12], [200, 203, 213, 214, 250, 328]),
 ("Shrines and death", "Claude", "A shrine is a chance event you can respawn from. Without one, a death ends the run.", [5, 17], [212, 277, 339]),
 ("Levels, gifts and potions", "Claude", "Level at shrines, gifts for the five gods, and H drinks a potion.", [4], [215, 217, 288]),
 ("The valley's world", "Both", "11 regions, villages, the lake, floating islands and dungeons.", [17, 2], [260, 301, 302, 319]),
 ("Barbarian camps", "Claude", "Four real camp types: outpost, war camp, beast den and stronghold.", [17], [218]),
 ("Tribes, trade and events", "Both", "Tribes fight beside you, trade with you, and like you more or less.", [17], [201, 202, 300]),
 ("Monsters and encounters", "Both", "Each region's mix, giant animals as mini bosses, and three-wave fights.", [14, 13], [256, 316, 317]),
 ("Mount and swimming", "Claude", "Keep the mount and swimming, and remove gliding.", [6], [292, 293, 361, 395]),
 ("Valley digging", "Claude", "For looks only at first, after a check that the ground always builds the same.", [19], [404, 408, 409]),
 ("The final battle", "Both", "The run ends in one huge battle, 500 on the field, with the Colossus.", [14, 15], [290, 388]),
 ("Valley HUD, map and recap", "Claude", "The HUD rows, the map keys, the end recap and saving.", [26, 4], [253, 271, 280]),
 ("Clean up the valley's code", "Claude", "Remove unread data, fix this mode's bugs, and rewrite its docs.", [29], [246, 308, 463, 464]),
 ("Playtest the valley", "You", "Three runs, aiming for 2 to 4 hours each.", [34], [276, 314, 466]),
]),
("3", "Field Battle", "6-14 weeks", [
 ("Paper fights", "Claude", "Far-off soldiers fight simply, so whole armies can clash.", [15], [257]),
 ("The enemy army", "Claude", "Adds archers, mages and large units.", [15], [298]),
 ("Morale and rout", "Both", "An army runs when 90% of it has fallen. Banners rally it.", [15], [258]),
 ("Your side", "Claude", "Five line blocks follow you, with fight and banner orders.", [15], [299, 389, 390]),
 ("Five battle maps", "Both", "River Valley, Open Plain, Mountain Pass, Burning Village and Beach, using your pieces.", [16], [177, 318]),
 ("Battle HUD and end screen", "Claude", "Army numbers, morale, a rout signal and Fight again.", [26, 5], [279, 329]),
 ("Clean up old branches", "Both", "Once paper fights are in, you pick which old branches go.", [33, 29], [313, 463, 464]),
 ("Playtest Field Battle", "You", "Three battles.", [34], [314, 466]),
]),
("4", "Finish", "4-8 weeks", [
 ("Music", "Both", "You pick from 2-3 tracks for each of the four places. Layers rise with the fight.", [25], [447, 448, 449]),
 ("Gamepad", "Both", "Claude drafts the layout and you tune it on a real pad.", [27], [454, 455]),
 ("Accessibility", "Claude", "Captions, colour-blind colours, a shake slider, hold or toggle, and text size.", [26], [452]),
 ("Lore and names", "You", "Titles for the Ice, Lightning and Stone gods, and any story text.", [2, 10], [251]),
 ("Bug sweep", "Claude", "No major bugs left in any mode.", [29, 30], [350]),
 ("Release build and credits", "Claude", "No cheat keys, and credits for every free asset.", [32, 28], [272, 344]),
 ("Friends and family playtest", "You", "Their first 15 minutes, then three runs per mode.", [34, 1, 3], [314, 330]),
]),
]
DONE = {"0.1", "0.2", "0.3"}

old = {}
if (HERE / "hub.json").exists():
    old = {i["id"]: i["status"] for p in json.loads((HERE / "hub.json").read_text(encoding="utf-8"))["pieces"] for i in p["items"]}
ledger = {int(n) for n in re.findall(r"^\| D(\d+) \|", (HERE.parent / "00-decisions-ledger.md").read_text(encoding="utf-8"), re.M)}
pieces, areas = [], set()
for pid, name, weeks, items in PIECES:
    out = []
    for n, (title, who, what, area, ds) in enumerate(items, 1):
        assert set(ds) <= ledger, (title, set(ds) - ledger)
        areas |= set(area)
        iid = f"{pid}.{n}"
        out.append({"id": iid, "title": title, "who": who, "what": what, "areas": area,
                    "decisions": [f"D{d}" for d in ds], "status": old.get(iid, "done" if iid in DONE else "todo")})
    pieces.append({"id": pid, "name": name, "weeks": weeks, "items": out})
assert areas == set(range(1, 35)), f"areas with no part: {set(range(1, 35)) - areas}"
(HERE / "hub.json").write_text(json.dumps({"pieces": pieces}, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
print(sum(len(p["items"]) for p in pieces), "parts in", len(pieces), "pieces; all 34 areas covered")
