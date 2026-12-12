@echo off
cd /d "%~dp0"
if defined GODOT_EXE (
  "%GODOT_EXE%" --editor --path "%CD%"
  exit /b
)
where godot >nul 2>nul
if not errorlevel 1 (
  godot --editor --path "%CD%"
  exit /b
)
where godot4 >nul 2>nul
if not errorlevel 1 (
  godot4 --editor --path "%CD%"
  exit /b
)
echo Abra project.godot no Godot 4 ou configure GODOT_EXE com o caminho do executavel.
pause
