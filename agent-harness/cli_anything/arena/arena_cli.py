"""cli-anything-arena: read and tune the Arena Game (Godot 4.7) from the command line.

Run with no arguments for the interactive REPL. Add --json for machine-readable output.
"""
import json
import shlex
import sys
from pathlib import Path

import click

from cli_anything.arena.core import data as data_mod
from cli_anything.arena.core import tuning as tuning_mod
from cli_anything.arena.utils import godot_backend
from cli_anything.arena.utils.repl_skin import ReplSkin

VERSION = "1.0.0"


def find_game_dir(start=None):
    """The game folder (the one with project.godot), searched upward from the current folder."""
    here = Path(start or Path.cwd()).resolve()
    for folder in [here, *here.parents]:
        if (folder / "game" / "project.godot").is_file():
            return folder / "game"
        if (folder / "project.godot").is_file() and folder.name == "game":
            return folder
    raise click.ClickException(
        "No Arena Game found from this folder. Run from the repo, or pass --game <path to the game folder>.")


def _game(ctx):
    obj = ctx.find_root().obj
    if obj.get("game"):
        path = Path(obj["game"])
        if not (path / "project.godot").is_file():
            raise click.ClickException(f"{path} has no project.godot")
        return path
    return find_game_dir()


def _emit(ctx, payload, lines):
    """JSON when --json is set, otherwise the readable lines."""
    if ctx.find_root().obj.get("json"):
        click.echo(json.dumps(payload, indent=2, ensure_ascii=False))
    else:
        for line in lines:
            click.echo(line)


def _fail(ctx, message):
    if ctx.find_root().obj.get("json"):
        click.echo(json.dumps({"error": message}, indent=2, ensure_ascii=False))
        ctx.exit(1)
    raise click.ClickException(message)


@click.group(invoke_without_command=True)
@click.option("--json", "use_json", is_flag=True, help="Output JSON for agents.")
@click.option("--game", default=None, help="Path to the game folder (the one with project.godot).")
@click.pass_context
def cli(ctx, use_json, game):
    ctx.ensure_object(dict)
    ctx.obj.update(json=use_json, game=game)
    if ctx.invoked_subcommand is None:
        ctx.invoke(repl)


# --- tuning -------------------------------------------------------------------

@cli.group()
def tuning():
    """Combat feel numbers: list, get, set, reset, check (Godot reads them back)."""


@tuning.command("list")
@click.option("--group", default=None, help="Only this @export_group, e.g. 'Knockback' (case-insensitive part match).")
@click.pass_context
def tuning_list(ctx, group):
    exports, overrides, _ = tuning_mod.load(_game(ctx))
    rows = []
    for info in exports.values():
        if group and group.lower() not in info["group"].lower():
            continue
        rows.append({"name": info["name"], "group": info["group"], "kind": info["kind"],
                     "default": info["default"], "override": overrides.get(info["name"]),
                     "min": info["min"], "max": info["max"]})
    lines = [f"{r['name']:<34} {r['default']:<22} {('override ' + r['override']) if r['override'] else ''}"
             f"  [{r['group']}]" for r in rows]
    _emit(ctx, {"count": len(rows), "values": rows}, lines or ["No values match."])


@tuning.command("get")
@click.argument("name")
@click.pass_context
def tuning_get(ctx, name):
    exports, overrides, _ = tuning_mod.load(_game(ctx))
    if name not in exports:
        _fail(ctx, f"No tuning value named {name!r}. Try: cli-anything-arena tuning list")
    info = exports[name]
    current = overrides.get(name, info["default"])
    payload = {"name": name, "group": info["group"], "kind": info["kind"], "default": info["default"],
               "override": overrides.get(name), "effective": current, "min": info["min"], "max": info["max"]}
    if info["min"] is None:
        span = "none"
    else:
        span = f"{info['min']:g}..{info['max']:g}"
    lines = [f"{name} = {current}" + (" (override)" if name in overrides else " (script default)"),
             f"  default {info['default']}, group {info['group']}, range {span}"]
    _emit(ctx, payload, lines)


@tuning.command("set")
@click.argument("name")
@click.argument("value")
@click.option("--dry-run", is_flag=True, help="Check the value and show the change, write nothing.")
@click.pass_context
def tuning_set(ctx, name, value, dry_run):
    game = _game(ctx)
    exports, _, tres_text = tuning_mod.load(game)
    if name not in exports:
        _fail(ctx, f"No tuning value named {name!r}. Try: cli-anything-arena tuning list")
    try:
        written = tuning_mod.check_value(exports[name], value)
    except ValueError as err:
        _fail(ctx, str(err))
    new_text = tuning_mod.set_override(tres_text, name, written)
    path = game / tuning_mod.TRES_REL
    if not dry_run:
        path.write_bytes(new_text.encode("utf-8"))
    payload = {"name": name, "value": written, "file": str(path), "written": not dry_run}
    verb = "Would set" if dry_run else "Set"
    _emit(ctx, payload, [f"{verb} {name} = {written} in {path.name}"])


@tuning.command("reset")
@click.argument("name")
@click.option("--dry-run", is_flag=True, help="Show the change, write nothing.")
@click.pass_context
def tuning_reset(ctx, name, dry_run):
    game = _game(ctx)
    exports, overrides, tres_text = tuning_mod.load(game)
    if name not in exports:
        _fail(ctx, f"No tuning value named {name!r}.")
    if name not in overrides:
        _emit(ctx, {"name": name, "changed": False}, [f"{name} has no override; nothing to reset."])
        return
    path = game / tuning_mod.TRES_REL
    if not dry_run:
        path.write_bytes(tuning_mod.remove_override(tres_text, name).encode("utf-8"))
    verb = "Would reset" if dry_run else "Reset"
    _emit(ctx, {"name": name, "changed": not dry_run, "default": exports[name]["default"]},
          [f"{verb} {name} to its script default {exports[name]['default']}"])


@tuning.command("check")
@click.argument("name")
@click.pass_context
def tuning_check(ctx, name):
    """Ask the real Godot engine what value it loads for NAME (proves the .tres reads back)."""
    game = _game(ctx)
    exports, overrides, tres_text = tuning_mod.load(game)
    if name not in exports:
        _fail(ctx, f"No tuning value named {name!r}.")
    gd_text = (game / tuning_mod.GD_REL).read_text(encoding="utf-8")
    try:
        loaded = godot_backend.probe_tuning(game, name, gd_text, tres_text)
    except RuntimeError as err:
        _fail(ctx, str(err))
    expected = overrides.get(name, exports[name]["default"])
    ok = loaded == expected or _same_number(loaded, expected)
    payload = {"name": name, "godot_value": loaded, "expected": expected, "match": ok}
    _emit(ctx, payload, [f"Godot loads {name} = {loaded} (expected {expected}): {'OK' if ok else 'MISMATCH'}"])
    if not ok:
        ctx.exit(1)


def _same_number(a, b):
    try:
        return float(a) == float(b)
    except ValueError:
        return False


# --- data ---------------------------------------------------------------------

@cli.group()
def data():
    """Game data in game/data/*.json: list, get, validate (read-only)."""


@data.command("list")
@click.pass_context
def data_list(ctx):
    rows = data_mod.list_files(_game(ctx))
    lines = [f"{r['file']:<26} {r['type']:<8} {'' if r['count'] is None else r['count']}" for r in rows]
    _emit(ctx, {"files": rows}, lines)


@data.command("get")
@click.argument("file_name")
@click.argument("path", required=False, default="")
@click.pass_context
def data_get(ctx, file_name, path):
    """Show a value: data get gods.json gods.0.display_name (no PATH shows the whole file)."""
    game = _game(ctx)
    try:
        value = data_mod.get_path(data_mod.load(game, file_name), path)
    except (ValueError, FileNotFoundError, KeyError) as err:
        _fail(ctx, str(err.args[0]) if isinstance(err, KeyError) else str(err))
    if ctx.find_root().obj.get("json"):
        click.echo(json.dumps({"file": file_name, "path": path, "value": value}, indent=2, ensure_ascii=False))
    else:
        click.echo(json.dumps(value, indent=2, ensure_ascii=False))


@data.command("validate")
@click.pass_context
def data_validate(ctx):
    problems = data_mod.validate(_game(ctx))
    if problems:
        lines = [f"✗ {p['file']}: {p['error']}" for p in problems]
        _emit(ctx, {"ok": False, "problems": problems}, lines)
        ctx.exit(1)
    count = len(data_mod.data_files(_game(ctx)))
    _emit(ctx, {"ok": True, "files": count}, [f"All {count} data files parse as JSON."])


# --- test and engine ----------------------------------------------------------

@cli.command("test")
@click.pass_context
def test_run(ctx):
    """Run the game's own test suite (tools/run_tests.py) on the real Godot engine."""
    try:
        code, output = godot_backend.run_tests(_game(ctx))
    except RuntimeError as err:
        _fail(ctx, str(err))
    if ctx.find_root().obj.get("json"):
        click.echo(json.dumps({"exit_code": code, "passed": code == 0, "output": output}, indent=2,
                              ensure_ascii=False))
    else:
        click.echo(output)
    if code != 0:
        ctx.exit(code)


@cli.command("engine")
@click.pass_context
def engine(ctx):
    """Which Godot is used, and its version."""
    try:
        godot = godot_backend.find_godot()
        ver = godot_backend.version(godot)
    except RuntimeError as err:
        _fail(ctx, str(err))
    _emit(ctx, {"godot": godot, "version": ver}, [f"Godot: {godot}", f"Version: {ver}"])


# --- REPL ---------------------------------------------------------------------

@cli.command()
@click.pass_context
def repl(ctx):
    """Interactive mode: type commands without the cli-anything-arena prefix."""
    skin = ReplSkin("arena", version=VERSION)
    skin.print_banner()
    pt_session = skin.create_prompt_session()
    root = ctx.find_root()
    commands = {name: cmd.get_short_help_str() for name, cmd in root.command.commands.items()}
    skin.help(commands)
    while True:
        try:
            line = skin.get_input(pt_session, project_name="Arena Game")
        except (EOFError, KeyboardInterrupt):
            break
        line = line.strip()
        if not line:
            continue
        if line in ("exit", "quit", "q"):
            break
        if line == "help":
            skin.help(commands)
            continue
        try:
            args = shlex.split(line)
            root.command.main(args=args, prog_name="cli-anything-arena", standalone_mode=False,
                              **{"obj": root.obj})
        except click.ClickException as err:
            skin.error(err.format_message())
        except SystemExit:
            pass
        except Exception as err:  # keep the REPL alive on a bad command
            skin.error(str(err))
    skin.print_goodbye()


def main():
    cli(obj={})


if __name__ == "__main__":
    sys.exit(main())
