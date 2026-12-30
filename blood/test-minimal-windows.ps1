# Test-only. With no switches, print a read-only inventory. Only the bounded
# guard runs elevated. Never change startup types or terminate a service host.
[CmdletBinding(DefaultParameterSetName='Preview')]
param(
    [Parameter(ParameterSetName='Live',Mandatory)][switch]$Live,
    [Parameter(ParameterSetName='Guard',Mandatory)][switch]$Guard,
    [Parameter(ParameterSetName='Guard',Mandatory)][int]$OwnerId,
    [Parameter(ParameterSetName='Guard',Mandatory)][int]$BarId,
    [ValidateRange(20,300)][int]$Seconds = 35,
    [ValidatePattern('^(InventorySvc|whesvc|DPS|StorSvc)(,(InventorySvc|whesvc|DPS|StorSvc))*\z')]
    [string]$Selection = 'InventorySvc,whesvc'
)
$ErrorActionPreference = 'Stop'
$names = @($Selection.Split(',') | Select-Object -Unique)
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)

function Test-LeafServiceCandidate($Service) {
    if (!$Service -or $Service.Status -ne 'Running' -or !$Service.CanStop) { return $false }
    foreach ($dependent in $Service.DependentServices) {
        if ($dependent.Status -ne 'Stopped') { return $false }
    }
    return $true
}

if ($Guard) {
    if (!$admin) { throw 'The timed service guard requires administrator rights.' }
    $owner = Get-Process -Id $OwnerId
    $bar = Get-Process -Id $BarId
    if ($bar.ProcessName -ne 'Leaf' -or $bar.SessionId -ne $owner.SessionId) { throw 'Invalid panel.' }
    # Keep process handles so a recycled PID cannot extend this session.
    $null = $owner.Handle
    $null = $bar.Handle
    $lock = [Threading.Mutex]::new($false,'Global\LeafBloodMinimalTrialV1')
    try { $acquired = $lock.WaitOne(0) } catch [Threading.AbandonedMutexException] { $acquired = $true }
    if (!$acquired) { throw 'Another service trial is running.' }
    $restore = [Collections.Generic.Stack[string]]::new()
    $failed = @()
    $sc = "$env:SystemRoot\System32\sc.exe"
    try {
        foreach ($name in $names) {
            if ($owner.HasExited -or $bar.HasExited) { break }
            $service = Get-Service -Name $name -ErrorAction SilentlyContinue
            if (!(Test-LeafServiceCandidate $service)) { continue }
            # The SCM rejects a stop with active dependents. Unlike a recursive
            # stop this cannot shut down a service outside the selection.
            & $sc stop $name | Out-Null
            if ($LASTEXITCODE -ne 0) { continue }
            $restore.Push($name)
            $service.WaitForStatus('Stopped',[TimeSpan]::FromSeconds(12))
        }
        if (!$restore.Count) { throw 'No stop accepted by the service manager.' }
        $clock = [Diagnostics.Stopwatch]::StartNew()
        while ($restore.Count -and $clock.Elapsed.TotalSeconds -lt $Seconds -and
               !$bar.HasExited -and !$owner.HasExited) { Start-Sleep -Milliseconds 250 }
    } finally {
        $starting = @()
        while ($restore.Count) {
            $name = $restore.Pop()
            try {
                $service = Get-Service -Name $name
                if ($service.Status -eq 'StopPending') {
                    $service.WaitForStatus('Stopped',[TimeSpan]::FromSeconds(25))
                }
                if ($service.Status -eq 'Stopped') { & $sc start $name | Out-Null }
                $starting += $service
            } catch { $failed += $name }
        }
        foreach ($service in $starting) {
            try { $service.WaitForStatus('Running',[TimeSpan]::FromSeconds(20)) }
            catch { $failed += $service.Name }
        }
        $lock.ReleaseMutex()
        $lock.Dispose()
        if ($failed.Count) { throw "Restore failed for $failed" }
    }
    exit 0
}

function Measure-LeafServices([string]$Phase, [int]$GuardId = 0) {
    $services = @(Get-CimInstance Win32_Service -Filter 'ProcessId <> 0')
    $processes = @(Get-CimInstance Win32_PerfFormattedData_PerfProc_Process)
    $memory = @{}
    foreach ($p in $processes) { $memory[[int]$p.IDProcess] = $p.WorkingSetPrivate }
    $row = [ordered]@{ Phase=$Phase; Time=(Get-Date -Format o); TotalMiB=0; GuardMiB=0 }
    $excluded = @()
    $running = @()
    foreach ($name in $names) {
        $svc = $services | Where-Object Name -eq $name
        $bytes = 0
        if ($svc) {
            $running += $name
            $key = [int]$svc.ProcessId
            if (@($services | Where-Object ProcessId -eq $key).Count -gt 1 -or !$memory.ContainsKey($key)) {
                $excluded += $name
            } else {
                $bytes = $memory[$key]
            }
        }
        $row[$name] = [math]::Round($bytes / 1MB,2)
        $row.TotalMiB += $row[$name]
    }
    if ($GuardId -and $memory.ContainsKey($GuardId)) { $row.GuardMiB = [math]::Round($memory[$GuardId]/1MB,2) }
    $row.Running = $running -join ','
    $row.TotalMiB = [math]::Round($row.TotalMiB,2)
    $row.Excluded = $excluded -join ','
    $row.AvailableMiB = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1024,2)
    [pscustomobject]$row
}

function Get-LeafMedian($Values) {
    $sorted = @($Values | Sort-Object)
    $mid = ($sorted.Count-1)/2
    [math]::Round(($sorted[[math]::Floor($mid)] + $sorted[[math]::Ceiling($mid)])/2,2)
}

if (!$Live) {
    Measure-LeafServices Preview
    return
}
if ($admin) { throw 'Launch the trial without elevation. Only the guard needs UAC.' }
$session = (Get-Process -Id $PID).SessionId
$bar = Get-Process -Name Leaf | Where-Object {
    $_.SessionId -eq $session -and $_.MainWindowTitle -eq 'Leaf Blood Bar'
} | Select-Object -First 1
if (!$bar) { throw 'No active Leaf panel.' }
$original = @(Get-Service -Name $names -ErrorAction SilentlyContinue | Where-Object { Test-LeafServiceCandidate $_ })
if (!$original.Count) { throw 'No eligible running services.' }
$selected = $original.Name -join ','
$samples = [Collections.Generic.List[object]]::new()
foreach ($i in 1..7) { $samples.Add((Measure-LeafServices Before)) }
if ($samples.Excluded | Where-Object { $_ }) { throw 'A process is shared or missing. Select independent services only.' }
if ($bar.HasExited) { throw 'Panel exited before the trial.' }
$argsLine = "-NoProfile -NonInteractive -File ""$PSCommandPath"" -Guard -OwnerId $PID -BarId $($bar.Id) -Seconds $Seconds -Selection $selected"
$worker = Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $argsLine -Verb RunAs -WindowStyle Hidden -PassThru
try {
    while (!$worker.HasExited) {
        $samples.Add((Measure-LeafServices During $worker.Id))
        Start-Sleep -Milliseconds 400
    }
} finally { $worker.WaitForExit() }
foreach ($i in 1..7) { $samples.Add((Measure-LeafServices After)) }
$missing = @($original | Where-Object { $_.Refresh(); $_.Status -ne 'Running' })
$dir = Join-Path $env:LOCALAPPDATA 'LeafBlood\shell-tests'
$null = New-Item -ItemType Directory -Force -Path $dir
$file = Join-Path $dir "services-$(Get-Date -Format yyyyMMdd-HHmmss)-$PID.csv"
$samples | Export-Csv -NoTypeInformation -LiteralPath $file -Encoding utf8
Write-Output "Samples: $file"
if ($missing.Count -or $worker.ExitCode -ne 0) { throw "Guard exit $($worker.ExitCode). Not restored: $($missing.Name -join ', ')" }
if ($bar.HasExited) { throw 'Panel exited. Service trial ended early.' }
$summary = foreach ($phase in 'Before','During','After') {
    $rows = @($samples | Where-Object { $_.Phase -eq $phase -and !$_.Excluded })
    # Discard both transitions, including the UAC helper startup and recovery.
    if ($phase -eq 'During' -and $rows.Count -gt 6) { $rows = $rows[3..($rows.Count-4)] }
    if ($rows.Count -lt 3) { throw "Insufficient independent samples for $phase." }
    $result = [ordered]@{ Phase=$phase; Samples=$rows.Count }
    foreach ($key in ($names + @('TotalMiB','GuardMiB','AvailableMiB'))) {
        $result[$key] = Get-LeafMedian $rows.$key
    }
    [pscustomobject]$result
}
$summary
$net = [math]::Round($summary[0].TotalMiB - $summary[1].TotalMiB - $summary[1].GuardMiB,2)
Write-Output "Service memory saved after guard cost (MiB): $net"
