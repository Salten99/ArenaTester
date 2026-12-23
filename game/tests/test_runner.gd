extends "res://tests/test_base.gd"
## Automated tests: runs every test in the suites below, in this order. Run from the ArenaGame folder:
##   tools\run_tests.bat
## ONLY=test_spells,test_cleave runs just those. Exit code 0 = all passed.

const SUITES := [
	preload("res://tests/tests_arena.gd"),
	preload("res://tests/tests_player.gd"),
	preload("res://tests/tests_combat.gd"),
	preload("res://tests/tests_spells.gd"),
	preload("res://tests/tests_regressions.gd"),
	preload("res://tests/tests_battle_objects.gd"),
]


func _ready() -> void:
	Playtest.persist = false
	await get_tree().process_frame
	var tests := [
		"test_data_loads", "test_data_is_consistent", "test_rng_is_deterministic", "test_damage_pipeline",
		"test_fire_ticks", "test_dodge_iframes", "test_move_freely", "test_hit_harder", "test_god_moves", "test_guardian_parry", "test_charge_throws_you",
		"test_attack_tokens",
		"test_ability_cast", "test_breakable_props", "test_ranged_shots_can_be_dodged", "test_aimed_ultimate", "test_ultimate_circles", "test_fire_ultimate", "test_stone_eruption", "test_spells", "test_ragdoll_death", "test_performance_40_enemies",
		"test_sprint_and_jump", "test_double_jump", "test_specials", "test_sand_demon", "test_slide_boost_and_crouch", "test_models_and_animations",
		"test_one_god_per_race",
		"test_void_mark", "test_all_movesets", "test_weapon_choice", "test_element_effects", "test_controls_rebind", "test_stamina", "test_checklist_viewer", "test_shelved_races", "test_weapons_and_classes", "test_wings", "test_own_effects", "test_stone_status", "test_launches_and_ragdolls", "test_top_review_fixes", "test_throw_key_and_weapon_aura", "test_myths", "test_pin_to_wall", "test_aiming", "test_fists_pickups_and_throws", "test_weapon_launch_knocks_on", "test_knock_on_effects", "test_paired_claws", "test_practice_picks", "test_demon_and_wings", "test_art_checklist", "test_combat_feel", "test_blood_and_falls", "test_audit_fixes", "test_audit_fixes_2", "test_hit_effects", "test_rhythm_and_charge", "test_weapon_and_spell_feel", "test_grab_crush_hurl", "test_large_grab", "test_chain_grab", "test_chain_colossus", "test_chain_surfaces", "test_throwable_items", "test_body_split", "test_crowd_split", "test_strike_frames", "test_anim_library", "test_endless_waves", "test_playtest_run_log", "test_impact_sounds", "test_arena_menu", "test_arena_tactics", "test_grab_aim_and_slams", "test_training_ground", "test_arena_textures", "test_arena_look", "test_mythical_roster", "test_tutorial", "test_hitstop_in_slow_motion", "test_test_arena_and_start_menu", "test_element_head", "test_pixelfx_effects", "test_hit_reactions", "test_aim_every_spell", "test_lance_flight_and_shoulder_camera", "test_walls_and_ledges", "test_audit_fixes_3", "test_audit_fixes_4", "test_audit_fixes_5", "test_audit_fixes_6", "test_speed_fixes", "test_rework_settings_and_guns", "test_exit_gate", "test_test_layout_picker", "test_field_battle", "test_field_battle_element", "test_field_battle_swings", "test_field_battle_400", "test_sand_dust", "test_sand_wave_travels", "test_field_battle_maps", "test_ballista", "test_oil_barrel", "test_rally_banner", "test_weapon_rack", "test_breakable_pillar", "test_block_structures", "test_block_yard", "test_new_features_scene", "test_bridge_stairs", "test_stone_bursts", "test_weapons_on_stone", "test_cleave_and_chain_on_blocks", "test_review_lane_a", "test_review_lane_b", "test_review_decisions", "test_review_lane_c", "test_cleave", "test_audit_fixes_7", "test_get_up_keeps_bones_sized", "test_playtest_frame_without_overlay", "test_input_actions_registered", "test_wave_ramp_on_physics_ticks",
	]
	if OS.get_environment("ONLY") != "":  # ONLY=test_mount,test_spells runs just those
		tests = tests.filter(func(name): return name in OS.get_environment("ONLY").split(","))
	var suites: Array = SUITES.map(func(s): return s.new())
	for s in suites:
		add_child(s)
	for t in tests:
		var suite: Node = suites.filter(func(s): return s.has_method(t))[0]
		await suite._setup()
		var before := _failures.size()
		await suite.call(t)
		var done := tests.find(t) + 1
		var bar := "#".repeat(done * 20 / tests.size()).rpad(20, "-")  # a progress bar: [#####---------------] 17/69
		print(("PASS  " if _failures.size() == before else "FAIL  ") + "[%s] %d/%d  " % [bar, done, tests.size()] + t)
		suite._teardown()
	print("\n%d checks passed, %d failed" % [_passed, _failures.size()])
	for f in _failures:
		print("  - " + f)
	get_tree().quit(1 if _failures.size() > 0 else 0)
