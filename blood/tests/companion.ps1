#Requires -Version 7.2
param(
    [Parameter(Mandatory)][string]$Binary,
    [Parameter(Mandatory)][string]$Output
)
# Isolated process and fresh fixture. Only the ephemeral loopback listener is used.
$ErrorActionPreference='Stop'
$exe=(Resolve-Path -LiteralPath $Binary).Path
if(Test-Path -LiteralPath $Output){throw 'Use an empty, new test directory'}
$root=(New-Item $Output -ItemType Directory).FullName
$base=(New-Item "$root/LeafBlood" -ItemType Directory).FullName
$previous=$env:LOCALAPPDATA
$env:LOCALAPPDATA=$root
$server=$null
$day='2026-02-13'
$long='Запись Привет 🌿 ' * 1450
@{notes=@(@{date=$day;body='Оригинал'});revision=1;links=@(@{url='https://example.org/one';title='Проверка';pinned=$true})} |ConvertTo-Json -Depth 6 |Set-Content "$base/library.json" -Encoding utf8

function Invoke-LeafRequest([string]$Route,[string]$Method='GET',[string]$Body='',[string]$Cookie='',[hashtable]$Extra=@{}){
    if(!$Route.StartsWith('/') -or $server.HasExited){throw 'Listener unavailable'}
    $headers=@{Authorization="Bearer $key"}
    if($Cookie){$headers.Cookie=$Cookie}
    foreach($name in $Extra.Keys){$headers[$name]=$Extra[$name]}
    $argsHttp=@{
        Uri=($origin+$Route)
        Method=$Method
        Headers=$headers
        NoProxy=$true
        MaximumRedirection=0
        SkipHttpErrorCheck=$true
        TimeoutSec=7
    }
    if($Body){$argsHttp.Body=[Text.Encoding]::UTF8.GetBytes($Body);$argsHttp.ContentType='application/json'}
    Invoke-WebRequest @argsHttp
}
function Assert-LeafHttp($Response,$Status){
    if($Response.StatusCode -ne $Status){throw "Unexpected HTTP response $($Response.StatusCode), expected $Status"}
}
try{
    $probe=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
    $probe.Start()
    $port=$probe.LocalEndpoint.Port
    $probe.Stop()
    $origin="http://127.0.0.1:$port"
    $server=Start-Process $exe -ArgumentList "--serve=$port" -PassThru -WindowStyle Hidden -RedirectStandardError "$root/stderr.txt"
    for($i=0;$i -lt 100 -and !$server.HasExited -and !(Test-Path "$base/mobile.key");$i++){Start-Sleep -Milliseconds 60}
    if($server.HasExited -or !(Test-Path "$base/mobile.key")) {throw 'No test service'}
    $key=[IO.File]::ReadAllText("$base/mobile.key")
    if($key.Length -ne 40){throw 'Wrong test key length'}
    $resource="/api/notes/$day"
    Assert-LeafHttp (Invoke-LeafRequest /api/ping -Extra @{Authorization='Bearer invalid'}) 401
    Assert-LeafHttp (Invoke-LeafRequest /api/ping -Extra @{Origin='https://example.org'}) 403
    Assert-LeafHttp (Invoke-LeafRequest /api/ping) 200
    Assert-LeafHttp (Invoke-LeafRequest '/api/vault/doc?path=missing') 404
    $a=Invoke-LeafRequest $resource
    $b=Invoke-LeafRequest $resource
    $cookies=@([string]$a.Headers['Set-Cookie'][0],[string]$b.Headers['Set-Cookie'][0])
    if(!$cookies[0] -or $cookies[0] -eq $cookies[1]){throw 'No session separation'}
    $body=@{raw_content=$long}|ConvertTo-Json -Compress
    $put=Invoke-LeafRequest $resource PUT $body $cookies[0].Split(';')[0]
    Assert-LeafHttp $put 200
    $out=$put.Content |ConvertFrom-Json
    if($out.raw_content -cne $long -or $out.file_path -ne "notes/$day.md"){throw 'Roundtrip mismatch'}
    $stale=@{raw_content='Старая версия'}|ConvertTo-Json -Compress
    Assert-LeafHttp (Invoke-LeafRequest $resource PUT $stale $cookies[1].Split(';')[0]) 409
    Assert-LeafHttp (Invoke-LeafRequest $resource PUT $stale -Extra @{'If-Match'='"stale"'}) 409
    Assert-LeafHttp (Invoke-LeafRequest "$resource/format" POST '{}') 200
    $actual=(Invoke-LeafRequest $resource).Content|ConvertFrom-Json
    if(!$actual.formatted_content -or $actual.formatted_raw_hash -ne $actual.raw_hash){throw 'Format mismatch'}
    if([IO.File]::ReadAllText("$base/notes/$day.md") -cne $long){throw 'Markdown mismatch'}
    $results=(Invoke-LeafRequest '/api/search?q=%D0%9F%D1%80%D0%B8%D0%B2%D0%B5%D1%82').Content |ConvertFrom-Json
    if($results[0].date -ne $day){throw 'No search hit'}
    Assert-LeafHttp (Invoke-LeafRequest '/api/timeline?offset=0&limit=1') 200
    Assert-LeafHttp (Invoke-LeafRequest '/api/ai/ask' POST '{}') 404
    Remove-Item -LiteralPath "$base/mobile.key"
    if(!$server.WaitForExit(7000) -or $server.ExitCode -or (Test-Path "$base/mobile.json")){throw 'Listener shutdown mismatch'}
    'Companion API and two concurrent sessions OK'
}finally{
    if($server -and !$server.HasExited){$server.Kill($true);$server.WaitForExit()}
    if(Test-Path "$base/mobile.key"){Remove-Item -LiteralPath "$base/mobile.key"}
    $env:LOCALAPPDATA=$previous
}
