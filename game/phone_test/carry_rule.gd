## Pick-up and drop rules for the phone test. No graphics code in here.
class_name CarryRule
extends RefCounted

enum Event { NONE, PICKED_UP, PLACED, REJECTED }

## Seconds the player must stand on a spot (06-gameplay-presentation.md, section 1).
const STAND_TIME := 0.3

## The part each slot accepts.
const SLOT_ACCEPTS := {
	&"junction": &"load_balancer",
}

var carried: StringName = &""

var _spot: StringName = &""
var _stood := 0.0
var _used := false


static func slot_accepts(slot: StringName, part: StringName) -> bool:
	return part != &"" and SLOT_ACCEPTS.get(slot, &"") == part


## Call once per frame. [param part] is the part lying on the spot the player
## stands on, [param slot] is the slot the player stands on. Either can be empty.
func update(delta: float, part: StringName, slot: StringName) -> Event:
	var spot := slot if slot != &"" else part
	if spot != _spot:
		_spot = spot
		_stood = 0.0
		_used = false
	if spot == &"" or _used:
		return Event.NONE

	_stood += delta
	if _stood < STAND_TIME:
		return Event.NONE

	if carried == &"" and part != &"":
		_used = true
		carried = part
		return Event.PICKED_UP
	if carried != &"" and slot != &"":
		_used = true
		if slot_accepts(slot, carried):
			carried = &""
			return Event.PLACED
		return Event.REJECTED
	return Event.NONE
