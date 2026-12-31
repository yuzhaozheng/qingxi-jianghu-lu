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
        if not quest.get("steps"):
            raise ValueError(f"quests/{quest_id}: missing steps")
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
