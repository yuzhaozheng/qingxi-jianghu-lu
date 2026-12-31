extends Node
## Global signal bus. Systems communicate through these signals instead of
## holding direct references to one another.

signal game_started
signal player_stats_changed(stats: Dictionary)
signal time_changed(day: int, hour: int, minute: int, season: String)
signal day_started(day: int)
signal night_started(day: int)
signal inventory_changed(item_id: String, count: int)
signal quest_started(quest_id: String)
signal quest_step_changed(quest_id: String, step_index: int)
signal quest_completed(quest_id: String)
signal dialogue_started(dialogue_id: String)
signal dialogue_line_changed(speaker: String, text: String, choices: Array)
signal dialogue_finished(dialogue_id: String)
signal interaction_requested(interactable: Node)
signal interact_prompt_changed(text: String)
signal toast_requested(message: String)
signal save_completed(slot: int)
signal load_completed(slot: int)
