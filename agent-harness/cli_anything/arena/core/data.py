"""Read and check the game data files in game/data/*.json.

Read-only on purpose: those files are hand-formatted (CRLF, mixed layout), and a
rewrite through json.dump would churn every line. Edit them by hand, then run
`data validate`.
"""
import json
from pathlib import Path

DATA_REL = Path("data")


def data_files(game_dir):
    return sorted((Path(game_dir) / DATA_REL).glob("*.json"))


def _file_path(game_dir, name):
    if Path(name).name != name or not name.endswith(".json"):
        raise ValueError(f"{name!r} is not a data file name; use one of: "
                         + ", ".join(p.name for p in data_files(game_dir)))
    path = Path(game_dir) / DATA_REL / name
    if not path.is_file():
        raise FileNotFoundError(f"No data file {name}; use one of: "
                                + ", ".join(p.name for p in data_files(game_dir)))
    return path


def list_files(game_dir):
    rows = []
    for path in data_files(game_dir):
        try:
            value = json.loads(path.read_text(encoding="utf-8"))
        except (ValueError, UnicodeDecodeError) as err:
            rows.append({"file": path.name, "type": "invalid", "count": None, "error": str(err)})
            continue
        kind = type(value).__name__
        rows.append({"file": path.name, "type": kind,
                     "count": len(value) if isinstance(value, (list, dict)) else None})
    return rows


def load(game_dir, name):
    return json.loads(_file_path(game_dir, name).read_text(encoding="utf-8"))


def get_path(value, path):
    """Walk a dotted path: 'gods.0.display_name' or 'gods/0/display_name'. Empty path = whole value."""
    parts = [p for p in path.replace("/", ".").split(".") if p != ""]
    here = value
    walked = []
    for part in parts:
        if isinstance(here, list):
            if not part.isdigit() or int(part) >= len(here):
                raise KeyError(f"{'.'.join(walked) or 'top level'} is a list of {len(here)}; "
                               f"no index {part!r}")
            here = here[int(part)]
        elif isinstance(here, dict):
            if part not in here:
                shown = list(here)[:20]
                raise KeyError(f"no key {part!r} under {'.'.join(walked) or 'top level'}; "
                               f"keys include {shown}")
            here = here[part]
        else:
            raise KeyError(f"{'.'.join(walked)} is a {type(here).__name__}, it has no {part!r}")
        walked.append(part)
    return here


def validate(game_dir):
    """Every data file parses as JSON. Returns a list of {file, error}; empty means all good."""
    problems = []
    for path in data_files(game_dir):
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except (ValueError, UnicodeDecodeError) as err:
            problems.append({"file": path.name, "error": str(err)})
    return problems
