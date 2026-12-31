#!/usr/bin/env python3
"""Validate JSON data tables and cross-references without opening Godot."""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLES = {
    "items": ROOT / "data/items/items.json",
    "quests": ROOT / "data/quests/chapter_01.json",
    "dialogues": ROOT / "data/dialogues/chapter_01.json",
    "npcs": ROOT / "data/npcs/npcs.json",
    "recipes_cooking": ROOT / "data/recipes/cooking.json",
    "recipes_alchemy": ROOT / "data/recipes/alchemy.json",
    "enemies": ROOT / "data/enemies/enemies.json",
    "bosses": ROOT / "data/bosses/bosses.json",
    "buildings": ROOT / "data/buildings/buildings.json",
    "building_placement": ROOT / "data/building/placement_rules.json",
    "building_upgrades": ROOT / "data/building/upgrades.json",
    "building_effects": ROOT / "data/building/effects.json",
}


def load_table(name: str, path: Path) -> dict:
    data = json.loads(path.read_text(encoding="utf-8"))
    entries = data.get("entries")
    if not isinstance(entries, dict) or not entries:
        raise ValueError(f"{name}: entries must be a non-empty object")
    return entries


def main() -> int:
    tables = {name: load_table(name, path) for name, path in TABLES.items()}
    item_ids = set(tables["items"])
    for table_name in ("recipes_cooking", "recipes_alchemy"):
        for recipe_id, recipe in tables[table_name].items():
            refs = [recipe.get("result_item_id")]
            refs += [x.get("item_id") for x in recipe.get("ingredients", [])]
            missing = [ref for ref in refs if ref not in item_ids]
            if missing:
                raise ValueError(f"{table_name}/{recipe_id}: unknown items {missing}")
    for quest_id, quest in tables["quests"].items():
        steps = quest.get("steps") or []
        if len(steps) != 12:
            raise ValueError(f"quests/{quest_id}: expected 12 steps, got {len(steps)}")
        seen = set()
        for step in steps:
            sid = step.get("id")
            if not sid or sid in seen:
                raise ValueError(f"quests/{quest_id}: duplicate/missing step id {sid}")
            pre = step.get("prerequisite")
            if pre and pre not in seen:
                raise ValueError(f"quests/{quest_id}/{sid}: prerequisite {pre} not earlier step")
            rewards = step.get("rewards", {})
            for item_id in rewards.get("items", {}):
                if item_id not in item_ids:
                    raise ValueError(f"quests/{quest_id}/{sid}: unknown reward item {item_id}")
            if rewards.get("building") and rewards["building"] not in tables["buildings"]:
                raise ValueError(f"quests/{quest_id}/{sid}: unknown building {rewards['building']}")
            for enemy_id in rewards.get("enemies", []):
                if enemy_id not in tables["enemies"]:
                    raise ValueError(f"quests/{quest_id}/{sid}: unknown enemy {enemy_id}")
            if rewards.get("boss") and rewards["boss"] not in tables["bosses"]:
                raise ValueError(f"quests/{quest_id}/{sid}: unknown boss {rewards['boss']}")
            seen.add(sid)
    if len(tables["buildings"]) != 7:
        raise ValueError(f"buildings: expected 7, got {len(tables['buildings'])}")
    for up_id, up in tables["building_upgrades"].items():
        if up_id not in tables["buildings"]:
            raise ValueError(f"building_upgrades/{up_id}: unknown building")
        missing = [k for k in up.get("cost", {}) if k not in item_ids]
        if missing:
            raise ValueError(f"building_upgrades/{up_id}: unknown cost items {missing}")
    for table_name in ("enemies", "bosses"):
        for entry_id, entry in tables[table_name].items():
            missing = [d["item_id"] for d in entry.get("drops", []) if d["item_id"] not in item_ids]
            if missing:
                raise ValueError(f"{table_name}/{entry_id}: unknown drop items {missing}")
    for building_id, building in tables["buildings"].items():
        missing = [k for k in building.get("cost", {}) if k not in item_ids]
        if missing:
            raise ValueError(f"buildings/{building_id}: unknown cost items {missing}")
    print("Data validation passed:", ", ".join(f"{k}={len(v)}" for k, v in tables.items()))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"Data validation failed: {exc}", file=sys.stderr)
        raise SystemExit(1)
