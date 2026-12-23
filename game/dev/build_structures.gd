extends SceneTree
## Lays the block structures and writes them to data/structures/*.json. Code only decides where blocks go; the
## blocks themselves are kit models (Structure.KIT), a stone's named after its row in the picture. Change a structure below, then run:
##   <godot_console.exe> --headless --path game --script res://dev/build_structures.gd
## Units are metres on a 0.5 m grid; a structure's front faces -z and its middle stands on the ground at 0, 0.

const GREY := "8c8c8c"
const BROWN := "6b4426"
const B := 0.5  ## a block's height and thickness
## The user's stone wall picture (textures/stone_masonry.png, 128 px, one repeat covers TILE m) and its dark lines:
## each row of stones from the bottom up as [top line, bottom line, joints] in px. A row without a joint in the
## picture is one long stone; the joint given for it is only where it ends. The thin bottom row is cut in half at 11 (user).
const PX := 128.0
const TILE := 1.25
const ROWS := [[104, 123, [11, 75]], [76, 104, [36, 91]], [45, 76, [8]], [17, 45, [57, 116]], [123, 145, [20]]]
const PLAIN_ROW := 2  ## the tallest row without joints: lintels use it

var _groups := {}


func _init() -> void:
	_pillar()
	_wall()
	_gate()
	_tower()
	_watchtower()
	_house(6.0, 5.0, 12)
	_save("house")
	_house(11.0, 7.0, 18)
	_save("hall")
	_bridge()
	_tree()
	_tree_tall()
	quit()


# ---------------------------------------------------------------- the structures

func _pillar() -> void:
	_box_walls(1.5, 1.5, 20, [])
	for c in 20:
		_stone("x", -0.25, 0.5, 0.0, _y(c), _y(c + 1) - _y(c), B, c)
	_save("pillar")


func _wall() -> void:
	for c in 16:
		_course("x", -5.0, 5.0, 0.0, c, 1.0)
	_merlons("x", -5.0, 5.0, -0.25, 16)
	_save("wall")


func _gate() -> void:
	for c in 24:
		_course("x", -6.0, 6.0, 0.0, c, 1.0, [[-2.0, 2.0]] if c < 16 else [], [-2.5, 2.5] if c == 16 else [])
	_merlons("x", -6.0, 6.0, -0.25, 24)
	_save("gate")


func _tower() -> void:
	_box_walls(5.0, 5.0, 40, [["front", 0.0, 1.0, 0, 10], ["front", 0.0, 1.0, 24, 30], ["back", 0.0, 1.0, 24, 30]])
	for c in [18, 38]:
		_floor(4.0, 4.0, c)
	for side in [-2.25, 2.25]:
		_merlons("x", -2.5, 2.5, side, 40)
		_merlons("z", -1.0, 1.0, side, 40)
	_save("tower")


## A timber lookout: four legs, braces, a platform and a rail.
func _watchtower() -> void:
	for x in [-1.25, 1.25]:
		for z in [-1.25, 1.25]:
			for y in 5:
				_put("post", "timber", Vector3(x, y, z), Vector3(B, 1.0, B))
	for x in [-1.25, 1.25]:
		_put("beam", "timber", Vector3(x, 2.0, 0.0), Vector3(B, B, 2.0), 90)
	for i in 4:
		_put("plank_4m", "timber", Vector3(i - 1.5, 5.0, 0.0), Vector3(1.0, B, 4.0), 90)
	for side in [-1.75, 1.75]:
		_put("beam_4m", "timber", Vector3(0.0, 5.5, side), Vector3(4.0, B, B))
		_put("beam_3m", "timber", Vector3(side, 5.5, 0.0), Vector3(B, B, 3.0), 90)
	_save("watchtower")


## Walls with a door and windows under a pitched roof. `courses` high to the eaves.
func _house(w: float, d: float, courses: int) -> void:
	var open := [["front", 0.0, 1.0, 0, 10]]
	for x: float in [-w * 0.5 + 1.5, w * 0.5 - 1.5]:
		open.append(["back", x, 1.0, 4, 8])
	_box_walls(w, d, courses, open)
	var top := _y(courses)
	var k := 0
	while d * 0.5 - B * k > 0.4:  # each row of tiles steps in half a block, lying half on the one below
		var z := d * 0.5 - B * k
		for x in int(w):
			for side in [-1.0, 1.0]:
				_put("roof_tile", "tile", Vector3(x + B - w * 0.5, top + k * B, side * z), Vector3(1.0, B, 1.0))
		if z - B > 0.0:  # the gable ends, between the two rows
			for x in [-w * 0.5 + 0.25, w * 0.5 - 0.25]:
				for half in 2:
					_run("z", -z + B, z - B, x, top + (k + half * 0.5) * B, B * 0.5, courses + k * 2 + half)
		k += 1
	for x in int(w):
		_put("roof_tile", "tile", Vector3(x + B - w * 0.5, top + k * B, 0.0), Vector3(1.0, B, 1.0))


## A timber deck on stone piers, with steps at both ends.
func _bridge() -> void:
	for x in [-5.5, -2.0, 2.0, 5.5]:
		for c in 8:
			_course("z", -1.5, 1.5, x, c, 1.0)
	for i in 12:
		_put("plank_3m", "timber", Vector3(i - 5.5, _y(8), 0.0), Vector3(1.0, B, 3.0), 90)
	for side in [-1.0, 1.0]:
		for step in 9:
			for c in 9 - step:
				_course("z", -1.5, 1.5, side * (6.25 + step * B), c)
	_save("bridge")


func _tree() -> void:
	for y in 3:
		_put("trunk", "timber", Vector3(0.0, y, 0.0), Vector3(B, 1.0, B), 0, BROWN)
	_crown(3.0, [1, 1, 0])
	_save("tree")


func _tree_tall() -> void:
	for y in 6:
		for x in [-0.25, 0.25]:
			for z in [-0.25, 0.25]:
				_put("trunk", "timber", Vector3(x, y, z), Vector3(B, 1.0, B), 0, BROWN)
	_crown(6.0, [1, 2, 2, 1, 0])
	_save("tree_tall")


## Round layers of leaf blocks from `y` up, each reaching so many blocks out from the trunk.
func _crown(y: float, reaches: Array) -> void:
	for layer in reaches.size():
		var r: int = reaches[layer]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if x * x + z * z <= r * r + 1 and (r != 1 or absi(x) + absi(z) < 2):
					_put("leaves", "leaves", Vector3(x, y + layer, z), Vector3.ONE, 0, BROWN)


# ---------------------------------------------------------------- the builder

## One block: `at` is the middle of its underside.
func _put(piece: String, material: String, at: Vector3, size: Vector3, turn := 0, box := GREY, uv := []) -> void:
	var key := "%s %s %s %d %s %s" % [piece, material, size, turn, box, uv]
	if not _groups.has(key):
		_groups[key] = {"piece": piece, "material": material, "size": [size.x, size.y, size.z], "turn": turn, "box": box, "uv": uv, "pieces": []}
	_groups[key].pieces.append([at.x, at.y + size.y * 0.5, at.z])


## How high course `c` starts: the picture's rows are not all as tall as each other, and five of them make TILE.
func _y(c: int) -> float:
	var up := TILE * (c / ROWS.size())
	for r in c % ROWS.size():
		up += (ROWS[r][1] - ROWS[r][0]) / PX * TILE
	return up


## Course `c` from the ground of a stone wall. See _run.
func _course(axis: String, a: float, b: float, side: float, c: int, thick := B, gaps := [], lintel := []) -> void:
	_run(axis, a, b, side, _y(c), _y(c + 1) - _y(c), c, thick, gaps, lintel)


## A row of stones along `axis` from `a` to `b`, its middle line at `side`, cut where the picture has its joints.
## `gaps` are left open; `lintel` is one long stone.
func _run(axis: String, a: float, b: float, side: float, y: float, high: float, row: int, thick := B, gaps := [], lintel := []) -> void:
	var stops: Array = gaps.map(func(g): return [g[0], g[1], false])
	if not lintel.is_empty():
		stops.append([lintel[0], lintel[1], true])
	stops.sort_custom(func(p, q): return p[0] < q[0])
	stops.append([b, b, false])
	var x := a
	for s in stops:
		var joints := []
		for px in ROWS[row % ROWS.size()][2]:
			for n in range(-7, 8):
				var at: float = (px / PX + n) * TILE
				if at > x + 0.25 and at < s[0] - 0.25:  # no slivers at the ends
					joints.append(at)
		joints.sort()
		joints.append(s[0])
		for at: float in joints:
			if at - x > 0.01:
				_stone(axis, x, at - x, side, y, high, thick, row)
				x = at
		if s[2]:
			_stone(axis, s[0], s[1] - s[0], side, y, high, thick, PLAIN_ROW)
		x = maxf(x, s[1])


## One stone, with the part of the picture it was cut from: "uv" is [left, right, top, bottom] in repeats.
func _stone(axis: String, from: float, long: float, side: float, y: float, high: float, thick: float, row: int) -> void:
	var r: Array = ROWS[row % ROWS.size()]
	var left := snappedf(fposmod(from / TILE, 1.0), 0.0001)
	var uv := [left, snappedf(left + long / TILE, 0.0001), r[0] / PX, r[1] / PX]
	var piece := "stone_%d" % (row % ROWS.size() + 1)  # one kit model for each row of the picture, stretched to fit
	var mid := from + long * 0.5
	if axis == "x":
		_put(piece, "stone", Vector3(mid, y, side), Vector3(long, high, thick), 0, GREY, uv)
	else:
		_put(piece, "stone", Vector3(side, y, mid), Vector3(thick, high, long), -90, GREY, uv)


## Four walls `w` by `d` outside, their corners interlocking. An opening is [side, middle, width, from course, to course].
func _box_walls(w: float, d: float, courses: int, openings: Array) -> void:
	for c in courses:
		var x_in := B * (c % 2)  # the long walls own the corners on even courses, the side walls on odd ones
		for side: String in ["front", "back", "left", "right"]:
			var gaps := []
			var lintel := []
			for o in openings:
				if o[0] == side and c >= o[3] and c < o[4]:
					gaps.append([o[1] - o[2] * 0.5, o[1] + o[2] * 0.5])
				elif o[0] == side and c == o[4]:
					lintel = [o[1] - o[2] * 0.5 - B, o[1] + o[2] * 0.5 + B]
			var out := 1.0 if side in ["back", "right"] else -1.0
			if side in ["front", "back"]:
				_course("x", -w * 0.5 + x_in, w * 0.5 - x_in, out * (d * 0.5 - 0.25), c, B, gaps, lintel)
			else:
				_course("z", -d * 0.5 + B - x_in, d * 0.5 - B + x_in, out * (w * 0.5 - 0.25), c, B, gaps, lintel)


## A timber floor `w` by `d` between the walls, its planks butting against them.
func _floor(w: float, d: float, c: int) -> void:
	for i in int(w):
		_put("plank_4m", "timber", Vector3(i + B - w * 0.5, _y(c), 0.0), Vector3(1.0, B, d), 90)


func _merlons(axis: String, a: float, b: float, side: float, c: int) -> void:
	var x := a
	while x < b - 0.01:
		for row in 2:
			_course(axis, x, x + 1.0, side, c + row)
		x += 2.0


func _save(id: String) -> void:
	var text := "{\n \"groups\": [\n"
	var parts: Array = _groups.values().map(func(g):
		var rows: Array = g.pieces.map(func(p): return "   " + JSON.stringify(p))
		return "  {\"piece\": \"%s\", \"material\": \"%s\", \"size\": %s, \"turn\": %d, \"box\": \"%s\", \"uv\": %s, \"pieces\": [\n%s\n  ]}" % [
			g.piece, g.material, JSON.stringify(g.size), g.turn, g.box, JSON.stringify(g.uv), ",\n".join(rows)])
	text += ",\n".join(parts) + "\n ]\n}\n"
	FileAccess.open("res://data/structures/%s.json" % id, FileAccess.WRITE).store_string(text)
	print("%s: %d blocks" % [id, _groups.values().reduce(func(n, g): return n + g.pieces.size(), 0)])
	_groups = {}
