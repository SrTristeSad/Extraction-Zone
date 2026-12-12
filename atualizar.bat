@echo off
setlocal
cd /d "%~dp0"
if not exist project.godot (
  echo Coloque este arquivo na pasta do projeto Extraction Zone.
  pause
  exit /b 1
)
where powershell >nul 2>nul || (echo PowerShell nao encontrado. & pause & exit /b 1)
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $root=(Get-Location).Path; $tmp=Join-Path ([IO.Path]::GetTempPath()) ('ExtractionZone-'+[guid]::NewGuid()); try { New-Item -ItemType Directory -Path $tmp | Out-Null; Invoke-WebRequest -UseBasicParsing 'https://github.com/SrTristeSad/Extraction-Zone/archive/refs/heads/main.zip' -OutFile (Join-Path $tmp 'source.zip'); Expand-Archive (Join-Path $tmp 'source.zip') (Join-Path $tmp 'src'); $src=Join-Path $tmp 'src\Extraction-Zone-main'; $files=@('project.godot','main.tscn','README.md','abrir.bat','.gitignore'); foreach($f in $files){if(!(Test-Path (Join-Path $src $f))){throw ('Arquivo ausente: '+$f)}}; if(!(Test-Path (Join-Path $src 'scripts\main.gd'))){throw 'Codigo ausente no GitHub'}; $backup=Join-Path $root ('backup_codigo_'+(Get-Date -Format 'yyyyMMdd_HHmmss_fff')); New-Item -ItemType Directory -Path $backup | Out-Null; foreach($f in $files+@('scripts')){if(Test-Path (Join-Path $root $f)){Copy-Item -LiteralPath (Join-Path $root $f) -Destination $backup -Recurse -Force}}; foreach($f in $files){Copy-Item -LiteralPath (Join-Path $src $f) -Destination (Join-Path $root $f) -Force}; New-Item -ItemType Directory -Path (Join-Path $root 'scripts') -Force | Out-Null; Copy-Item (Join-Path $src 'scripts\*') (Join-Path $root 'scripts') -Recurse -Force; Write-Host ('Atualizado. Backup: '+$backup) } finally { if(Test-Path $tmp){Remove-Item $tmp -Recurse -Force} }"
if errorlevel 1 (
  echo Falha na atualizacao. Verifique a conexao e o backup de codigo, se criado.
  pause
  exit /b 1
)
echo Assets e save local preservados. Reabra o Godot.
pause
