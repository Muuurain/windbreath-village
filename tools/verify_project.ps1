param(
    [switch]$ExportAndroid = $false,
    [switch]$ExportAndroidRelease = $false,
    [switch]$ExportWindows = $false
)

$ErrorActionPreference = "Stop"
$Godot = "D:\Godot\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe"
$Proj = "D:\Code\project\windbreath_village"

Write-Host "=== 1. Running Headless Test Suite ===" -ForegroundColor Cyan
& $Godot --headless --path $Proj "res://tests/test_runner.tscn"
if ($LASTEXITCODE -ne 0) {
    throw "TestSuite failed with exit code $LASTEXITCODE"
}

if ($ExportAndroid) {
    Write-Host "`n=== 2. Exporting Android Debug APK ===" -ForegroundColor Cyan
    & $Godot --headless --path $Proj --export-debug "Android" "$Proj\build\windbreath_village_debug.apk"
    if ($LASTEXITCODE -ne 0) {
        throw "Android export failed with exit code $LASTEXITCODE"
    }
}

if ($ExportAndroidRelease) {
    Write-Host "`n=== 2b. Exporting Signed Android Release APK ===" -ForegroundColor Cyan
    $ksPath = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH
    $ksUser = $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER
    $ksPass = $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
    if ([string]::IsNullOrWhiteSpace($ksPath) -or [string]::IsNullOrWhiteSpace($ksUser) -or [string]::IsNullOrWhiteSpace($ksPass)) {
        throw "Missing env vars: GODOT_ANDROID_KEYSTORE_RELEASE_PATH / USER / PASSWORD. Do NOT commit keystores or passwords to Git."
    }
    if (-not (Test-Path $ksPath)) {
        throw "Release keystore not found at: $ksPath"
    }
    & $Godot --headless --path $Proj --export-release "Android" "$Proj\build\windbreath_village_release.apk"
    if ($LASTEXITCODE -ne 0) {
        throw "Android release export failed with exit code $LASTEXITCODE"
    }
}

if ($ExportWindows) {
    Write-Host "`n=== 3. Exporting Windows Desktop Release ===" -ForegroundColor Cyan
    & $Godot --headless --path $Proj --export-release "WindowsDesktop" "$Proj\build\windbreath_village_win64.exe"
    if ($LASTEXITCODE -ne 0) {
        throw "Windows export failed with exit code $LASTEXITCODE"
    }
}

Write-Host "`n=== All Verification Steps Completed Cleanly ===" -ForegroundColor Green
