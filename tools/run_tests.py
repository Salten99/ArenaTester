"""Runs the game's tests headless (tools/run_tests.bat calls this) and fails on engine errors too.

A test can pass while Godot prints an error (a freed node, a script that crashed halfway). Those are
bugs, so any error line not in EXPECTED fails the run. Usage: run_tests.py <godot exe> <game folder>
The suites run in parts side by side, each with its own save folder; the speed tests run alone at the end.
ONLY=test_a,test_b runs just those.
"""
import os
import re
import subprocess
import sys
import tempfile
import time

# Errors the tests cause on purpose, or that only exist on this machine.
EXPECTED = [
    "/asset_library/",              # the asset viewer test: asset_library is local only, not in git
    "leaked at exit",               # Godot's own exit bookkeeping, not the game's
    "resources still in use at exit",
    "CryptoCore::b64_decode",       # the fog-of-war test loads a damaged save on purpose
    "Parse JSON failed",            # test_saves_survive loads damaged save files on purpose
]
ERRORS = ("ERROR:", "SCRIPT ERROR:", "SHADER ERROR:")
# A parse error leaves headless Godot idling instead of quitting: past this, the run is stopped and fails.
TIMEOUT_S = 900
# (scene, the script listing its tests, how many parts to split it into)
SUITES = [("arena", "tests/test_main.tscn", "tests/test_runner.gd", 2),
          ("valley", "tests/valley/valley_main.tscn", "tests/valley/valley_runner.gd", 4)]
SPEED = {"test_performance_40_enemies", "test_field_battle_400"}  # they time frames: nothing else may run


def test_names(game: str, script: str) -> list:
    with open(os.path.join(game, script), encoding="utf-8") as f:
        text = f.read()
    names = re.findall(r'"(test_\w+)"', re.search(r"var tests := \[(.*?)\n\t\]", text, re.S).group(1))
    only = os.environ.get("ONLY")
    return [n for n in names if n in only.split(",")] if only else names


def unexpected(log: str) -> list:
    return [l.strip() for l in log.splitlines() if l.startswith(ERRORS) and not any(e in l for e in EXPECTED)]


def run(godot: str, game: str, parts: list, folder: str) -> tuple:
    """Runs the parts (name, scene, tests) side by side. Returns (checks passed, all fine)."""
    started = time.time()
    left = []
    for name, scene, tests in parts:
        home = os.path.join(folder, name)  # user:// lives under APPDATA: the parts must not share saves
        os.makedirs(home)
        with open(home + ".log", "w") as out:
            proc = subprocess.Popen([godot, "--headless", "--path", game, "--fixed-fps", "60", "res://" + scene],
                                    env=dict(os.environ, ONLY=",".join(tests), APPDATA=home), stdout=out, stderr=subprocess.STDOUT)
        left.append((name, tests, proc))
    checks, fine = 0, True
    while left:
        time.sleep(0.3)
        late = time.time() - started > TIMEOUT_S
        for part in [p for p in left if late or p[2].poll() is not None]:
            left.remove(part)
            name, tests, proc = part
            problems = []
            if proc.poll() is None:
                subprocess.run(["taskkill", "/T", "/F", "/PID", str(proc.pid)], capture_output=True)  # the console exe and its child
                proc.wait()
                problems.append("didn't finish in %d s (a parse error?), so it was stopped" % TIMEOUT_S)
            with open(os.path.join(folder, name + ".log"), encoding="utf-8", errors="replace") as f:
                log = f.read()
            problems += unexpected(log)[:10]
            ran = len(re.findall(r"^(?:PASS|FAIL)  ", log, re.M))
            if ran != len(tests):
                problems.append("ran %d of its %d tests" % (ran, len(tests)))
            if proc.returncode and not problems:
                problems.append("exit code %d" % proc.returncode)
            found = re.search(r"^(\d+) checks passed", log, re.M)
            checks += int(found.group(1)) if found else 0
            if problems:
                fine = False
                print(log)
            print("%s  %s: %d tests, %d s" % ("FAIL" if problems else "PASS", name, len(tests), time.time() - started), flush=True)
            for p in problems:
                print("  " + p, flush=True)
    return checks, fine


def main() -> int:
    godot, game = sys.argv[1], sys.argv[2]
    assert unexpected("SCRIPT ERROR: x\nERROR: y\nERROR: 2 RIDs leaked at exit\nfine") == ["SCRIPT ERROR: x", "ERROR: y"]
    parts, speed = [], []
    for name, scene, script, count in SUITES:
        names = test_names(game, script)
        rest = [n for n in names if n not in SPEED]
        parts += [("%s-%d" % (name, i + 1), scene, rest[i::count]) for i in range(count) if rest[i::count]]
        timed = [n for n in names if n in SPEED]
        if timed:
            speed.append((name + "-speed", scene, timed))
    if not parts and not speed:
        print("No test has that name (ONLY=%s)." % os.environ.get("ONLY"))
        return 1
    print("Running %d tests in %d parts, a few minutes..." % (sum(len(p[2]) for p in parts + speed), len(parts + speed)), flush=True)
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        results = [run(godot, game, group, folder) for group in [parts] + [[s] for s in speed]]
    fine = all(r[1] for r in results)
    print("\n%d checks passed. %s" % (sum(r[0] for r in results), "All fine." if fine else "SOME PARTS FAILED, see above."))
    return 0 if fine else 1


if __name__ == "__main__":
    sys.exit(main())
