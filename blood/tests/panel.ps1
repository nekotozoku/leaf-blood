param(
  [Parameter(Mandatory)][string]$Binary,
  [Parameter(Mandatory)][string]$Output
)
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class Probe {
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr GetProp(IntPtr h,string key);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out RECT r);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr w,System.Text.StringBuilder buf,int n);
 public static IntPtr At(IntPtr w,int x){RECT r;GetWindowRect(w,out r);long bits=(((long)r.top+28)<<32)|(uint)(r.left+x);return (IntPtr)bits;}
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int cmd);
 [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr dpi);
 [DllImport("user32.dll")] public static extern IntPtr FindWindow(string cls,string title);
 [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr w,int msg,IntPtr wp,IntPtr lp);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetMenuString(IntPtr menu,int item,System.Text.StringBuilder text,int n,int flags);
 public delegate bool EnumProc(IntPtr h, IntPtr param);
 [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc e, IntPtr p);
 [DllImport("user32.dll")] public static extern int GetWindowThreadProcessId(IntPtr h, out int pid);
 [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h,IntPtr dc,int f);
 [DllImport("user32.dll",EntryPoint="PostMessageW")] public static extern bool PostMessage(IntPtr h, int m,IntPtr w,IntPtr l);
 [StructLayout(LayoutKind.Sequential)] public struct RECT {public int left,top,right,bottom;}
 public static IntPtr Find(int id){IntPtr res=IntPtr.Zero;EnumWindows((h,p)=>{int pid=0;GetWindowThreadProcessId(h,out pid);if(pid==id){RECT r;GetClientRect(h,out r);if(r.right>300&&r.bottom>30)res=h;}return true;},IntPtr.Zero);return res;}
}
'@
[void][Probe]::SetThreadDpiAwarenessContext(-4)
function Save-LeafCapture($window,$name){
$r=[Probe+RECT]::new()
[void][Probe]::GetClientRect($window,[ref]$r)
"size $($r.right)x$($r.bottom)"
$b=[Drawing.Bitmap]::new($r.right,$r.bottom);$g=[Drawing.Graphics]::FromImage($b)
$d=$g.GetHdc();[void][Probe]::PrintWindow($window,$d,0);$g.ReleaseHdc($d);$g.Dispose();$b.Save((Join-Path $root "$name.png"));$b.Dispose()
}

$ErrorActionPreference='Stop'
if(Test-Path -LiteralPath $Output){throw 'Use a new empty run directory.'}
$root=(New-Item $Output -ItemType Directory).FullName
if(Test-Path "$root/LeafBlood/library.db"){throw 'test directory must be new'}
$null=New-Item "$root/LeafBlood" -ItemType Directory -Force
$env:LOCALAPPDATA=$root
$bin=(Resolve-Path -LiteralPath $Binary).Path
if([IO.Path]::GetFileName($bin) -ne 'Test-Panel.exe'){throw 'Compile the disposable panel fixture first.'}
@{revision=3;links=@(@{url='https://example.net/docs';title='Гид';pinned=$true},@{url='https://example.net/blog';title='Блог';pinned=$true},@{url='https://example.net/portal';title='Портал';pinned=$true})}|ConvertTo-Json -Depth 10 | Set-Content "$root/LeafBlood/library.json" -Encoding utf8
function Send-LeafTestEvent([int]$msg,[long]$wp,[long]$lp,[int]$pause=130){
 if(![Probe]::PostMessage($w,$msg,$wp,$lp)){throw 'test message failed'}
 if($p.WaitForExit($pause)){throw "unexpected exit $($p.ExitCode)"}
}
function Read-Panel {
 $snap=Get-Content "$root/LeafBlood/panel.json" -Raw |ConvertFrom-Json
 ($snap.pins.title -join ',')
}
function Start-LeafFixture{
 $script:p=Start-Process $bin -ArgumentList '--soak-panel' -WindowStyle Hidden -PassThru -RedirectStandardError "$root/error.txt"
 $script:w=[IntPtr]::Zero
 for($i=0;$i -lt 100 -and !$w.ToInt64();$i++){[void]$p.WaitForExit(20);$script:w=[Probe]::Find($p.Id)}
 if(!$w.ToInt64()){throw 'missing panel'}
 [void]$p.WaitForExit(360)
}
function Stop-LeafFixture {
 if(!$p.HasExited -and $w.ToInt64()){[void][Probe]::SendMessage($w,16,0,0)}
 if(!$p.WaitForExit(4500)){$p.Kill();throw 'fixture shutdown timed out'}
 if($p.ExitCode){throw "exit $($p.ExitCode)"}
 Get-Content "$root/error.txt" -First 2
}
Start-LeafFixture
try{
 Send-LeafTestEvent 0x80ee 2 0
 $title=[Text.StringBuilder]::new(200)
 [void][Probe]::GetWindowText($w,$title,200)
 "Reset event id $([Probe]::GetProp($w,'Leaf.ResetSent')), received $([Probe]::GetProp($w,'Leaf.ResetReceived'))"
 if([Probe]::GetProp($w,'Leaf.ResetReceived').ToInt64() -ne 1){throw "shell hook blocked $title"}
 Send-LeafTestEvent 0x312 2 0
 Save-LeafCapture $w focus
 Send-LeafTestEvent 0x100 39 9 400
 if((Read-Panel) -ne 'Блог,Гид,Портал'){throw "keyboard order $(Read-Panel)"}
 Save-LeafCapture $w moved
 Send-LeafTestEvent 0x100 27 0
 Send-LeafTestEvent 0x201 0 138
 Send-LeafTestEvent 0x202 0 184 360
 if((Read-Panel) -ne 'Гид,Блог,Портал'){throw "mouse order $(Read-Panel)"}
 Send-LeafTestEvent 0x80ee 1 ([Probe]::At($w,202).ToInt64()) 475
 Save-LeafCapture $w inserted
 if((Read-Panel) -ne 'Гид,Блог,Портал'){throw "drop changed pins $(Read-Panel)"}
 Send-LeafTestEvent 0x312 2 0
 Send-LeafTestEvent 0x100 90 9 450
 Save-LeafCapture $w canceled
 if((Read-Panel) -ne 'Гид,Блог,Портал'){throw "undo failed $(Read-Panel)"}
 Send-LeafTestEvent 0x80ee 1 ([Probe]::At($w,202).ToInt64()) 475
 if((Read-Panel) -ne 'Гид,Блог,Портал'){throw "second drop changed pins $(Read-Panel)"}
}finally{Stop-LeafFixture}
Start-LeafFixture
try{
 Save-LeafCapture $w restarted
 Send-LeafTestEvent 0x312 2 0
 Send-LeafTestEvent 0x100 39 9 430
 if((Read-Panel) -ne 'Блог,Гид,Портал'){throw "launch #2 failed $(Read-Panel)"}
 "taskbar event, keyboard, mouse, OLE, undo, restart, shutdown ok"
}finally{Stop-LeafFixture}
