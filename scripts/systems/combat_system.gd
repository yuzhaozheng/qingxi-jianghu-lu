class_name CombatSystem
extends RefCounted
## Damage calculation placeholder. Weapon lines and heart-method builds
## will feed modifiers into this single calculation point.

static func calculate_damage(base_damage: int, attacker_power: int, defender_defense: int) -> int:
	return maxi(1, base_damage + attacker_power - defender_defense)
