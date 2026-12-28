## Counts frames in one-second windows and remembers the slowest window.
class_name FrameMeter
extends RefCounted

## Loading and first-time shader work are not part of the measurement.
const WARM_UP := 3.0
## Google Play counts frames slower than this towards a slow session.
const SLOW_FRAME := 0.05

var measured := 0.0
var current_fps := 0.0
var lowest_fps := INF
var frames := 0
var slow_frames := 0

var _warm := 0.0
var _window := 0.0
var _window_frames := 0


func add_frame(delta: float) -> void:
	if _warm < WARM_UP:
		_warm += delta
		return
	measured += delta
	frames += 1
	if delta > SLOW_FRAME:
		slow_frames += 1
	_window += delta
	_window_frames += 1
	if _window >= 1.0:
		current_fps = _window_frames / _window
		lowest_fps = minf(lowest_fps, current_fps)
		_window = 0.0
		_window_frames = 0


## Time in the background is not a slow frame. Drop the open window and warm up again.
func interrupted() -> void:
	_warm = 0.0
	_window = 0.0
	_window_frames = 0


## True between windows, when every measured frame has counted towards lowest_fps.
func window_complete() -> bool:
	return _window_frames == 0


func average_fps() -> float:
	return frames / measured if measured > 0.0 else 0.0


func slow_percent() -> float:
	return 100.0 * slow_frames / frames if frames > 0 else 0.0
