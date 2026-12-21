# Production and workflow: Godot's import files in git
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/A-build-tests.md "Git churn from Godot runs" and "Questions for the user" item 4; 00-state/M-branches-tools.md section 3 (78 modified `.import` files in the main working tree)

## Question
Every Godot run that opens the project rewrites tracked `.import` files (about 76 to 78 files) and sometimes a `.gd` file's trailing blank lines. Choices: keep the `.import` files out of git, commit them as they are, or commit them only when the import changes on purpose. The user chooses; the git setting is a separate step.
Keep as built: the `.import` files stay tracked in git, as they are today.

## Facts it rests on
- About 76 `.import` files were rewritten after the screenshot runs, and `player.gd` lost trailing blank lines once (00-state/A-build-tests.md "Git churn from Godot runs").
- Git prints "LF will be replaced by CRLF" warnings for those files on every diff; the cause is unchecked (00-state/A-build-tests.md).

## Resolution
Closed 2026-12-21 (D247). "Commit only on purpose". Godot's .import files stay tracked; stray rewrites from opening Godot are reverted, and they are committed only when an import is changed on purpose.
