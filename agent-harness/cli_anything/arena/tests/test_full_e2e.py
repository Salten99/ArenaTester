"""E2E tests: real project files, the real Godot 4.7 engine, and the installed command.

Godot must be installed (set GODOT_BIN). These tests fail rather than skip when it is missing.
Run: CLI_ANYTHING_FORCE_INSTALLED=1 python -m pytest cli_anything/arena/tests -v -s
"""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

from cli_anything.arena.arena_cli import find_game_dir
from cli_anything.arena.core import data as data_mod
from cli_anything.arena.core import tuning as tuning_mod
from cli_anything.arena.utils import godot_backend

GAME = find_game_dir(Path(__file__).parent)


def _resolve_cli(name):
    """The installed command if it's on PATH; set CLI_ANYTHING_FORCE_INSTALLED=1 to require it."""
    force = os.environ.get("CLI_ANYTHING_FORCE_INSTALLED", "").strip() == "1"
    path = shutil.which(name)
    if path:
        print(f"[_resolve_cli] Using installed command: {path}")
        return [path]
    if force:
        raise RuntimeError(f"{name} not found in PATH. Install with: pip install -e .")
    module = "cli_anything.arena.arena_cli"
    print(f"[_resolve_cli] Falling back to: {sys.executable} -m {module}")
    return [sys.executable, "-m", module]


CLI_BASE = _resolve_cli("cli-anything-arena")


def run_cli(args, cwd=None):
    return subprocess.run(CLI_BASE + args, capture_output=True, text=True, encoding="utf-8",
                          errors="replace", cwd=cwd)


@pytest.fixture
def scratch_game(tmp_path):
    """A copy of only the tuning files, so writes never touch the real project."""
    godot_backend.find_godot()  # fail loudly if Godot is missing
    root = tmp_path / "game"
    (root / "scripts" / "combat").mkdir(parents=True)
    (root / "tuning").mkdir()
    (root / "project.godot").write_text('config_version=5\n\n[application]\n\nconfig/name="scratch"\n',
                                        encoding="utf-8")
    shutil.copy(GAME / tuning_mod.GD_REL, root / tuning_mod.GD_REL)
    shutil.copy(GAME / tuning_mod.TRES_REL, root / tuning_mod.TRES_REL)
    return root


# --- real project files -------------------------------------------------------

def test_real_script_parses_every_export():
    gd = (GAME / tuning_mod.GD_REL).read_text(encoding="utf-8")
    expected = sum(1 for line in gd.splitlines()
                   if line.lstrip().startswith(("@export var", "@export_range")))
    exports = tuning_mod.parse_exports(gd)
    print(f"\n  combat_tuning.gd: {len(exports)} tuning values")
    assert len(exports) == expected
    assert all(info["group"] for info in exports.values())


def test_real_tres_has_no_stray_overrides_it_cannot_read():
    tres = (GAME / tuning_mod.TRES_REL).read_text(encoding="utf-8")
    exports = tuning_mod.parse_exports((GAME / tuning_mod.GD_REL).read_text(encoding="utf-8"))
    for name in tuning_mod.read_overrides(tres):
        assert name in exports, f"{name} is overridden in the .tres but not an @export in the script"


def test_real_data_files_all_parse():
    rows = data_mod.list_files(GAME)
    print("\n  data files: " + ", ".join(f"{r['file']} ({r['type']})" for r in rows))
    assert len(rows) == 7
    assert data_mod.validate(GAME) == []


# --- real Godot engine --------------------------------------------------------

def test_godot_reads_a_set_value_back(scratch_game):
    done = run_cli(["--game", str(scratch_game), "tuning", "set", "move_speed", "6.5"])
    assert done.returncode == 0, done.stderr
    check = run_cli(["--game", str(scratch_game), "tuning", "check", "move_speed"])
    print("\n  " + check.stdout.strip())
    assert check.returncode == 0, check.stdout + check.stderr
    assert "MISMATCH" not in check.stdout and "OK" in check.stdout
    assert "move_speed = 6.5" in check.stdout


def test_reset_gives_the_script_default_back(scratch_game):
    original = (scratch_game / tuning_mod.TRES_REL).read_bytes()
    run_cli(["--game", str(scratch_game), "tuning", "set", "move_speed", "9"])
    reset = run_cli(["--game", str(scratch_game), "tuning", "reset", "move_speed"])
    assert reset.returncode == 0, reset.stderr
    assert (scratch_game / tuning_mod.TRES_REL).read_bytes() == original
    check = run_cli(["--game", str(scratch_game), "tuning", "check", "move_speed"])
    assert "move_speed = 5.0" in check.stdout and "OK" in check.stdout


def test_refused_value_writes_nothing(scratch_game):
    before = (scratch_game / tuning_mod.TRES_REL).read_bytes()
    done = run_cli(["--game", str(scratch_game), "tuning", "set", "move_speed", "99"])
    assert done.returncode != 0
    assert "must be between" in (done.stdout + done.stderr)
    assert (scratch_game / tuning_mod.TRES_REL).read_bytes() == before


# --- installed command --------------------------------------------------------

def test_help_lists_command_groups():
    done = run_cli(["--help"])
    assert done.returncode == 0
    for group in ("tuning", "data", "test", "engine"):
        assert group in done.stdout


def test_json_tuning_get_reads_real_default():
    done = run_cli(["--json", "--game", str(GAME), "tuning", "get", "hitstop_light"])
    assert done.returncode == 0, done.stderr
    payload = json.loads(done.stdout)
    assert payload["name"] == "hitstop_light"
    assert payload["effective"] in (payload["default"], payload["override"])


def test_json_data_validate_on_real_project():
    done = run_cli(["--json", "--game", str(GAME), "data", "validate"])
    assert done.returncode == 0, done.stdout + done.stderr
    assert json.loads(done.stdout)["ok"] is True


def test_dry_run_leaves_the_tres_unchanged(scratch_game):
    before = (scratch_game / tuning_mod.TRES_REL).read_bytes()
    done = run_cli(["--game", str(scratch_game), "tuning", "set", "move_speed", "7", "--dry-run"])
    assert done.returncode == 0, done.stderr
    assert "Would set move_speed = 7.0" in done.stdout
    assert (scratch_game / tuning_mod.TRES_REL).read_bytes() == before
