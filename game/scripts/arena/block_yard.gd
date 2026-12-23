class_name BlockYard
extends TestArena
## The new features to try in one place (user, 2026-12-23): Test's Block Yard, plus crowds to throw and knock about.
## Everything else is Test's: number keys, no cooldowns, nothing hurts you, B brings a colossus.

const YARD_SCENE := "res://scenes/block_yard.tscn"
const CROWD := 20  ## enemies each press of N brings
const CROWD_MAX := 100


func _build_level() -> void:
	_yard = true
	setting = SETTINGS.size() - 1  # the castle's light and ground, as in Test
	super()


func start_test() -> void:
	super()
	hud.show_message("N: %d enemies (up to %d)   K: clear them\nL: rebuild everything   B: a colossus\n1 to 9: element (Fire has the Fireball)\nHeavies, spells and thrown enemies break stone" % [CROWD, CROWD_MAX], 10.0)


## L builds it all again instead of going to the next layout.
func next_layout() -> void:
	restart()


func call_crowd() -> void:
	for i in mini(CROWD, CROWD_MAX - waves.alive()):
		waves.spawn("barb_berserker" if i % 5 == 0 else "barb_raider", player.global_position)


func clear_crowd() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not get_tree().paused:
		if event.keycode == KEY_N:
			call_crowd()
		elif event.keycode == KEY_K:
			clear_crowd()
	super(event)  # last: L leaves this scene
