# Without -Live only a non-input desktop is used. No changes to login,
# startup tasks or policies. Only -Minimal requests a timed service trial.
[CmdletBinding()]
param(
    [switch]$Live,
    [switch]$Isolated,
    [ValidateRange(15,1800)][int]$Seconds = 120,
    [switch]$Trim,
    [switch]$Minimal,
    [switch]$Build
)
$ErrorActionPreference = 'Stop'
$folder = Join-Path $PSScriptRoot 'dist\standalone'
$exe = Join-Path $folder 'Leaf.exe'
if ($Isolated -and $Live) { throw 'Choose either -Isolated or -Live.' }
if ($Trim -and !$Live) { throw '-Trim requires -Live.' }
if ($Minimal -and (!$Live -or $Seconds -lt 90)) { throw '-Minimal requires -Live and at least 90 seconds.' }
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
Write-Output 'PASS  Isolated desktop, wallpaper clicks and stacking, tray, legacy and v4 callbacks, panel shutdown.'
if (!$Live -and !$Isolated) { return }

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
if ([Security.Principal.WindowsPrincipal]::new($identity).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Use a normal non-administrator window for the trial.'
}
if (!(Test-Path -LiteralPath "$env:LOCALAPPDATA\rustyfiles\current\rustyfiles.exe" -PathType Leaf)) {
    throw 'RustyFiles is missing.'
}
if ($Isolated) {
    Write-Output "Running full Leaf on a separate, non-input desktop for $Seconds s."
    # PROCESS_MEMORY_COUNTERS_EX2 on Windows 11 x64.
    if (!('LeafTrialMemory' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LeafTrialMemory {
    [DllImport("psapi.dll")]
    static extern bool GetProcessMemoryInfo(IntPtr h, [Out] ulong[] data, uint size);
    public static ulong PrivateWorkingSet(IntPtr handle) {
        var data = new ulong[12];
        if (!GetProcessMemoryInfo(handle, data, 96)) throw new InvalidOperationException();
        return data[10];
    }
}
'@
    }
    $trial = Start-Process -FilePath $exe -ArgumentList '--test-shell-session',$Seconds -WindowStyle Hidden -PassThru
    $samples = @()
    $bar = $null
    while (!$trial.WaitForExit(1000)) {
        try {
            # Only the supervisor and its own bar, never the installed Leaf.
            if (!$bar) {
                $record = Get-CimInstance Win32_Process -Filter "ParentProcessId=$($trial.Id) AND Name='Leaf.exe'" |
                    Where-Object { $_.ExecutablePath -eq $exe -and $_.CommandLine -like '*--standalone-shell *--isolated' } |
                    Select-Object -First 1
                if (!$record) { continue }
                $bar = Get-Process -Id $record.ProcessId
            }
            $bar.Refresh()
            $trial.Refresh()
            if ($bar.HasExited -or $trial.HasExited) { continue }
            $samples += [pscustomobject]@{
                PrivateWS = [LeafTrialMemory]::PrivateWorkingSet($bar.Handle) + [LeafTrialMemory]::PrivateWorkingSet($trial.Handle)
                WS = $bar.WorkingSet64 + $trial.WorkingSet64
            }
        } catch {
            # Sampling problems must not abandon the trial.
            if (!$trial.HasExited -and (!$bar -or !$bar.HasExited)) {
                Write-Warning "Cannot sample memory. $_"
                $trial.WaitForExit()
            }
        }
    }
    if ($trial.ExitCode) { throw "Isolated session failed ($($trial.ExitCode))." }
    Write-Output 'PASS  Leaf owned the bar, wallpaper and tray. Trial closed on schedule.'
    if ($samples.Count) {
        $left = [int][math]::Floor(($samples.Count - 1) / 2)
        $right = [int][math]::Floor($samples.Count / 2)
        $metrics = [ordered]@{ Samples = $samples.Count }
        foreach ($key in 'PrivateWS','WS') {
            $values = @($samples | ForEach-Object { $_.$key } | Sort-Object)
            $metrics["Median${key}MiB"] = [math]::Round(($values[$left] + $values[$right]) / 2MB, 2)
        }
        [pscustomobject]$metrics
    } else { Write-Warning 'No memory samples were available.' }
    return
}
Write-Warning 'Explorer can take up to 150 s to exit. The panel may be unavailable. Use -Isolated for a non-disruptive test.'
Write-Output "Trial duration $Seconds s. Ctrl+Alt+F10 to exit. Recovery via Task Manager > Run new task > explorer.exe."
# The independent Blood parent owns restoration, even if this console closes.
$trial = Start-Process -FilePath $exe -ArgumentList '--try-standalone-shell',$Seconds -WindowStyle Hidden -PassThru
$session = $trial.SessionId
$bar = $null
for ($i = 0; $i -lt 850 -and !$trial.HasExited; $i++) {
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
    if ($Minimal -and !$bar.HasExited -and !$trial.HasExited) {
        try { & "$PSScriptRoot\test-minimal-windows.ps1" -Live | Format-List }
        catch { Write-Warning "Service trial failed. $_"; $trial.WaitForExit(); throw }
    }
}
$trial.WaitForExit()
if ($trial.ExitCode) {
    $reason = switch ($trial.ExitCode) {
        65 { 'Another trial is running.' }
        66 { 'Explorer is unavailable.' }
        67 { 'Close Leaf workspace windows and verify the running bar is the installed copy.' }
        68 { 'The installed bar could not close cleanly.' }
        69 { 'Explorer did not exit cleanly or restarted.' }
        70 { 'The trial process failed or exceeded its deadline.' }
        71 { 'Explorer recovery was not confirmed. Run explorer.exe via Task Manager.' }
        75 { 'The original Leaf bar could not restart.' }
        76 { 'Shell ownership changed. The trial ended early.' }
        77 { 'The test panel did not reach a responsive state.' }
        80 { 'Finish adding the bookmark in Leaf.' }
        81 { 'Close Explorer folder windows.' }
        82 { 'Close the Explorer dialog.' }
        83 { 'Wait for the Explorer file operation to finish.' }
        84 { 'Could not inspect Explorer windows. Try again.' }
        default { 'Trial failed.' }
    }
    throw "$reason ($($trial.ExitCode))"
}
Write-Output 'Trial finished. Windows taskbar and desktop are responding.'
