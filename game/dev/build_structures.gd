extends SceneTree
## Lays the block structures and writes them to data/structures/*.json. Code only decides where blocks go; the
## blocks themselves are kit models (Structure.KIT), so a piece name always means one size. Change a structure below, then run:
##   <godot_console.exe> --headless --path game --script res://dev/build_structures.gd
## Units are metres on a 0.5 m grid; a structure's front faces -z and its middle stands on the ground at 0, 0.

const GREY := "8c8c8c"
const BROWN := "6b4426"
const B := 0.5  ## a block's height and thickness

var _groups := {}


func _init() -> void:
	_pillar()
	_wall()
	_gate()
	_tower()
	_watchtower()
	_house(6.0, 5.0, 6)
	_save("house")
	_house(11.0, 7.0, 9)
	_save("hall")
	_bridge()
	_tree()
	_tree_tall()
	quit()


# ---------------------------------------------------------------- the structures

func _pillar() -> void:
	for y in 10:
		for x in 3:
			for z in 3:
				_put("stone_block", "stone", Vector3(x * B - B, y * B, z * B - B), Vector3(B, B, B))
	_save("pillar")


func _wall() -> void:
	for c in 8:
		_run("x", -5.0, 5.0, 0.0, c, 1.0)
	_merlons("x", -5.0, 5.0, -0.25, 8)
	_save("wall")


func _gate() -> void:
	for c in 12:
		_run("x", -6.0, 6.0, 0.0, c, 1.0, [[-2.0, 2.0]] if c < 8 else [], [-2.5, 2.5] if c == 8 else [])
	_merlons("x", -6.0, 6.0, -0.25, 12)
	_save("gate")


func _tower() -> void:
	_box_walls(5.0, 5.0, 20, [["front", 0.0, 1.0, 0, 5], ["front", 0.0, 1.0, 12, 15], ["back", 0.0, 1.0, 12, 15]])
	for c in [9, 19]:
		_floor(4.0, 4.0, c)
	for side in [-2.25, 2.25]:
		_merlons("x", -2.5, 2.5, side, 20)
		_merlons("z", -1.0, 1.0, side, 20)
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
		_run("x", -2.0, 2.0, side, 11, B, [], [], "timber")
		_run("z", -1.5, 1.5, side, 11, B, [], [], "timber")
	_save("watchtower")


## Walls with a door and windows under a pitched roof. `courses` high to the eaves.
func _house(w: float, d: float, courses: int) -> void:
	var open := [["front", 0.0, 1.0, 0, 5]]
	for x: float in [-w * 0.5 + 1.5, w * 0.5 - 1.5]:
		open.append(["back", x, 1.0, 2, 4])
	_box_walls(w, d, courses, open)
	var k := 0
	while d * 0.5 - B * k > 0.4:  # each row of tiles steps in half a block, lying half on the one below
		var z := d * 0.5 - B * k
		for x in int(w):
			for side in [-1.0, 1.0]:
				_put("roof_tile", "tile", Vector3(x + B - w * 0.5, (courses + k) * B, side * z), Vector3(1.0, B, 1.0))
		if z - B > 0.0:  # the gable ends, between the two rows
			for x in [-w * 0.5 + 0.25, w * 0.5 - 0.25]:
				_run("z", -z + B, z - B, x, courses + k)
		k += 1
	for x in int(w):
		_put("roof_tile", "tile", Vector3(x + B - w * 0.5, (courses + k) * B, 0.0), Vector3(1.0, B, 1.0))


## A timber deck on stone piers, with steps at both ends.
func _bridge() -> void:
	for x in [-5.5, -2.0, 2.0, 5.5]:
		for c in 4:
			for z in [-1.0, 0.0, 1.0]:
				_put("stone_block_long_deep", "stone", Vector3(x, c * B, z), Vector3(1.0, B, 1.0))
	for i in 12:
		_put("plank_3m", "timber", Vector3(i - 5.5, 2.0, 0.0), Vector3(1.0, B, 3.0), 90)
	for side in [-1.0, 1.0]:
		for step in 4:
			for c in 4 - step:
				_put("stone_step", "stone", Vector3(side * (6.25 + step * B), c * B, 0.0), Vector3(B, B, 3.0), 90)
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
func _put(piece: String, material: String, at: Vector3, size: Vector3, turn := 0, box := GREY) -> void:
	var key := "%s %s %s %d %s" % [piece, material, size, turn, box]
	if not _groups.has(key):
		_groups[key] = {"piece": piece, "material": material, "size": [size.x, size.y, size.z], "turn": turn, "box": box, "pieces": []}
	_groups[key].pieces.append([at.x, at.y + size.y * 0.5, at.z])


## One course (number `c` from the ground) of a wall along `axis` from `a` to `b`, its middle line at `side`.
## Every other course starts with a half block, so joints don't line up. `gaps` are left open; `lintel` is one long beam.
func _run(axis: String, a: float, b: float, side: float, c: int, thick := B, gaps := [], lintel := [], material := "stone") -> void:
	var stops: Array = gaps.map(func(g): return [g[0], g[1], false])
	if not lintel.is_empty():
		stops.append([lintel[0], lintel[1], true])
	stops.sort_custom(func(p, q): return p[0] < q[0])
	stops.append([b, b, false])
	var x := a
	for s in stops:
		var first := c % 2 == 1 and is_equal_approx(x, a) and is_equal_approx(thick, 1.0)
		while x < s[0] - 0.01:
			var long := B if first or s[0] - x < 0.99 else 1.0
			_lay(axis, x, long, side, c, thick, material + ("_block" if long < 0.99 else "_block_long") + ("_deep" if thick > B else ""), material)
			x += long
			first = false
		if s[2]:
			_lay(axis, s[0], s[1] - s[0], side, c, thick, "lintel" if thick < 1.0 else "lintel_gate", material)
		x = maxf(x, s[1])


func _lay(axis: String, from: float, long: float, side: float, c: int, thick: float, piece: String, material: String) -> void:
	var mid := from + long * 0.5
	if axis == "x":
		_put(piece, material, Vector3(mid, c * B, side), Vector3(long, B, thick))
	else:
		_put(piece, material, Vector3(side, c * B, mid), Vector3(thick, B, long), 90)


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
				_run("x", -w * 0.5 + x_in, w * 0.5 - x_in, out * (d * 0.5 - 0.25), c, B, gaps, lintel)
			else:
				_run("z", -d * 0.5 + B - x_in, d * 0.5 - B + x_in, out * (w * 0.5 - 0.25), c, B, gaps, lintel)


## A timber floor `w` by `d` between the walls, its planks butting against them.
func _floor(w: float, d: float, c: int) -> void:
	for i in int(w):
		_put("plank_4m", "timber", Vector3(i + B - w * 0.5, c * B, 0.0), Vector3(1.0, B, d), 90)


func _merlons(axis: String, a: float, b: float, side: float, c: int) -> void:
	var x := a
	while x < b - 0.01:
		_lay(axis, x, 1.0, side, c, B, "stone_block_long", "stone")
		x += 2.0


func _save(id: String) -> void:
	var text := "{\n \"groups\": [\n"
	var parts: Array = _groups.values().map(func(g):
		var rows: Array = g.pieces.map(func(p): return "   " + JSON.stringify(p))
		return "  {\"piece\": \"%s\", \"material\": \"%s\", \"size\": %s, \"turn\": %d, \"box\": \"%s\", \"pieces\": [\n%s\n  ]}" % [
			g.piece, g.material, JSON.stringify(g.size), g.turn, g.box, ",\n".join(rows)])
	text += ",\n".join(parts) + "\n ]\n}\n"
	FileAccess.open("res://data/structures/%s.json" % id, FileAccess.WRITE).store_string(text)
	print("%s: %d blocks" % [id, _groups.values().reduce(func(n, g): return n + g.pieces.size(), 0)])
	_groups = {}
