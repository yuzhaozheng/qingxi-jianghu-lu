extends Node
## Loads designer-owned JSON tables from res://data.
## Content should be added as data rows whenever possible, not hard-coded.

const TABLES := {
	"items": "res://data/items/items.json",
	"quests": "res://data/quests/chapter_01.json",
	"dialogues": "res://data/dialogues/chapter_01.json",
	"npcs": "res://data/npcs/npcs.json",
	"recipes_cooking": "res://data/recipes/cooking.json",
	"recipes_alchemy": "res://data/recipes/alchemy.json",
	"enemies": "res://data/enemies/enemies.json",
	"bosses": "res://data/bosses/bosses.json",
	"buildings": "res://data/buildings/buildings.json",
}

var _tables: Dictionary = {}

func _ready() -> void:
	reload_all()

func reload_all() -> void:
	_tables.clear()
	for table_name in TABLES:
		_tables[table_name] = _load_json(TABLES[table_name])

func get_table(table_name: String) -> Dictionary:
	return _tables.get(table_name, {})

func get_entry(table_name: String, entry_id: String) -> Dictionary:
	var table := get_table(table_name)
	var entries: Dictionary = table.get("entries", {})
	return entries.get(entry_id, {})

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Missing data table: %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open data table: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Data table must contain a JSON object: %s" % path)
		return {}
	return parsed
