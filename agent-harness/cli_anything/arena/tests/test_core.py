"""Unit tests: synthetic text and tmp folders, no Godot needed."""
import json
from pathlib import Path

import pytest
from click.testing import CliRunner

from cli_anything.arena.arena_cli import cli, find_game_dir
from cli_anything.arena.core import data as data_mod
from cli_anything.arena.core import tuning as tuning_mod
from cli_anything.arena.utils import godot_backend

GD = """class_name CombatTuning
extends Resource

@export_group("Knockback")
@export_range(0.0, 30.0, 0.5) var knockback_light := 5.5  # comment
@export var knockback_extra := 2.0
@export_group("Feedback")
@export var show_numbers := true
@export_range(1, 10) var hits := 3
@export var dash_color := Color(0.55, 0.8, 1.0, 0.45)
@export var typed_speed: float = 4.0
var not_exported := 9.0
"""

TRES = "[gd_resource type=\"Resource\" script_class=\"CombatTuning\" load_steps=2 format=3]\r\n" \
       "\r\n[ext_resource type=\"Script\" path=\"res://scripts/combat/combat_tuning.gd\" id=\"1\"]\r\n" \
       "\r\n[resource]\r\nscript = ExtResource(\"1\")\r\nknockback_light = 6.0\r\n"


@pytest.fixture
def exports():
    return tuning_mod.parse_exports(GD)


def test_parse_exports_reads_group_range_and_kind(exports):
    light = exports["knockback_light"]
    assert light == {"name": "knockback_light", "group": "Knockback", "kind": "float",
                     "default": "5.5", "min": 0.0, "max": 30.0}


def test_parse_exports_plain_export_has_no_range(exports):
    assert exports["knockback_extra"]["min"] is None
    assert exports["knockback_extra"]["group"] == "Knockback"


def test_parse_exports_kinds(exports):
    assert exports["show_numbers"]["kind"] == "bool"
    assert exports["hits"]["kind"] == "int"
    assert exports["dash_color"]["kind"] == "other"
    assert exports["dash_color"]["group"] == "Feedback"


def test_parse_exports_typed_form_and_skips_plain_vars(exports):
    assert exports["typed_speed"]["default"] == "4.0"
    assert "not_exported" not in exports


def test_read_overrides_only_under_resource():
    text = "[gd_resource]\nmove = 9\n[resource]\nscript = ExtResource(\"1\")\nmove = 7.5\n[other]\nx = 1\n"
    assert tuning_mod.read_overrides(text) == {"move": "7.5"}


def test_check_value_in_range(exports):
    assert tuning_mod.check_value(exports["knockback_light"], "6") == "6.0"
    assert tuning_mod.check_value(exports["knockback_light"], "0.25") == "0.25"


def test_check_value_out_of_range_names_the_range(exports):
    with pytest.raises(ValueError, match="between 0 and 30"):
        tuning_mod.check_value(exports["knockback_light"], "31")


def test_check_value_bool_and_int(exports):
    assert tuning_mod.check_value(exports["show_numbers"], "false") == "false"
    with pytest.raises(ValueError, match="true or false"):
        tuning_mod.check_value(exports["show_numbers"], "yes")
    assert tuning_mod.check_value(exports["hits"], "4") == "4"
    with pytest.raises(ValueError, match="whole number"):
        tuning_mod.check_value(exports["hits"], "2.5")


def test_check_value_refuses_other_kinds_and_non_numbers(exports):
    with pytest.raises(ValueError, match="not a number or bool"):
        tuning_mod.check_value(exports["dash_color"], "1")
    with pytest.raises(ValueError, match="takes a number"):
        tuning_mod.check_value(exports["knockback_light"], "fast")


def test_set_override_replaces_and_keeps_crlf(exports):
    new = tuning_mod.set_override(TRES, "knockback_light", "7.0")
    assert "knockback_light = 7.0\r\n" in new
    assert "knockback_light = 6.0" not in new
    assert new.count("\r\n") == TRES.count("\r\n")
    assert "\n" not in new.replace("\r\n", "")


def test_set_override_adds_line_inside_resource_section(exports):
    new = tuning_mod.set_override(TRES, "knockback_extra", "3.0")
    assert new.endswith("knockback_light = 6.0\r\nknockback_extra = 3.0\r\n")
    assert tuning_mod.read_overrides(new) == {"knockback_light": "6.0", "knockback_extra": "3.0"}


def test_set_override_without_resource_section_fails():
    with pytest.raises(ValueError, match=r"no \[resource\]"):
        tuning_mod.set_override("[gd_resource]\n", "x", "1.0")


def test_remove_override_only_that_line():
    text = TRES.replace("\r\n", "\n").replace("[resource]\nscript", "[resource]\nknockback_extra = 1.0\nscript")
    out = tuning_mod.remove_override(text, "knockback_light")
    assert tuning_mod.read_overrides(out) == {"knockback_extra": "1.0"}
    assert "script = " in out


def test_get_path_dict_list_and_slash():
    value = {"gods": [{"display_name": "Lord of the Forge"}]}
    assert data_mod.get_path(value, "gods.0.display_name") == "Lord of the Forge"
    assert data_mod.get_path(value, "gods/0/display_name") == "Lord of the Forge"
    assert data_mod.get_path(value, "") == value


def test_get_path_errors_are_clear():
    value = {"gods": [{"a": 1}]}
    with pytest.raises(KeyError, match="no key 'nope'"):
        data_mod.get_path(value, "gods.0.nope")
    with pytest.raises(KeyError, match="no index '5'"):
        data_mod.get_path(value, "gods.5")
    with pytest.raises(KeyError, match="is a int"):
        data_mod.get_path({"n": 1}, "n.deeper")


@pytest.fixture
def data_dir(tmp_path):
    folder = tmp_path / "game" / "data"
    folder.mkdir(parents=True)
    (folder / "good.json").write_text('{"a": [1, 2]}', encoding="utf-8")
    (folder / "broken.json").write_text('{"a": [1,', encoding="utf-8")
    return tmp_path / "game"


def test_load_refuses_paths_and_unknown_files(data_dir):
    with pytest.raises(ValueError, match="not a data file name"):
        data_mod.load(data_dir, "../good.json")
    with pytest.raises(ValueError, match="not a data file name"):
        data_mod.load(data_dir, "good.txt")
    with pytest.raises(FileNotFoundError, match="No data file missing.json"):
        data_mod.load(data_dir, "missing.json")
    assert data_mod.load(data_dir, "good.json") == {"a": [1, 2]}


def test_validate_reports_only_the_broken_file(data_dir):
    problems = data_mod.validate(data_dir)
    assert [p["file"] for p in problems] == ["broken.json"]


def test_list_files_marks_invalid(data_dir):
    rows = {r["file"]: r for r in data_mod.list_files(data_dir)}
    assert rows["good.json"] == {"file": "good.json", "type": "dict", "count": 1}
    assert rows["broken.json"]["type"] == "invalid"


def test_find_game_dir_walks_up_from_nested_folder(tmp_path):
    game = tmp_path / "repo" / "game"
    (game / "project.godot").parent.mkdir(parents=True)
    (game / "project.godot").write_text("config_version=5\n", encoding="utf-8")
    nested = tmp_path / "repo" / "agent-harness" / "deep"
    nested.mkdir(parents=True)
    assert find_game_dir(nested) == game


def test_find_game_dir_outside_project_raises(tmp_path):
    from click.exceptions import ClickException
    with pytest.raises(ClickException, match="No Arena Game found"):
        find_game_dir(tmp_path)


def test_find_godot_missing_env_path_raises(monkeypatch, tmp_path):
    monkeypatch.setenv("GODOT_BIN", str(tmp_path / "nope.exe"))
    with pytest.raises(RuntimeError, match="does not exist"):
        godot_backend.find_godot()


def test_cli_data_validate_json_on_scratch_game(data_dir):
    (data_dir / "project.godot").write_text("config_version=5\n", encoding="utf-8")
    result = CliRunner().invoke(cli, ["--json", "--game", str(data_dir), "data", "validate"])
    assert result.exit_code == 1
    payload = json.loads(result.output)
    assert payload["ok"] is False
    assert payload["problems"][0]["file"] == "broken.json"
