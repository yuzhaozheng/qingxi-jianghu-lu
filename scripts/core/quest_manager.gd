extends Node
## Data-driven quest state machine.
## Quest definitions live in data/quests/*.json; scene scripts only report
## objective progress and play演出.

var active_quests: Dictionary = {}
var completed_quests: Dictionary = {}

func start_quest(quest_id: String) -> bool:
	if active_quests.has(quest_id) or completed_quests.has(quest_id):
		return false
	var definition := DataRegistry.get_entry("quests", quest_id)
	if definition.is_empty():
		push_warning("Unknown quest: %s" % quest_id)
		return false
	active_quests[quest_id] = {"step_index": 0, "progress": {}}
	EventBus.quest_started.emit(quest_id)
	EventBus.quest_step_changed.emit(quest_id, 0)
	return true

func current_step(quest_id: String) -> Dictionary:
	if not active_quests.has(quest_id):
		return {}
	var definition := DataRegistry.get_entry("quests", quest_id)
	var steps: Array = definition.get("steps", [])
	var index := int(active_quests[quest_id].get("step_index", 0))
	if index < 0 or index >= steps.size():
		return {}
	return steps[index]

func advance_quest(quest_id: String) -> bool:
	if not active_quests.has(quest_id):
		return false
	var definition := DataRegistry.get_entry("quests", quest_id)
	var steps: Array = definition.get("steps", [])
	var next_index := int(active_quests[quest_id].get("step_index", 0)) + 1
	if next_index >= steps.size():
		return complete_quest(quest_id)
	active_quests[quest_id]["step_index"] = next_index
	EventBus.quest_step_changed.emit(quest_id, next_index)
	return true

func complete_quest(quest_id: String) -> bool:
	if not active_quests.has(quest_id):
		return false
	active_quests.erase(quest_id)
	completed_quests[quest_id] = true
	EventBus.quest_completed.emit(quest_id)
	return true

func is_active(quest_id: String) -> bool:
	return active_quests.has(quest_id)

func is_completed(quest_id: String) -> bool:
	return completed_quests.has(quest_id)

func active_quest_title() -> String:
	if active_quests.is_empty():
		return "暂无任务"
	var quest_id := String(active_quests.keys()[0])
	var definition := DataRegistry.get_entry("quests", quest_id)
	var step := current_step(quest_id)
	return "%s：%s" % [definition.get("title", quest_id), step.get("objective", "")]

func to_save_data() -> Dictionary:
	return {
		"active": active_quests.duplicate(true),
		"completed": completed_quests.duplicate(true),
	}

func apply_save_data(data: Dictionary) -> void:
	active_quests = data.get("active", {}).duplicate(true)
	completed_quests = data.get("completed", {}).duplicate(true)
