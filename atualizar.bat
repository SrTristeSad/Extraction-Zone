@echo off
setlocal
cd /d "%~dp0"
if not exist project.godot (
  echo Execute na pasta que contem project.godot.
  pause
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0atualizar.ps1"
if errorlevel 1 (
  echo Falha na atualizacao. Consulte a mensagem acima.
  pause
  exit /b 1
)
echo Atualizado. Abra o Godot e aguarde a importacao.
pause
