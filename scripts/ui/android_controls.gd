extends CanvasLayer
## Android release autoload. Route touches through the same keyboard actions as the PC build.
const PAD := Vector2(68, 245)
const BUTTONS := {
	KEY_E: [Vector2(585, 202), 32, "Act"],
	KEY_ESCAPE: [Vector2(585, 275), 27, "Back"],
	KEY_M: [Vector2(236, 21), 22, "Menu"],
	KEY_I: [Vector2(292, 21), 22, "Bag"],
	KEY_F5: [Vector2(348, 21), 22, "Save"],
	KEY_X: [Vector2(404, 21), 22, "Skip"]
}
const GOLD := Color("ffe299")
const DARK := Color("081329ad")
var fingers := {}
var held := {}
var overlay := Node2D.new()

func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	overlay.draw.connect(_paint)
	overlay.queue_redraw()
	if OS.has_feature("android"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_tree().quit_on_go_back = false

func _paint() -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_circle(PAD, 59, DARK)
	overlay.draw_circle(PAD, 59, GOLD, false, 1)
	overlay.draw_circle(PAD, 14, Color("ffda8966"))
	for key in [KEY_D, KEY_S, KEY_A, KEY_W]:
		var angle := [KEY_D, KEY_S, KEY_A, KEY_W].find(key) * PI / 2
		var dir := Vector2.RIGHT.rotated(angle)
		var side := dir.orthogonal() * 8
		overlay.draw_colored_polygon(PackedVector2Array([PAD + dir * 51, PAD + dir * 36 + side, PAD + dir * 36 - side]), Color.WHITE if held.has(key) else GOLD)
	for key in BUTTONS:
		var button: Array = BUTTONS[key]
		var pos: Vector2 = button[0]
		var radius: float = button[1]
		var fill := Color("ffce75ed") if key == KEY_E else DARK
		if held.has(key):
			fill = Color("fff0c0")
		if pos.y < 50:
			var rect := Rect2(pos - Vector2(26, 18), Vector2(52, 36))
			overlay.draw_rect(rect, fill)
			overlay.draw_rect(rect, GOLD, false, 1)
		else:
			overlay.draw_circle(pos, radius, fill)
			overlay.draw_circle(pos, radius, GOLD, false, 1)
		overlay.draw_string(font, pos + Vector2(-25, 5), button[2], HORIZONTAL_ALIGNMENT_CENTER, 50, 14, Color.BLACK if held.has(key) or key == KEY_E else GOLD)

func _sync() -> void:
	var next := {}
	for keys in fingers.values():
		for key in keys:
			next[key] = true
	for key in BUTTONS.keys() + [KEY_W, KEY_A, KEY_S, KEY_D]:
		if next.has(key) != held.has(key):
			var event := InputEventKey.new()
			event.keycode = key
			event.physical_keycode = key
			event.pressed = next.has(key)
			Input.parse_input_event(event)
	held = next
	overlay.queue_redraw()

func _move(index: int, pos: Vector2) -> void:
	var delta := pos - PAD
	var keys := []
	if delta.length() > 12:
		if absf(delta.x) > absf(delta.y) * 0.42:
			keys.append(KEY_D if delta.x > 0 else KEY_A)
		if absf(delta.y) > absf(delta.x) * 0.42:
			keys.append(KEY_S if delta.y > 0 else KEY_W)
	fingers[index] = keys

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if not fingers.erase(event.index):
				return
		elif event.position.distance_to(PAD) <= 66:
			_move(event.index, event.position)
		else:
			for key in BUTTONS:
				var offset: Vector2 = event.position - BUTTONS[key][0]
				if (BUTTONS[key][0].y < 50 and absf(offset.x) <= 26 and absf(offset.y) <= 20) or offset.length() <= BUTTONS[key][1]:
					fingers[event.index] = [key]
					break
			if not fingers.has(event.index):
				return
	elif event is InputEventScreenDrag and fingers.has(event.index):
		var keys: Array = fingers[event.index]
		if keys.is_empty() or not BUTTONS.has(keys[0]):
			_move(event.index, event.position)
	else:
		return
	get_viewport().set_input_as_handled()
	_sync()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		fingers.clear()
		_sync()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		fingers[-1] = [KEY_ESCAPE]
		_sync()
		fingers.erase(-1)
		_sync()
