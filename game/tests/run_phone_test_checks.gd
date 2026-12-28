## Checks for the phone test: the rules on their own, then one full carry using real
## touch events on the on-screen joystick.
## godot --headless --path game --script res://tests/run_phone_test_checks.gd
extends SceneTree

const LB := &"load_balancer"
const SLOT := &"junction"

var _checks := 0
var _failures := 0
var _finger := Vector2.ZERO


func _initialize() -> void:
	_check_rules()
	_check_meter()
	_run_scene.call_deferred()


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
		printerr("FAIL: ", what)


func _check_rules() -> void:
	_check(CarryRule.slot_accepts(SLOT, LB), "the slot accepts the load balancer")
	_check(not CarryRule.slot_accepts(SLOT, &"second_server"), "the slot refuses another part")
	_check(not CarryRule.slot_accepts(&"floor", LB), "an unknown slot accepts nothing")
	_check(not CarryRule.slot_accepts(SLOT, &""), "the slot refuses empty hands")

	var rule := CarryRule.new()
	_check(rule.update(0.2, LB, &"") == CarryRule.Event.NONE, "0.2 s is too short to pick up")
	rule.update(0.2, &"", &"")
	_check(rule.update(0.2, LB, &"") == CarryRule.Event.NONE, "leaving the spot resets the time")
	_check(rule.update(0.15, LB, &"") == CarryRule.Event.PICKED_UP, "standing 0.3 s picks up")
	_check(rule.update(5.0, &"", &"") == CarryRule.Event.NONE and rule.carried == LB,
			"standing away from the slot never drops")
	_check(rule.update(0.35, &"", SLOT) == CarryRule.Event.PLACED, "standing on the slot places")
	_check(rule.carried == &"", "hands are empty after placing")
	rule.update(0.01, &"", &"")
	rule.carried = &"second_server"
	_check(rule.update(0.35, &"", SLOT) == CarryRule.Event.REJECTED, "the wrong part is refused")
	_check(rule.carried == &"second_server", "a refused part stays in hand")


func _check_meter() -> void:
	var meter := FrameMeter.new()
	for i in 200:
		meter.add_frame(1.0 / 60.0)
	var before := meter.measured
	meter.interrupted()
	meter.add_frame(20.0)
	_check(is_equal_approx(meter.measured, before), "time in the background is not measured")
	meter = FrameMeter.new()
	meter.add_frame(3.0)
	for i in 130:
		meter.add_frame(1.0 / 60.0)
	for i in 21:
		meter.add_frame(1.0 / 20.0)
	_check(meter.lowest_fps < 30.0, "a slow second lowers the lowest FPS")
	meter = FrameMeter.new()
	meter.add_frame(3.0)
	meter.add_frame(0.9)
	_check(not meter.window_complete(), "a slow frame in an open window is not ready to judge")
	meter.add_frame(0.2)
	_check(meter.window_complete() and meter.lowest_fps < 30.0, "the closed window counts it")


func _run_scene() -> void:
	root.size = Vector2i(1080, 2340)
	var scene: Node = load("res://phone_test/phone_test.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var start: Vector3 = scene.player.position
	_touch(Vector2(540, 600), true)
	_drag(Vector2(540, 300))
	await _wait(0.2)
	_check(scene.player.position.is_equal_approx(start), "the upper half does not steer")
	_touch(_finger, false)

	for i in 2:
		await _walk_to(scene, scene.PART_HOME)
		_check(scene.rule.carried == LB, "carry %d: the part is picked up" % (i + 1))
		await _walk_to(scene, scene.SLOT_POSITION)
		_check(scene.placements == i + 1, "carry %d: the part is placed" % (i + 1))
		await _wait(0.4)
	_check(scene.slowest_carry < 5.0, "a carry takes less than 5 s")

	scene._on_load_pressed()
	_check(scene.placements == 0 and scene.detailed, "changing the load restarts the test")
	scene.placements = scene.TARGET_PLACEMENTS
	scene.meter.measured = scene.TARGET_SECONDS
	scene.meter.lowest_fps = 29.0
	scene._finish()
	_check(scene._result.text.begins_with("FAIL"), "29 FPS fails the phone test")
	scene.meter.lowest_fps = 30.0
	scene._finish()
	_check(scene._result.text.begins_with("PASS"), "30 FPS passes the phone test")

	print("%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures else 0)


## Steers with one finger on the joystick until the player has stood on the spot.
func _walk_to(scene: Node, spot: Vector3) -> void:
	var thumb := Vector2(540, 1800)
	_touch(thumb, true)
	for i in 6000:
		var gap: Vector3 = spot - scene.player.position
		var flat := Vector2(gap.x, gap.z)
		if flat.length() < 0.3:
			break
		_drag(thumb + flat.normalized() * 150.0)
		await process_frame
	_touch(_finger, false)
	await _wait(0.4)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	_finger = at
	Input.parse_input_event(event)


func _drag(to: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = to
	event.relative = to - _finger
	_finger = to
	Input.parse_input_event(event)
