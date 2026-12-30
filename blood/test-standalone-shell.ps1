# Without -Live only a non-input desktop is used. No changes to login,
# startup tasks, services or policies. Run from a non-elevated session.
[CmdletBinding()]
param(
    [switch]$Live,
    [ValidateRange(15,1800)][int]$Seconds = 120,
    [switch]$Trim,
    [switch]$Build
)
$ErrorActionPreference = 'Stop'
$folder = Join-Path $PSScriptRoot 'dist\standalone'
$exe = Join-Path $folder 'Leaf.exe'
if ($Trim -and !$Live) { throw '-Trim requires -Live.' }
if ($Build) {
    Push-Location $PSScriptRoot
    try {
        New-Item -ItemType Directory -Path "$folder\assets" -Force | Out-Null
        lld-link /lib /def:system-ucrt.def /machine:x64 /out:leaf-ucrt.lib
        if ($LASTEXITCODE) { throw 'UCRT import build failed.' }
        blood pkg fetch
        if ($LASTEXITCODE) { throw 'Dependency fetch failed.' }
        & "$PSScriptRoot\engine\build-windows.ps1" -OutputPath $exe
        Copy-Item -LiteralPath fonts/LeafSans-Regular.ttf,fonts/LeafSans-SemiBold.ttf,THIRD-PARTY-Blood.txt,../docs/blood/assets/leaf.png,../docs/blood/assets/leaf-blood-5120x1440.png -Destination "$folder\assets"
    } finally { Pop-Location }
}
if (!(Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Build the experiment with -Build first.' }
$test = Start-Process -FilePath $exe -ArgumentList '--test-shell-watch' -WindowStyle Hidden -PassThru
if (!$test.WaitForExit(15000)) {
    $test.Kill()
    throw 'Isolated shell test timed out.'
}
if ($test.ExitCode) { throw "Isolated shell test failed ($($test.ExitCode))." }
Write-Output 'PASS  Isolated desktop, wallpaper, tray, legacy and v4 callbacks, panel shutdown.'
if (!$Live) { return }

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
if ([Security.Principal.WindowsPrincipal]::new($identity).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Use a normal non-administrator window for the live trial.'
}
if (!(Test-Path -LiteralPath "$env:LOCALAPPDATA\rustyfiles\current\rustyfiles.exe" -PathType Leaf)) {
    throw 'RustyFiles is missing.'
}
Write-Output "Trial duration $Seconds s. Ctrl+Alt+F10 to exit. Recovery via Task Manager > Run new task > explorer.exe."
# The independent Blood parent owns restoration, even if this console closes.
$trial = Start-Process -FilePath $exe -ArgumentList '--try-standalone-shell',$Seconds -WindowStyle Hidden -PassThru
$session = $trial.SessionId
$bar = $null
for ($i = 0; $i -lt 110 -and !$trial.HasExited; $i++) {
    $bar = Get-Process -Name Leaf -ErrorAction SilentlyContinue | Where-Object {
        $_.SessionId -eq $session -and $_.Id -ne $trial.Id -and $_.Path -eq $exe -and $_.MainWindowTitle -eq 'Leaf Blood Bar'
    } | Select-Object -First 1
    if ($bar) { break }
    Start-Sleep -Milliseconds 200
}
if ($bar) {
    if ($Trim -and !$bar.HasExited -and !$trial.HasExited) {
        # One pass only. Windows can relaunch these on demand.
        foreach ($file in @(
            'MicrosoftWindows.Client.CBS_cw5n1h2txyewy\SearchHost.exe',
            'Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy\StartMenuExperienceHost.exe'
        )) {
            $name = [IO.Path]::GetFileNameWithoutExtension($file)
            Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object {
                $_.SessionId -eq $session -and $_.Path -eq "$env:SystemRoot\SystemApps\$file"
            } | Stop-Process -ErrorAction Continue
        }
    }
    Write-Output "Leaf PID $($bar.Id). Win opens the launcher. Win+E opens RustyFiles."
}
$trial.WaitForExit()
if ($trial.ExitCode) {
    $reason = switch ($trial.ExitCode) {
        65 { 'Another trial is running.' }
        66 { 'Explorer is unavailable.' }
        67 { 'Close Leaf workspace windows and Explorer folders first.' }
        68 { 'The installed bar could not close cleanly.' }
        69 { 'Explorer did not exit cleanly or restarted.' }
        70 { 'The trial process failed or exceeded its deadline.' }
        71 { 'Explorer recovery was not confirmed. Run explorer.exe via Task Manager.' }
        75 { 'The original Leaf bar could not restart.' }
        default { 'Trial failed.' }
    }
    throw "$reason ($($trial.ExitCode))"
}
Write-Output 'Trial finished. Windows taskbar host detected.'
