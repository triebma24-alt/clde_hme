# Exportiert Web, Windows, Linux und Android (APK) nach build/ (Presets aus export_presets.cfg).
# Nur bei GESCHLOSSENEM Godot-Editor ausführen (sonst geht dessen MCP-Registry-Eintrag verloren).
# Im Terminal-Panel bzw. einer normalen PowerShell starten (nicht aus der Claude-App heraus): Android braucht die
# echten Editoreinstellungen unter %APPDATA% (SDK-Pfade, Debug-Keystore).
# Aufruf aus dem Projektordner:  & .\tools\build\export_all.ps1  [-Debug]
param(
    [switch]$Debug,
    [string]$Godot = "D:\Claude\THG\claude-projekt\godot\Godot_v4.8-stable_win64_console.exe"
)
$ErrorActionPreference = "Stop"
$project = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $project

$mode = if ($Debug) { "--export-debug" } else { "--export-release" }
$targets = @(
    @{ Preset = "Web";     Path = "build/web/index.html" },
    @{ Preset = "Windows"; Path = "build/windows/SnakeGarden.exe" },
    @{ Preset = "Linux";   Path = "build/linux/SnakeGarden.x86_64" },
    # Android immer als Debug-Build (Debug-Keystore des Editors), bis es einen Release-Keystore gibt
    @{ Preset = "Android"; Path = "build/android/SnakeGarden.apk"; Mode = "--export-debug" }
)

# Godot soll die Build-Ausgaben nicht als Projekt-Ressourcen importieren
New-Item -ItemType Directory -Force build | Out-Null
New-Item -ItemType File -Force build/.gdignore | Out-Null

$failed = @()
foreach ($t in $targets) {
    New-Item -ItemType Directory -Force (Split-Path $t.Path) | Out-Null
    $m = if ($t.Mode) { $t.Mode } else { $mode }
    Write-Host "=== Export $($t.Preset) ($m) -> $($t.Path)" -ForegroundColor Cyan
    # Alte Ausgabe entfernen, damit ein fehlgeschlagener Export nicht als Erfolg zählt
    if (Test-Path $t.Path) { Remove-Item $t.Path -Confirm:$false }
    & $Godot --headless --path $project $m $t.Preset $t.Path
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
