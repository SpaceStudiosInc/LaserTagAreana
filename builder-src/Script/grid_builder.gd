extends GridMap

# ── Config ──
const MAPS_DIR := "user://maps"
const DEFAULT_NAME := "my_map"
const LETTERS := ["W", "D", "S", "H"]
const EMPTY_CODE := "O"
const FORMAT_TAG := "LTA1"
const BAD_CODE := -2
const IMPORT_WAIT := 120.0
const BRIDGE_JS := """
window.ltaFileText = "";
window.ltaFileName = "";
window.ltaPickFile = function () {
  var input = document.createElement("input");
  input.type = "file";
  input.accept = ".txt,.json,text/plain";
  input.onchange = function () {
    var file = input.files[0];
    if (!file) return;
    var reader = new FileReader();
    reader.onload = function () {
      window.ltaFileName = file.name;
      window.ltaFileText = reader.result;
    };
    reader.readAsText(file);
  };
  input.click();
};
"""
const DEFAULT_LIMIT := 999
const CONFIG_PATH := "config.json"
const QUIT_JS := "if (window.parent !== window) { window.parent.postMessage('lta-quit', window.location.origin); } else { window.location.assign('../index.html'); }"
const PIECE_KEYS := ["wall", "door", "half", "window"]
const PIECE_NAMES := ["Wall", "Door Frame", "Half Wall", "Window"]
const SIDE_NAMES := ["Front", "Right", "Back", "Left"]
const TOOL_PLACE := 0
const TOOL_ERASE := 1
const LOOK_SENS := 0.003
const YAW_SPEED := 1.6
const MIN_PITCH := deg_to_rad(-89.0)
const MAX_PITCH := deg_to_rad(89.0)
const SPEED_MIN := 2.0
const SPEED_MAX := 40.0
const BOUNDS_XZ := 190.0
const BOUNDS_Y := Vector2(0.5, 60.0)
const HISTORY_MAX := 200
const START_POS := Vector3(-4, 9, 14)
const START_PITCH := deg_to_rad(-35.0)
const HOVER_Y := 0.02

# ── Nodes ──
@onready var cam: Camera3D = get_node("../Camera3D")
@onready var hover: MeshInstance3D = %HoverCell
@onready var place_ghost: MeshInstance3D = %PlaceGhost
@onready var erase_ghost: MeshInstance3D = %EraseGhost
@onready var piece_buttons: Array[Button] = [%WallBtn, %DoorBtn, %HalfBtn, %WindowBtn]
@onready var config_request: HTTPRequest = %ConfigRequest
@onready var orient_button: Button = %OrientBtn
@onready var place_button: Button = %PlaceBtn
@onready var erase_button: Button = %EraseBtn
@onready var undo_button: Button = %UndoBtn
@onready var redo_button: Button = %RedoBtn
@onready var menu_button: Button = %MenuBtn
@onready var menu_panel: Control = %MenuPanel
@onready var resume_button: Button = %ResumeBtn
@onready var name_edit: LineEdit = %NameEdit
@onready var save_button: Button = %SaveBtn
@onready var load_option: OptionButton = %LoadOption
@onready var load_button: Button = %LoadBtn
@onready var new_button: Button = %NewBtn
@onready var quit_button: Button = %QuitBtn
@onready var status: Label = %StatusLabel
@onready var top_bar: Control = %TopBar
@onready var left_panel: Control = %LeftPanel
@onready var tooltip: PanelContainer = %ToolTip
@onready var tip_text: Label = %TipText
@onready var cell_label: Label = %CellLabel
@onready var folder_button: Button = %FolderBtn
@onready var import_button: Button = %ImportBtn

# ── State ──
var yaw := 0.0
var pitch := 0.0
var fly_speed := 10.0
var piece := 0
var side := 0
var tool := TOOL_PLACE
var counts := [0, 0, 0, 0]
var looking := false
var menu_open := false
var painting := false
var undo_stack: Array = []
var redo_stack: Array = []
var limits := [DEFAULT_LIMIT, DEFAULT_LIMIT, DEFAULT_LIMIT, DEFAULT_LIMIT]
var enabled := [true, true, true, true]
var import_time_left := 0.0
var menu_tween: Tween


func _ready() -> void:
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(START_PITCH, 0, 0)), START_POS)
	pitch = START_PITCH
	yaw = 0.0
	for i in 4:
		piece_buttons[i].pressed.connect(_select.bind(i))
		piece_buttons[i].mouse_entered.connect(_show_tip.bind(i))
		piece_buttons[i].mouse_exited.connect(_hide_tip)
	orient_button.pressed.connect(_cycle_side)
	place_button.pressed.connect(_set_tool.bind(TOOL_PLACE))
	erase_button.pressed.connect(_set_tool.bind(TOOL_ERASE))
	undo_button.pressed.connect(_undo)
	redo_button.pressed.connect(_redo)
	menu_button.pressed.connect(_set_menu.bind(true))
	resume_button.pressed.connect(_set_menu.bind(false))
	save_button.pressed.connect(_on_save)
	load_button.pressed.connect(_on_load)
	new_button.pressed.connect(_on_new)
	folder_button.pressed.connect(_on_open_folder)
	config_request.request_completed.connect(_on_config_loaded)
	import_button.pressed.connect(_on_import)
	if OS.has_feature("web"):
		JavaScriptBridge.eval(BRIDGE_JS, true)
		folder_button.visible = false
		load_button.visible = false
		load_option.visible = false
	else:
		import_button.visible = false
	_load_config()
	quit_button.pressed.connect(_on_quit_pressed)
	_recount()
	_select(0)
	_set_tool(TOOL_PLACE)
	_set_menu(false)
	_set_status("Ready")
	_intro()


func _on_quit_pressed() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(QUIT_JS, true)
	else:
		get_tree().quit()


# ── Intro ──
func _intro() -> void:
	await get_tree().process_frame
	menu_panel.pivot_offset = menu_panel.size * 0.5
	var top_home := top_bar.position
	var left_home := left_panel.position
	top_bar.position = top_home + Vector2(0, -40)
	top_bar.modulate.a = 0.0
	left_panel.position = left_home + Vector2(-60, 0)
	left_panel.modulate.a = 0.0
	var t := create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(top_bar, "position", top_home, 0.45)
	t.tween_property(top_bar, "modulate:a", 1.0, 0.45)
	t.tween_property(left_panel, "position", left_home, 0.45).set_delay(0.12)
	t.tween_property(left_panel, "modulate:a", 1.0, 0.45).set_delay(0.12)


func _process(delta: float) -> void:
	if import_time_left > 0.0:
		_poll_import(delta)
	if not menu_open and not (Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)):
		var input := Vector3.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			input.z -= 1
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			input.z += 1
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			input.x += 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			input.x -= 1
		if Input.is_key_pressed(KEY_Z):
			input.y += 1
		if Input.is_key_pressed(KEY_C):
			input.y -= 1
		_fly(input, delta)
		if Input.is_key_pressed(KEY_Q):
			yaw += YAW_SPEED * delta
		if Input.is_key_pressed(KEY_E):
			yaw -= YAW_SPEED * delta
	_apply_camera()
	_update_hover()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event.ctrl_pressed or event.meta_pressed) and event.keycode == KEY_Z:
			if event.shift_pressed:
				_redo()
			else:
				_undo()
			return
		if (event.ctrl_pressed or event.meta_pressed) and event.keycode == KEY_Y:
			_redo()
			return
		match event.keycode:
			KEY_ESCAPE:
				if menu_open:
					_set_menu(false)
				elif looking:
					_set_looking(false)
				else:
					_set_menu(true)
			KEY_TAB:
				if not menu_open:
					_set_looking(not looking)
			KEY_1, KEY_2, KEY_3, KEY_4:
				if not menu_open:
					_select(event.keycode - KEY_1)
			KEY_R:
				if not menu_open:
					_cycle_side()
			KEY_S:
				if event.ctrl_pressed:
					_on_save()
	elif event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					fly_speed = clampf(fly_speed * 1.2, SPEED_MIN, SPEED_MAX)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					fly_speed = clampf(fly_speed / 1.2, SPEED_MIN, SPEED_MAX)
			MOUSE_BUTTON_LEFT:
				if event.pressed and not looking and not menu_open:
					painting = true
					_apply_at(event.position)
				elif not event.pressed and painting:
					painting = false
	elif event is InputEventMouseMotion:
		if looking:
			yaw -= event.relative.x * LOOK_SENS
			pitch = clampf(pitch - event.relative.y * LOOK_SENS, MIN_PITCH, MAX_PITCH)
		elif painting:
			_apply_at(event.position)


# ── Modes ──
func _set_looking(on: bool) -> void:
	if on and menu_open:
		return
	looking = on
	painting = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE


func _set_menu(on: bool) -> void:
	menu_open = on
	if on:
		_set_looking(false)
		_refresh_load_list()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if menu_tween:
		menu_tween.kill()
	if on:
		menu_panel.visible = true
		menu_panel.modulate.a = 0.0
		menu_panel.scale = Vector2.ONE * 0.92
		menu_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_OUT)
		menu_tween.tween_property(menu_panel, "modulate:a", 1.0, 0.18)
		menu_tween.tween_property(menu_panel, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK)
	elif menu_panel.visible:
		menu_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_IN)
		menu_tween.tween_property(menu_panel, "modulate:a", 0.0, 0.14)
		menu_tween.tween_property(menu_panel, "scale", Vector2.ONE * 0.92, 0.14)
		menu_tween.chain().tween_callback(menu_panel.hide)


func _set_tool(t: int) -> void:
	tool = t
	place_button.button_pressed = t == TOOL_PLACE
	erase_button.button_pressed = t == TOOL_ERASE
	_set_status("Place blocks" if t == TOOL_PLACE else "Erase blocks")


func _set_status(msg: String) -> void:
	status.text = msg


# ── Camera ──
func _fly(input: Vector3, delta: float) -> void:
	if input == Vector3.ZERO:
		return
	var basis := Basis.from_euler(Vector3(pitch, yaw, 0))
	var step := (basis.z * input.z + basis.x * input.x + Vector3.UP * input.y).normalized()
	var p := cam.global_position + step * fly_speed * delta
	p.x = clampf(p.x, -BOUNDS_XZ, BOUNDS_XZ)
	p.z = clampf(p.z, -BOUNDS_XZ, BOUNDS_XZ)
	p.y = clampf(p.y, BOUNDS_Y.x, BOUNDS_Y.y)
	cam.global_position = p


func _apply_camera() -> void:
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), cam.global_position)


# ── Selection ──
func _item() -> int:
	return piece * 4 + side


func _select(i: int) -> void:
	if not enabled[i]:
		return
	piece = i
	for j in 4:
		piece_buttons[j].button_pressed = (j == i)


func _cycle_side() -> void:
	side = (side + 1) % 4
	orient_button.text = SIDE_NAMES[side]


func _refresh_counts() -> void:
	undo_button.disabled = undo_stack.is_empty()
	redo_button.disabled = redo_stack.is_empty()


func _recount() -> void:
	counts = [0, 0, 0, 0]
	for c in get_used_cells():
		counts[get_cell_item(c) / 4] += 1
	_refresh_counts()


# ── Settings ──
func _load_config() -> void:
	if OS.has_feature("web"):
		var base := str(JavaScriptBridge.eval("new URL('" + CONFIG_PATH + "', window.location.href).href", true))
		var url := base + "?t=" + str(Time.get_unix_time_from_system())
		if config_request.request(url) != OK:
			_set_status("Could not load builder settings")
	else:
		_apply_config(FileAccess.get_file_as_string("res://" + CONFIG_PATH))


func _on_config_loaded(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_set_status("Could not load builder settings")
		return
	_apply_config(body.get_string_from_utf8())


func _apply_config(text: String) -> void:
	var data = JSON.parse_string(text)
	if not data is Dictionary or not data.has("pieces") or not data["pieces"] is Dictionary:
		_set_status("Builder settings are damaged, using defaults")
		return
	var pieces: Dictionary = data["pieces"]
	for i in 4:
		var entry = pieces.get(PIECE_KEYS[i], {})
		if entry is Dictionary:
			enabled[i] = bool(entry.get("enabled", true))
			limits[i] = clampi(int(entry.get("limit", DEFAULT_LIMIT)), 0, DEFAULT_LIMIT)
		piece_buttons[i].visible = enabled[i]
	if not enabled[piece]:
		for i in 4:
			if enabled[i]:
				_select(i)
				break
	_refresh_counts()


# ── Tooltip ──
func _show_tip(i: int) -> void:
	tip_text.text = "%s   %d / %d" % [PIECE_NAMES[i], counts[i], limits[i]]
	tooltip.visible = true
	tooltip.reset_size()
	var b := piece_buttons[i]
	tooltip.global_position = b.global_position + Vector2(b.size.x + 8.0, (b.size.y - tooltip.size.y) * 0.5)


func _hide_tip() -> void:
	tooltip.visible = false


# ── Hover and ghosts ──
func _update_hover() -> void:
	hover.visible = false
	place_ghost.visible = false
	erase_ghost.visible = false
	if looking or menu_open:
		cell_label.text = ""
		return
	var cell = _cell_under(get_viewport().get_mouse_position())
	if cell == null:
		cell_label.text = ""
		return
	cell_label.text = "Tile %d, %d   %s" % [cell.x, cell.z, _code(get_cell_item(cell))]
	var c := map_to_local(cell)
	hover.visible = true
	hover.position = Vector3(c.x, HOVER_Y, c.z)
	if tool == TOOL_PLACE:
		if _can_place(cell):
			_show_model(place_ghost, _item(), c)
	else:
		var old := get_cell_item(cell)
		if old != INVALID_CELL_ITEM:
			_show_model(erase_ghost, old, c)


func _show_model(node: MeshInstance3D, item: int, c: Vector3) -> void:
	node.visible = true
	node.mesh = mesh_library.get_item_mesh(item)
	node.transform = Transform3D(Basis(), c) * mesh_library.get_item_mesh_transform(item)


# ── Editing ──
func _can_place(cell: Vector3i) -> bool:
	var old := get_cell_item(cell)
	if old == _item():
		return false
	if not enabled[piece]:
		return false
	if old != INVALID_CELL_ITEM and old / 4 == piece:
		return true
	return counts[piece] < limits[piece]


func _apply_at(screen: Vector2) -> void:
	if looking or menu_open:
		return
	var cell = _cell_under(screen)
	if cell == null:
		return
	var old := get_cell_item(cell)
	var new_item := INVALID_CELL_ITEM
	if tool == TOOL_PLACE:
		if not _can_place(cell):
			if enabled[piece] and counts[piece] >= limits[piece] and old != _item():
				_set_status("Limit of %d reached for %s" % [limits[piece], PIECE_NAMES[piece]])
			return
		new_item = _item()
	elif old == INVALID_CELL_ITEM:
		return
	_set_cell(cell, new_item)
	_push_history([[cell, old, new_item]])


func _set_cell(cell: Vector3i, item: int) -> void:
	var old := get_cell_item(cell)
	if old != INVALID_CELL_ITEM:
		counts[old / 4] -= 1
	if item == INVALID_CELL_ITEM:
		set_cell_item(cell, INVALID_CELL_ITEM)
	else:
		counts[item / 4] += 1
		set_cell_item(cell, item)
	_refresh_counts()


func _push_history(changes: Array) -> void:
	if changes.is_empty():
		return
	undo_stack.append(changes)
	if undo_stack.size() > HISTORY_MAX:
		undo_stack.pop_front()
	redo_stack.clear()
	_refresh_counts()


func _undo() -> void:
	if undo_stack.is_empty():
		return
	var changes: Array = undo_stack.pop_back()
	for c in changes:
		_set_cell(c[0], c[1])
	redo_stack.append(changes)
	_refresh_counts()


func _redo() -> void:
	if redo_stack.is_empty():
		return
	var changes: Array = redo_stack.pop_back()
	for c in changes:
		_set_cell(c[0], c[2])
	undo_stack.append(changes)
	_refresh_counts()


func _clear_all() -> void:
	var changes := []
	for c in get_used_cells():
		changes.append([c, get_cell_item(c), INVALID_CELL_ITEM])
	for c in changes:
		_set_cell(c[0], c[2])
	_push_history(changes)


func _cell_under(screen: Vector2) -> Variant:
	var origin := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	if is_zero_approx(dir.y):
		return null
	var t := -origin.y / dir.y
	if t < 0.0:
		return null
	return local_to_map(to_local(origin + dir * t))


# ── Menu actions ──
func _clean_name(s: String) -> String:
	var re := RegEx.new()
	re.compile("[^A-Za-z0-9_ -]")
	return re.sub(s.strip_edges(), "", true).strip_edges()


# ── Tile codes ──
func _code(item: int) -> String:
	if item == INVALID_CELL_ITEM:
		return EMPTY_CODE
	return "%s%d" % [LETTERS[item / 4], item % 4]


func _parse_code(tok: String) -> int:
	var t := tok.to_upper()
	if t == EMPTY_CODE:
		return INVALID_CELL_ITEM
	var idx := LETTERS.find(t.substr(0, 1))
	if idx < 0 or t.length() > 2:
		return BAD_CODE
	var side := 0
	if t.length() == 2:
		if not t.substr(1, 1).is_valid_int():
			return BAD_CODE
		side = t.substr(1, 1).to_int()
		if side > 3:
			return BAD_CODE
	return idx * 4 + side


# ── Save and load ──
func _map_path(file_name: String) -> String:
	return MAPS_DIR + "/" + file_name


func _on_save() -> void:
	var map_name := _clean_name(name_edit.text)
	if map_name == "":
		map_name = DEFAULT_NAME
	name_edit.text = map_name
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(_to_text().to_utf8_buffer(), map_name + ".txt", "text/plain")
		_set_status("Downloaded '%s.txt'" % map_name)
		return
	DirAccess.make_dir_recursive_absolute(MAPS_DIR)
	var f := FileAccess.open(_map_path(map_name + ".txt"), FileAccess.WRITE)
	if f == null:
		_set_status("Could not save " + map_name)
		return
	f.store_string(_to_text())
	_refresh_load_list()
	_set_status("Saved '%s' (%d tiles)" % [map_name, get_used_cells().size()])


func _to_text() -> String:
	var ground: Array[Vector3i] = []
	for c in get_used_cells():
		if c.y == 0:
			ground.append(c)
	var lines := PackedStringArray([
		"# Laser Tag map. W Wall, D Door, S Short wall, H Hole/window, O blank.",
		"# The digit after a letter is the side: 0 Front, 1 Right, 2 Back, 3 Left.",
		FORMAT_TAG])
	if ground.is_empty():
		lines.append("origin 0 0")
		lines.append("size 0 0")
		return "\n".join(lines) + "\n"
	var min_x: int = ground[0].x
	var max_x: int = ground[0].x
	var min_z: int = ground[0].z
	var max_z: int = ground[0].z
	for c in ground:
		min_x = mini(min_x, c.x)
		max_x = maxi(max_x, c.x)
		min_z = mini(min_z, c.z)
		max_z = maxi(max_z, c.z)
	var w := max_x - min_x + 1
	var h := max_z - min_z + 1
	var grid: Array = []
	grid.resize(w * h)
	grid.fill(EMPTY_CODE)
	for c in ground:
		grid[(c.z - min_z) * w + (c.x - min_x)] = _code(get_cell_item(c))
	lines.append("origin %d %d" % [min_x, min_z])
	lines.append("size %d %d" % [w, h])
	for r in h:
		var row := PackedStringArray()
		for col in w:
			row.append(grid[r * w + col])
		lines.append(" ".join(row))
	return "\n".join(lines) + "\n"


func _from_text(text: String) -> Variant:
	var origin := Vector2i.ZERO
	var size := Vector2i.ZERO
	var header := false
	var rows := 0
	var cells := []
	for raw in text.split("\n"):
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		if not header:
			if line != FORMAT_TAG:
				return null
			header = true
		elif line.begins_with("origin "):
			var p := line.split(" ", false)
			if p.size() < 3:
				return null
			origin = Vector2i(int(p[1]), int(p[2]))
		elif line.begins_with("size "):
			var p := line.split(" ", false)
			if p.size() < 3:
				return null
			size = Vector2i(int(p[1]), int(p[2]))
		else:
			var tokens := line.split(" ", false)
			if tokens.size() != size.x or rows >= size.y:
				return null
			for col in tokens.size():
				var item := _parse_code(tokens[col])
				if item == BAD_CODE:
					return null
				if item != INVALID_CELL_ITEM:
					cells.append([Vector3i(origin.x + col, 0, origin.y + rows), item])
			rows += 1
	if rows != size.y:
		return null
	return cells


func _cells_from_json(text: String) -> Variant:
	var data = JSON.parse_string(text)
	if not data is Array:
		return null
	var cells := []
	for d in data:
		cells.append([Vector3i(int(d[0]), int(d[1]), int(d[2])), int(d[3])])
	return cells


func _on_load() -> void:
	if load_option.item_count == 0:
		_set_status("No saved maps yet")
		return
	_load_file(load_option.get_item_text(maxi(load_option.selected, 0)))


func _load_file(file_name: String) -> void:
	var path := _map_path(file_name)
	if not FileAccess.file_exists(path):
		_set_status("Map not found: " + file_name)
		return
	if _import_text(FileAccess.get_file_as_string(path), file_name):
		_set_menu(false)


func _import_text(text: String, file_name: String) -> bool:
	var lower := file_name.to_lower()
	var cells = _cells_from_json(text) if lower.ends_with(".json") else _from_text(text)
	if cells == null:
		_set_status("Map file is damaged: " + file_name)
		return false
	undo_stack.clear()
	redo_stack.clear()
	clear()
	for pair in cells:
		set_cell_item(pair[0], pair[1])
	_recount()
	name_edit.text = file_name.get_basename()
	_set_status("Loaded '%s' (%d tiles)" % [file_name, cells.size()])
	return true


func _on_import() -> void:
	JavaScriptBridge.eval("window.ltaPickFile()", true)
	import_time_left = IMPORT_WAIT
	_set_status("Choose a map file")


func _poll_import(delta: float) -> void:
	import_time_left -= delta
	var text = JavaScriptBridge.eval("window.ltaFileText", true)
	if text is String and text != "":
		var file_name := str(JavaScriptBridge.eval("window.ltaFileName", true))
		JavaScriptBridge.eval("window.ltaFileText = ''", true)
		import_time_left = 0.0
		if _import_text(text, file_name):
			_set_menu(false)
	elif import_time_left <= 0.0:
		_set_status("Import cancelled")


func _on_open_folder() -> void:
	DirAccess.make_dir_recursive_absolute(MAPS_DIR)
	OS.shell_open(ProjectSettings.globalize_path(MAPS_DIR))


func _on_new() -> void:
	_clear_all()
	name_edit.text = DEFAULT_NAME
	_set_status("New map")


func _refresh_load_list() -> void:
	load_option.clear()
	if not DirAccess.dir_exists_absolute(MAPS_DIR):
		return
	for f in DirAccess.get_files_at(MAPS_DIR):
		if f.ends_with(".txt") or f.ends_with(".json"):
			load_option.add_item(f)
	if load_option.item_count > 0:
		load_option.select(0)
