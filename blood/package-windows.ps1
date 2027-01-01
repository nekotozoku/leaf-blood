param(
    [string]$Wix = "wix",
    [switch]$PackageOnly
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$root = Join-Path $PWD 'dist'
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'package.blood') -Raw
if ($manifest -cnotmatch '(?m)^    version: "(\d+\.\d+\.\d+)"\s*$') { throw 'Invalid version in package.blood' }
$version = $Matches[1]
$base = Join-Path $root "Leaf-Blood-$version-win-x64"
$workId = [guid]::NewGuid().ToString('N')
$work = Join-Path $root $workId
$payload = Join-Path $work 'Leaf'
New-Item "$payload/assets" -ItemType Directory -Force | Out-Null
& lld-link /lib /def:system-ucrt.def /machine:x64 /out:leaf-ucrt.lib
if ($LASTEXITCODE) { throw 'Cannot prepare Windows UCRT imports' }
blood pkg fetch
if ($LASTEXITCODE) { throw 'Dependency fetch failed' }
if (!$PackageOnly) {
    blood check
    if ($LASTEXITCODE) { throw 'Check failed' }
    blood lint
    if ($LASTEXITCODE) { throw 'Lint failed' }
    blood test
    if ($LASTEXITCODE) { throw 'Tests failed' }
}
& "$PSScriptRoot/engine/build-windows.ps1" -OutputPath "$payload/Leaf.exe"
if ($LASTEXITCODE) { throw 'Build failed' }
$imports = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$payload/Leaf.exe"))
if ($imports -match 'vcruntime[0-9_]+\.dll') { throw 'Unexpected Visual C++ runtime DLL dependency' }
Copy-Item -LiteralPath fonts/LeafSans-Regular.ttf,fonts/LeafSans-SemiBold.ttf,THIRD-PARTY-Blood.txt -Destination "$payload/assets"
if (!$PackageOnly) {
    $originalLocal=$env:LOCALAPPDATA
    try {
        $env:LOCALAPPDATA=(New-Item "$work/TestProfile" -ItemType Directory).FullName
        foreach($check in '--test-drop','--test-vault','--test-secret-vault','--test-knowledge','--test-camera','--test-rich','--test-guard'){
            $proc=Start-Process -FilePath "$payload/Leaf.exe" -WindowStyle Hidden -ArgumentList $check -PassThru -RedirectStandardOutput "$work/$check.txt" -RedirectStandardError "$work/$check.err"
            if(!$proc.WaitForExit(30000)){$proc.Kill();$proc.WaitForExit();throw "Timeout $check"}
            if($proc.ExitCode -ne 0){throw "Check failed $check, code $($proc.ExitCode)"}
        }
    } finally { $env:LOCALAPPDATA=$originalLocal }
}
Copy-Item -LiteralPath '../README.ru.md' -Destination $payload
Copy-Item -LiteralPath '../LICENSE' -Destination "$payload/LICENSE.txt"
foreach ($image in 'leaf.png','leaf-blood-5120x1440.png') {
    Copy-Item -LiteralPath "../docs/blood/assets/$image" -Destination "$payload/assets"
}
& $Wix build Leaf.wxs -arch x64 -d "Payload=$payload" -d "Version=$version" -pdbtype none -intermediateFolder "$work/obj" -o "$base.msi"
if ($LASTEXITCODE) { throw 'MSI build failed' }
[IO.Compression.ZipFile]::CreateFromDirectory($payload,"$work/portable.zip")
Copy-Item -LiteralPath "$work/portable.zip" -Destination "$base.zip" -Force
[IO.Compression.ZipFile]::ExtractToDirectory("$base.zip","$work/portable")
if (!$PackageOnly) {
    $admin=Join-Path $work 'admin'
    New-Item $admin -ItemType Directory|Out-Null
    $extract=Start-Process -FilePath "$env:SystemRoot/System32/msiexec.exe" -WindowStyle Hidden -ArgumentList ('/a "'+$base+'.msi" /qn TARGETDIR="'+$admin+'" /L*v "'+$work+'\admin.log"') -PassThru
    if(!$extract.WaitForExit(60000) -or $extract.ExitCode){throw 'Could not verify MSI payload'}
    $installed=@(Get-ChildItem $admin -Recurse -File -Filter Leaf.exe)
    if($installed.Count -ne 1){throw 'Unexpected MSI content'}
    $expectedCount = @(Get-ChildItem -LiteralPath $payload -Recurse -File -Force).Count
    foreach($copy in @("$work/portable",$installed[0].Directory.FullName)){
        $contents=@(Get-ChildItem -LiteralPath $copy -Recurse -File -Force)
        if($contents.Count -ne $expectedCount){throw 'Unexpected package contents'}
        foreach($item in $contents){
            $relative=$item.FullName.Substring($copy.Length+1)
            if((Get-FileHash -LiteralPath "$payload/$relative").Hash -ne (Get-FileHash -LiteralPath $item.FullName).Hash){throw 'Different package content'}
        }
    }
}
Get-FileHash "$base.zip","$base.msi" | ForEach-Object {"$($_.Hash)  $(Split-Path -Leaf $_.Path)"} | Set-Content "$base.sha256" -Encoding ascii
Get-Content "$base.sha256"
# Only discard this invocation's scratch directory after the packages are complete.
$expected = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "dist/$workId"))
$actual = (Resolve-Path -LiteralPath $work).Path
if ($actual -ne $expected -or (Get-Item -LiteralPath $root).LinkType -or (Get-Item -LiteralPath $actual).LinkType -or
    @(Get-ChildItem -LiteralPath $actual -Recurse -Force -Attributes ReparsePoint).Count) {
    throw 'Unexpected staging path. Leaving the build directory intact.'
}
Remove-Item -LiteralPath $actual -Recurse -Force
