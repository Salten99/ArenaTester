import os
# Writes the progress files the 2.0 plan dashboard reads. Edit the lists, rerun, re-upload.
import json
stages = [
 {"order":1,"stage":"Housekeeping","done":4,"total":4,"note":"Backup pushed; CLAUDE.md and branch cleanup after Stage 0"},
 {"order":2,"stage":"Stage 0: where we are","done":15,"total":16,"note":"Lane P part 2: you play each mode now (D158)"},
 {"order":3,"stage":"Stage 1: what 2.0 is","done":1,"total":1,"note":"Brief approved"},
 {"order":4,"stage":"Stage 2: the map","done":5,"total":5,"note":"Map done; 7 research tickets have findings for your review"},
 {"order":5,"stage":"Stage 2b/2c: coverage and links","done":2,"total":2,"note":"Coverage 415 items, 0 gaps; links wired, 0 loops; 4 conflicts settled"},
 {"order":6,"stage":"Stage 3: council","done":1,"total":1,"note":"9 seats; play now, build as we go, fewer sessions, fixes approved"},
 {"order":7,"stage":"Stage 4: fold back, PLAN.md","done":1,"total":1,"note":"PLAN.md approved 2026-12-20"},
 {"order":8,"stage":"Stage 5: work the tickets","done":0,"total":1,"note":"315 of 360 open (map check 1: 346 -> 317, tools clean). Closed: 28 findings, 01-02 pillars, 33-03 rhythm, 33-04 scope check. Next: 01-04 smallest 2.0 after 03-02"},
]
B = [
 (1,"Vision and pillars","Direction","Grill pillars first"),(2,"World, setting and tone","Direction","Light: text only"),
 (3,"Modes and flow","Structure","Rework"),(4,"Progression and meta","Structure","Rework"),(5,"Score, failure and endings","Structure","Rework"),
 (6,"Movement and traversal","The player","Decide in its tickets"),(7,"Camera","The player","Decide in its tickets"),(8,"Core combat","The player","Decide in its tickets"),
 (9,"Weapon classes and movesets","The player","Decide in its tickets"),(10,"Gods and magic","The player","Rework"),(11,"Elements and status effects","The player","Rework"),(12,"Races and the player's look","The player","Decide in its tickets"),
 (13,"Enemies and AI","Opposition and allies","Rework"),(14,"Waves, encounters and bosses","Opposition and allies","Rework"),(15,"Allies, factions and armies","Opposition and allies","Rework"),
 (16,"Levels and maps","The world","Rebuild"),(17,"Valley mode content","The world","Rework"),(18,"Destruction and modular building","The world","Keep the plan"),(19,"Nature and environment","The world","Rework"),
 (20,"Art direction and style guide","Look and sound","Rebuild"),(21,"Characters, creatures and animation","Look and sound","Rework"),(22,"Materials, shaders, lighting","Look and sound","Rework"),(23,"Visual effects","Look and sound","Rework"),
 (24,"Sound effects","Look and sound","Rebuild"),(25,"Music and voice","Look and sound","Yes, music"),(26,"UI, HUD and menus","Look and sound","Rebuild"),(27,"Controls and input","Look and sound","Rework"),
 (28,"Asset production plan","Making it","Built from other branches"),(29,"Code architecture and health","Making it","Rework"),(30,"Testing and quality","Making it","Rework"),(31,"Performance budgets","Making it","Rework"),
 (32,"Tools","Making it","Rework"),(33,"Production and workflow","Making it","Rework"),(34,"Playtesting and logging","Making it","Rework"),
]
branches = [{"branch":n,"name":nm,"group":g,"breadth":a or "Not asked yet","asked":1 if a else 0,"tickets_closed":0,"tickets_total":0} for n,nm,g,a in B]
json.dump({"rows":stages},open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"stages.json"),"w",encoding="utf-8"),indent=1)
json.dump({"rows":branches},open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"branches.json"),"w",encoding="utf-8"),indent=1)
print(sum(b["asked"] for b in branches),"of",len(branches))
