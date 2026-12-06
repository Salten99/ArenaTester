class_name FarCrowd
extends Node3D
## Distant soldiers drawn by the GPU (user, 2026-12-03). Each kind's clips are baked once into a
## texture of bone matrices; all of a kind are one MultiMesh, posed and moved by
## shaders/far_crowd.gdshader. The CPU writes a soldier's row only when it thinks (put).
## Near you a soldier wears its real model again (Enemy._set_far).
## shortcut: soldiers on their real model still run the vertex shader (collapsed); compact the slots past ~2000.

## What enemies play (Enemy._enter, _update_model_look); any other clip keeps the real model.
const CLIPS := ["Idle_A", "Walking_A", "Running_A", "Melee_1H_Attack_Chop", "Hit_A", "Hit_B"]
const FPS := 30.0
const TEXELS := 6  ## per soldier
const ROW := TEXELS * 4  ## floats per soldier

static var _bakes := {}  ## kind -> Bake, kept for the next battle

var _kinds := {}  ## kind -> Kind
var _ticks := 0
var _tick_len := 1.0 / 60.0


class Bake:
	var mesh: ArrayMesh
	var bones: ImageTexture
	var looks: Array = []  ## per surface: the shader's parameters
	var clips := {}  ## clip -> [first row, length (negative: loops)]


class Kind:
	var bake: Bake
	var data := PackedFloat32Array()
	var count := 0
	var dirty := true
	var texture: ImageTexture
	var materials: Array = []


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


## Game time, in step with the physics ticks the soldiers move on.
func now() -> float:
	return _ticks * _tick_len


func _physics_process(delta: float) -> void:
	_tick_len = delta
	_ticks += 1


## Gives every soldier its place in its kind's draw. Call once, when they all stand on the field.
func build(soldiers: Array) -> void:
	for e: Enemy in soldiers:
		if not e.model is CharacterModel or e.model._skeleton == null:
			continue
		var kind := "%s_%d" % [e.unit_id, e.team]
		if not _kinds.has(kind):
			var k := Kind.new()
			if not _bakes.has(kind):
				_bakes[kind] = _bake(e)
			k.bake = _bakes[kind]
			_kinds[kind] = k
		e.far_crowd = self
		e.far_kind = _kinds[kind]
		e.far_row = e.far_kind.count * ROW
		e.far_kind.count += 1
	for kind: String in _kinds:
		var k: Kind = _kinds[kind]
		k.data.resize(k.count * ROW)
		k.texture = ImageTexture.create_from_image(_image(k))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = k.bake.mesh.duplicate()  # its materials are this battle's own
		mm.instance_count = k.count
		for i in k.count:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
		for s in k.bake.looks.size():
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://shaders/far_crowd.gdshader")
			mat.set_shader_parameter("bones", k.bake.bones)
			mat.set_shader_parameter("soldiers", k.texture)
			for p: String in k.bake.looks[s]:
				mat.set_shader_parameter(p, k.bake.looks[s][p])
			mm.mesh.surface_set_material(s, mat)
			k.materials.append(mat)
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.custom_aabb = AABB(Vector3(-1000, -100, -1000), Vector3(2000, 300, 2000))  # the shader places them
		add_child(node)


func _image(k: Kind) -> Image:
	return Image.create_from_data(TEXELS, k.count, false, Image.FORMAT_RGBAF, k.data.to_byte_array())


func _process(_delta: float) -> void:
	var t := now() + Engine.get_physics_interpolation_fraction() * _tick_len
	for kind: String in _kinds:
		var k: Kind = _kinds[kind]
		if k.dirty:
			k.dirty = false
			k.texture.update(_image(k))
		for m: ShaderMaterial in k.materials:
			m.set_shader_parameter("now", t)


func can_show(e: Enemy) -> bool:
	return e.model.anim != null and e.far_kind.bake.clips.has(String(e.model.anim.assigned_animation))  # a static beast has no clips


## Draws `e` as it stands now; it walks there from where it was drawn over the next `time` s.
func put(e: Enemy, time: float, fresh: bool) -> void:
	var k: Kind = e.far_kind
	var d := k.data
	k.data = PackedFloat32Array()  # one owner: writing doesn't copy the whole array
	var r := e.far_row
	var t := now()
	var at := e.global_position
	var yaw := e.rotation.y
	var was := Vector3(d[r + 4], d[r + 5], d[r + 6])
	if fresh or was.distance_squared_to(at) > Enemy.GLIDE_MAX * Enemy.GLIDE_MAX:
		was = at
		d[r + 7] = yaw
	d[r] = was.x
	d[r + 1] = was.y
	d[r + 2] = was.z
	d[r + 3] = d[r + 7]
	d[r + 4] = at.x
	d[r + 5] = at.y
	d[r + 6] = at.z
	d[r + 7] = d[r + 3] + angle_difference(d[r + 3], yaw)
	d[r + 8] = t
	d[r + 9] = maxf(time, 0.001)
	d[r + 10] = 1.0
	d[r + 11] = e.model._blood
	var m: CharacterModel = e.model
	var speed := m.anim.get_playing_speed()
	if fresh or e.far_play != m.plays or not is_equal_approx(speed, d[r + 15]):
		var clip: Array = k.bake.clips[String(m.anim.assigned_animation)]
		var pos := m.anim.current_animation_position if fresh else 0.0  # a new clip starts now
		if not fresh:
			if e.far_play == m.plays:
				pos = position_of(d, r, t)
			d[r + 20] = d[r + 12] + position_of(d, r, t) * FPS  # fade from the pose it's in
			d[r + 21] = t if e.far_play != m.plays else -100.0
		else:
			d[r + 21] = -100.0
		d[r + 12] = clip[0]
		d[r + 13] = clip[1]
		d[r + 14] = t - pos / speed if speed > 0.001 else t
		d[r + 15] = speed
		if speed <= 0.001:  # held still: a one-row clip
			d[r + 12] = floorf(clip[0] + pos * FPS)
			d[r + 13] = 0.0001
		e.far_play = m.plays
	d[r + 16] = m.tint.r
	d[r + 17] = m.tint.g
	d[r + 18] = m.tint.b
	d[r + 19] = m.tint.a
	k.data = d
	k.dirty = true


## Seconds into its clip (what the shader's row_of shows).
static func position_of(d: PackedFloat32Array, r: int, t: float) -> float:
	var at := maxf((t - d[r + 14]) * d[r + 15], 0.0)
	return fmod(at, -d[r + 13]) if d[r + 13] < 0.0 else minf(at, d[r + 13])


func hide_soldier(e: Enemy) -> void:
	e.far_kind.data[e.far_row + 10] = 0.0
	e.far_kind.dirty = true


# ---------------------------------------------------------------- baking

func _bake(e: Enemy) -> Bake:
	var out := Bake.new()
	var m: CharacterModel = e.model
	var sk := m._skeleton
	var to_e := e.global_transform.affine_inverse()
	var sources: Array = []  # [bone (-1: the body itself), transform before it]
	out.mesh = ArrayMesh.new()
	for mi: MeshInstance3D in e.find_children("*", "MeshInstance3D", true, false):
		var first := sources.size()
		var local := Transform3D.IDENTITY
		if mi.skin != null:
			for b in mi.skin.get_bind_count():
				var bone := mi.skin.get_bind_bone(b)
				if bone < 0:
					bone = sk.find_bone(mi.skin.get_bind_name(b))
				sources.append([bone, mi.skin.get_bind_pose(b)])
		else:
			var up: Node = mi.get_parent()
			while up != e and not up is BoneAttachment3D:
				up = up.get_parent()
			if up is BoneAttachment3D:
				local = (up as Node3D).global_transform.affine_inverse() * mi.global_transform
				sources.append([sk.find_bone((up as BoneAttachment3D).bone_name), Transform3D.IDENTITY])
			else:
				local = to_e * mi.global_transform
				sources.append([-1, Transform3D.IDENTITY])
		for s in mi.mesh.get_surface_count():
			_add_surface(out, mi, s, first, local)
	var rows: Array = []
	for name: String in CLIPS:
		var clip: String = CharacterModel.TWO_HANDED_ANIMS.get(name, name) if m._left_ik != null else name
		if out.clips.has(clip) or not m.anim.has_animation(clip):
			continue
		var a := m.anim.get_animation(clip)
		out.clips[clip] = [float(rows.size()), -a.length if a.loop_mode != Animation.LOOP_NONE else a.length]
		m.anim.play(clip, 0.0)
		for f in ceili(a.length * FPS) + 2:  # +2: the shader also reads the row after
			m.anim.seek(minf(f / FPS, a.length - 0.001), true)
			var row := PackedFloat32Array()
			var base := to_e * sk.global_transform
			for src: Array in sources:
				var x := Transform3D.IDENTITY
				if src[0] >= 0:
					x = base * sk.get_bone_global_pose(src[0]) * (src[1] as Transform3D)
				row.append_array([x.basis.x.x, x.basis.y.x, x.basis.z.x, x.origin.x,
					x.basis.x.y, x.basis.y.y, x.basis.z.y, x.origin.y,
					x.basis.x.z, x.basis.y.z, x.basis.z.z, x.origin.z])
			rows.append(row)
	var all := PackedFloat32Array()
	for row: PackedFloat32Array in rows:
		all.append_array(row)
	out.bones = ImageTexture.create_from_image(Image.create_from_data(sources.size() * 3, rows.size(), false, Image.FORMAT_RGBAF, all.to_byte_array()))
	m.play("Idle_A", 0.0, true)
	return out


func _add_surface(out: Bake, mi: MeshInstance3D, s: int, first: int, local: Transform3D) -> void:
	var src := mi.mesh.surface_get_arrays(s)
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
	var ids := PackedFloat32Array()
	var weights := PackedFloat32Array()
	ids.resize(verts.size() * 4)
	weights.resize(verts.size() * 4)
	if mi.skin != null:
		var b: PackedInt32Array = src[Mesh.ARRAY_BONES]
		var w: PackedFloat32Array = src[Mesh.ARRAY_WEIGHTS]
		var per := b.size() / verts.size()  # 4 or 8
		for v in verts.size():
			var sum := 0.0
			for i in 4:
				ids[v * 4 + i] = first + b[v * per + i]
				weights[v * 4 + i] = w[v * per + i]
				sum += w[v * per + i]
			for i in 4:
				weights[v * 4 + i] /= maxf(sum, 0.0001)
	else:
		for v in verts.size():
			verts[v] = local * verts[v]
			normals[v] = (local.basis.inverse().transposed() * normals[v]).normalized()
			ids[v * 4] = first
			weights[v * 4] = 1.0
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	for a in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]:
		arrays[a] = src[a]
	arrays[Mesh.ARRAY_CUSTOM0] = ids
	arrays[Mesh.ARRAY_CUSTOM1] = weights
	var four := Mesh.ARRAY_CUSTOM_RGBA_FLOAT
	out.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, (four << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (four << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	var look := {}
	var mat := mi.get_active_material(s) as BaseMaterial3D
	if mat != null:
		look = {"albedo": mat.albedo_color, "vertex_colors": mat.vertex_color_use_as_albedo and src[Mesh.ARRAY_COLOR] != null, "vertex_srgb": mat.vertex_color_is_srgb,
			"flat_color": mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "rough": mat.roughness, "metal": mat.metallic}
		if mat.albedo_texture != null:
			look["albedo_tex"] = mat.albedo_texture
	out.looks.append(look)
