#Requires -Version 7.2
param([Parameter(Mandatory)][string]$Fixture)
$ErrorActionPreference='Stop'
$originalLocal=$env:LOCALAPPDATA
$originalPeer=$env:LEAF_TEST_COMPANION
Push-Location -LiteralPath $Fixture
try {
$bin=Join-Path $PWD 'serve-ui/Test-Serve.exe'
if(!(Test-Path $bin) -or !(Get-Content 'serve-ui/privatehttps.blood' -Raw).Contains('LEAF_TEST_COMPANION')){throw 'no fixture'}
$env:LEAF_TEST_COMPANION=$bin
function Start-LeafFixtureServer([string]$path,[bool]$occupied){
    if(Test-Path $path){throw 'duplicate profile'}
    $local=Join-Path $path "LeafBlood"
    $null=New-Item $local -ItemType Directory
    $env:LOCALAPPDATA=$path
    $listener=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
    $listener.Start()
    $port=$listener.LocalEndpoint.Port
    $listener.Stop()
    $expected='http://127.0.0.1:3478'
    if($occupied){[IO.File]::WriteAllText("$local/test-lease.txt",$expected)}
    $p=Start-Process $bin -WindowStyle Hidden -ArgumentList "--private-books=$port" -RedirectStandardError "$path/err.txt" -PassThru
    try {
        for($i=0;$i -lt 100 -and !$p.HasExited -and !(Test-Path "$local/mobile.key");$i++){ Start-Sleep -Milliseconds 70 }
        if($occupied){
            if(!$p.HasExited -or $p.ExitCode -ne 38 -or (Test-Path "$local/mobile.key") -or $expected -ne [IO.File]::ReadAllText("$local/test-lease.txt")){throw "lease collision, $($p.ExitCode)"}
            'existing route untouched OK'
        }else{
            if($p.HasExited){Get-Content "$path/err.txt" -First 4;Get-Content "$local/mobile-error.txt" -First 3 -ErrorAction SilentlyContinue;throw "session failed, $($p.ExitCode)"}
            if(!(Test-Path "$local/mobile.key")){throw 'startup timeout'}
            $info=Get-Content "$local/mobile.json" -Raw|ConvertFrom-Json
            if($info.domain -ne 'example.home.ts.net:8443' -or $info.port -ne $port -or !$info.books){throw 'wrong lease status'}
            $localTarget='http://127.0.0.1:'+$port
            if($localTarget -ne [IO.File]::ReadAllText("$local/test-lease.txt")){throw 'invalid proxy target'}
            $key=[IO.File]::ReadAllText("$local/mobile.key")
            $result=Invoke-RestMethod -Uri "$localTarget/api/ping" -Headers @{Authorization="Bearer $key"} -NoProxy -TimeoutSec 5
            if(!$result.ok){throw 'ping failed'}
            Remove-Item -LiteralPath "$local/mobile.key"
            if(!$p.WaitForExit(6000) -or $p.ExitCode){throw 'server did not stop'}
            $tick=(Get-Item "$local/test-alive.txt").LastWriteTimeUtc
            Start-Sleep -Milliseconds 420
            if($tick -ne (Get-Item "$local/test-alive.txt").LastWriteTimeUtc -or (Test-Path "$local/mobile.json")){throw 'child survived'}
            'foreground route · loopback ping · lease stopped OK'
        }
    }finally{if(!$p.HasExited){$p.Kill($true);$p.WaitForExit()}}
}
$run=Join-Path $PWD ('tls-test-'+[Guid]::NewGuid().ToString('N').Substring(0,8))
Start-LeafFixtureServer ($run+'-busy') $true
Start-LeafFixtureServer ($run+'-free') $false
}finally{
    Pop-Location
    $env:LOCALAPPDATA=$originalLocal
    $env:LEAF_TEST_COMPANION=$originalPeer
}
