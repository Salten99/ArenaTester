extends Node
## Playtest numbers: how long you've played, deaths, kills and where a frame's time goes.
## F11 shows them on screen; events are also written to user://playtest_log.txt.
## The game reports events here; nothing here changes gameplay.

const LOG_PATH := "user://playtest_log.txt"
const MAX_LOG_BYTES := 1_000_000

## Tests turn this off so they never write the real log.
var persist := true
var session_start := 0
var deaths := 0
var kills := 0
var _layer: CanvasLayer
var _label: Label
var _session_logged := false
var _run_open := false
var _run_start := 0
var _run_kills := 0
## The last line logged (kept even when persist is off, so tests can read it).
var last_event := ""


func _ready() -> void:
	session_start = Time.get_ticks_msec()
	process_mode = Node.PROCESS_MODE_ALWAYS
	Combat.killed.connect(_on_killed)
	_layer = CanvasLayer.new()
	_layer.layer = 60
	_layer.visible = false
	add_child(_layer)
	var panel := PanelContainer.new()
	panel.theme = UiStyle.theme()
	var style := UiStyle.panel()
	style.set_content_margin_all(10)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(16, 300)
	_layer.add_child(panel)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 15)
	panel.add_child(_label)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("playtest_overlay"):
		_layer.visible = not _layer.visible


func _process(_delta: float) -> void:
	if _layer.visible:
		_label.text = summary()


## The overlay text.
func summary() -> String:
	var lines := ["PLAYTEST  (F11 hides)", "Session %s" % _clock((Time.get_ticks_msec() - session_start) / 1000.0)]
	lines.append("Deaths %d   ·   kills %d   ·   %d fps" % [deaths, kills, Engine.get_frames_per_second()])
	# Where a frame's time goes: scripts (_process), physics ticks (scripts + Jolt), and what is drawn.
	lines.append("Frame %.1f ms   ·   scripts %.1f   ·   physics %.1f   ·   draw calls %d   ·   units %d" % [
		1000.0 / maxf(Engine.get_frames_per_second(), 1.0), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), get_tree().get_nodes_in_group("enemies").size()])
	return "\n".join(lines)


## A fight began (Arena._ready): logged with its mode, god and seed.
func run_started(mode: String, god_id: String, seed_value: int) -> void:
	run_ended("left")  # a run still open was left without an end (a scene change we didn't hear about)
	_run_open = true
	_run_start = Time.get_ticks_msec()
	_run_kills = kills
	_log("run started: %s, %s (seed %d)" % [mode, god_id, seed_value])


## A fight ended: how ("died", "left" for a restart or the menu, "quit"), how long it lasted and its kills.
## Only the first end of a run is logged.
func run_ended(how: String, detail := "") -> void:
	if not _run_open:
		return
	_run_open = false
	var line := "run ended (%s) after %s, %d kills" % [how, _clock((Time.get_ticks_msec() - _run_start) / 1000.0), kills - _run_kills]
	_log(line + (", " + detail if detail != "" else ""))


## You fell; `detail` adds what the mode knows (the endless arena's wave).
func death(detail := "") -> void:
	deaths += 1
	if _run_open:
		run_ended("died", detail)
	else:
		_log("died")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		run_ended("quit")  # closing the window: log the run before the scene is torn down


func _on_killed(target: Node, _info: DamageInfo) -> void:
	if target is Enemy:
		kills += 1


func _log(text: String) -> void:
	last_event = text
	if not persist:
		return
	if not _session_logged:
		_session_logged = true  # one header per session that actually does something
		_log("session started")
	# Over MAX_LOG_BYTES the log starts fresh, so it never grows without end.
	var f := FileAccess.open(LOG_PATH, FileAccess.READ_WRITE) if FileAccess.file_exists(LOG_PATH) else null
	if f == null or f.get_length() >= MAX_LOG_BYTES:
		f = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line("%s  [%s]  %s" % [Time.get_datetime_string_from_system(), _clock((Time.get_ticks_msec() - session_start) / 1000.0), text])


static func _clock(seconds: float) -> String:
	var s := int(maxf(seconds, 0.0))
	return "%d:%02d" % [s / 60, s % 60]
