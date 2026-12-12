# Exportiert Web, Windows und Linux nach build/ (Presets aus export_presets.cfg).
# Nur bei GESCHLOSSENEM Godot-Editor ausführen (sonst geht dessen MCP-Registry-Eintrag verloren).
# Aufruf aus dem Projektordner:  & .\tools\export_all.ps1  [-Debug]
param(
    [switch]$Debug,
    [string]$Godot = "D:\Claude\THG\claude-projekt\godot\Godot_v4.8-stable_win64_console.exe"
)
$ErrorActionPreference = "Stop"
$project = Split-Path -Parent $PSScriptRoot
Set-Location $project

$mode = if ($Debug) { "--export-debug" } else { "--export-release" }
$targets = @(
    @{ Preset = "Web";     Path = "build/web/index.html" },
    @{ Preset = "Windows"; Path = "build/windows/SnakeGarden.exe" },
    @{ Preset = "Linux";   Path = "build/linux/SnakeGarden.x86_64" }
)

# Godot soll die Build-Ausgaben nicht als Projekt-Ressourcen importieren
New-Item -ItemType Directory -Force build | Out-Null
New-Item -ItemType File -Force build/.gdignore | Out-Null

$failed = @()
foreach ($t in $targets) {
    New-Item -ItemType Directory -Force (Split-Path $t.Path) | Out-Null
    Write-Host "=== Export $($t.Preset) -> $($t.Path)" -ForegroundColor Cyan
    & $Godot --headless --path $project $mode $t.Preset $t.Path
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $t.Path)) {
        Write-Host "FEHLER beim Export $($t.Preset) (Exit $LASTEXITCODE)" -ForegroundColor Red
        $failed += $t.Preset
    }
}

Write-Host ""
Get-ChildItem build -Recurse -File | Select-Object @{n="Datei";e={$_.FullName.Substring($project.Length + 1)}}, @{n="KB";e={[math]::Round($_.Length / 1KB)}} | Format-Table -AutoSize
if ($failed.Count -gt 0) {
    Write-Host "EXPORT FEHLGESCHLAGEN: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}
Write-Host "EXPORT OK" -ForegroundColor Green
