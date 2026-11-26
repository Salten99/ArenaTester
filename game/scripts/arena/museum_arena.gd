class_name MuseumArena
extends TestArena
## The museum (user, 2026-11-26): Test mode's arena with every enemy Play can send standing still on a ring,
## facing the middle, its name above it. Walk around to look at the models in the game's own light.

const MUSEUM_SCENE := "res://scenes/museum_arena.tscn"  # TestArena already owns SCENE
const RING := 9.0  # past Test's prop ring, inside the castle houses (11 m)


func start_test() -> void:
	player.god_mode = true
	var ids: Array = EndlessArena.HITS_TO_KILL.keys()
	for i in ids.size():
		exhibit(ids[i], TAU * i / ids.size())
	hud.show_message("Museum: every enemy in the arena. Walk around to see them.", 5.0)


## Stands the enemy `id` on the ring at angle `a`, frozen in its idle and named.
func exhibit(id: String, a: float) -> Enemy:
	var e := Enemy.new()
	e.setup(id, player, waves.director)
	add_child(e)
	e.set_physics_process(false)  # no AI: it only stands
	var at := Vector3(cos(a), 0.0, sin(a)) * RING
	at.y = waves.ground_y(at.x, at.z)
	e.global_position = at
	e.rotation.y = -a - PI / 2.0  # face the middle
	if e.model != null:
		e.model.play("Idle_A")
	var name_tag := Label3D.new()
	name_tag.text = GameData.text(e.unit, "display_name", id)
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.font_size = 48
	name_tag.position.y = 2.3 * e.size_scale
	e.add_child(name_tag)
	return e
