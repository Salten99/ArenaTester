class_name Hud
extends CanvasLayer
## On-screen info: health, stamina, abilities, wave, FPS, messages and the debug key help (F1).

var player: Player
var waves: WaveDirector
var director: CrowdDirector
## Shown at the top when no waves are running ("" between fights).
var idle_text := "Practice"

var _reticle: Control
var _charge: ColorRect
var _charge_fill: ColorRect
## A boss's health along the top while it fights near you (user, 2026-11-05).
var _boss_box: VBoxContainer
var _boss_name: Label
var _boss_bar: ProgressBar
var boss: Enemy
var _boss_look := 0.0
const BOSS_RANGE := 50.0
var _hp_bar: ProgressBar
var _stamina_bar: ProgressBar
var _hp_label: Label
var _abilities: Label
var _wave: Label
var _stats: Label
var _message: Label
var _help: Label

const HELP := """WASD move  ·  Shift sprint  ·  Space jump  ·  Mouse side button slide  ·  Ctrl dodge
LMB light combo  ·  RMB heavy slam
Q signature  ·  E special  ·  R ultimate  ·  V race skill  ·  G throw your weapon (hold for force)  ·  T first person
P god mode  ·  Esc menu

Debug:  F1 this help  ·  F2 spawn 10 skeletons  ·  F3 spawn a cyclops
F6 god mode (fly: Space / Ctrl)  ·  F7 kill all  ·  F8 skip to next wave  ·  F9 restart
F11 playtest numbers (deaths, kills, frame time; deaths also logged to playtest_log.txt)
Valley:  F10 jump to the next place  ·  F12 the final battle"""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.theme = UiStyle.theme()  # a CanvasLayer cuts off the window's theme: give it here
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# A parchment scroll in the top right (UiStyle): who you are, health, stamina.
	var scroll := PanelContainer.new()
	scroll.add_theme_stylebox_override("panel", UiStyle.parchment())
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(scroll, Vector2(1.0, 0.0), Rect2(-400, 22, 380, 118))
	root.add_child(scroll)
	for rod_y in [14.0, 136.0]:  # the scroll's wooden rods, top and bottom
		var rod := Panel.new()
		rod.add_theme_stylebox_override("panel", UiStyle.box(Color(0.3, 0.19, 0.09), Color(0.16, 0.09, 0.03), 2, 3, 0))
		rod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(rod, Vector2(1.0, 0.0), Rect2(-410, rod_y, 400, 12))
		root.add_child(rod)
	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 4)
	scroll.add_child(bottom)
	_hp_label = _ink(_label(bottom, "", 17), true)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_bar = _bar(bottom, UiStyle.BLOOD)
	_hp_bar.custom_minimum_size = Vector2(340, 15)
	_stamina_bar = _bar(bottom, UiStyle.STAMINA)
	_stamina_bar.custom_minimum_size = Vector2(340, 9)
	_level_label = _ink(_label(bottom, "", 14), false)  # the valley's level, potions, supplies, mount
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_wave = UiStyle.title(_label(root, "", 22), 22)
	_place(_wave, Vector2(0.5, 0.0), Rect2(-200, 38, 400, 30))  # top middle
	_wave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# A small cross, always there: where the chain shoots (user, 2026-12-03).
	for bar in [Rect2(-6, -2, 12, 4), Rect2(-2, -6, 4, 12), Rect2(-5, -1, 10, 2), Rect2(-1, -5, 2, 10)]:
		var line := ColorRect.new()
		line.color = Color(0.05, 0.03, 0.01, 0.6) if bar.size.x * bar.size.y > 20.0 else Color.WHITE  # a dark rim under it
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(line)
		_place(line, Vector2(0.5, 0.5), bar)
	# With a bow or spell weapon, a gold reticle around it: four arms with a gap (user, 2026-11-05).
	_reticle = Control.new()
	_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_reticle)
	_place(_reticle, Vector2(0.5, 0.5), Rect2(0, 0, 0, 0))
	for arm in [Rect2(-16, -1.5, 9, 3), Rect2(7, -1.5, 9, 3), Rect2(-1.5, -16, 3, 9), Rect2(-1.5, 7, 3, 9)]:
		var shade := ColorRect.new()
		shade.color = Color(0.05, 0.03, 0.01, 0.8)
		shade.position = arm.position - Vector2(1, 1)
		shade.size = arm.size + Vector2(2, 2)
		_reticle.add_child(shade)
		var line := ColorRect.new()
		line.color = UiStyle.GOLD
		line.position = arm.position
		line.size = arm.size
		_reticle.add_child(line)

	# The heavy's charge bar under the crosshair (combat feel plan, 2026-11-18): only while you
	# charge, filling red, then orange, then yellow.
	_charge = ColorRect.new()
	_charge.color = Color(0.05, 0.03, 0.01, 0.8)
	_charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_charge)
	_place(_charge, Vector2(0.5, 0.5), Rect2(-32, 26, 64, 7))
	_charge_fill = ColorRect.new()
	_charge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_charge_fill.position = Vector2(1, 1)
	_charge_fill.size = Vector2(0, 5)
	_charge.add_child(_charge_fill)
	_charge.visible = false

	_stats = _label(root, "", 14)
	_place(_stats, Vector2(1.0, 0.0), Rect2(-260, 160, 240, 80))
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_stats.visible = false  # the test numbers show with the F1 help, or in god mode

	_abilities = _label(root, "", 15)
	_place(_abilities, Vector2(0.5, 1.0), Rect2(-450, -46, 900, 30))
	_abilities.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_message = UiStyle.title(_label(root, "", 34), 34)
	_place(_message, Vector2(0.5, 0.5), Rect2(-500, -200, 1000, 50))
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_help = _label(root, HELP, 15)
	_place(_help, Vector2(0.0, 1.0), Rect2(20, -190, 900, 150))
	_help.visible = false

	_boss_box = VBoxContainer.new()
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_boss_box, Vector2(0.5, 0.0), Rect2(-280, 64, 560, 50))
	root.add_child(_boss_box)
	_boss_name = UiStyle.title(_label(_boss_box, "", 20), 20)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_bar = _bar(_boss_box, UiStyle.BLOOD)
	_boss_bar.custom_minimum_size = Vector2(560, 14)
	_boss_box.visible = false

	# Pantheon Valley: your godly gifts, the offer screen and the spyglass.
	_godly_gifts = _label(root, "", 15)
	_place(_godly_gifts, Vector2(1.0, 0.5), Rect2(-300, -140, 280, 280))
	_build_choice(root)
	_build_spyglass(root)


## The boss fighting near you: a boss or mini boss (by its sheet role) that's after you.
func _find_boss() -> Enemy:
	var best: Enemy = null
	var best_d := BOSS_RANGE
	for e in get_tree().get_nodes_in_group("enemies"):
		var u: Enemy = e as Enemy
		if u == null or u.is_dead():
			continue
		var big := GameData.text(u.unit, "role") in ["Boss", "Miniboss"]
		if not big or u.target == null:
			continue
		var d := u.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = u
	return best


func _process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	_boss_look -= delta
	if _boss_look <= 0.0:
		_boss_look = 0.25
		boss = _find_boss()
	_boss_box.visible = boss != null and is_instance_valid(boss) and not boss.is_dead()
	if _boss_box.visible:
		_boss_name.text = GameData.text(boss.unit, "display_name", boss.unit_id)
		_boss_bar.max_value = boss.health.max_hp
		_boss_bar.value = boss.health.hp
	_reticle.visible = player.crosshair_shown()
	_update_spyglass(delta)
	if Run.active:
		var owed := "   ·   %d to choose at a shrine" % Run.state.pending_level_ups if Run.state.pending_level_ups > 0 else ""
		_level_label.text = "Level %d   ·   %d / %d XP%s   ·   %d potions [H]   ·   %d supplies%s" % [Run.state.level, Run.state.xp, LevelSystem.xp_to_next(Run.state.level), owed, Run.state.potions, Run.state.supplies, _mount_text()]
	_level_label.visible = Run.active
	var gifts: Array = ["Godly Gifts"]
	for b in player.godly_gifts.owned:
		gifts.append("· %s%s" % [GameData.text(b.def, "display_name"), "" if b.rank == 1 else " (rank %d)" % b.rank])
	_godly_gifts.text = "\n".join(gifts) if gifts.size() > 1 else ""
	var charge: float = player.charge_shown()
	_charge.visible = charge >= 0.0
	if _charge.visible:
		_charge_fill.size.x = 62.0 * charge
		_charge_fill.color = Color(0.85, 0.12, 0.08) if charge < 0.34 else (Color(0.95, 0.5, 0.1) if charge < 0.67 else Color(1.0, 0.85, 0.2))
	# Spells hit anything in the wider circle: their reticle is that wide.
	_hp_bar.max_value = player.health.max_hp
	_hp_bar.value = player.health.hp
	_hp_label.text = "%s   %d / %d" % [GameData.text(GameData.god(player.god_id), "display_name"), ceili(player.health.hp), ceili(player.health.max_hp)]
	_stamina_bar.max_value = player.max_stamina
	_stamina_bar.value = player.stamina
	var parts: Array = []
	for slot in [["Q", "Signature"], ["E", "Special"], ["R", "Ultimate"]]:
		var a: Dictionary = player.abilities.defs.get(slot[1], {})
		var left: float = player.abilities.ready_in(slot[1])
		parts.append("[%s] %s %s" % [slot[0], GameData.text(a, "display_name", slot[1]), "ready" if left <= 0.0 else "%.0fs" % ceilf(left)])
	parts.append("Fists: walk over a weapon to take it" if player.weapon_id == GameData.FISTS
		else "[G] Throw the %s" % GameData.text(player.weapon(), "display_name", player.weapon_id))
	_abilities.text = "   ".join(parts)
	if waves != null:
		if waves.wave < 0:
			_wave.text = "" if idle_text == "" else "%s   ·   %d enemies" % [idle_text, waves.alive()]
		else:
			_wave.text = "Wave %d   ·   %d enemies" % [waves.wave + 1, waves.alive()]
	_stats.visible = _help.visible or player.god_mode
	_stats.text = "%d FPS\nattackers %d / %d\nseed %d%s" % [Engine.get_frames_per_second(),
		director.attackers() if director != null else 0, GameData.tuning.max_attackers, RunRng.seed_value,
		"\nGOD MODE" if player.god_mode else ""]


var _screen_flash: ColorRect
var _flash_tween: Tween


## One frame of color over the whole screen, fading fast (the crush's red flash, user 2026-11-18).
func flash(color: Color, seconds := 0.12) -> void:
	if _screen_flash == null:
		_screen_flash = ColorRect.new()
		_screen_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_screen_flash)
	_screen_flash.color = color
	_screen_flash.visible = true
	if _flash_tween != null:
		_flash_tween.kill()  # else its end hides this newer flash early
	var tw := _screen_flash.create_tween()
	_flash_tween = tw
	tw.tween_property(_screen_flash, "color:a", 0.0, seconds)
	tw.tween_callback(func(): _screen_flash.visible = false)


var _message_serial := 0  ## each message's number, so an older one's timer can't clear a newer one


func show_message(text: String, seconds := 2.5) -> void:
	_message.text = text
	_message_serial += 1
	if seconds > 0.0:
		get_tree().create_timer(seconds, true, false, true).timeout.connect(_clear_message.bind(_message_serial))


func _clear_message(serial: int) -> void:
	if serial == _message_serial:
		_message.text = ""


func toggle_help() -> void:
	_help.visible = not _help.visible


## A big button in the middle of the screen (e.g. "Try again").
func show_action(text: String, action: Callable) -> void:
	var b := Button.new()
	_action = b
	b.text = text
	b.add_theme_font_size_override("font_size", 20)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	_place(b, Vector2(0.5, 0.5), Rect2(-180, 60, 360, 56))
	b.pressed.connect(action)
	get_node("Root").add_child(b)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	b.grab_focus()


## Pins a control to a screen point (0..1 on each axis) with a pixel rect relative to it.
func _place(c: Control, anchor: Vector2, rect: Rect2) -> void:
	c.anchor_left = anchor.x
	c.anchor_right = anchor.x
	c.anchor_top = anchor.y
	c.anchor_bottom = anchor.y
	c.offset_left = rect.position.x
	c.offset_top = rect.position.y
	c.offset_right = rect.position.x + rect.size.x
	c.offset_bottom = rect.position.y + rect.size.y


func _label(parent: Node, text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## Dark ink on the parchment scroll, bold for the title line.
func _ink(l: Label, bold: bool) -> Label:
	if bold:
		l.add_theme_font_override("font", UiStyle.font(600))
	l.add_theme_color_override("font_color", UiStyle.INK)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return l


func _bar(parent: Node, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(620, 16)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", UiStyle.fill(color))
	bar.add_theme_stylebox_override("background", UiStyle.trough())
	parent.add_child(bar)
	return bar


# ---------------------------------------------------------------- from Pantheon Valley (2026-12-18)
signal godly_gift_chosen(godly_gift_id: String)


signal level_up_chosen(upgrade_id: String)


## The godly gift id picked from a god ("" for none).
signal god_chosen(choice: String)


## Any other choice opened with offer_choice(): its kind and the picked id.
signal choice_made(kind: String, id: String)


var _spy_ring: Control


var _spy_label: Label


var _spy_look := 0.0


var spied: Node3D  ## the creature in the middle of the spyglass, or null




var _level_label: Label


var _godly_gifts: Label


var _choice: PanelContainer


var _choice_title: Label


var _choice_buttons: Array = []


var _offer: Array = []


var _offer_kind := "godly_gift"  ## "godly gift" or "level"


var _waiting_choices: Array = []  ## [[kind, title, ids, texts]] offered while another menu was open


## "[X] War Ram 120/150", or how long until it can be called again.
func _mount_text() -> String:
	var m: Mount = player.mount
	if m == null or not m.has_mount():
		return ""
	var name := GameData.text(m.data, "display_name")
	if m.cooldown > 0.0:
		return "\n[X] %s recovering: %ds" % [name, ceili(m.cooldown)]
	if m.max_hp <= 0.0:
		return "\n[X] %s" % name
	return "\n[X] %s %d / %d" % [name, ceili(m.hp), ceili(m.max_hp)]


## The spyglass (user, 2026-11-06): a dark ring around a narrow view; whatever is in the middle
## is named, with what it is, how it feels about you and its health, and goes in the bestiary.
class SpyRing extends Control:
	func _draw() -> void:
		var r := size.y * 0.44
		var w := size.length()
		draw_arc(size * 0.5, r + w * 0.5, 0.0, TAU, 72, Color(0, 0, 0, 0.92), w)
		draw_arc(size * 0.5, r, 0.0, TAU, 72, Color(0.55, 0.42, 0.2), 5.0)


func _build_spyglass(root: Control) -> void:
	_spy_ring = SpyRing.new()
	_spy_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	_spy_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spy_ring.visible = false
	root.add_child(_spy_ring)
	_spy_ring.resized.connect(_spy_ring.queue_redraw)
	_spy_label = _label(root, "", 20)
	_spy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_spy_label, Vector2(0.5, 0.78), Rect2(-360, 0, 720, 90))
	_spy_label.visible = false


func _update_spyglass(delta: float) -> void:
	if _spy_ring == null:
		return
	_spy_ring.visible = player.spying
	_spy_label.visible = player.spying
	if not player.spying:
		spied = null
		return
	_spy_look -= delta
	if _spy_look <= 0.0:
		_spy_look = 0.1
		spied = spy_target()
		if spied != null:
			Meta.discover(str(spied.get("unit_id")))
	_spy_label.text = describe(spied) if spied != null and is_instance_valid(spied) else "Look at a creature to identify it"


## The creature nearest the middle of the view, within the spyglass's range.
func spy_target() -> Node3D:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return null
	var from := cam.global_position
	var look := -cam.global_basis.z
	var best: Node3D = null
	var best_angle := deg_to_rad(maxf(GameData.tuning.spyglass_fov * 0.12, 0.6))
	for group in ["enemies", "villagers", "allies"]:
		for e in get_tree().get_nodes_in_group(group):
			if not e is Enemy or e.is_dead():
				continue
			var to: Vector3 = e.global_position + Vector3.UP * e.aim_height() - from
			if to.length() > GameData.tuning.spyglass_range:
				continue
			var a := look.angle_to(to)
			if a < best_angle:
				best_angle = a
				best = e
	return best


static func describe(e: Node3D) -> String:
	var u: Dictionary = e.get("unit")
	var mood: String = {Enemy.Team.HOSTILE: "Hostile", Enemy.Team.FRIENDLY: "Friendly", Enemy.Team.NEUTRAL: "Passive"}.get(e.get("team"), "")
	var hp: HealthComponent = e.get("health")
	return "%s%s   ·   %s %s   ·   %s\n%d / %d health   ·   hits for %d   ·   %d m away" % [
		"Giant " if e.get("giant") else "", GameData.text(u, "display_name", str(e.get("unit_id"))), GameData.text(u, "faction", GameData.text(u, "race_id").capitalize()),
		GameData.text(u, "role"), mood, ceili(hp.hp) if hp else 0, ceili(hp.max_hp) if hp else 0, int(GameData.num(u, "damage")),
		int(e.global_position.distance_to(e.get_viewport().get_camera_3d().global_position)) if e.get_viewport().get_camera_3d() else 0]


func offer_godly_gifts(god_id: String, ids: Array) -> void:
	if ids.is_empty():
		godly_gift_chosen.emit("")
		return
	_open_choice("godly_gift", "%s offers a godly gift" % GameData.text(GameData.god(god_id), "display_name"), ids,
		ids.map(func(id): return _describe(id, ids.find(id) + 1)))


## A god revealed itself: take one of its godly gifts. Your own god stays (user, 2026-11-05:
## no switching gods; the gods you meet add to the build your race's god started).
func offer_god(god_id: String, godly_gift_ids: Array) -> void:
	var g := GameData.god(god_id)
	var ids: Array = []
	var texts: Array = []
	for id in godly_gift_ids:
		if ids.size() >= 3:
			break
		ids.append(id)
		texts.append(_describe(id, ids.size()))
	if ids.is_empty():  # nothing left to give: a menu with no buttons would never close
		god_chosen.emit("")
		return
	_open_choice("god", "%s, %s, appears" % [GameData.text(g, "display_name"), GameData.text(g, "epithet")], ids, texts)


## A choice of up to 3 options (e.g. befriend or attack a tribe). Answers via choice_made.
func offer_choice(kind: String, title: String, ids: Array, texts: Array) -> void:
	_open_choice(kind, title, ids, texts)


## A level-up: pick one of the offered stat upgrades.
func offer_level_up(level: int, ids: Array) -> void:
	if ids.is_empty():
		level_up_chosen.emit("")
		return
	var texts: Array = []
	for i in ids.size():
		var o := GameData.row("level_up_options", ids[i])
		texts.append("%d.  %s  [%s]
%s" % [i + 1, GameData.text(o, "display_name"), GameData.text(o, "rarity"), GameData.text(o, "description")])
	_open_choice("level", "Level %d! Choose an upgrade" % level, ids, texts)


func _open_choice(kind: String, title: String, ids: Array, texts: Array) -> void:
	if _choice.visible:  # one's already open: this one waits its turn, so nothing offered is lost
		_waiting_choices.append([kind, title, ids, texts])
		return
	_offer = ids
	_offer_kind = kind
	_message.text = ""  # the panel has the stage
	_choice_title.text = title
	for i in _choice_buttons.size():
		var btn: Button = _choice_buttons[i]
		btn.visible = i < ids.size()
		if btn.visible:
			btn.text = texts[i]
	_choice.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func is_choosing() -> bool:
	return _choice.visible


func _describe(id: String, number: int) -> String:
	var def := GameData.row("godly_gifts", id)
	var duo := def.is_empty()
	if duo:
		def = GameData.row("duo_godly_gifts", id)
	var rank: int = player.godly_gifts.rank_of(id)
	var tag := "DUO · " if duo else ""
	var rank_text := "  (rank %d)" % (rank + 1) if rank > 0 else ""
	return "%d.  %s%s  [%s]%s\n%s" % [number, tag, GameData.text(def, "display_name"), GameData.text(def, "rarity"), rank_text, GameData.text(def, "description")]


func _pick(index: int) -> void:
	if not _choice.visible or index >= _offer.size():
		return
	_choice.visible = false
	get_tree().paused = false
	if _offer_kind == "level":
		level_up_chosen.emit(_offer[index])
	elif _offer_kind == "god":
		god_chosen.emit(_offer[index])
	elif _offer_kind == "godly_gift":
		godly_gift_chosen.emit(_offer[index])
	else:
		choice_made.emit(_offer_kind, _offer[index])
	if not _choice.visible and not _waiting_choices.is_empty():
		_open_choice.callv(_waiting_choices.pop_front())
	if not _choice.visible:  # the next page (the elder's) keeps the cursor where it is, not captured and freed
		Input.mouse_mode = mouse_after_choice()


var _action: Button  ## a big button waiting for a click ("Back to the start screen")


## The mouse after a menu closes: back to the camera, unless a big button still waits for a
## click (playtest 2026-11-05: a level-up on the final kill took the mouse from "Back to the start screen").
func mouse_after_choice() -> Input.MouseMode:
	return Input.MOUSE_MODE_VISIBLE if is_instance_valid(_action) and _action.is_visible_in_tree() else Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not _choice.visible:
		return
	for i in 3:
		if event.is_action_pressed("choose_%d" % (i + 1)):
			_pick(i)
			get_viewport().set_input_as_handled()


func _build_choice(root: Control) -> void:
	_choice = PanelContainer.new()
	_choice.add_theme_stylebox_override("panel", UiStyle.panel())
	_place(_choice, Vector2(0.5, 0.5), Rect2(-330, -220, 660, 0))
	_choice.visible = false
	root.add_child(_choice)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	_choice.add_child(box)
	_choice_title = UiStyle.title(_label(box, "", 24), 24)
	_choice_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in 3:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(620, 80)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.pressed.connect(_pick.bind(i))
		box.add_child(btn)
		_choice_buttons.append(btn)
