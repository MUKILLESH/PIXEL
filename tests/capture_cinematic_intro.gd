extends SceneTree
## ASHVALE: THE THIRTEENTH BELL — Cinematic Intro Asset Capture (Spoiler-Free)
## Generates exact 1080p nearest-neighbor screenshots & deterministic 30fps raw PNG frame
## sequences for H.264 MP4 encoding under docs/trailer_capture/.
## Never modifies gameplay, saves, or permanent scene/script files.

const OUT_SCREENSHOTS := "res://docs/trailer_capture/screenshots/"
const TMP_FRAMES_ROOT := "C:/Users/srmuk/.gemini/antigravity/brain/a8646f21-0ec2-42b1-a637-8862e5d7da05/scratch/trailer_frames/"
const QuestManagerScript = preload("res://scripts/systems/quest_manager.gd")

const FPS := 30

func _init() -> void:
	call_deferred("run")

func _ease_in_out(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

func _frames(count: int = 3) -> void:
	for _i in range(count):
		await physics_frame

func _wait_scene(expected: String) -> Node2D:
	for _i in range(60):
		await process_frame
		if current_scene != null and current_scene.name == expected:
			await _frames(4)
			return current_scene as Node2D
	return null

func _enable_cinematic_capture_mode(world: Node2D, hide_player: bool = true) -> Camera2D:
	var hud := world.get_node_or_null("HUD") as CanvasLayer
	if hud != null:
		hud.visible = false
		hud.set_process(false)
		hud.set_process_input(false)
		hud.set_process_unhandled_input(false)
	var player := world.get_node_or_null("Actors/Player") as CharacterBody2D
	if player != null:
		player.movement_locked = hide_player
		player.visible = not hide_player
		if hide_player:
			player.set_physics_process(false)
		var old_cam := player.get_node_or_null("Camera2D") as Camera2D
		if old_cam != null:
			old_cam.enabled = false
	for actor in world.get_node("Actors").get_children():
		if actor.has_method("set_dialogue_open"):
			actor.set_dialogue_open(true)
		var ind := actor.get_node_or_null("Indicator") as Label
		if ind != null:
			ind.visible = false
	var cin_cam := Camera2D.new()
	cin_cam.name = "CinematicCaptureCamera"
	cin_cam.top_level = true
	cin_cam.position_smoothing_enabled = false
	world.add_child(cin_cam)
	cin_cam.make_current()
	return cin_cam

func _suppress_indicators(world: Node2D) -> void:
	for actor in world.get_node("Actors").get_children():
		var ind := actor.get_node_or_null("Indicator") as Label
		if ind != null:
			ind.visible = false

func _capture_screenshot(cam: Camera2D, focus: Vector2, zoom_val: Vector2, out_filename: String, world: Node2D) -> void:
	cam.zoom = zoom_val
	cam.global_position = focus.round()
	_suppress_indicators(world)
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.resize(1920, 1080, Image.INTERPOLATE_NEAREST)
	var full_path := OUT_SCREENSHOTS + out_filename
	var err := img.save_png(full_path)
	if err != OK:
		push_error("Failed saving screenshot: " + full_path)
		quit(1)
		return
	print("SHOT SAVED: " + full_path)

func _capture_clip(
	world: Node2D,
	cam: Camera2D,
	clip_id: String,
	duration_sec: float,
	start_focus: Vector2,
	end_focus: Vector2,
	start_zoom: Vector2,
	end_zoom: Vector2,
	frame_cb: Callable = Callable()
) -> void:
	var frame_dir := TMP_FRAMES_ROOT + clip_id + "/"
	DirAccess.make_dir_recursive_absolute(frame_dir)
	var total_frames := int(round(duration_sec * float(FPS)))
	for i in range(total_frames):
		var t: float = float(i) / float(maxi(1, total_frames - 1))
		var e: float = _ease_in_out(t)
		var cur_focus: Vector2 = start_focus.lerp(end_focus, e)
		var cur_zoom: Vector2 = start_zoom.lerp(end_zoom, e)
		if frame_cb.is_valid():
			var override_focus: Variant = frame_cb.call(i, total_frames, t, e, cur_focus)
			if override_focus is Vector2:
				cur_focus = override_focus
		cam.zoom = cur_zoom
		cam.global_position = cur_focus
		_suppress_indicators(world)
		# Step 2 physics ticks (~1/30s @ 60Hz) so native animations & particles run smoothly
		await physics_frame
		await physics_frame
		await RenderingServer.frame_post_draw
		var img: Image = root.get_texture().get_image()
		var fp := frame_dir + ("frame_%04d.png" % (i + 1))
		var err := img.save_png(fp)
		if err != OK:
			push_error("Failed saving clip frame: " + fp)
			quit(1)
			return
	print("CLIP FRAMES SAVED: %s (%d frames @ %dfps)" % [clip_id, total_frames, FPS])

func run() -> void:
	# Mute runtime game audio cleanly so clips have zero unwanted background synthesis
	for b in range(AudioServer.bus_count):
		AudioServer.set_bus_mute(b, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_SCREENSHOTS))
	DirAccess.make_dir_recursive_absolute(TMP_FRAMES_ROOT)
	QuestManagerScript.reset_session_state()

	# =========================================================================
	# BELLHAVEN CAPTURES: 01, 02, 03, 04, 05a/b/c, 13
	# =========================================================================
	change_scene_to_file("res://scenes/sjt_exterior.tscn")
	var bh := await _wait_scene("BellhavenVillage")
	if bh == null:
		quit(1)
		return
	var cam := _enable_cinematic_capture_mode(bh, true)
	var sun_mod := bh.get_node_or_null("SunriseModulate") as CanvasModulate

	# CAPTURE 01 — BELLHAVEN ESTABLISHING SHOT (1 PNG + 6.0s clip)
	await _capture_screenshot(cam, Vector2(-6, -18), Vector2(1.0, 1.0), "01_bellhaven_establishing.png", bh)
	await _capture_clip(bh, cam, "01_bellhaven_establishing", 6.0, Vector2(-28, -10), Vector2(14, -24), Vector2(1.0, 1.0), Vector2(1.0, 1.0))

	# CAPTURE 02 — THE VILLAGE BELL (Peaceful -> 13th Toll Transition, 1 PNG + 7.0s clip)
	await _capture_screenshot(cam, Vector2(6, -102), Vector2(1.55, 1.55), "02_village_bell.png", bh)
	await _capture_clip(
		bh, cam, "02_village_bell", 7.0,
		Vector2(6, -68), Vector2(6, -108),
		Vector2(1.50, 1.50), Vector2(1.62, 1.62),
		func(_i: int, _n: int, t: float, _e: float, f: Vector2) -> Vector2:
			if sun_mod != null:
				if t < 0.45:
					sun_mod.color = Color(1.0, 1.0, 1.0, 1.0)
				else:
					var storm_t := clampf((t - 0.45) / 0.35, 0.0, 1.0)
					sun_mod.color = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(0.58, 0.60, 0.80, 1.0), _ease_in_out(storm_t))
			# Subtle low-frequency bell toll resonance vibration on strike around t=0.45..0.58
			if t >= 0.45 and t <= 0.58:
				var damp := 1.0 - (t - 0.45) / 0.13
				return f + Vector2(sin(t * 210.0) * 1.4 * damp, cos(t * 170.0) * 0.9 * damp)
			return f
	)
	if sun_mod != null:
		sun_mod.color = Color(1.0, 1.0, 1.0, 1.0)

	# CAPTURE 04 — ELENA'S CLUES (Survey Chest, Rolled Map & Seal, 1 PNG + 4.0s clip)
	var chest := bh.get_node_or_null("Actors/MothersLetter")
	if chest != null:
		chest.set("letter_highlighted", true)
		chest.queue_redraw()
	await _capture_screenshot(cam, Vector2(-84, 30), Vector2(1.85, 1.85), "04_elenas_clues.png", bh)
	await _capture_clip(bh, cam, "04_elenas_clues", 4.0, Vector2(-72, 22), Vector2(-88, 30), Vector2(1.75, 1.75), Vector2(1.92, 1.92))

	# CAPTURE 05 — KEY VILLAGE CHARACTERS (3 separate clean PNGs)
	await _capture_screenshot(cam, Vector2(52, 46), Vector2(1.85, 1.85), "05a_master_caelen.png", bh)
	await _capture_screenshot(cam, Vector2(122, -24), Vector2(1.85, 1.85), "05b_mira_blacksmith.png", bh)
	await _capture_screenshot(cam, Vector2(-18, 128), Vector2(1.85, 1.85), "05c_sister_elara.png", bh)

	# CAPTURE 03 — AREN, OUR PROTAGONIST (1 PNG + 5.0s authentic walk/idle clip)
	var aren := bh.get_node("Actors/Player") as CharacterBody2D
	aren.visible = true
	aren.movement_locked = false
	aren.set_physics_process(true)
	aren.position = Vector2(36, 70)
	aren.facing = 3 # down-left toward camera along plaza
	aren.queue_redraw()
	await _frames(3)
	await _capture_screenshot(cam, Vector2(10, 68), Vector2(1.60, 1.60), "03_aren_protagonist.png", bh)
	await _capture_clip(
		bh, cam, "03_aren_protagonist", 5.0,
		Vector2(10, 68), Vector2(-28, 86),
		Vector2(1.60, 1.60), Vector2(1.62, 1.62),
		func(_i: int, _n: int, t: float, _e: float, _f: Vector2) -> Vector2:
			for act in ["move_left", "move_right", "move_up", "move_down"]:
				if Input.is_action_pressed(act):
					Input.action_release(act)
			if t < 0.72:
				Input.action_press("move_left")
				Input.action_press("move_down")
			else:
				aren.facing = 2 # come to serene idle facing forward/rightward
			return aren.global_position + Vector2(0, -14)
	)
	for act in ["move_left", "move_right", "move_up", "move_down"]:
		if Input.is_action_pressed(act):
			Input.action_release(act)
	aren.visible = false
	aren.set_physics_process(false)

	# CAPTURE 13 — THE THIRTEENTH TOLL (Ominous belfry darkness + clean fade to black card hook, 1 PNG + 7.0s clip)
	if sun_mod != null:
		sun_mod.color = Color(0.56, 0.58, 0.78, 1.0)
	await _capture_screenshot(cam, Vector2(6, -104), Vector2(1.60, 1.60), "13_the_thirteenth_toll.png", bh)
	await _capture_clip(
		bh, cam, "13_the_thirteenth_toll", 7.0,
		Vector2(6, -78), Vector2(6, -110),
		Vector2(1.52, 1.52), Vector2(1.68, 1.68),
		func(_i: int, _n: int, t: float, _e: float, f: Vector2) -> Vector2:
			if sun_mod != null:
				if t < 0.35:
					sun_mod.color = Color(0.60, 0.62, 0.80, 1.0).lerp(Color(0.46, 0.44, 0.66, 1.0), t / 0.35)
				elif t < 0.75:
					var d_t := (t - 0.35) / 0.40
					sun_mod.color = Color(0.46, 0.44, 0.66, 1.0).lerp(Color(0.28, 0.28, 0.42, 1.0), d_t)
				else:
					var blk := clampf((t - 0.75) / 0.22, 0.0, 1.0)
					sun_mod.color = Color(0.28, 0.28, 0.42, 1.0).lerp(Color(0.0, 0.0, 0.0, 1.0), _ease_in_out(blk))
			if t >= 0.35 and t <= 0.48:
				var damp := 1.0 - (t - 0.35) / 0.13
				return f + Vector2(sin(t * 240.0) * 1.6 * damp, cos(t * 190.0) * 1.0 * damp)
			return f
	)

	# =========================================================================
	# BRIARWOOD CAPTURES: 06, 07, 08, 09 (NO SPOILERS — pre-bridge, pre-beacon)
	# =========================================================================
	QuestManagerScript.carry_prologue_completed = true
	change_scene_to_file("res://scenes/briarwood_forest.tscn")
	var bw := await _wait_scene("BriarwoodForest")
	if bw == null:
		quit(1)
		return
	var bw_cam := _enable_cinematic_capture_mode(bw, true)
	bw.quest_manager.bridge_repaired = false
	bw.quest_manager.mirror_puzzle_solved = false
	bw.quest_manager.beacon_activated = false
	bw._sync_world_from_quest()

	# CAPTURE 06 — BRIARWOOD FOREST (Dense canopy & mist, 1 PNG + 6.0s clip)
	await _capture_screenshot(bw_cam, Vector2(18, 84), Vector2(1.05, 1.05), "06_briarwood_forest.png", bw)
	await _capture_clip(bw, bw_cam, "06_briarwood_forest", 6.0, Vector2(36, 108), Vector2(-18, 48), Vector2(1.05, 1.05), Vector2(1.05, 1.05))

	# CAPTURE 07 — LYRA (Arrival campsite beside Forest Edge tent, 1 PNG + 5.0s clip)
	await _capture_screenshot(bw_cam, Vector2(46, 160), Vector2(1.65, 1.65), "07_lyra_campsite.png", bw)
	await _capture_clip(bw, bw_cam, "07_lyra_campsite", 5.0, Vector2(36, 162), Vector2(54, 156), Vector2(1.60, 1.60), Vector2(1.70, 1.70))

	# CAPTURE 08 — THE OLD BRIDGE (Broken bridge obstacle & stream before repair, 1 PNG + 5.0s clip)
	await _capture_screenshot(bw_cam, Vector2(-90, -18), Vector2(1.35, 1.35), "08_old_bridge_broken.png", bw)
	await _capture_clip(bw, bw_cam, "08_old_bridge_broken", 5.0, Vector2(-120, -10), Vector2(-62, -22), Vector2(1.32, 1.32), Vector2(1.38, 1.38))

	# CAPTURE 09 — MIRROR GROVE (Unsolved ancient mirrors, 1 PNG only)
	await _capture_screenshot(bw_cam, Vector2(-136, -128), Vector2(1.55, 1.55), "09_mirror_grove_unsolved.png", bw)

	# =========================================================================
	# FLOODMILL CAPTURE: 10 (Abandoned drowned village + broken Watermill)
	# =========================================================================
	QuestManagerScript.carry_chapter1_completed = true
	change_scene_to_file("res://scenes/floodmill_village.tscn")
	var fm := await _wait_scene("FloodmillVillage")
	if fm == null:
		quit(1)
		return
	var fm_cam := _enable_cinematic_capture_mode(fm, true)
	fm.quest_manager.watermill_repaired = false
	fm.quest_manager.sluice_solved = false
	fm.quest_manager.second_beacon_activated = false
	fm._sync_world_from_quest()

	await _capture_screenshot(fm_cam, Vector2(70, 44), Vector2(1.28, 1.28), "10_floodmill_village.png", fm)
	await _capture_clip(fm, fm_cam, "10_floodmill_village", 5.0, Vector2(92, 56), Vector2(46, 28), Vector2(1.28, 1.28), Vector2(1.28, 1.28))

	# =========================================================================
	# IRONWATCH CAPTURE: 11 (Monumental Keep entrance & courtyard, NO Last Warden)
	# =========================================================================
	QuestManagerScript.carry_chapter2_completed = true
	change_scene_to_file("res://scenes/ironwatch_keep.tscn")
	var iw := await _wait_scene("IronwatchKeep")
	if iw == null:
		quit(1)
		return
	var iw_cam := _enable_cinematic_capture_mode(iw, true)
	var lw := iw.get_node_or_null("Actors/LastWarden") as Node2D
	if lw != null:
		lw.visible = false # Keep Last Bell Warden completely absent per spoiler rules

	await _capture_screenshot(iw_cam, Vector2(28, 80), Vector2(1.15, 1.15), "11_ironwatch_fortress.png", iw)
	await _capture_clip(iw, iw_cam, "11_ironwatch_fortress", 5.0, Vector2(48, 94), Vector2(10, 64), Vector2(1.15, 1.15), Vector2(1.15, 1.15))

	# =========================================================================
	# DAWNSPIRE CAPTURE: 12 (Mountain cliffs & Skybridge approach, NO sanctuary activation)
	# =========================================================================
	QuestManagerScript.carry_chapter3_completed = true
	change_scene_to_file("res://scenes/dawnspire_mountain.tscn")
	var ds := await _wait_scene("DawnspireMountain")
	if ds == null:
		quit(1)
		return
	var ds_cam := _enable_cinematic_capture_mode(ds, true)
	ds.quest_manager.skybridge_repaired = false
	ds.quest_manager.observatory_solved = false
	ds.quest_manager.beacons_synchronized = false
	ds.quest_manager.great_bell_gate_unlocked = false
	ds._sync_world_from_quest()

	await _capture_screenshot(ds_cam, Vector2(-2, 42), Vector2(1.10, 1.10), "12_dawnspire_mountain.png", ds)
	await _capture_clip(ds, ds_cam, "12_dawnspire_mountain", 5.0, Vector2(12, 78), Vector2(-10, 16), Vector2(1.10, 1.10), Vector2(1.10, 1.10))

	print("CINEMATIC INTRO CAPTURE COMPLETE")
	quit(0)
