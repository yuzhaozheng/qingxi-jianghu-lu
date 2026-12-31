extends CharacterBody2D
## Schedule-driven NPC placeholder.
## Later: schedule table -> navigation target -> action animation.

@export var npc_id: String = "atang"
@export var display_name: String = "阿棠"

@onready var name_label: Label = $NameLabel

func _ready() -> void:
	add_to_group("npc")
	name_label.text = display_name
	EventBus.time_changed.connect(_on_time_changed)

func current_schedule_entry() -> Dictionary:
	var definition := DataRegistry.get_entry("npcs", npc_id)
	for entry in definition.get("schedule", []):
		if int(entry.get("hour", -1)) == TimeSystem.hour:
			return entry
	return {}

func _on_time_changed(_day: int, _hour: int, _minute: int, _season: String) -> void:
	var entry := current_schedule_entry()
	if not entry.is_empty():
		# Movement/navigation is intentionally left for the NPC milestone.
		pass
