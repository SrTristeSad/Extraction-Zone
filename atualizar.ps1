$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('ExtractionZone-' + [guid]::NewGuid())
$backup = $null
$started = $false
function Assert-Assets([string]$directory) {
    $manifest = Get-Content -LiteralPath (Join-Path $directory 'assets\manifest.json') -Raw | ConvertFrom-Json
    if ($manifest.files.Count -lt 74) { throw 'Manifesto incompleto' }
    $sha = [System.Security.Cryptography.SHA1]::Create()
    try {
        foreach ($entry in $manifest.files) {
            $path = Join-Path $directory $entry.path
            if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Modelo ausente: $($entry.path)" }
            $bytes = [IO.File]::ReadAllBytes($path)
            if ($bytes.Length -ne $entry.size) { throw "Tamanho incorreto: $($entry.path)" }
            $head = [Text.Encoding]::ASCII.GetBytes("blob $($bytes.Length)" + [char]0)
            $hash = [BitConverter]::ToString($sha.ComputeHash([byte[]]($head + $bytes))).Replace('-','').ToLowerInvariant()
            if ($hash -ne $entry.sha) { throw "Hash incorreto: $($entry.path)" }
        }
    } finally { $sha.Dispose() }
}
try {
    New-Item -ItemType Directory -Path $tmp | Out-Null
    Invoke-WebRequest -UseBasicParsing 'https://github.com/SrTristeSad/Extraction-Zone/archive/refs/heads/main.zip' -OutFile (Join-Path $tmp 'source.zip')
    Expand-Archive -LiteralPath (Join-Path $tmp 'source.zip') -DestinationPath (Join-Path $tmp 'src')
    $src = Join-Path $tmp 'src\Extraction-Zone-main'
    $files = @('project.godot','main.tscn','README.md','abrir.bat','.gitignore','atualizar.ps1')
    $dirs = @('scripts','assets')
    foreach ($name in $files + $dirs) {
        if (!(Test-Path -LiteralPath (Join-Path $src $name))) { throw "Arquivo ausente na atualizacao: $name" }
    }
    Assert-Assets $src
    $backup = Join-Path $root ('backup_codigo_' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff'))
    New-Item -ItemType Directory -Path $backup | Out-Null
    foreach ($name in $files + $dirs) {
        $old = Join-Path $root $name
        if (Test-Path -LiteralPath $old) { Copy-Item -LiteralPath $old -Destination $backup -Recurse -Force }
    }
    $started = $true
    foreach ($name in $files) {
        Copy-Item -LiteralPath (Join-Path $src $name) -Destination (Join-Path $root $name) -Force
    }
    foreach ($name in $dirs) {
        $dest = Join-Path $root $name
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        Copy-Item -Path (Join-Path (Join-Path $src $name) '*') -Destination $dest -Recurse -Force
    }
    Assert-Assets $root
    Write-Host "Codigo e modelos verificados. Backup: $backup"
} catch {
    if ($started -and $backup) {
        foreach ($name in $files + $dirs) {
            $old = Join-Path $backup $name
            $dest = Join-Path $root $name
            if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
            if (Test-Path -LiteralPath $old) { Copy-Item -LiteralPath $old -Destination $root -Recurse -Force }
        }
    }
    Write-Error $_ -ErrorAction Continue
    exit 1
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
}
