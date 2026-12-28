param(
  [Parameter(Mandatory)][string]$Binary,
  [Parameter(Mandatory)][string]$Output
)
$ErrorActionPreference='Stop'
$bin=(Resolve-Path -LiteralPath $Binary).Path
if([IO.Path]::GetFileName($bin) -ne 'Test-Recovery.exe'){throw 'Compile the disposable crash fixture first.'}
if(Test-Path -LiteralPath $Output){throw 'Use a new empty run directory.'}
$base=(New-Item $Output -ItemType Directory).FullName
function Start-LeafRecoveryTest([string]$folder,[string]$action){
    $env:LOCALAPPDATA=$folder
    $log="$folder/$action"
    $process=Start-Process -FilePath $bin -WindowStyle Hidden -ArgumentList "--fixture-$action" -RedirectStandardOutput "$log.out" -RedirectStandardError "$log.err" -PassThru
    return $process
}
function Invoke-LeafRecoveryTest([string]$folder,[string]$action){
    $process=Start-LeafRecoveryTest $folder $action
    if(!$process.WaitForExit(60000)){$process.Kill(); throw "Test $action stalled."}
    if($process.ExitCode -ne 0){Get-Content "$folder/$action.err" -First 4;throw "Test $action returned $($process.ExitCode)."}
    return (Get-Content -LiteralPath "$folder/$action.out" -Raw)
}
$origin="$base/original"
$folder=New-Item "$origin/LeafBlood" -ItemType Directory -Force
[IO.File]::WriteAllText("$folder/disposable.fixture",'leaf-fixture')
$null=Invoke-LeafRecoveryTest $origin 'init'
$original=Get-Item -LiteralPath "$folder/library.db"
$before=Get-FileHash -LiteralPath $original.FullName
$rows=@()
foreach($cut in ('early','journal','install','late','commit')){
    $root="$base/$cut"
    $dir=New-Item "$root/LeafBlood" -ItemType Directory -Force
    Copy-Item -LiteralPath "$folder/disposable.fixture",$original.FullName -Destination $dir
    $db="$dir/library.db"
    $undo="$db-journal"
    $process=Start-LeafRecoveryTest $root 'write'
    $stopped=$false
    $elapsed=[Diagnostics.Stopwatch]::StartNew()
    $side=[IO.FileInfo]::new($undo)
    $main=[IO.FileInfo]::new($db)
    $peak=0L
    while(!$process.HasExited -and $elapsed.Elapsed.TotalSeconds -lt 45) {
        $side.Refresh()
        if($side.Exists){$peak=[Math]::Max([long]$peak,$side.Length)}
        $main.Refresh()
        if(($cut -eq 'early' -and $elapsed.ElapsedMilliseconds -gt 75) -or
           ($cut -eq 'journal' -and $peak -ge 500000) -or
           ($cut -eq 'install' -and $peak -ge 500000 -and $main.Length -gt $original.Length) -or
           ($cut -eq 'late' -and $peak -ge 500000 -and $main.Length -gt $original.Length+10MB)){
            if(!$process.HasExited){
                $process.Kill()
                $stopped=$true
            }
            break
        }
        if(!$side.Exists){[void]$process.WaitForExit(1)}else{[void][Threading.Thread]::Yield()}
    }
    if(!$process.WaitForExit(5000)){$process.Kill();throw 'Writer stalled.'}
    if(!$stopped -and $process.ExitCode){throw "Writer failed $($process.ExitCode)"}
    $preHash=(Get-FileHash -LiteralPath $db).Hash
    $size=(Get-Item -LiteralPath $db).Length
    $journal=if(Test-Path -LiteralPath $undo){(Get-Item -LiteralPath $undo).Length}else{0}
    $test=Invoke-LeafRecoveryTest $root 'read'
    if($test -notmatch 'consistent=ok rewrite=ok'){throw 'Missing verification.'}
    $integrity=node --no-warnings -e "let db = new (require('node:sqlite').DatabaseSync)(process.argv[1],{readOnly:true}); console.log(db.prepare('pragma integrity_check').get().integrity_check)" "$db"
    if($LASTEXITCODE -or $integrity -ne 'ok'){throw "Integrity failure $cut."}
    $record=[pscustomobject]@{Cut=$cut;Interrupted=$stopped;Changed=($preHash -ne $before.Hash);Journal=$journal;Growth=$size-$original.Length;Output=$test.Trim();Integrity=$integrity}
    $record | ConvertTo-Json -Compress
    $rows+=$record
    $rows|Export-Csv "$base/summary.csv" -NoTypeInformation
}
if(@($rows|Where-Object {$_.Interrupted -and $_.Changed -and $_.Journal -gt 0 -and $_.Output.StartsWith('recovered=1 ')}).Count -lt 1){throw 'The test missed the page-install phase.'}
if(!$rows[-1].Output.StartsWith('recovered=2 ')){throw 'Committed result was lost.'}
