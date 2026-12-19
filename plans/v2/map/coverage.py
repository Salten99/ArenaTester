# Stage 2b coverage check (plan Part 6). Mechanical: lists every item the plan names and finds the
# tickets or fog files that mention it. Writes plans/v2/02-coverage.md. Rerun whenever the map changes shape:
#   C:/ProgramData/anaconda3/python.exe plans/v2/map/coverage.py
import os, re, glob

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
V2 = os.path.join(ROOT, "plans", "v2")
MAP = os.path.join(V2, "map")
GODS = os.path.abspath(os.path.join(ROOT, "..", "GodsGame"))
EXTRA = os.path.join(MAP, "coverage-extra.md")  # hand-pinned items: "- <group> | <item> | <where> | <reason>"


def rd(p):
    return open(p, encoding="utf-8", errors="replace").read()


docs = {}
for p in sorted(glob.glob(os.path.join(MAP, "tickets", "*.md"))) + sorted(glob.glob(os.path.join(MAP, "fog", "*.md"))):
    name = os.path.basename(p)
    docs[("fog/" if "fog" in os.path.dirname(p) else "") + name[:-3]] = rd(p)
extra = {}
if os.path.exists(EXTRA):
    for line in rd(EXTRA).splitlines():
        parts = [x.strip() for x in line.lstrip("- ").split("|")]
        if line.startswith("- ") and len(parts) >= 3:
            extra[(parts[0], parts[1])] = parts[2] + (f" ({parts[3]})" if len(parts) > 3 and parts[3] else "")


def short(k):
    return k[:5] if not k.startswith("fog/") else k


def find(patterns):
    hits = []
    for k, s in docs.items():
        if any(re.search(p, s) for p in patterns):
            hits.append(short(k))
    return hits


def esc(x):
    return re.escape(x)


groups = []  # (group, [(item, patterns, preset_where)])

# scripts: every folder and every script over 300 lines
items = []
sd = os.path.join(ROOT, "game", "scripts")
for f in sorted(os.listdir(sd)):
    if os.path.isdir(os.path.join(sd, f)):
        items.append((f"scripts/{f}/", [esc(f"scripts/{f}"), r"\b" + esc(f) + r"/"], None))
for p in sorted(glob.glob(os.path.join(sd, "**", "*.gd"), recursive=True)):
    n = sum(1 for _ in open(p, encoding="utf-8", errors="replace"))
    if n > 300:
        b = os.path.basename(p)
        items.append((f"{os.path.relpath(p, sd).replace(os.sep, '/')} ({n} lines)", [esc(b), r"\b" + esc(b[:-3]) + r"\b(?![-.])"], None))
groups.append(("Scripts", items))

# scenes
items = []
for p in sorted(glob.glob(os.path.join(ROOT, "game", "scenes", "**", "*.tscn"), recursive=True)):
    b = os.path.basename(p)
    items.append((os.path.relpath(p, os.path.join(ROOT, "game")).replace(os.sep, "/"), [esc(b), r"\b" + esc(b[:-5]) + r"\b"], None))
groups.append(("Scenes", items))

# data tables
items = []
for p in sorted(glob.glob(os.path.join(ROOT, "game", "data", "*.json"))):
    b = os.path.basename(p)
    items.append((f"data/{b}", [esc(b), r"\b" + esc(b[:-5]) + r"\b"], None))
groups.append(("Data tables", items))

# asset folders and kinds
items = []
for top in ["models", "sounds", "textures", "materials"]:
    d = os.path.join(ROOT, "game", top)
    items.append((f"{top}/", [r"\b" + esc(top) + r"/", r"game/" + esc(top)], None))
    for f in sorted(os.listdir(d)):
        if os.path.isdir(os.path.join(d, f)):
            items.append((f"{top}/{f}/", [esc(f"{top}/{f}"), r"`" + esc(f) + r"/`", r"\b" + esc(f) + r"/"], None))
groups.append(("Asset folders", items))

# shaders
items = []
for p in sorted(glob.glob(os.path.join(ROOT, "game", "shaders", "*.gdshader*"))):
    b = os.path.basename(p)
    if b.endswith(".uid"):
        continue
    stem = b.split(".")[0]
    items.append((f"shaders/{b}", [esc(b), r"\b" + esc(stem) + r"\b"], None))
groups.append(("Shaders", items))

# input actions
items = []
ctrl = rd(os.path.join(ROOT, "game", "scripts", "autoload", "controls.gd"))
acts = []
for m in re.finditer(r'"([a-z_0-9]+)":\s*(\[|MOUSE)', ctrl):
    if m.group(1) not in acts:
        acts.append(m.group(1))
for a in acts:
    items.append((f"action {a}", [r"\b" + esc(a) + r"\b"], None))
groups.append(("Input actions", items))

# 00-sources.md table rows
items = []
for line in rd(os.path.join(V2, "00-sources.md")).splitlines():
    m = re.match(r"^\| ([^|]+?) \|", line)
    if m and not m.group(1).startswith(("Source", "---", "Branch", "Item", "What")):
        cell = m.group(1).replace("*", "").strip()
        paths = re.findall(r"[A-Za-z0-9_\-./]+\.(?:md|html|gd|json)|[A-Za-z0-9_\-]+/[A-Za-z0-9_\-./]*", cell)
        pats = [esc(p.rstrip("/").split("/")[-1] if p.endswith(".md") and p.count("/") > 1 else p.rstrip("/")) for p in paths] or [esc(cell[:30])]
        items.append((cell[:90], pats, None))
groups.append(("00-sources.md rows", items))

# old tickets
items = []
for p in sorted(glob.glob(os.path.join(ROOT, "docs", "wayfinder", "tickets", "*.md"))):
    n = os.path.basename(p)[:2]
    items.append((f"demo map {os.path.basename(p)[:-3]}", [r"tickets/" + n + r"\b", r"old ticket " + str(int(n)) + r"\b", r"\bold (?:tickets? )?(?:\d+[, and-]+)*" + str(int(n)) + r"\b", r"wayfinder ticket " + str(int(n)) + r"\b"], None))
for p in sorted(glob.glob(os.path.join(ROOT, "docs", "wayfinder", "movesets", "tickets", "*.md"))):
    n = os.path.basename(p)[:2]
    items.append((f"moveset map {os.path.basename(p)[:-3]}", [r"movesets/tickets/" + n, r"moveset(?:s)? (?:map )?ticket " + str(int(n)) + r"\b", r"movesets? " + n + r"\b"], None))
groups.append(("Old tickets", items))

# ledger
items = []
for line in rd(os.path.join(V2, "00-decisions-ledger.md")).splitlines():
    m = re.match(r"^\| (D\d+) \| (.{0,70})", line)
    if m:
        items.append((f"{m.group(1)} {m.group(2).strip()}", [r"\b" + m.group(1) + r"\b"], None))
groups.append(("Decisions ledger", items))

# lane N bugs: fixed, refuted and decided ones are settled; the rest need a ticket
items = []
for line in rd(os.path.join(V2, "00-state", "N-bugs.md")).splitlines():
    m = re.match(r"^\| ([A-Z][A-Za-z0-9-]+) \| ([^|]+) \| ([^|]+) \| [^|]* \| ([^|]+) \|", line)
    if m and m.group(1) not in ("id",):
        st = m.group(4).strip()
        settled = re.match(r"(FIXED|REFUTED|DECIDED)", st)
        items.append((f"{m.group(1)} {m.group(3).strip()[:60]}", [r"\b" + esc(m.group(1)) + r"\b"],
                      ("settled in Stage 0: " + settled.group(1)) if settled else None))
groups.append(("Lane N bugs", items))

# Stage 0 gaps list
st = rd(os.path.join(V2, "00-state", "STATE.md"))
gl = re.search(r"## 5\. Gaps[^\n]*\n(.+?)\n\n", st, re.S).group(1)
items = []
for g in [x.strip().rstrip(".") for x in gl.split(";")]:
    words = [w for w in re.findall(r"[A-Za-z]{5,}", g) if w.lower() not in ("things", "today", "covers", "frame", "numbers", "files", "source", "valley")]
    items.append((g, [r"(?i)" + r".{0,60}".join(esc(w) for w in words[:2])] if words else [esc(g)], None))
groups.append(("Stage 0 gaps", items))

# Pantheon Valley planning docs
items = []
for p in sorted(glob.glob(os.path.join(GODS, "*.md")) + glob.glob(os.path.join(GODS, "docs", "*.md"))):
    b = os.path.basename(p)
    items.append((f"GodsGame/{os.path.relpath(p, GODS).replace(os.sep, '/')}", [esc(b)], None))
groups.append(("Pantheon Valley planning docs", items))

# write the report
out = ["# Stage 2b: coverage check", "",
       "Generated by `map/coverage.py` (plan Part 6). Each item names the tickets (`BB-NN`) or fog files that cover it.",
       "Items marked **GAP** are covered nowhere yet: each becomes a ticket, fog, or an out-of-scope line (by hand in `map/coverage-extra.md`), then this is rerun.", ""]
total = gaps = 0
body = []
for gname, its in groups:
    rows = []
    g_gap = 0
    for item, pats, preset in its:
        total += 1
        where = extra.get((gname, item.replace("|", "/"))) or preset
        if not where:
            hits = find(pats)
            where = ", ".join(hits[:8]) + (f" (+{len(hits) - 8})" if len(hits) > 8 else "") if hits else None
        if not where:
            g_gap += 1
            where = "**GAP**"
        rows.append(f"| {item.replace('|', '/')} | {where} |")
    gaps += g_gap
    body += [f"## {gname} ({len(its)} items, {g_gap} gaps)", "", "| Item | Covered by |", "|---|---|"] + rows + [""]
out.append(f"**{total} items, {gaps} gaps.**")
out.append("")
open(os.path.join(V2, "02-coverage.md"), "w", encoding="utf-8").write("\n".join(out + body))
print(total, "items,", gaps, "gaps")
for gname, its in groups:
    pass
