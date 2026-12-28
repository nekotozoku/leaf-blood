param([string]$Binary)
$ErrorActionPreference='Stop'
$binaryPath=(Resolve-Path -LiteralPath $Binary).Path
$base=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$tag="Leaf-Diary-DryRun-$([guid]::NewGuid().ToString('N'))"
$temp=Join-Path $base $tag
$envBackup=$env:LOCALAPPDATA
function Invoke-DiaryProof([string]$Name){
 $child=Start-Process -FilePath $binaryPath -ArgumentList "--proof-$Name" -WindowStyle Hidden -PassThru -RedirectStandardError "$temp/errors.txt" -RedirectStandardOutput "$temp/summary.txt"
 if(!$child.WaitForExit(30000)){$child.Kill();throw "Timeout in $Name"}
 if($child.ExitCode){throw "Diary step $Name failed with $($child.ExitCode)"}
 "$Name success $(Get-Content -LiteralPath "$temp/summary.txt" -Raw)"
}
function Compare-DiaryZip {
 $file=(Get-ChildItem -LiteralPath "$root/export" -Filter '*.zip' |Sort-Object LastWriteTime -Descending|Select-Object -First 1)
 $archive=[IO.Compression.ZipFile]::OpenRead($file.FullName)
 try{
  $entries=@(Get-ChildItem -LiteralPath "$root/original" -File -Filter '*.md')
  foreach($entry in $entries){
   $source=$archive.GetEntry("notes/$($entry.Name)")
   if(!$source){throw 'Missing entry'}
   $stream=$source.Open()
   try{
    $left=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
    $right=(Get-FileHash -LiteralPath $entry.FullName -Algorithm SHA256).Hash
    if($left -ne $right){throw 'Mismatched document in ZIP'}
   }finally{$stream.Dispose()}
  }
  "Archive verified byte-for-byte, documents=$($entries.Count)"
 }finally{$archive.Dispose()}
}
try{
 $null=New-Item $temp -ItemType Directory
 $root=Join-Path $temp 'LeafBlood'
 $null=New-Item "$root/original" -ItemType Directory -Force
 [IO.File]::WriteAllText("$root/fixture-ok","test")

$date='2026-03-01'
$sample=@'
---
date: 2026-03-01
raw_sha256: original
formatted_raw_sha256: original
updated_at: 2026-03-01T10:00:00Z
ai_model: "Fixture"
summary: "План"
tags: ["работа","дневник"]
---

<!-- leaf:ai:start -->
## План
- [ ] Сверить перенос
<!-- leaf:ai:end -->

---

<!-- leaf:raw:start -->
  Исходник 🌱.
LEAF_WHITESPACE_SAMPLE
<!-- leaf:raw:end -->
'@
$sample=$sample.Replace("LEAF_WHITESPACE_SAMPLE","    ").Replace("`r`n","`n")+"`n"
[IO.File]::WriteAllText("$root/original/$date.md",$sample)
[IO.File]::WriteAllText("$root/original/2026-03-02.md","Вторая заметка`n")
[IO.File]::WriteAllText("$root/original/2026-03-03.md",$sample.Replace('2026-03-01','2026-03-03').Replace("`n","`r`n"))

 $env:LOCALAPPDATA=$temp
 Invoke-DiaryProof import
 Invoke-DiaryProof repeat
 Invoke-DiaryProof reopen
 Compare-DiaryZip
 Invoke-DiaryProof undo
 if(@(Get-ChildItem -LiteralPath "$root/notes" -File -Filter '*.md').Count -ne 0){throw 'Rollback left notes'}
 Invoke-DiaryProof restore
 Invoke-DiaryProof reopen
 Compare-DiaryZip
 Invoke-DiaryProof edit
}finally{
 $env:LOCALAPPDATA=$envBackup
 if(Test-Path -LiteralPath $temp){
  $resolved=(Resolve-Path -LiteralPath $temp).Path
  if([IO.Path]::GetFullPath($temp) -ne $resolved -or (Split-Path -Leaf $resolved) -ne $tag -or (Split-Path -Parent $resolved) -ne $base.TrimEnd('\','/')){throw 'Test directory mismatch'}
  Remove-Item -LiteralPath $resolved -Recurse -Force
  if(Test-Path -LiteralPath $resolved){throw 'Could not clean test data'}
 }
}
