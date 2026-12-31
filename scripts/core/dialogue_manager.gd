extends Node
## Linear dialogue runner with choices. Dialogue content lives in JSON.
## A future timeline/演出 layer can subscribe to the same signals.

var current_dialogue_id: String = ""
var _lines: Array = []
var _index: int = -1

func start_dialogue(dialogue_id: String) -> bool:
	var definition := DataRegistry.get_entry("dialogues", dialogue_id)
	if definition.is_empty():
		push_warning("Unknown dialogue: %s" % dialogue_id)
		return false
	current_dialogue_id = dialogue_id
	_lines = definition.get("lines", []).duplicate(true)
	_index = -1
	EventBus.dialogue_started.emit(dialogue_id)
	return next_line()

func next_line() -> bool:
	_index += 1
	if _index >= _lines.size():
		finish_dialogue()
		return false
	var line: Dictionary = _lines[_index]
	EventBus.dialogue_line_changed.emit(
		String(line.get("speaker", "")),
		String(line.get("text", "")),
		line.get("choices", [])
	)
	return true

func choose(choice_index: int) -> bool:
	if _index < 0 or _index >= _lines.size():
		return false
	var choices: Array = _lines[_index].get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return false
	var choice: Dictionary = choices[choice_index]
	var variable := String(choice.get("set_variable", ""))
	if not variable.is_empty():
		GameState.set_variable(variable, choice.get("value", true))
	return next_line()

func finish_dialogue() -> void:
	var finished_id := current_dialogue_id
	current_dialogue_id = ""
	_lines.clear()
	_index = -1
	if not finished_id.is_empty():
		EventBus.dialogue_finished.emit(finished_id)

func is_active() -> bool:
	return not current_dialogue_id.is_empty()
