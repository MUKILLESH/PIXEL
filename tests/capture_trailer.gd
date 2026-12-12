extends SceneTree
## Generates a curated 19-shot Full HD (1920x1080, 3x nearest-neighbor) chronological
## trailer screenshot pack under docs/trailer/.
## Isolated save path; never touches user saves.

const TMP_SAVE := "user://capture_trailer_tmp.json"
const QuestManagerScript = preload("res://scripts/systems/quest_manager.gd")

func _init() -> void:
	call_deferred("capture")

func frames(count: int = 4) -> void:
	for _i in range(count):
		await physics_frame

func _wait_scene(expected: String) -> Node2D:
	for _i in range(60):
		await process_frame
		if current_scene != null and current_scene.name == expected:
			await frames(5)
			return current_scene as Node2D
	return null

func _clear_hud_banners(hud: CanvasLayer) -> void:
	hud.set("_region_fade_alpha", 0.0)
	hud.set("_region_banner_timer", 0.0)
	if hud.get("transition_fade") != null:
		hud.transition_fade.color.a = 0.0
	if hud.get("region_banner") != null:
		hud.region_banner.visible = false

func _save_shot(out_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.resize(1920, 1080, Image.INTERPOLATE_NEAREST)
	var out_path := "res://docs/trailer/" + out_name
	var err := img.save_png(out_path)
	if err != OK:
		push_error("Failed saving: " + out_path)
		quit(1)
		return
	print("SAVED: " + out_path)

func _pose_and_save(world: Node2D, player_pos: Vector2, facing: int, out_name: String, show_world_prompts: bool = false) -> void:
	var hud: CanvasLayer = world.get_node("HUD")
	var player := world.get_node("Actors/Player") as CharacterBody2D
	var cam := player.get_node("Camera2D") as Camera2D
	_clear_hud_banners(hud)
	player.position = player_pos
	player.facing = facing
	player.queue_redraw()
	cam.snap_to_target()
	await frames(4)
	if not show_world_prompts:
		var prompt_lbl := hud.get_node_or_null("Prompt") as Control
		if prompt_lbl != null:
			prompt_lbl.visible = false
		for actor in world.get_node("Actors").get_children():
			var ind := actor.get_node_or_null("Indicator") as Label
			if ind != null:
				ind.visible = false
	await create_timer(0.15).timeout
	await _save_shot(out_name)

func _finish_qm_display(qm: Node) -> void:
	qm.current_index = qm.objectives.size()
	qm.objective_changed.emit(qm.get_current_objective_id(), qm.get_current_objective_text())

func capture() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/trailer"))
	QuestManagerScript.reset_session_state()

	# =========================================================
	# PROLOGUE — BELLHAVEN VILLAGE
	# =========================================================
	change_scene_to_file("res://scenes/sjt_exterior.tscn")
	var bh := await _wait_scene("BellhavenVillage")
	if bh == null:
		quit(1)
		return
	var bh_hud: CanvasLayer = bh.get_node("HUD")
	bh_hud.save_path = TMP_SAVE
	var bh_qm: Node = bh.get_node("QuestManager")
	bh.get_node("Actors/Player").set_physics_process(false)

	# 01: Title Screen over Bellhaven
	_clear_hud_banners(bh_hud)
	bh_hud.open_title_menu("")
	await frames(4)
	await _save_shot("01_title_screen.png")
	bh_hud.title_menu.hide()
	bh.get_node("Actors/Player").set("movement_locked", false)
	if bh_hud.terminal != null:
		bh_hud.terminal.set_dialogue_open(false)

	# 02: Bellhaven Village Square & Belfry
	await _pose_and_save(bh, Vector2(36, 48), 2, "02_prologue_bellhaven_belfry.png")

	# 03: Celestial Rune Disc Puzzle
	bh_qm.talked_npcs = {"caelen": true, "mira": true, "elara": true}
	bh_qm.letter_found = true
	bh_qm.current_index = 3
	bh._sync_world_from_quest()
	var term := bh.get_node("Actors/Terminal") as StaticBody2D
	bh.get_node("Actors/Player").position = Vector2(106, 78)
	bh.get_node("Actors/Player/Camera2D").snap_to_target()
	await frames(3)
	bh_hud.open_rune_puzzle(term)
	var rune_ui := bh_hud.get_node("RunePuzzle")
	rune_ui.set_disc_symbol(0, "MOON")
	rune_ui.set_disc_symbol(1, "SUN")
	rune_ui.set_disc_symbol(2, "STAR")
	await frames(3)
	_clear_hud_banners(bh_hud)
	await _save_shot("03_prologue_rune_puzzle.png")
	rune_ui.hide()

	# =========================================================
	# CHAPTER 1 — BRIARWOOD FOREST
	# =========================================================
	QuestManagerScript.carry_prologue_completed = true
	change_scene_to_file("res://scenes/briarwood_forest.tscn")
	var bw := await _wait_scene("BriarwoodForest")
	if bw == null:
		quit(1)
		return
	var bw_qm: Node = bw.get_node("QuestManager")
	bw.get_node("Actors/Player").set_physics_process(false)
	bw.get_node("Landscape").set("_anim_time", 2.0)

	# 04: Briarwood Broken Bridge & Stream
	await _pose_and_save(bw, Vector2(-90, 18), 0, "04_ch1_briarwood_broken_bridge.png")

	# 05 & 06: Repaired Bridge + Awakened First Beacon with Lyra
	bw_qm.materials_collected = {"plank_1": true, "plank_2": true, "rope_coil": true}
	bw_qm.bridge_repaired = true
	bw_qm.mirror_puzzle_solved = true
	bw_qm.beacon_activated = true
	bw_qm.elena_echo_heard = true
	bw_qm.chapter1_completed = true
	bw_qm.floodmill_unlocked = true
	_finish_qm_display(bw_qm)
	bw._sync_world_from_quest()
	await _pose_and_save(bw, Vector2(-90, -18), 0, "05_ch1_briarwood_repaired_bridge.png")
	await _pose_and_save(bw, Vector2(-16, -182), 0, "06_ch1_briarwood_first_beacon.png")

	# =========================================================
	# CHAPTER 2 — FLOODMILL WETLANDS
	# =========================================================
	QuestManagerScript.carry_chapter1_completed = true
	change_scene_to_file("res://scenes/floodmill_village.tscn")
	var fm := await _wait_scene("FloodmillVillage")
	if fm == null:
		quit(1)
		return
	var fm_qm: Node = fm.get_node("QuestManager")
	fm.get_node("Actors/Player").set_physics_process(false)

	# 07: Drowned Village & Broken Old Watermill
	await _pose_and_save(fm, Vector2(142, 72), 2, "07_ch2_floodmill_drowned_village.png")

	# 08 & 09: Drained Sluice + Second Ancient Beacon
	fm_qm.mill_parts_collected = {"gear": true, "pinion": true, "belt": true}
	fm_qm.watermill_repaired = true
	fm_qm.sluice_solved = true
	fm_qm.sluice_gate_states.assign([2, 1, 3])
	fm_qm.ledger_reconstructed = true
	fm_qm.villagers_truth_discovered = true
	fm_qm.second_beacon_activated = true
	fm_qm.chapter2_completed = true
	fm_qm.ironwatch_unlocked = true
	_finish_qm_display(fm_qm)
	fm._sync_world_from_quest()
	await _pose_and_save(fm, Vector2(20, 22), 0, "08_ch2_floodmill_sluice_drained.png")
	await _pose_and_save(fm, Vector2(92, -172), 0, "09_ch2_floodmill_second_beacon.png")

	# =========================================================
	# CHAPTER 3 — IRONWATCH KEEP
	# =========================================================
	QuestManagerScript.carry_chapter2_completed = true
	change_scene_to_file("res://scenes/ironwatch_keep.tscn")
	var iw := await _wait_scene("IronwatchKeep")
	if iw == null:
		quit(1)
		return
	var iw_qm: Node = iw.get_node("QuestManager")
	iw.get_node("Actors/Player").set_physics_process(false)
	for i in range(2):
		var sentinel: Node2D = iw.get_node("Actors/ShadowSentinel" + str(i + 1))
		sentinel.set_process(false)
		sentinel.set_patrol_phase(0.35 if i == 0 else 2.8)

	# 10: Hall of Crests & Courtyard
	await _pose_and_save(iw, Vector2(-18, 36), 0, "10_ch3_ironwatch_hall_of_crests.png")

	# 11: Shadowed Passage Stealth Sentinels
	iw_qm.crest_puzzle_solved = true
	iw._sync_world_from_quest()
	await _pose_and_save(iw, Vector2(-160, -108), 0, "11_ch3_ironwatch_shadow_passage.png")

	# 12: Beacon Vault & Three-Beacon Triad
	iw_qm.shadow_passage_cleared = true
	iw_qm.warden_confronted = true
	iw_qm.elena_research_found = true
	iw_qm.third_beacon_activated = true
	iw_qm.dawnspire_unlocked = true
	iw_qm.chapter3_completed = true
	_finish_qm_display(iw_qm)
	iw._sync_world_from_quest()
	await _pose_and_save(iw, Vector2(68, -124), 0, "12_ch3_ironwatch_triad_vault.png")

	# =========================================================
	# CHAPTER 4 — DAWNSPIRE MOUNTAIN
	# =========================================================
	QuestManagerScript.carry_chapter3_completed = true
	change_scene_to_file("res://scenes/dawnspire_mountain.tscn")
	var ds := await _wait_scene("DawnspireMountain")
	if ds == null:
		quit(1)
		return
	var ds_qm: Node = ds.get_node("QuestManager")
	ds.get_node("Actors/Player").set_physics_process(false)

	# 13: Repaired Alpine Skybridge above the Chasm
	ds_qm.cliffs_navigated = true
	ds_qm.skybridge_repaired = true
	ds._sync_world_from_quest()
	await _pose_and_save(ds, Vector2(-12, 22), 0, "13_ch4_dawnspire_skybridge.png")

	# 14: Celestial Observatory & Synchronized Great Bell Gate
	ds_qm.observatory_solved = true
	ds_qm.sanctuary_entered = true
	ds_qm.beacons_synchronized = true
	ds_qm.sanctuary_revelation_witnessed = true
	ds_qm.great_bell_gate_unlocked = true
	ds_qm.chapter4_completed = true
	_finish_qm_display(ds_qm)
	ds._sync_world_from_quest()
	await _pose_and_save(ds, Vector2(46, -184), 0, "14_ch4_dawnspire_summit_sanctuary.png")

	# =========================================================
	# CHAPTER 5 & EPILOGUE — GREAT BELL SANCTUM
	# =========================================================
	QuestManagerScript.carry_chapter4_completed = true
	change_scene_to_file("res://scenes/great_bell_sanctum.tscn")
	var gb := await _wait_scene("GreatBellSanctum")
	if gb == null:
		quit(1)
		return
	var gb_hud: CanvasLayer = gb.get_node("HUD")
	gb_hud.save_path = TMP_SAVE
	var gb_qm: Node = gb.get_node("QuestManager")
	gb.get_node("Actors/Player").set_physics_process(false)

	# 15: Hall of Forgotten Names
	gb_qm.great_bell_chamber_entered = true
	gb_qm.lyra_antechamber_spoken = true
	gb_qm.forgotten_hall_investigated = true
	gb_qm.memory_fragments_recovered = {"frag_home": true, "frag_promise": true, "frag_sacrifice": true}
	gb._sync_world_from_quest()
	await _pose_and_save(gb, Vector2(-120, 100), 0, "15_ch5_forgotten_names_hall.png")

	# 16: Heart of the Bell — 3 Conduits Energized
	gb_qm.warden_record_revealed = true
	gb_qm.elena_final_message_heard = true
	gb_qm.memory_binding_examined = true
	gb_qm.beacon_conduits_activated = {"conduit_briarwood": true, "conduit_floodmill": true, "conduit_ironwatch": true}
	gb_qm.protective_network_stabilized = true
	gb._sync_world_from_quest()
	await _pose_and_save(gb, Vector2(46, -54), 0, "16_ch5_heart_conduits_active.png")

	# 17: Last Bell Climax — Severing the Chains & Golden Dawn Break
	gb_qm.binding_severed = true
	gb_qm.storm_resolved = true
	gb_qm.current_index = mini(10, gb_qm.objectives.size() - 1)
	gb_qm.objective_changed.emit(gb_qm.get_current_objective_id(), gb_qm.get_current_objective_text())
	gb._sync_world_from_quest()
	gb_hud.start_story_cinematic("last_bell_climax", Vector2(30, -96), Color(1.0, 0.88, 0.48), "")
	await _pose_and_save(gb, Vector2(46, -54), 0, "17_ch5_last_bell_climax.png")
	gb_hud.get_node("CinematicDirector").finish_story_cinematic(false)

	# 18: Dawn Terrace Epilogue with Lyra & Journal
	gb_qm.last_bell_cinematic_seen = true
	gb_qm.dawn_terrace_returned = true
	gb_qm.epilogue_completed = true
	gb_qm.elena_journal_placed = true
	gb_qm.chapter5_completed = true
	_finish_qm_display(gb_qm)
	gb._sync_world_from_quest()
	var epilogue_lines: Array[String] = [
		"AREN: \"Of places. And of the people we almost forgot.\""
	]
	gb_hud.show_dialogue("THE DAWN TERRACE", epilogue_lines, null)
	await frames(3)
	await _pose_and_save(gb, Vector2(266, -84), 2, "18_epilogue_dawn_terrace.png")
	gb_hud._close_dialogue(false)

	# =========================================================
	# EPILOGUE — BELLHAVEN AT SUNRISE
	# =========================================================
	gb.travel_to_bellhaven_sunrise()
	var bh_sun := await _wait_scene("BellhavenVillage")
	if bh_sun == null:
		quit(1)
		return
	bh_sun.get_node("Actors/Player").set_physics_process(false)
	await _pose_and_save(bh_sun, Vector2(0, 128), 0, "19_epilogue_bellhaven_sunrise.png")

	print("TRAILER SCREENSHOT PACK COMPLETE (19 SHOTS AT 1920x1080)")
	quit(0)
