"""Combat tuning: the "feel" numbers in game/scripts/combat/combat_tuning.gd.

The defaults are the @export lines in the .gd script. The Inspector writes any
change you make into game/tuning/combat_tuning.tres as a property under [resource],
so this module reads both: the default from the script, the override from the .tres.
set/reset edit only that one line of the .tres, the same thing the Inspector does.
"""
import re
from pathlib import Path

GD_REL = Path("scripts/combat/combat_tuning.gd")
TRES_REL = Path("tuning/combat_tuning.tres")

_EXPORT_RE = re.compile(
    r"^\s*@export(?:_range\((?P<range>[^)]*)\))?\s+var\s+(?P<name>\w+)"
    r"\s*(?::\s*[\w.]+)?\s*:?=\s*(?P<value>.*?)\s*(?:#.*)?$"
)
_GROUP_RE = re.compile(r'^\s*@export_group\("(?P<group>[^"]*)"\)')
_PROP_RE = re.compile(r"^(?P<name>\w+)\s*=\s*(?P<value>.*?)\s*$")


def _number_or_none(text):
    try:
        return float(text)
    except ValueError:
        return None


def _kind(default_text):
    if default_text in ("true", "false"):
        return "bool"
    if re.fullmatch(r"-?\d+", default_text):
        return "int"
    if re.fullmatch(r"-?\d+\.\d*(e-?\d+)?", default_text):
        return "float"
    return "other"


def parse_exports(gd_text):
    """Every @export var in the script, in file order, with its group, type, range and default."""
    result = {}
    group = ""
    for line in gd_text.splitlines():
        group_match = _GROUP_RE.match(line)
        if group_match:
            group = group_match.group("group")
            continue
        match = _EXPORT_RE.match(line)
        if not match:
            continue
        default = match.group("value")
        lo = hi = None
        if match.group("range") is not None:
            parts = [p.strip() for p in match.group("range").split(",")]
            if len(parts) >= 2:
                lo, hi = _number_or_none(parts[0]), _number_or_none(parts[1])
        result[match.group("name")] = {
            "name": match.group("name"),
            "group": group,
            "kind": _kind(default),
            "default": default,
            "min": lo,
            "max": hi,
        }
    return result


def read_overrides(tres_text):
    """Property lines under [resource] in the .tres: name -> raw value text."""
    overrides = {}
    in_resource = False
    for line in tres_text.splitlines():
        if line.startswith("["):
            in_resource = line.strip() == "[resource]"
            continue
        if in_resource:
            match = _PROP_RE.match(line)
            if match and match.group("name") != "script":
                overrides[match.group("name")] = match.group("value")
    return overrides


def check_value(info, raw):
    """Turn user text into the value to write, or raise ValueError with the reason."""
    text = str(raw).strip()
    if info["kind"] == "other":
        raise ValueError(
            f"{info['name']} is a {info['default']} value, not a number or bool; "
            "edit it in combat_tuning.gd or in the Godot Inspector"
        )
    if info["kind"] == "bool":
        if text not in ("true", "false"):
            raise ValueError(f"{info['name']} takes true or false, got {raw!r}")
        return text
    number = _number_or_none(text)
    if number is None or not re.fullmatch(r"-?\d+(\.\d+)?", text):
        raise ValueError(f"{info['name']} takes a number, got {raw!r}")
    if info["min"] is not None and not info["min"] <= number <= info["max"]:
        raise ValueError(
            f"{info['name']} must be between {info['min']:g} and {info['max']:g}, got {raw}"
        )
    if info["kind"] == "int":
        if "." in text:
            raise ValueError(f"{info['name']} is a whole number, got {raw!r}")
        return str(int(number))
    # Godot keeps a float as a float: 5 becomes 5.0
    return text if "." in text else text + ".0"


def set_override(tres_text, name, value):
    """Return the .tres text with name set to value (replacing or adding its line)."""
    newline = "\r\n" if "\r\n" in tres_text else "\n"
    lines = tres_text.replace("\r\n", "\n").split("\n")
    start = next((i for i, l in enumerate(lines) if l.strip() == "[resource]"), None)
    if start is None:
        raise ValueError("combat_tuning.tres has no [resource] section")
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("[")), len(lines))
    body = lines[start + 1:end]
    while body and body[-1].strip() == "":
        body.pop()
    new_line = f"{name} = {value}"
    for i in range(start + 1, start + 1 + len(body)):
        match = _PROP_RE.match(lines[i])
        if match and match.group("name") == name:
            lines[i] = new_line
            break
    else:
        lines.insert(start + 1 + len(body), new_line)
    return newline.join(lines)


def remove_override(tres_text, name):
    """Return the .tres text without name's line (the default applies again)."""
    newline = "\r\n" if "\r\n" in tres_text else "\n"
    lines = tres_text.replace("\r\n", "\n").split("\n")
    in_resource = False
    kept = []
    for line in lines:
        if line.startswith("["):
            in_resource = line.strip() == "[resource]"
        elif in_resource:
            match = _PROP_RE.match(line)
            if match and match.group("name") == name:
                continue
        kept.append(line)
    return newline.join(kept)


def load(game_dir):
    """(exports, overrides, tres_text) read from a game folder."""
    gd_text = (Path(game_dir) / GD_REL).read_text(encoding="utf-8")
    # Raw bytes, not read_text: text mode would turn CRLF into LF and every write would change the file.
    tres_text = (Path(game_dir) / TRES_REL).read_bytes().decode("utf-8")
    return parse_exports(gd_text), read_overrides(tres_text), tres_text
