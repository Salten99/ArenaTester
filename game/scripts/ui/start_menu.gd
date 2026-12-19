class_name StartMenu
extends Control
## The start screen (user, 2026-11-20): Pantheon Valley (the valley's runs, user 2026-12-18), Tutorial, Play (the endless waves), Test (TestArena) and Jail (the enemies you have defeated, in cells).

const SCENE := "res://scenes/start_menu.tscn"


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var box := UiStyle.menu(self, Color(0.02, 0.02, 0.04), 360, "Pantheon Valley 2.0", 32)
	var main := VBoxContainer.new()  # the menu, and under Field Battle the map list in its place
	main.add_theme_constant_override("separation", 10)
	box.add_child(main)
	var maps := VBoxContainer.new()
	maps.add_theme_constant_override("separation", 10)
	maps.visible = false
	box.add_child(maps)
	for b in [["Pantheon Valley", Flow.DIRECTOR], ["Tutorial", TutorialArena.SCENE], ["Play", TutorialArena.ENDLESS_SCENE], ["Field Battle", ""], ["Test", TestArena.SCENE], ["Jail", MuseumArena.MUSEUM_SCENE]]:
		var button := _button(b[0], 48, 20)
		if b[1] == "":
			button.pressed.connect(_show_maps.bind(main, maps, true))
		else:
			button.pressed.connect(open.bind(b[1]))
		main.add_child(button)
	for id in FieldBattle.MAPS:
		var map_button := _button(FieldBattle.MAPS[id], 48, 20)
		map_button.pressed.connect(open_map.bind(id))
		maps.add_child(map_button)
	var back := _button("Back", 40, 16)
	back.pressed.connect(_show_maps.bind(main, maps, false))
	maps.add_child(back)
	var controls := _button("Controls", 40, 16)
	controls.pressed.connect(func(): ControlsMenu.open(self))
	main.add_child(controls)
	var quit := _button("Quit", 40, 16)
	quit.pressed.connect(get_tree().quit)
	main.add_child(quit)


## Swaps the menu for the map list (on) and back.
func _show_maps(main: Control, maps: Control, on: bool) -> void:
	main.visible = not on
	maps.visible = on


func _button(label: String, height: int, font: int) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(0, height)
	button.add_theme_font_size_override("font_size", font)
	return button


func open(scene: String) -> void:
	Arena.loadout_picked = false  # Play and Field Battle always ask for your element first
	get_tree().change_scene_to_file(scene)


## Field Battle's map picked from the list: the battle builds that map.
func open_map(id: String) -> void:
	FieldBattle.map = id
	open(FieldBattle.SCENE)
