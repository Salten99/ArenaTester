"""Runs the game's tests headless (tools/run_tests.bat calls this) and fails on engine errors too.

A test can pass while Godot prints "ERROR:" lines (a freed node, a zero-sized bone). Those are
bugs, so any ERROR line not in EXPECTED fails the run. Usage: run_tests.py <godot exe> <game folder>
"""
import subprocess
import sys

# Errors the tests cause on purpose, or that only exist on this machine.
EXPECTED = [
    "/asset_library/",              # the asset viewer test: asset_library is local only, not in git
    "leaked at exit",               # Godot's own exit bookkeeping, not the game's
    "resources still in use at exit",
]


def moves_sheet_round_trip() -> None:
    """The moves spreadsheet gives back the JSON it was made from."""
    import tempfile
    from pathlib import Path
    import moves_sheet
    before = moves_sheet.JSON.read_text(encoding="utf-8")
    real_json, real_sheet = moves_sheet.JSON, moves_sheet.SHEET
    with tempfile.TemporaryDirectory() as tmp:
        moves_sheet.SHEET, moves_sheet.JSON = Path(tmp) / "s.xlsx", Path(tmp) / "a.json"
        moves_sheet.JSON.write_text(before, encoding="utf-8")
        moves_sheet.export()
        moves_sheet.import_()
        assert moves_sheet.JSON.read_text(encoding="utf-8") == before, "moves spreadsheet round trip changed the JSON"
    moves_sheet.JSON, moves_sheet.SHEET = real_json, real_sheet


def main() -> int:
    godot, game = sys.argv[1], sys.argv[2]
    moves_sheet_round_trip()
    proc = subprocess.Popen([godot, "--headless", "--path", game, "--fixed-fps", "60", "res://tests/test_main.tscn"],
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
    errors = []
    for line in proc.stdout:
        print(line, end="")
        if line.startswith("ERROR:") and not any(e in line for e in EXPECTED):
            errors.append(line.strip())
    code = proc.wait()
    if errors:
        print("\n%d unexpected engine error(s), the first ones:" % len(errors))
        for e in errors[:10]:
            print("  " + e)
        return code or 1
    return code


if __name__ == "__main__":
    sys.exit(main())
