import os, re, sys

TICKETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tickets")


def load():
    all_ids, titles, open_tk = set(), {}, {}
    for f in sorted(os.listdir(TICKETS)):
        if not f.endswith(".md"):
            continue
        tid = f[:5]
        all_ids.add(tid)
        text = open(os.path.join(TICKETS, f), encoding="utf8").read()
        first = text.split("\n", 1)[0]
        titles[first[2:].strip()] = tid
        st = re.search(r"^Status:(.*)$", text, re.M)
        st = st.group(1).strip() if st else ""
        if st.lower().startswith("closed"):
            continue
        open_tk[tid] = text
    return all_ids, titles, open_tk


def deps(text):
    """Return (ids, unknown_titles) from Blocked by and Needs lines. Informs lines are ignored."""
    ids, bad = set(), []
    m = re.search(r"^Blocked by:(.*)$", text, re.M)
    if m:
        for part in m.group(1).split(";"):
            part = part.strip()
            if not part or part.lower() == "none":
                continue
            ids.add(("TITLE", part))
    m = re.search(r"^Needs from other branches:(.*)$", text, re.M)
    if m:
        for part in re.split(r"(?:;|\s\+)\s*(?=\d\d-\d\d\b|NO TICKET)", m.group(1)):
            mm = re.match(r"\s*(\d\d-\d\d)\b", part)
            if mm:
                ids.add(mm.group(1))
    return ids


def main():
    all_ids, titles, open_tk = load()
    graph, problems = {}, []
    for tid, text in open_tk.items():
        graph[tid] = set()
        for d in deps(text):
            if isinstance(d, tuple):
                title = d[1]
                mm = re.match(r"(\d\d-\d\d)\b", title)
                if mm and mm.group(1) in all_ids:
                    graph[tid].add(mm.group(1))
                elif title in titles:
                    graph[tid].add(titles[title])
                else:
                    problems.append(f"{tid}: blocked-by title not a ticket: {title[:80]}")
            else:
                if d not in all_ids:
                    problems.append(f"{tid}: id is not a ticket: {d}")
                else:
                    graph[tid].add(d)
    for p in problems:
        print(p)
    # cycle detection (iterative DFS, three colours)
    color, cycles, stack_path = {}, [], []
    sys.setrecursionlimit(10000)

    def visit(v):
        color[v] = 1
        stack_path.append(v)
        for w in graph.get(v, ()):
            if w not in graph:
                continue
            if color.get(w, 0) == 0:
                visit(w)
            elif color.get(w) == 1:
                i = stack_path.index(w)
                cycles.append(stack_path[i:] + [w])
        stack_path.pop()
        color[v] = 2

    for v in graph:
        if color.get(v, 0) == 0:
            visit(v)
    for c in cycles:
        print("cycle: " + " -> ".join(c))
    print(f"problems {len(problems)}")
    print(f"cycles {len(cycles)}")


if __name__ == "__main__":
    main()
