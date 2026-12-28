param(
    [Parameter(Mandatory=$true)][string]$Binary,
    [ValidateRange(1,10)][int]$Minutes=1,
    [string]$Output=(Join-Path ([IO.Path]::GetTempPath()) ('leaf-soak-'+[guid]::NewGuid().ToString('N')))
)
$ErrorActionPreference='Stop'
$Binary=(Resolve-Path -LiteralPath $Binary).Path
if(Test-Path -LiteralPath $Output){throw 'Use a new empty directory for the profile.'}
New-Item -ItemType Directory -Path "$Output/LeafBlood" -Force | Out-Null
$Output=(Resolve-Path -LiteralPath $Output).Path
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class LeafProbe {
    public delegate bool Visit(IntPtr hwnd,IntPtr ctx);
    [DllImport("user32.dll")] public static extern int GetGuiResources(IntPtr h,int code);
    [DllImport("user32.dll")] public static extern bool EnumWindows(Visit cb,IntPtr ctx);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out int pid);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr hwnd,System.Text.StringBuilder buf,int max);
    [DllImport("user32.dll",EntryPoint="PostMessageW",SetLastError=true)] public static extern bool PostMessage(IntPtr hwnd,int message,IntPtr wp,IntPtr lp);
    public static IntPtr Find(int pid) {
        IntPtr found=IntPtr.Zero;
        EnumWindows((h,c)=>{
            int p;GetWindowThreadProcessId(h,out p);
            if(p==pid){
                var title=new System.Text.StringBuilder(100);
                GetWindowText(h,title,100);
                if(title.ToString()=="Leaf Bar endurance probe")found=h;
            }
            return true;
        },IntPtr.Zero);
        return found;
    }
}
'@
$links=1..12|ForEach-Object {@{title="Test $_";url="https://example.net/$_";pinned=$true}}
@{links=$links;revision=1}|ConvertTo-Json -Depth 6 | Set-Content -LiteralPath "$Output/LeafBlood/library.json" -Encoding utf8
$before=$env:LOCALAPPDATA
$env:LOCALAPPDATA=$Output
try{
    $p=Start-Process -FilePath $Binary -WindowStyle Hidden -ArgumentList '--soak-panel' -PassThru -RedirectStandardError "$Output/error.txt"
}finally{ $env:LOCALAPPDATA=$before }
$w=[IntPtr]::Zero
try{
    $watch=[Diagnostics.Stopwatch]::StartNew()
    while($watch.Elapsed.TotalSeconds -lt 12 -and $w -eq [IntPtr]::Zero -and !$p.HasExited){
        $w=[LeafProbe]::Find($p.Id)
        if(!$w.ToInt64()){[void]$p.WaitForExit(100)}
    }
    if(!$w.ToInt64() -or [LeafProbe]::IsWindowVisible($w)){throw 'Hidden panel did not start'}
    [pscustomobject]@{
        pid=$p.Id;start=(Get-Date).ToUniversalTime().ToString('o')
        sha256=(Get-FileHash -LiteralPath $Binary).Hash
        durationMin=$Minutes;windows=[Environment]::OSVersion.Version.ToString()
        cores=[Environment]::ProcessorCount
    }|ConvertTo-Json|Set-Content "$Output/run.json" -Encoding utf8
    for($i=0;$i -le $Minutes;$i++){
        $ms=[int][Math]::Max(0,2000+60000*$i-$watch.ElapsedMilliseconds)
        if($p.WaitForExit($ms)){throw "Panel exited early, code $($p.ExitCode)"}
        $p.Refresh()
        if([LeafProbe]::Find($p.Id) -ne $w -or [LeafProbe]::IsWindowVisible($w)){throw 'Unexpected window state'}
        $mem=Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess = $($p.Id)"
        if(!$mem){throw 'No private working set counter'}
        [pscustomobject]@{
            elapsedMs=$watch.ElapsedMilliseconds;privateBytes=$mem.WorkingSetPrivate;residentBytes=$p.WorkingSet64
            committedBytes=$p.PrivateMemorySize64;cpuMs=[int64]$p.TotalProcessorTime.TotalMilliseconds
            handles=$p.HandleCount;gdi=[LeafProbe]::GetGuiResources($p.Handle,0);user=[LeafProbe]::GetGuiResources($p.Handle,1)
        }|Export-Csv "$Output/samples.csv" -NoTypeInformation -Encoding utf8 -Append
    }
}finally{
    $shutdown=[Diagnostics.Stopwatch]::StartNew()
    $posted=$false
    $postError=0
    if(!$p.HasExited -and $w.ToInt64() -and [LeafProbe]::Find($p.Id) -eq $w){
        $posted=[LeafProbe]::PostMessage($w,16,0,0)
        if(!$posted){ $postError=[Runtime.InteropServices.Marshal]::GetLastWin32Error() }
    }
    $slow=!$p.WaitForExit(2000)
    if($slow){
        $p.Refresh()
        [pscustomobject]@{
            posted=$posted;postError=$postError;panelStillPresent=([LeafProbe]::Find($p.Id) -eq $w)
            threads=@($p.Threads|ForEach-Object{[pscustomobject]@{state=[string]$_.ThreadState;cpuMs=$_.TotalProcessorTime.TotalMilliseconds}})
        } | ConvertTo-Json -Depth 4 | Set-Content "$Output/shutdown.json" -Encoding utf8
    }
    if(!$p.WaitForExit(13000)){$p.Kill();throw 'Timed out during probe shutdown'}
    $shutdown.Stop()
}
if($p.ExitCode){throw "Unexpected exit $($p.ExitCode)"}
$samples=Import-Csv "$Output/samples.csv"
$secs=([double]$samples[-1].elapsedMs-[double]$samples[0].elapsedMs)/1000
$stats=[pscustomobject]@{
    shutdownMs=$shutdown.ElapsedMilliseconds;posted=$posted;slowExit=$slow
    finished=(Get-Date).ToUniversalTime().ToString('o');seconds=$secs;count=$samples.Count
    minPrivateMiB=[Math]::Round(($samples|Measure-Object -Property privateBytes -Minimum).Minimum/1MB,3)
    maxPrivateMiB=[Math]::Round(($samples|Measure-Object -Property privateBytes -Maximum).Maximum/1MB,3)
    oneCorePercent=[Math]::Round(([double]$samples[-1].cpuMs-[double]$samples[0].cpuMs)/(10*$secs),4)
    gdiDelta=[int]$samples[-1].gdi-[int]$samples[0].gdi
    userDelta=[int]$samples[-1].user-[int]$samples[0].user
    handleDelta=[int]$samples[-1].handles-[int]$samples[0].handles
}
$stats|ConvertTo-Json|Set-Content "$Output/summary.json" -Encoding utf8
$stats
