param([Parameter(Mandatory)][string]$OutputPath)
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$exe = [IO.Path]::GetFullPath($OutputPath)
$cache = Join-Path $env:LOCALAPPDATA 'blood/cache/v1/pkgs'
$root = Join-Path ([IO.Path]::GetTempPath()) ('leaf-gpu-' + [guid]::NewGuid().ToString('N'))
$app = New-Item -ItemType Directory -Path "$root/app"
try {
    # Use only the packages resolved by blood pkg fetch. Never edit the SDK cache.
    $lock = Get-Content -LiteralPath "$project/package.lock" -Raw
    $hasUi = $false
    foreach ($dep in ($lock -split 'LockedDep \{' | Select-Object -Skip 1)) {
        $hash = [regex]::Match($dep,'hash: "blake3:([0-9a-f]{64})"').Groups[1].Value
        $path = [regex]::Match($dep,'path: "(pkg/[a-z_]+(?:/[a-z_]+)*)"').Groups[1].Value
        if (!$hash -or !$path) { throw 'Unexpected Blood package lock entry' }
        if ($path -eq 'pkg/ui') {
            if ($hash -ne '76cd50b4243a624dffbf2b08739b90cfe4658b4565032c868d433acd2d46a374') {
                throw 'Blood UI changed. Rebase the Windows renderer patch first.'
            }
            $hasUi = $true
        }
        $target = New-Item -ItemType Directory -Path "$root/$path" -Force
        Get-ChildItem -LiteralPath "$cache/$hash" -Force | Copy-Item -Destination $target -Recurse -Force
    }
    if (!$hasUi) { throw 'Missing locked Blood UI package' }
    Get-ChildItem -LiteralPath $project -File -Filter '*.blood' | Copy-Item -Destination $app
    Copy-Item -LiteralPath "$project/leaf.ico" -Destination $app
    Copy-Item -LiteralPath "$project/leaf-ucrt.lib" -Destination $root

    # Blood 0.0.25 declares the toolchain at workspace level. Registry source
    # and external callback declarations do not apply to local members.
    $manifest = Get-Content -LiteralPath "$app/package.blood" -Raw
    if ($manifest -notmatch '(?m)^    toolchain: "0\.0\.25"\r?$') { throw 'Unexpected toolchain' }
    $manifest = $manifest.Replace($Matches[0], '').Replace(', source: .Blood', '').Replace(', allow_callbacks: ["blood_ui_live_relayout_cb"]', '')
    $utf8 = [Text.UTF8Encoding]::new($false)
    [IO.File]::WriteAllText("$app/package.blood", $manifest, $utf8)
    [IO.File]::WriteAllText("$root/workspace.blood", 'Workspace { toolchain: "0.0.25", members: ["app","pkg/**"] }', $utf8)
    Push-Location $root
    try {
        git apply --no-index --whitespace=nowarn "$PSScriptRoot/blood-ui-win.patch"
        if ($LASTEXITCODE -or !(Select-String -LiteralPath 'pkg/ui/win/d3d12_win.c' -Pattern 'static bool ensure_frame_upload' -Quiet)) {
            throw 'Windows renderer patch failed'
        }
        blood build app --release -o $exe
        if ($LASTEXITCODE) { throw 'Blood workspace build failed' }
    } finally { Pop-Location }
} finally {
    $actual = (Resolve-Path -LiteralPath $root).Path
    if ($actual -ne [IO.Path]::GetFullPath($root) -or (Get-Item -LiteralPath $actual).LinkType -or
        @(Get-ChildItem -LiteralPath $actual -Recurse -Force -Attributes ReparsePoint).Count) {
        throw 'Unexpected temporary workspace path. Leaving the build directory intact.'
    }
    Remove-Item -LiteralPath $actual -Recurse -Force
}
