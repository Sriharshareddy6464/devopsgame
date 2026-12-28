extends SceneTree
## Run from the repository root:
##   godot --headless --path game --script res://tests/run_tests.gd
## Exits with 0 when every check passes and 1 otherwise.

const FirstRoom := preload("res://simulation/first_room.gd")
const Phase := FirstRoom.Phase
const Light := FirstRoom.Light

const TRIP_TICKS := 50 # about 5 s per round trip by hand
const LIMITER := ["rate_limiter", "entrance"]
const SERVER := ["second_server", "server_spot"]
const BALANCER := ["load_balancer", "junction"]

var _checks := 0
var _failures := 0
var _current := ""


func _init() -> void:
	var count := 0
	for method in get_method_list():
		if method.name.begins_with("test_"):
			_current = method.name
			var before := _checks
			call(_current)
			count += 1
			# A script error aborts a test early without failing it, so catch that here.
			if _checks == before:
				_fail("made no checks")
	if count == 0:
		_fail("no tests found")
	print("%d tests, %d checks, %d failures" % [count, _checks, _failures])
	quit(1 if _failures > 0 else 0)


# --- The simulated rounds in 05-first-room-rules.md ---

func test_doing_nothing_closes_the_company() -> void:
	var room := _play({})
	_near(room.siren_tick, 970, 10, "siren time")
	_equal(room.phase, Phase.CLOSED, "phase")
	_equal(room.calm_tick, -1, "calm")
	_equal(room.stars(), 0, "stars")


func test_second_server_alone_does_nothing() -> void:
	var idle := _play({})
	var room := _play({ 25: [SERVER] })
	_equal(room.phase, Phase.CLOSED, "phase")
	_equal(room.lost, idle.lost, "lost")
	_equal(room.served, idle.served, "served")


func test_limiter_alone_survives_but_never_calms() -> void:
	var room := _play({ 8: [LIMITER] })
	_expect_round(room, { "calm": -1, "lost": 5, "reputation": 100, "money": 411, "stars": 2 })


func test_limiter_then_full_fix_earns_three_stars() -> void:
	var room := _play({ 8: [LIMITER], 25: [SERVER, BALANCER] })
	_expect_round(room, { "calm": 1350, "lost": 5, "reputation": 100, "money": 498, "stars": 3 })


func test_full_fix_without_limiter_earns_one_star() -> void:
	var room := _play({ 25: [SERVER, BALANCER] })
	_expect_round(room, { "calm": -1, "lost": 9, "reputation": 100, "money": 528, "stars": 1 })


func test_slow_fix_earns_one_star() -> void:
	var room := _play({ 25: [LIMITER], 50: [SERVER, BALANCER] })
	_expect_round(room, { "calm": 1610, "lost": 20, "reputation": 48, "money": 413, "stars": 1 })


# --- Single rules ---

func test_carrying_by_hand() -> void:
	var room := FirstRoom.new()
	_equal(room.pick_up(), 0, "nothing to carry yet")
	_advance(room, 80)
	_equal(room.waiting(), 4, "one figure every 2 s")
	_equal(room.pick_up(), 3, "three per trip")
	_equal(room.pick_up(), 0, "hands full")
	_equal(room.money, 0, "no income before delivery")
	_equal(room.deliver(), 3, "delivered")
	_equal(room.money, 15, "income")
	_equal(room.deliver(), 0, "nothing left to deliver")


func test_impatient_figures_leave() -> void:
	var room := FirstRoom.new()
	_advance(room, 139)
	_equal(room.lost, 0, "still waiting")
	_advance(room, 1)
	_equal(room.lost, 1, "left after 12 s")
	_equal(room.reputation(), 95.0, "reputation")


func test_purchases_are_checked() -> void:
	var room := FirstRoom.new()
	_equal(room.buy("cable").reason, "not_enough_money", "poor")
	room.money = 1000
	_equal(room.buy("ad_sign").reason, "needs_cable", "order")
	_equal(room.buy("rate_limiter").reason, "unknown_item", "parts are placed, not bought")
	_equal(room.buy("cable").ok, true, "cable")
	_equal(room.money, 960, "price")
	_equal(room.buy("cable").reason, "already_owned", "twice")


func test_wrong_drop_costs_nothing_and_explains() -> void:
	var room := FirstRoom.new()
	room.money = 1000
	room.buy("cable")
	var result := room.place("load_balancer", "entrance")
	_equal(result.ok, false, "refused")
	_equal(result.reason, "wrong_slot", "reason")
	_equal(room.money, 960, "money kept")
	_equal(room.reputation(), 100.0, "reputation kept")


func test_full_fix_works_in_either_order() -> void:
	for order: Array in [[SERVER, BALANCER], [BALANCER, SERVER]]:
		var room := FirstRoom.new()
		room.money = 1000
		room.buy("cable")
		var first := room.place(order[0][0], order[0][1])
		_equal(first.ok, true, "first part accepted")
		_equal(first.reason != "", true, "first part explains it does nothing yet")
		_equal(room.working_servers(), 1, "half a fix")
		_equal(room.place(order[1][0], order[1][1]).reason, "", "second part")
		_equal(room.working_servers(), 2, "full fix")


func test_limiter_turns_new_figures_away_without_losing_them() -> void:
	var room := _play({ 8: [LIMITER] }, 1300)
	var lost := room.lost
	var turned_away := room.turned_away
	for i in 400:
		room.tick()
		if room.waiting() > FirstRoom.LIMITER_LINE:
			_fail("line grew to %d" % room.waiting())
	_equal(room.lost, lost, "lost")
	_equal(room.turned_away > turned_away, true, "turned away")


func test_running_cost() -> void:
	var room := FirstRoom.new()
	room.money = 1000
	room.buy("cable")
	_advance(room, 10) # nobody has been served yet
	_equal(room.money, 959, "one server")


func test_money_never_goes_below_zero() -> void:
	var room := FirstRoom.new()
	room.money = 40
	room.buy("cable")
	_advance(room, 10)
	_equal(room.money, 0, "money")


func test_status_lights() -> void:
	var room := FirstRoom.new()
	_equal(room.status_lights().values(), [0, 0, 0, 0], "all green at the start")
	room = _play({}, 1300)
	_equal(room.status_lights().values(), [2, 2, 2, 2], "all red in the overload")
	_equal(room.status_lights().slow, Light.RED, "light names")


func test_restart_from_siren() -> void:
	var room := _play({})
	_equal(room.restart_from_siren(), true, "restarted")
	_equal(room.phase, Phase.SIREN, "phase")
	_equal(room.ticks, room.siren_tick, "time")
	_equal(room.waiting(), FirstRoom.SIREN_LINE, "line")
	_equal(room.restart_from_siren(), false, "only after closing")

	# The second attempt must play exactly like a first one, and again after that.
	_fix(room, { 8: [LIMITER], 25: [SERVER, BALANCER] })
	var fresh := _play({ 8: [LIMITER], 25: [SERVER, BALANCER] })
	_equal(_summary(room), _summary(fresh), "same round")


func test_restart_works_more_than_once() -> void:
	var room := _play({})
	for i in 2:
		_equal(room.restart_from_siren(), true, "restart")
		_equal(room.waiting(), FirstRoom.SIREN_LINE, "line")
		_fix(room, {})
		_equal(room.phase, Phase.CLOSED, "closed again")


func test_closing_before_any_siren_needs_a_new_round() -> void:
	var room := FirstRoom.new()
	_advance(room, FirstRoom.ROUND_TICKS)
	_equal(room.phase, Phase.CLOSED, "ignoring everyone closes the company")
	_equal(room.siren_tick, -1, "no siren")
	_equal(room.restart_from_siren(), false, "nothing to go back to")


func test_acting_early_prevents_the_siren() -> void:
	var room := FirstRoom.new()
	room.money = 1000
	for item: String in ["cable", "ad_sign"]:
		room.buy(item)
	for part: Array in [SERVER, BALANCER]:
		room.place(part[0], part[1])
	_advance(room, FirstRoom.ROUND_TICKS)
	_equal(room.siren_tick, -1, "no siren")
	_equal(room.stars(), 3, "stars")


func test_nothing_changes_after_the_round() -> void:
	var room := _play({ 8: [LIMITER] })
	var before := _summary(room)
	_advance(room, 100)
	_equal(room.place(SERVER[0], SERVER[1]).reason, "round_over", "placement")
	_equal(_summary(room), before, "state")


func test_events_are_reported_once() -> void:
	var room := _play({ 8: [LIMITER], 25: [SERVER, BALANCER] })
	var events := room.take_events()
	for event: String in ["siren", "calm", "finished", "got_load_balancer"]:
		_equal(events.count(event), 1, event)
	_equal(events.count("served"), room.served, "served")
	_equal(events.count("lost"), room.lost, "lost")
	_equal(room.take_events().size(), 0, "taken")


# --- Helpers ---

## Plays like the file's simulated player: carries by hand, buys each upgrade as
## soon as it is affordable, then places parts the given seconds after the siren.
func _play(plan: Dictionary, until := FirstRoom.ROUND_TICKS) -> FirstRoom:
	var room := FirstRoom.new()
	var trip_ends := -1
	while room.siren_tick < 0 and room.ticks < until and not room.is_over():
		room.tick()
		if room.ticks == trip_ends:
			room.deliver()
		if room.carried == 0 and room.pick_up() > 0:
			trip_ends = room.ticks + TRIP_TICKS
		for item: String in ["cable", "lights", "ad_sign"]:
			if not room.owns(item):
				room.buy(item)
				break
	_fix(room, plan, until)
	return room


func _fix(room: FirstRoom, plan: Dictionary, until := FirstRoom.ROUND_TICKS) -> void:
	while room.ticks < until and not room.is_over():
		room.tick()
		for seconds: int in plan:
			if room.ticks == room.siren_tick + seconds * FirstRoom.TICKS_PER_SECOND:
				for part: Array in plan[seconds]:
					_equal(room.place(part[0], part[1]).ok, true, "placed " + part[0])


func _advance(room: FirstRoom, count: int) -> void:
	for i in count:
		room.tick()


func _summary(room: FirstRoom) -> Array:
	return [room.phase, room.ticks, room.money, room.reputation_halves, room.served,
			room.lost, room.turned_away, room.siren_tick, room.calm_tick, room.waiting(), room.stars()]


## Stars and whether calm was reached must match the file exactly. Its other
## figures get a margin, because it does not record every detail of its player.
func _expect_round(room: FirstRoom, expected: Dictionary) -> void:
	_equal(room.phase, Phase.FINISHED, "phase")
	_equal(room.stars(), expected.stars, "stars")
	_near(room.siren_tick, 970, 10, "siren time")
	if expected.calm < 0:
		_equal(room.calm_tick, -1, "calm")
	else:
		_near(room.calm_tick, expected.calm, 10, "calm time")
	_near(room.lost, expected.lost, 3, "lost")
	_near(room.reputation(), expected.reputation, 16, "reputation")
	_near(room.money, expected.money, 50, "money")


func _equal(actual: Variant, expected: Variant, what: String) -> void:
	_checks += 1
	if actual != expected:
		_fail("%s: expected %s, got %s" % [what, expected, actual])


func _near(actual: float, expected: float, margin: float, what: String) -> void:
	_checks += 1
	if absf(actual - expected) > margin:
		_fail("%s: expected %s within %s, got %s" % [what, expected, margin, actual])


func _fail(message: String) -> void:
	_failures += 1
	printerr("FAIL %s: %s" % [_current, message])
