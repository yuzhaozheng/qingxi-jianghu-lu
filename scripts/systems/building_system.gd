class_name BuildingSystem
extends RefCounted
## Modular building is limited to Qingxi Valley in the design.
## Grid occupancy and placement preview belong to the building milestone.

const GRID_SIZE := 32
static var occupied_cells: Dictionary = {}

static func world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(floori(world_position.x / GRID_SIZE), floori(world_position.y / GRID_SIZE))

static func can_place(cell: Vector2i) -> bool:
	return not occupied_cells.has(cell)

static func place(building_id: String, cell: Vector2i) -> bool:
	if not can_place(cell):
		return false
	occupied_cells[cell] = building_id
	return true
