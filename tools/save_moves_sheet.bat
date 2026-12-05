@echo off
rem Copies your spreadsheet edits (game\data\god_abilities.xlsx) into the game data (god_abilities.json).
C:\ProgramData\anaconda3\python.exe "%~dp0moves_sheet.py" import
pause
