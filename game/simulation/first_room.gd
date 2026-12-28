extends RefCounted
## Rules of the first room: one server, one overload, one round. No graphics.
##
## Numbers come from 05-first-room-rules.md. Lines marked GUESS are not in that
## file. State is whole numbers only and nothing is random, so the same actions
## always give the same round. The screen owns walking speed, animation and
## pauses: it calls tick() ten times per game second and draws what it finds.

const TICKS_PER_SECOND := 10

const ROUND_TICKS := 180 * TICKS_PER_SECOND
const PATIENCE_TICKS := 12 * TICKS_PER_SECOND
const SERVE_TICKS := 1 * TICKS_PER_SECOND
const CARRY_LIMIT := 3
const INCOME_PER_FIGURE := 5
const SIREN_LINE := 10
const LIMITER_LINE := 6
const STAR_CALM_TICKS := 45 * TICKS_PER_SECOND
const STAR_MAX_LOST := 5

# Arrival rates are in tenths of a figure per second.
const ARRIVALS_START := 5
const ARRIVALS_CABLE := 8
const ARRIVALS_MAX := 18
const AD_STEP_TICKS := 4 * TICKS_PER_SECOND
const ARRIVAL_UNITS := 10 * TICKS_PER_SECOND

# Reputation is stored in halves, because a served figure earns 0.5.
const REPUTATION_MAX := 200
const REPUTATION_LOST := 10
const REPUTATION_SERVED := 1

## GUESS: the file never defines "calm". A line of 1 or none after the siren
## matches its calm times, and the limiter alone (line of 6) never reaches it.
const CALM_LINE := 1

# GUESS: when each status light turns amber, then red.
const SLOW_LIGHT: Array[int] = [40, 80] # ticks the oldest figure has waited
const BUSY_LIGHT: Array[int] = [5, 10] # figures waiting
const FAILING_LIGHT: Array[int] = [1, 3] # figures lost in the last 10 seconds
const FULL_LIGHT: Array[int] = [80, 101] # percent of capacity asked for
const FAILING_WINDOW_TICKS := 10 * TICKS_PER_SECOND

const PRICES := {
	"cable": 40,
	"lights": 60,
	"ad_sign": 80,
	"rate_limiter": 0,
	"load_balancer": 60,
	"second_server": 80,
}

## The place in the room where each incident part belongs.
const PART_SLOTS := {
	"rate_limiter": "entrance",
	"load_balancer": "junction",
	"second_server": "server_spot",
}

enum Phase { BOSS, SIREN, CALM, FINISHED, CLOSED }
enum Light { GREEN, AMBER, RED }

var phase := Phase.BOSS
var ticks := 0
var money := 0
var reputation_halves := REPUTATION_MAX
var served := 0
var lost := 0
var turned_away := 0
var carried := 0
var siren_tick := -1
var calm_tick := -1

## What happened since the screen last called take_events().
var events: Array[String] = []

var _owned: Array[String] = []
var _waiting: Array[int] = [] # arrival tick of each waiting figure, oldest first
var _servers: Array[int] = [0, 0] # ticks left on the figure each server is serving
var _recent_losses: Array[int] = []
var _arrival_units := 0
var _cost_ticks := 0
var _ad_tick := -1
var _siren_state := {}


func tick() -> void:
	if is_over():
		return
	ticks += 1
	_arrive()
	_leave()
	_serve()
	_charge()
	_update_phase()


func is_over() -> bool:
	return phase == Phase.FINISHED or phase == Phase.CLOSED


func owns(item: String) -> bool:
	return item in _owned


## Before the cable: take up to three requests from the line. Returns how many.
func pick_up() -> int:
	if is_over() or owns("cable"):
		return 0
	var count := mini(CARRY_LIMIT - carried, _waiting.size())
	for i in count:
		_waiting.pop_front()
	carried += count
	return count


## Hand over the carried requests at the server. Returns how many were served.
func deliver() -> int:
	if is_over():
		return 0
	var count := carried
	carried = 0
	_reward(count)
	return count


## Buy "cable", "lights" or "ad_sign". Returns { ok, reason }.
func buy(item: String) -> Dictionary:
	if not PRICES.has(item) or PART_SLOTS.has(item):
		return _refuse("unknown_item")
	return _acquire(item)


## Drop an incident part on a slot. A refused part costs nothing. An accepted
## part can still carry a reason, when it does nothing until its partner arrives.
func place(part: String, slot: String) -> Dictionary:
	if not PART_SLOTS.has(part):
		return _refuse("unknown_item")
	if PART_SLOTS[part] != slot:
		return _refuse("wrong_slot")
	var result := _acquire(part)
	if result.ok:
		if part == "second_server" and not owns("load_balancer"):
			result.reason = "no_traffic_reaches_it"
		elif part == "load_balancer" and not owns("second_server"):
			result.reason = "nothing_to_share_with"
	return result


## Go back to the moment of the siren after the company closed.
func restart_from_siren() -> bool:
	if phase != Phase.CLOSED or _siren_state.is_empty():
		return false
	var saved := _siren_state
	for key: String in saved:
		var value: Variant = saved[key]
		set(key, value.duplicate() if value is Array else value)
	_siren_state = saved
	return true


func take_events() -> Array[String]:
	var taken := events
	events = []
	return taken


func waiting() -> int:
	return _waiting.size()


func reputation() -> float:
	return reputation_halves / 2.0


## Servers that requests can actually reach.
func working_servers() -> int:
	if not owns("cable"):
		return 0
	return 2 if owns("second_server") and owns("load_balancer") else 1


## Arrivals as a percentage of what the working servers can handle.
func load_percent() -> int:
	return 0 if working_servers() == 0 else _arrival_rate() * 10 / working_servers()


## Light levels. The screen shows them only if owns("lights").
func status_lights() -> Dictionary:
	var oldest_wait := 0 if _waiting.is_empty() else ticks - _waiting[0]
	return {
		"slow": _light(oldest_wait, SLOW_LIGHT),
		"busy": _light(waiting(), BUSY_LIGHT),
		"failing": _light(_recent_losses.size(), FAILING_LIGHT),
		"full": _light(load_percent(), FULL_LIGHT),
	}


## Seconds from the siren to calm, or -1 if that has not happened.
func seconds_to_calm() -> float:
	return -1.0 if calm_tick < 0 else (calm_tick - siren_tick) / float(TICKS_PER_SECOND)


## 0 until the round is survived. GUESS: preventing the siren also earns star 2.
func stars() -> int:
	if phase != Phase.FINISHED:
		return 0
	var total := 1
	if siren_tick < 0 or (calm_tick >= 0 and calm_tick - siren_tick <= STAR_CALM_TICKS):
		total += 1
	if lost <= STAR_MAX_LOST:
		total += 1
	return total


func _arrival_rate() -> int:
	if not owns("cable"):
		return ARRIVALS_START
	if not owns("ad_sign"):
		return ARRIVALS_CABLE
	# GUESS: the first step comes at once, which is closest to the file's siren time.
	return mini(ARRIVALS_MAX, ARRIVALS_CABLE + 1 + (ticks - _ad_tick) / AD_STEP_TICKS)


func _arrive() -> void:
	_arrival_units += _arrival_rate()
	if _arrival_units < ARRIVAL_UNITS:
		return
	_arrival_units -= ARRIVAL_UNITS
	if owns("rate_limiter") and waiting() >= LIMITER_LINE:
		turned_away += 1
		events.append("turned_away")
	else:
		_waiting.append(ticks)


func _leave() -> void:
	while not _waiting.is_empty() and ticks - _waiting[0] >= PATIENCE_TICKS:
		_waiting.pop_front()
		_recent_losses.append(ticks)
		lost += 1
		reputation_halves = maxi(0, reputation_halves - REPUTATION_LOST)
		events.append("lost")
	while not _recent_losses.is_empty() and ticks - _recent_losses[0] >= FAILING_WINDOW_TICKS:
		_recent_losses.pop_front()


func _serve() -> void:
	for i in working_servers():
		if _servers[i] > 0:
			_servers[i] -= 1
			if _servers[i] == 0:
				_reward(1)
		if _servers[i] == 0 and not _waiting.is_empty():
			_waiting.pop_front()
			_servers[i] = SERVE_TICKS


func _reward(count: int) -> void:
	served += count
	money += INCOME_PER_FIGURE * count
	reputation_halves = mini(REPUTATION_MAX, reputation_halves + REPUTATION_SERVED * count)
	for i in count:
		events.append("served")


func _charge() -> void:
	if not owns("cable"):
		return
	# GUESS: a second server costs money from purchase, even with no traffic.
	_cost_ticks += 2 if owns("second_server") else 1
	if _cost_ticks >= TICKS_PER_SECOND:
		_cost_ticks -= TICKS_PER_SECOND
		money = maxi(0, money - 1) # GUESS: no debt


func _update_phase() -> void:
	if reputation_halves == 0:
		phase = Phase.CLOSED
		events.append("closed")
	elif ticks >= ROUND_TICKS:
		phase = Phase.FINISHED
		events.append("finished")
	elif phase == Phase.BOSS and waiting() >= SIREN_LINE:
		phase = Phase.SIREN
		siren_tick = ticks
		events.append("siren")
		_siren_state = _copy_state()
	elif phase == Phase.SIREN and waiting() <= CALM_LINE:
		phase = Phase.CALM
		calm_tick = ticks
		events.append("calm")


func _acquire(item: String) -> Dictionary:
	if is_over():
		return _refuse("round_over")
	if owns(item):
		return _refuse("already_owned")
	# GUESS: everything else connects to the cable, so the cable comes first.
	if item != "cable" and not owns("cable"):
		return _refuse("needs_cable")
	if money < PRICES[item]:
		return _refuse("not_enough_money")
	money -= PRICES[item]
	_owned.append(item)
	if item == "ad_sign":
		_ad_tick = ticks
	events.append("got_" + item)
	return { "ok": true, "reason": "" }


func _refuse(reason: String) -> Dictionary:
	return { "ok": false, "reason": reason }


func _light(value: int, levels: Array[int]) -> Light:
	if value >= levels[1]:
		return Light.RED
	return Light.AMBER if value >= levels[0] else Light.GREEN


func _copy_state() -> Dictionary:
	var copy := {}
	for property in get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name != "_siren_state":
			var value: Variant = get(property.name)
			copy[property.name] = value.duplicate() if value is Array else value
	return copy
