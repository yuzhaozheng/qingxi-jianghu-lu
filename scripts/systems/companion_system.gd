class_name CompanionSystem
extends RefCounted
## Companions use the same schedule state machine as NPCs, plus work assignment.

static var assignments: Dictionary = {}
static var follower_id: String = ""

static func assign_work(companion_id: String, work_id: String) -> void:
	assignments[companion_id] = work_id

static func set_follower(companion_id: String) -> void:
	follower_id = companion_id
