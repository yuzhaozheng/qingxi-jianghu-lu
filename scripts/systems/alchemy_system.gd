class_name AlchemySystem
extends RefCounted

static func can_refine(recipe_id: String) -> bool:
	if not GameState.is_unlocked("alchemy"):
		return false
	var recipe := DataRegistry.get_entry("recipes_alchemy", recipe_id)
	if recipe.is_empty():
		return false
	for ingredient in recipe.get("ingredients", []):
		if not Inventory.has_item(String(ingredient.get("item_id", "")), int(ingredient.get("amount", 1))):
			return false
	return true
