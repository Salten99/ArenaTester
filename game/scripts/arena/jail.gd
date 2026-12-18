class_name Jail
## The enemy types you have defeated (user, 2026-11-26): each one you kill is locked up in its cell in the
## museum. Saved to user://jail.cfg so it lasts between sessions.

static var path := "user://jail.cfg"  ## tests point this elsewhere so they don't fill your jail
## Types already in the saved jail, so a kill of a known type doesn't read the file again.
static var _saved := {}


static func unlocked() -> Array:
	var cfg := ConfigFile.new()
	cfg.load(path)
	return cfg.get_value("jail", "defeated", [])


static func unlock(unit_id: String) -> void:
	if not FileAccess.file_exists(path):
		_saved.clear()  # the file is gone (a test, a fresh start): nothing is known to be saved
	elif _saved.has(unit_id):
		return
	elif ConfigFile.new().load(path) != OK:
		return  # unreadable: keep it rather than overwrite every earlier kill
	var have := unlocked()
	for id in have:
		_saved[id] = true
	if unit_id in have:
		return
	have.append(unit_id)
	var cfg := ConfigFile.new()
	cfg.set_value("jail", "defeated", have)
	if cfg.save(path) != OK:
		push_warning("Couldn't save the jail to " + path)
	else:
		_saved[unit_id] = true
