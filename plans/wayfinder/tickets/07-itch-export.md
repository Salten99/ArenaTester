# How to ship to itch.io
Type: wayfinder:research (AFK) · Status: closed · Assignee: — · Blocked by: —

## Question

What does publishing a Godot 4.7 game on itch.io take? Find out:
- Whether to release a Windows download, a web build, or both. Consider web limits with Forward+ or Mobile rendering, and file size.
- What export templates are needed.
- Page requirements and how uploads work (butler).
- What's needed to keep the dev-only Test arena out of the export.

## Resolution

**Ship a Windows download first.** A web build is optional and costs a lot.

**Web limits.** A Godot 4 web build can only use the **Compatibility** renderer (WebGL 2). Forward+ and Mobile don't run in a browser. Switching to it means lights, shadows and effects look different and the game runs slower, and WebAssembly is tight on CPU too. That's a poor fit for many enemies and heavy effects. Since Godot 4.3, web exports default to single-threaded, which runs on itch.io as-is. If you turn on Thread Support, it needs SharedArrayBuffer. itch.io then needs the "SharedArrayBuffer support" embed checkbox ticked on the game's edit page. itch HTML5 zips: at most 1,000 files, 500 MB unpacked, 200 MB per file, 240-character paths. itch doesn't compress files on the fly, so web downloads are larger.

**Export templates.** These are the prebuilt game players Godot packs your game into. They must match your exact editor version (4.7.2). In the editor: Editor > Manage Export Templates > Download and Install. You can also download the `.tpz` file from godotengine.org and use "Install from File". Then Project > Export > Add... > Windows Desktop > Export Project. That gives you an `.exe` and a `.pck`, or one file if you tick "Embed PCK".

**Uploading.**
- Make a free itch.io account, then Dashboard > Create new project.
- Fill in the title, a short description, a cover image (630x500 recommended), screenshots, "Kind of project: Downloadable" and pricing "No payments" (or donations), then set Visibility to Public.
- Simple way: zip the export folder and upload it, then tick the "Windows" platform box.
- butler is itch's command-line tool (`butler push folder user/game:windows`). It uploads only what changed and keeps version history. It's handy once you update often, but not needed for the first demo.

**Keeping the Test arena out.** Open Project > Export > (preset) > Resources:
- Set "Export Mode" to "Export all resources, except selected", then untick `test_arena.tscn`, its script and the `tests/` folder. Or use "Filters to exclude files", for example `tests/*, scenes/test_arena.tscn`.
- In the same preset's Features tab, add a custom feature such as `demo`. Then in code, hide the menu's Test button with `if OS.has_feature("demo"): test_button.hide()`.
- Godot doesn't check whether removed files are still referenced, so run the exported `.exe` once and click through every menu.

Unverified (from memory, not read): butler, feature-tag and export-template details; the itch SharedArrayBuffer checkbox; the 630x500 cover size.

Sources: docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html, .../export/exporting_projects.html, .../export/feature_tags.html, itch.io/docs/creators/html5, itch.io/docs/butler/
