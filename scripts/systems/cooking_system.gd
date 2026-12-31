class_name CookingSystem
extends RefCounted

static func can_cook(recipe_id: String) -> bool:
	var recipe := DataRegistry.get_entry("recipes_cooking", recipe_id)
	if recipe.is_empty():
		return false
	for ingredient in recipe.get("ingredients", []):
		if not Inventory.has_item(String(ingredient.get("item_id", "")), int(ingredient.get("amount", 1))):
			return false
	return true

static func cook(recipe_id: String) -> bool:
	if not can_cook(recipe_id):
		return false
	var recipe := DataRegistry.get_entry("recipes_cooking", recipe_id)
	for ingredient in recipe.get("ingredients", []):
		Inventory.remove_item(String(ingredient.get("item_id", "")), int(ingredient.get("amount", 1)))
	Inventory.add_item(String(recipe.get("result_item_id", "")), int(recipe.get("result_amount", 1)))
	return true
