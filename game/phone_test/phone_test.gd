## Phone test for the engine decision: carry one part to one slot with one thumb
## while 30 figures move, and measure the frame rate. Grey boxes only, on purpose.
extends Node3D

const TARGET_PLACEMENTS := 10
const TARGET_SECONDS := 180.0
const TARGET_FPS := 30.0

const FIGURES := 30
const WALK_SPEED := 4.0
const ROOM := Vector2(5.0, 7.0)  # half width, half depth
const PART_HOME := Vector3(-3.0, 0.0, 5.0)
const SLOT_POSITION := Vector3(2.0, 0.0, -1.0)
const SPOT_RADIUS := 0.9
const CAMERA_OFFSET := Vector3(0.0, 11.0, 8.0)

const PART := &"load_balancer"
const SLOT := &"junction"

var rule := CarryRule.new()
var meter := FrameMeter.new()
var placements := 0
var slowest_carry := 0.0
var detailed := false
var finished := false

var player: Node3D
var part: Node3D
var joystick: VirtualJoystick

var _camera: Camera3D
var _crowd: MultiMesh
var _hud: Label
var _result: Label
var _load_button: Button
var _top: VBoxContainer
var _clock := 0.0
var _carry_time := 0.0
var _last_ticks := 0


func _ready() -> void:
	_build_room()
	_build_crowd()
	_build_screen()
	restart()


func restart() -> void:
	rule = CarryRule.new()
	meter = FrameMeter.new()
	placements = 0
	slowest_carry = 0.0
	finished = false
	player.position = Vector3(0.0, 0.0, 2.0)
	_put_part_home()
	_crowd.mesh = _figure_mesh()
	_load_button.text = "Load: detailed" if detailed else "Load: blocks"
	_result.hide()
	_last_ticks = 0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		_last_ticks = 0
		meter.interrupted()


func _process(delta: float) -> void:
	# The engine's delta can be capped after a hitch, so the meter uses the real clock.
	var ticks := Time.get_ticks_usec()
	if _last_ticks > 0 and not finished:
		meter.add_frame((ticks - _last_ticks) / 1_000_000.0)
	_last_ticks = ticks

	_move_player(delta)
	_move_crowd(delta)
	_apply_rule(delta)
	_camera.position = _camera.position.lerp(
			player.position + CAMERA_OFFSET, 1.0 - exp(-8.0 * delta))
	_update_hud()
	if (not finished and placements >= TARGET_PLACEMENTS
			and meter.measured >= TARGET_SECONDS and meter.window_complete()):
		_finish()


func _move_player(delta: float) -> void:
	var stick := Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")
	player.position += Vector3(stick.x, 0.0, stick.y) * WALK_SPEED * delta
	player.position.x = clampf(player.position.x, -ROOM.x + 0.4, ROOM.x - 0.4)
	player.position.z = clampf(player.position.z, -ROOM.y + 3.0, ROOM.y - 0.4)
	if rule.carried != &"":
		_carry_time += delta
		part.position = player.position + Vector3(0.0, 1.5, 0.0)


func _apply_rule(delta: float) -> void:
	var on_part := rule.carried == &"" and _near(part.position)
	var on_slot := _near(SLOT_POSITION)
	match rule.update(delta, PART if on_part else &"", SLOT if on_slot else &""):
		CarryRule.Event.PICKED_UP:
			_carry_time = 0.0
		CarryRule.Event.PLACED:
			placements += 1
			slowest_carry = maxf(slowest_carry, _carry_time)
			_show_placed()


## Leaves the part in the slot for a moment, then offers it again.
func _show_placed() -> void:
	part.position = SLOT_POSITION
	var tween := create_tween()
	tween.tween_property(part, ^"scale", Vector3.ONE, 0.3).from(Vector3.ONE * 1.4)
	tween.tween_callback(_put_part_home)


func _put_part_home() -> void:
	part.position = PART_HOME
	part.scale = Vector3.ONE


func _near(spot: Vector3) -> bool:
	var gap := player.position - spot
	return Vector2(gap.x, gap.z).length() <= SPOT_RADIUS


func _move_crowd(delta: float) -> void:
	_clock += delta
	for i in FIGURES:
		var x := (i % 10 - 4.5) * 0.95 + sin(_clock * 1.3 + i) * 0.3
		var z := -ROOM.y + 0.5 + floorf(i / 10.0) * 0.9 + cos(_clock * 1.7 + i * 2.0) * 0.2
		var turn := Basis(Vector3.UP, sin(_clock + i) * 0.6)
		_crowd.set_instance_transform(i, Transform3D(turn, Vector3(x, 0.6, z)))


func _finish() -> void:
	finished = true
	var passed := meter.lowest_fps >= TARGET_FPS
	_result.text = "\n".join([
		"PASS" if passed else "FAIL",
		"Lowest %d FPS, average %d FPS" % [meter.lowest_fps, meter.average_fps()],
		"Frames over 50 ms: %.1f%%" % meter.slow_percent(),
		"Placed %d of %d" % [placements, TARGET_PLACEMENTS],
		"Slowest carry %.1f s" % slowest_carry,
		"Load: %s, %d figures" % ["detailed" if detailed else "blocks", FIGURES],
		OS.get_model_name(),
		RenderingServer.get_video_adapter_name(),
		"Take a screenshot of this",
	])
	_result.show()


func _update_hud() -> void:
	var lowest := "-" if is_inf(meter.lowest_fps) else str(int(meter.lowest_fps))
	var left := maxi(0, ceili(TARGET_SECONDS - meter.measured))
	_hud.text = "FPS %d   lowest %s\nPlaced %d of %d   time left %d:%02d" % [
		meter.current_fps, lowest, placements, TARGET_PLACEMENTS, left / 60, left % 60]


func _build_room() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("5b6470")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.5
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -35.0, 0.0)
	sun.light_energy = 0.8
	sun.shadow_enabled = false
	add_child(sun)

	_add_box(self, Vector3(ROOM.x * 2.0, 0.2, ROOM.y * 2.0), Vector3(0.0, -0.1, 0.0), Color("a9aeb5"))
	_add_disc(PART_HOME, Color("e6e8eb"))
	_add_disc(SLOT_POSITION, Color("f08a24"))
	_add_label(self, "Drop here", SLOT_POSITION + Vector3(0.0, 0.1, 1.3))

	player = Node3D.new()
	add_child(player)
	_add_box(player, Vector3(0.7, 1.2, 0.7), Vector3(0.0, 0.6, 0.0), Color("2f6fd6"))

	part = Node3D.new()
	add_child(part)
	_add_box(part, Vector3(0.8, 0.6, 0.8), Vector3(0.0, 0.3, 0.0), Color("d9dce1"))
	_add_label(part, "Load balancer", Vector3(0.0, 1.0, 0.0))

	_camera = Camera3D.new()
	_camera.fov = 50.0
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	add_child(_camera)
	_camera.look_at_from_position(CAMERA_OFFSET, Vector3(0.0, 0.0, -0.5))


func _build_crowd() -> void:
	_crowd = MultiMesh.new()
	_crowd.transform_format = MultiMesh.TRANSFORM_3D
	_crowd.mesh = _figure_mesh()
	_crowd.instance_count = FIGURES
	var node := MultiMeshInstance3D.new()
	node.multimesh = _crowd
	add_child(node)


## Blocks are the agreed test. Detailed is a stand-in for finished characters: about
## 3,000 triangles each, close to the 100,000 triangle budget for the whole screen.
func _figure_mesh() -> Mesh:
	var mesh: PrimitiveMesh
	if detailed:
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.3
		capsule.height = 1.2
		capsule.radial_segments = 32
		capsule.rings = 15
		mesh = capsule
	else:
		var box := BoxMesh.new()
		box.size = Vector3(0.6, 1.2, 0.6)
		mesh = box
	mesh.material = _material(Color("8a5fc7"))
	return mesh


func _build_screen() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	joystick = VirtualJoystick.new()
	joystick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
	joystick.visibility_mode = VirtualJoystick.VISIBILITY_WHEN_TOUCHED
	joystick.joystick_size = 320.0
	joystick.tip_size = 150.0
	joystick.deadzone_ratio = 0.15
	joystick.anchor_top = 0.5
	joystick.anchor_right = 1.0
	joystick.anchor_bottom = 1.0
	layer.add_child(joystick)

	_top = VBoxContainer.new()
	_top.anchor_right = 1.0
	_top.offset_left = 40.0
	_top.offset_right = -40.0
	_top.offset_top = _safe_top() + 30.0
	_top.add_theme_constant_override(&"separation", 24)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_top)

	_hud = _add_text(52)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 24)
	_top.add_child(buttons)
	_load_button = _add_button(buttons, _on_load_pressed)
	_add_button(buttons, restart).text = "Restart"
	_result = _add_text(56)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("1f2937")
	panel.set_content_margin_all(32.0)
	_result.add_theme_stylebox_override(&"normal", panel)


func _on_load_pressed() -> void:
	detailed = not detailed
	restart()


## Height of a camera cut-out, in viewport units.
func _safe_top() -> float:
	var window_width := DisplayServer.window_get_size().x
	if not OS.has_feature("mobile") or window_width <= 0:
		return 0.0
	return DisplayServer.get_display_safe_area().position.y * 1080.0 / window_width


func _add_text(size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_outline_color", Color("1f2937"))
	label.add_theme_constant_override(&"outline_size", 12)
	_top.add_child(label)
	return label


func _add_button(parent: Control, action: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(420.0, 150.0)
	button.add_theme_font_size_override(&"font_size", 46)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _add_box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var box := BoxMesh.new()
	box.size = size
	_add_mesh(parent, box, at, color)


func _add_disc(at: Vector3, color: Color) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = SPOT_RADIUS
	disc.bottom_radius = SPOT_RADIUS
	disc.height = 0.04
	_add_mesh(self, disc, at + Vector3(0.0, 0.02, 0.0), color)


func _add_mesh(parent: Node3D, mesh: PrimitiveMesh, at: Vector3, color: Color) -> void:
	mesh.material = _material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	parent.add_child(node)


func _add_label(parent: Node3D, text: String, at: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 72
	label.outline_size = 20
	label.pixel_size = 0.007
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position = at
	parent.add_child(label)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material
