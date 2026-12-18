"""The real Godot engine, used for the tests and for checking a tuning value.

Godot 4.7 is a hard dependency: there is no fallback. Set GODOT_BIN to the console
exe (Godot_v4.7.2-stable_win64_console.exe). Without it, the CLI looks in the
default download folder used by this project's tools/run_tests.bat.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

DEFAULT_GODOT = (Path(os.environ.get("USERPROFILE", "")) / "Downloads"
                 / "Godot_v4.7.2-stable_win64.exe" / "Godot_v4.7.2-stable_win64_console.exe")

INSTALL_HELP = (
    "Godot 4.7 is not installed or not found. Download Godot 4.7 from https://godotengine.org/download, "
    "then set GODOT_BIN to the console exe, for example:\n"
    "  $env:GODOT_BIN = 'C:\\path\\to\\Godot_v4.7.2-stable_win64_console.exe'"
)


def find_godot():
    env = os.environ.get("GODOT_BIN", "").strip()
    if env:
        if Path(env).is_file():
            return env
        raise RuntimeError(f"GODOT_BIN is set to {env!r}, but that file does not exist.\n{INSTALL_HELP}")
    if DEFAULT_GODOT.is_file():
        return str(DEFAULT_GODOT)
    found = shutil.which("godot")
    if found:
        return found
    raise RuntimeError(INSTALL_HELP)


def version(godot):
    done = subprocess.run([godot, "--version"], capture_output=True, text=True, timeout=60)
    return done.stdout.strip()


def run_tests(game_dir):
    """The project's own test runner (tools/run_tests.py): returns (exit code, output)."""
    game_dir = Path(game_dir)
    runner = game_dir.parent / "tools" / "run_tests.py"
    if not runner.is_file():
        raise RuntimeError(f"Test runner not found at {runner}")
    godot = find_godot()
    done = subprocess.run([sys.executable, str(runner), godot, str(game_dir)],
                          capture_output=True, text=True, encoding="utf-8", errors="replace")
    return done.returncode, done.stdout + done.stderr


PROBE_GD = """extends SceneTree

func _init():
\tvar tuning = load("res://tuning/combat_tuning.tres")
\tprint("ARENA_VALUE " + str(tuning.get("{name}")))
\tquit()
"""


def probe_tuning(game_dir, name, tuning_text_gd, tuning_text_tres):
    """Ask Godot what value it loads for a tuning name, from a scratch copy of just the tuning files.

    The copy has its own minimal project.godot, so the real project's autoloads don't load.
    Returns the value text Godot printed.
    """
    godot = find_godot()
    with tempfile.TemporaryDirectory(prefix="arena_probe_") as tmp:
        root = Path(tmp)
        (root / "project.godot").write_text('config_version=5\n\n[application]\n\nconfig/name="probe"\n',
                                            encoding="utf-8")
        (root / "scripts" / "combat").mkdir(parents=True)
        (root / "tuning").mkdir()
        (root / "scripts" / "combat" / "combat_tuning.gd").write_text(tuning_text_gd, encoding="utf-8")
        (root / "tuning" / "combat_tuning.tres").write_text(tuning_text_tres, encoding="utf-8")
        (root / "probe.gd").write_text(PROBE_GD.replace("{name}", name), encoding="utf-8")
        done = subprocess.run([godot, "--headless", "--path", str(root), "--script", "res://probe.gd"],
                              capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=120)
    for line in done.stdout.splitlines():
        if line.startswith("ARENA_VALUE "):
            return line[len("ARENA_VALUE "):].strip()
    raise RuntimeError("Godot did not print a value. Output:\n" + done.stdout + done.stderr)
