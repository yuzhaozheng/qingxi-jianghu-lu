extends Node
## One in-game day lasts about 20 real minutes by default.
## A season lasts 7 days; the monthly spirit-tide event can hook day_started.

const SEASONS := ["春", "夏", "秋", "冬"]
const SECONDS_PER_GAME_MINUTE := 50.0 / 60.0

var day: int = 1
var hour: int = 7
var minute: int = 0
var paused: bool = false
var _accumulator: float = 0.0
var _was_night: bool = false

func _process(delta: float) -> void:
	if paused:
		return
	_accumulator += delta
	while _accumulator >= SECONDS_PER_GAME_MINUTE:
		_accumulator -= SECONDS_PER_GAME_MINUTE
		advance_minutes(1)

func advance_minutes(amount: int) -> void:
	minute += amount
	while minute >= 60:
		minute -= 60
		hour += 1
	while hour >= 24:
		hour -= 24
		day += 1
		EventBus.day_started.emit(day)
	var night := is_night()
	if night and not _was_night:
		EventBus.night_started.emit(day)
	_was_night = night
	EventBus.time_changed.emit(day, hour, minute, season_name())

func season_name() -> String:
	return SEASONS[int((day - 1) / 7) % SEASONS.size()]

func is_night() -> bool:
	return hour >= 19 or hour < 6

func time_text() -> String:
	return "第%d天 %s %02d:%02d" % [day, season_name(), hour, minute]

func sleep_until_morning() -> void:
	day += 1
	hour = 7
	minute = 0
	_accumulator = 0.0
	_was_night = false
	EventBus.day_started.emit(day)
	EventBus.time_changed.emit(day, hour, minute, season_name())

func to_save_data() -> Dictionary:
	return {"day": day, "hour": hour, "minute": minute}

func apply_save_data(data: Dictionary) -> void:
	day = int(data.get("day", 1))
	hour = int(data.get("hour", 7))
	minute = int(data.get("minute", 0))
	_was_night = is_night()
	EventBus.time_changed.emit(day, hour, minute, season_name())
