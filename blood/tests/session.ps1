param(
    [Parameter(Mandatory)][string]$Binary,
    [Parameter(Mandatory)][string]$Output
)
$ErrorActionPreference='Stop'
$Binary=(Resolve-Path -LiteralPath $Binary).Path
if((Split-Path -Leaf $Binary) -ne 'Test-Session.exe' -or (Test-Path -LiteralPath $Output)){throw 'Use the dedicated fixture and an empty profile.'}
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class LeafTestSession {
    [DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(IntPtr cls,string name);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr GetProp(IntPtr hwnd,string key);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool SetProp(IntPtr hwnd,string key,IntPtr data);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr hwnd,uint msg,IntPtr wp,IntPtr lp);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr CreateWindowEx(int ex,string cls,string name,uint style,int x,int y,int width,int height,IntPtr parent,IntPtr menu,IntPtr instance,IntPtr param);
    [DllImport("user32.dll")]public static extern bool DestroyWindow(IntPtr hwnd);
    [DllImport("user32.dll")]public static extern uint GetWindowThreadProcessId(IntPtr hwnd,out int pid);
    public static bool Owned(IntPtr hwnd,int pid){
        return GetWindowThreadProcessId(hwnd,out int id)!=0 && id==pid;
    }
}
'@
function Wait-LeafProperty($window,$key,$expected) {
    for($i=0;$i -lt 250;$i++){
        $value=[LeafTestSession]::GetProp($window,$key).ToInt64()
        if($value -eq $expected){return}
        Start-Sleep -Milliseconds 20
    }
    throw "Expected $key=$expected, observed $value"
}
function Send-LeafCommand($window,$code) {
    if(![LeafTestSession]::PostMessage($window,0x80e0,$code,0)){throw "Post failed $code"}
}
if([LeafTestSession]::FindWindow(0,'Leaf synthetic OS').ToInt64() -ne 0){throw 'Concurrent session fixture'}
$owner=[LeafTestSession]::CreateWindowEx(0x8000080,'STATIC','Leaf synthetic OS',2147483648,0,0,50,40,0,0,0,0)
if(!$owner.ToInt64()){throw 'No test frame'}
$local=$env:LOCALAPPDATA
try{
    $env:LOCALAPPDATA=(New-Item "$Output/Я #%" -ItemType Directory -Force).FullName
    foreach($test in 'normal','crash','external','already'){
        $start=if($test -eq 'already'){4}else{3}
        if(![LeafTestSession]::SetProp($owner,'Leaf.Mode',$start)){throw 'Mode setup failed'}
        $p=Start-Process -FilePath $Binary -WindowStyle Hidden -ArgumentList '--mock-session' -PassThru -RedirectStandardError "$Output/$test.err"
        try{
            for($i=0;$i -lt 250;$i++){
                $w=[LeafTestSession]::FindWindow(0,'Leaf test-only owner')
                if([LeafTestSession]::Owned($w,$p.Id)){break}
                if($p.WaitForExit(20)){throw "Fixture exited early $($p.ExitCode)"}
            }
            if(![LeafTestSession]::Owned($w,$p.Id)){throw 'Missing test window'}
            if($test -eq 'normal'){
                Send-LeafCommand $w 49
                Wait-LeafProperty $w 'Leaf.Result' 100
                Send-LeafCommand $w 47
                Wait-LeafProperty $w 'Leaf.Result' 47
                $dir="$env:LOCALAPPDATA/LeafBlood/screenshots"
                for($i=0;$i -lt 250 -and !(Test-Path -LiteralPath "$dir/latest");$i++){Start-Sleep -Milliseconds 20}
                $file=Get-Content -LiteralPath "$dir/latest" -Raw
                $png=[IO.File]::ReadAllBytes("$dir/$file")
                if($png[19] -ne 204 -or $png[23] -ne 112){throw 'Unexpected dimensions'}
                foreach($cmd in 49,50,51){
                    Send-LeafCommand $w $cmd
                    Wait-LeafProperty $w 'Leaf.Result' $cmd
                    Wait-LeafProperty $w 'Leaf.Format' $cmd
                }
                'Synthetic PNG, encoded file URI, bitmap and Unicode path received by test sink'
            }
            Send-LeafCommand $w 1
            Wait-LeafProperty $w 'Leaf.Changed' 1
            Wait-LeafProperty $owner 'Leaf.Mode' 4
            if($test -eq 'external'){[void][LeafTestSession]::SetProp($owner,'Leaf.Mode',1)}
            if($test -in 'crash','external'){$p.Kill()}
            else{[void][LeafTestSession]::PostMessage($w,16,0,0)}
            if(!$p.WaitForExit(3000)){throw 'Panel did not close'}
            if($test -in 'normal','already' -and $p.ExitCode){throw 'Exit failure'}
            $after=if($test -eq 'already'){4}elseif($test -eq 'external'){1}else{3}
            Wait-LeafProperty $owner 'Leaf.Mode' $after
            "Simulated taskbar $test OK"
        }finally{if(!$p.HasExited){$p.Kill();$p.WaitForExit()}}
    }
}finally{
    [void][LeafTestSession]::DestroyWindow($owner)
    $env:LOCALAPPDATA=$local
}
