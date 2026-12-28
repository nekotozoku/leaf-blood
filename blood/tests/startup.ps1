param(
    [Parameter(Mandatory=$true)][string]$Binary,
    [ValidateRange(1,500)][int]$LibraryCycles=100,
    [ValidateRange(1,500)][int]$QuickCycles=30,
    [string]$Output=(Join-Path ([IO.Path]::GetTempPath()) ('leaf-start-'+[guid]::NewGuid().ToString('N'))),
    [string]$Fixture=''
)
$ErrorActionPreference='Stop'
$Binary=(Resolve-Path -LiteralPath $Binary).Path
if(Test-Path -LiteralPath $Output){throw 'Use an empty test directory.'}
New-Item "$Output/LeafBlood" -ItemType Directory -Force | Out-Null
$Output=(Resolve-Path -LiteralPath $Output).Path
if($Fixture){
    Copy-Item -LiteralPath $Fixture -Destination "$Output/LeafBlood/library.db"
}else{
    $links=1..90 | ForEach-Object {@{title="Test $_";url="https://example.net/docs/$_";pinned=$_ -le 8}}
    @{links=$links;revision=1;notes=@(@{date=(Get-Date -Format yyyy-MM-dd);body='Ready 🌿'})} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath "$Output/LeafBlood/library.json" -Encoding utf8
}
Add-Type @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;
public class ReadyProbe {
    public delegate bool Visit(IntPtr hwnd,IntPtr ctx);
    [DllImport("user32.dll")] public static extern bool EnumWindows(Visit cb,IntPtr ctx);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out int pid);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string cls,string title);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr hwnd,System.Text.StringBuilder buf,int max);
    [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr hwnd,int id);
    [DllImport("user32.dll",EntryPoint="PostMessageW")] public static extern bool PostMessage(IntPtr hwnd,int message,IntPtr wp,IntPtr lp);
    [DllImport("user32.dll",EntryPoint="SendMessageTimeoutW")] public static extern IntPtr Ping(IntPtr hwnd,uint msg,IntPtr wp,IntPtr lp,uint flags,uint ms,out IntPtr reply);
    [DllImport("user32.dll")] public static extern int GetGuiResources(IntPtr h,int code);
    public static IntPtr Wait(Process p,string title,bool edit) {
        var t=Stopwatch.StartNew();
        var pid=p.Id;
        while(t.ElapsedMilliseconds<12000&&!p.HasExited) {
            var w=FindWindow(null,title);
            int found=0;
            if(w!=IntPtr.Zero&&GetWindowThreadProcessId(w,out found)!=0&&found==pid) {
                var control=edit?GetDlgItem(w,1):w;
                IntPtr result;
                if(control!=IntPtr.Zero&&Ping(control,edit?14u:0u,IntPtr.Zero,IntPtr.Zero,3,2000,out result)!=IntPtr.Zero) {
                    if(!edit||GetDlgItem(GetDlgItem(w,2),114)!=IntPtr.Zero)return w;
                }
            }
            Thread.Sleep(1);
        }
        return IntPtr.Zero;
    }
}
'@
$items=@()
$prev=$env:LOCALAPPDATA
$env:LOCALAPPDATA=$Output
try{
    foreach($mode in @('--quick','--library')){
        $quick=$mode -eq '--quick'
        $count=if($quick){$QuickCycles}else{$LibraryCycles}
        $title=if($quick){(Get-Date -Format yyyy-MM-dd)}else{'Leaf Bar · Blood'}
        if([ReadyProbe]::FindWindow($null,$title).ToInt64()){ throw 'A Leaf window is already open. No user windows were closed.' }
        for($i=0;$i -lt $count;$i++){
            $started=[Diagnostics.Stopwatch]::StartNew()
            $child=Start-Process -FilePath $Binary -ArgumentList $mode -WindowStyle Hidden -PassThru
            $w=[IntPtr]::Zero
            try {
                $w=[ReadyProbe]::Wait($child,$title,$quick)
                $time=$started.Elapsed.TotalMilliseconds
                if (!$w.ToInt64()){throw "Test window failed on $mode #$i"}
                if(!$child.WaitForInputIdle(6000)){throw "No input idle $mode #$i"}
                $idle=$started.Elapsed.TotalMilliseconds
                if($child.WaitForExit(95)){throw "Premature exit $mode #$i"}
                $child.Refresh()
                $private=$null
                if($i -in @(0,1,($count-1))){
                   $mem=Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "IDProcess = $($child.Id)"
                   if($mem){$private=[Math]::Round($mem.WorkingSetPrivate/1MB,2)}
                }
                $items+=[pscustomobject]@{
                    mode=$mode;cycle=$i+1;responseMs=[Math]::Round($time,2);idleMs=[Math]::Round($idle,2)
                    privateMiB=$private;wsMiB=[Math]::Round($child.WorkingSet64/1MB,2)
                    commitMiB=[Math]::Round($child.PrivateMemorySize64/1MB,2)
                    cpuMs=[Math]::Round($child.CPU*1000,1);handles=$child.HandleCount
                    gdi=[ReadyProbe]::GetGuiResources($child.Handle,0);user=[ReadyProbe]::GetGuiResources($child.Handle,1)
                }
            } finally {
                if(!$child.HasExited -and $w.ToInt64()){[void][ReadyProbe]::PostMessage($w,16,0,0)}
                if(!$child.WaitForExit(6000)){$child.Kill();throw "Test shutdown hung $mode #$i"}
                if($child.ExitCode){throw "Unexpected exit $mode #$i - $($child.ExitCode)"}
                $child.Dispose()
            }
        }
    }
}finally{
    $env:LOCALAPPDATA=$prev
    $items | Export-Csv "$Output/cycles.csv" -NoTypeInformation
}
$report=foreach($group in ($items|Group-Object mode)) {
    $rows=$group.Group
    $sorted=@($rows.responseMs|Sort-Object)
    $idles=@($rows.idleMs|Sort-Object)
    $p=[Math]::Ceiling($rows.Count*0.95)-1
    [pscustomobject]@{
        mode=$group.Name;cycles=$rows.Count;firstMs=$rows[0].responseMs;p95Ms=$sorted[$p]
        p95IdleMs=$idles[$p];privateMiB=$rows[-1].privateMiB
        maxHandles=($rows.handles|Measure-Object -Maximum).Maximum
        sha256=(Get-FileHash -LiteralPath $Binary).Hash
    }
}
$report|ConvertTo-Json -Depth 4 | Set-Content "$Output/summary.json" -Encoding utf8
$report|Format-Table -Property mode,cycles,firstMs,p95Ms,p95IdleMs,privateMiB,maxHandles
