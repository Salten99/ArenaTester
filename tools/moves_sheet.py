"""The moves spreadsheet: god_abilities.json <-> god_abilities.xlsx (one row per ability).
Only the four gods in the game are on the sheet; the shelved gods' rows stay in the JSON untouched.

  python moves_sheet.py export   JSON -> spreadsheet (overwrites the spreadsheet)
  python moves_sheet.py import   spreadsheet -> JSON (the game reads the JSON)
"""
import json
import sys
from pathlib import Path

import openpyxl
from openpyxl.styles import Font

DATA = Path(__file__).resolve().parent.parent / "game" / "data"
JSON = DATA / "god_abilities.json"
SHEET = DATA / "god_abilities.xlsx"
# shortcut: copy of the gods not in GameData.SHELVED_GODS (game_data.gd); update both when a god comes back.
KEPT_GODS = ["forge_god", "snow_god", "storm_god", "animal_god", "desert_god"]


def export() -> None:
    rows = [r for r in json.loads(JSON.read_text(encoding="utf-8")) if r["god_id"] in KEPT_GODS]
    keys = list(rows[0])
    for r in rows:
        keys += [k for k in r if k not in keys]
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "abilities"
    ws.append(keys)
    for r in rows:
        ws.append([r.get(k) for k in keys])
    for c in ws[1]:
        c.font = Font(bold=True)
    ws.freeze_panes = "C2"
    ws.auto_filter.ref = ws.dimensions
    for col in ws.columns:
        ws.column_dimensions[col[0].column_letter].width = min(60, max(len(str(c.value or "")) for c in col) + 2)
    wb.save(SHEET)
    print(f"{len(rows)} abilities -> {SHEET}")


def _value(v):
    if isinstance(v, float) and v.is_integer():
        return int(v)  # Excel stores 40 as 40.0
    if isinstance(v, str) and v.strip() == "":
        return None
    return v


def import_() -> None:
    ws = openpyxl.load_workbook(SHEET, data_only=True).active
    lines = list(ws.iter_rows(values_only=True))
    keys = [k for k in lines[0] if k]
    rows = [{k: _value(v) for k, v in zip(keys, line)} for line in lines[1:] if any(v is not None for v in line)]
    ids = [r["ability_id"] for r in rows]
    missing = [i for i, a in enumerate(ids) if not a]
    dupes = {a for a in ids if a and ids.count(a) > 1}
    if missing or dupes:  # don't write a JSON the game can't use
        sys.exit(f"Not saved: rows without ability_id {[i + 2 for i in missing]}, repeated ids {sorted(dupes)}")
    edited = {r["ability_id"]: r for r in rows}
    old = json.loads(JSON.read_text(encoding="utf-8"))
    # each sheet row replaces its JSON row in place; shelved gods' rows are kept; new ids go at the end
    rows = [edited.pop(r["ability_id"], r) if r["god_id"] in KEPT_GODS else r for r in old
            if r["god_id"] not in KEPT_GODS or r["ability_id"] in edited] + list(edited.values())
    JSON.write_text(json.dumps(rows, indent=1, ensure_ascii=False), encoding="utf-8")
    print(f"{len(rows)} abilities -> {JSON}")


if __name__ == "__main__":
    {"export": export, "import": import_}[sys.argv[1]]()
