param(
    [Parameter(Mandatory)][string]$Output,
    [switch]$CheckOnly
)
$ErrorActionPreference='Stop'
if(Test-Path -LiteralPath $Output){throw 'Use a fresh destination.'}
$tools=(New-Item $Output -ItemType Directory).FullName
$source=(Resolve-Path -LiteralPath "$PSScriptRoot/..").Path
$store=$env:BLOOD_DB
$profileRoot=$env:LOCALAPPDATA
function Build-LeafFixture([string]$Name) {
    if($CheckOnly){ blood check }
    else { blood build --release -o $Name }
    if($LASTEXITCODE){throw "Fixture build failed for $Name"}
}
Push-Location
try {
Set-Location -LiteralPath $source
$testDir="$tools\crash-ui"
New-Item $testDir -ItemType Directory -Force | Out-Null
Get-ChildItem -File -Path '*.blood','leaf.ico','package.lock' | Copy-Item -Destination $testDir -Force
Copy-Item -LiteralPath 'tests/crash.fixture' -Destination "$testDir\probe.blood" -Force
Set-Location $testDir
$env:BLOOD_DB="$tools\crash-ui-db"
$src=(Get-Content main.blood -Raw).Replace('if mode == "--serve"','if mode.starts_with("--fixture-") { return crash_fixture(mode) }; if mode == "--serve"')
Set-Content -LiteralPath 'main.blood' -Value $src -Encoding utf8
Build-LeafFixture 'Test-Recovery.exe'

Set-Location -LiteralPath $source
$testDir="$tools\bar-ui"
New-Item $testDir -ItemType Directory -Force | Out-Null
Get-ChildItem -File -Path '*.blood','leaf.ico','package.lock' | Copy-Item -Destination $testDir -Force
Copy-Item -LiteralPath 'tests/panel.fixture' -Destination "$testDir\probe.blood" -Force
Set-Location $testDir
$env:BLOOD_DB="$tools\bar-ui-db"
$src=(Get-Content bar.blood -Raw).Replace('let binding: i32 = 0','let binding: i32 = 0x5e07').Replace('if probe && e.message != 0x113 && e.message != 16','if probe && e.message != 0x113 && e.message != 16 && e.message != 0x312 && e.message != 0x100 && e.message != 0x201 && e.message != 0x202 && e.message != 0x8061 && e.message != 0x8064 && e.message != 0x8067 && e.message != 0x8068 && e.message != 0x80ee')
$src=$src.Replace('        let act: u32 = 0',@'
        if probe && e.message == 0x80ee {
            if e.wp == 1 { let code = deliver_drop(drop,e.lp); if code != 0 { break } }
            if e.wp == 2 { let _ = Win.set_request(hwnd,wide("Leaf.ResetSent"),reset.to_u64()); let _ = Win.signal(hwnd,reset,0,0) }
            continue
        }
        if probe && e.message == 0x8067 { let _ = Win.set_request(hwnd,wide("Leaf.ResetReceived"),1) }
        let act: u32 = 0
'@)
$src=$src.Replace('if e.message == 0x312 && !covered && !probe','if e.message == 0x312 && !covered').Replace('let _ = Win.focus(hwnd)','let _ = Win.exists(hwnd)').Replace('let _ = Win.hot(hwnd)','let _ = Win.exists(hwnd)').Replace('Win.key(17) < 0','e.lp == 9').Replace('let preferred = desk_options()','let preferred = DeskOptions { apps: false,tray_icons: false,scale: 100 }')
$src=$src.Replace('if launch(item.url) { return true }','if !item.url.is_empty() { return false }')
$transfer=(Get-Content 'transfer.blood' -Raw).Replace('if launch(item.url) { return true }','if !item.url.is_empty() { return false }')
Set-Content -LiteralPath transfer.blood -Value $transfer -Encoding utf8
Set-Content -LiteralPath 'bar.blood' -Value $src -Encoding utf8
$quick=(Get-Content quick.blood -Raw).Replace('else { "$date" }','else { "Leaf input fixture" }').Replace('Win.show(shell,5)','Win.show(shell,0)').Replace('Win.focus(shell)','Win.exists(shell)')
Set-Content -LiteralPath 'quick.blood' -Value $quick -Encoding utf8
Build-LeafFixture 'Test-Panel.exe'
Set-Location -LiteralPath $source
$ErrorActionPreference='Stop'
$testDir="$tools\serve-ui"
New-Item $testDir -ItemType Directory -Force | Out-Null
Get-ChildItem -File -Path '*.blood','leaf.ico','package.lock' | Copy-Item -Destination $testDir -Force
$demo=Get-Content 'tests/serve.fixture' -Raw
Set-Location $testDir
$env:BLOOD_DB="$tools\serve-db"
$src=Get-Content privatehttps.blood -Raw
$src=$src.Substring(0,$src.IndexOf('priv fn serve_cli()'))+$demo+[Environment]::NewLine+$src.Substring($src.IndexOf('priv fn serve_read('))
if($src.Contains('/Tailscale/tailscale.exe') -or !$src.Contains('LEAF_TEST_COMPANION')){throw 'refused non-fixture'}
Set-Content -LiteralPath 'privatehttps.blood' -Value $src -Encoding utf8
$origin='let mode = std.sys.Env.arg(0) ?? ""'
$main=(Get-Content main.blood -Raw).Replace($origin,$origin+[Environment]::NewLine+'        if mode == "serve" || mode == "status" { return mock_serve() }')
Set-Content -LiteralPath 'main.blood' -Value $main -Encoding utf8
Build-LeafFixture 'Test-Serve.exe'
Set-Location -LiteralPath $source
$ErrorActionPreference = 'Stop'
$testDir="$tools\diary-proof"
New-Item $testDir -ItemType Directory -Force | Out-Null
Get-ChildItem -File -Path '*.blood','leaf.ico','package.lock' | Copy-Item -Destination $testDir -Force
Copy-Item -LiteralPath 'tests/diary.fixture' -Destination "$testDir\probe.blood" -Force
Set-Location $testDir
$env:BLOOD_DB="$tools\diary-db"
$src=(Get-Content 'main.blood' -Raw).Replace('if mode == "--test-knowledge" ||','if mode.starts_with("--proof-") { return verify_diary_run(mode) }
        if mode == "--test-knowledge" ||')
if(!$src.Contains("verify_diary_run(mode)")){throw 'missing fixture hook'}
Set-Content -LiteralPath main.blood -Value $src -Encoding utf8
Build-LeafFixture 'Test-Diary.exe'
Set-Location -LiteralPath $source
$ErrorActionPreference='Stop'
$testDir="$tools\session-probe"
New-Item $testDir -ItemType Directory -Force | Out-Null
Get-ChildItem -File -Path '*.blood','leaf.ico','package.lock' | Copy-Item -Destination $testDir -Force
Copy-Item -LiteralPath 'tests/session.fixture' -Destination "$testDir\probe.blood" -Force
Set-Location $testDir
$env:BLOOD_DB="$tools\session-db"
$src=(Get-Content 'main.blood' -Raw).Replace('if mode == "--test-camera"','if mode == "--mock-session" { return mock_session() }
                if mode == "--test-camera"').Replace('win_shot(mode == "--screenshot-display")','proof_shot()').Replace('wide("Leaf Blood Bar")','wide("Leaf test-only owner")')
if($src.Contains('win_shot(') -or !$src.Contains('return mock_session()')){throw 'Capture injection failed'}
Set-Content -LiteralPath 'main.blood' -Value $src -Encoding utf8
$src=(Get-Content 'shotbar.blood' -Raw).Replace('let dir = "$base/tests/$name"','let dir = shot_dir()').Replace('(std.sys.Fs.exists(dir) ?? true) || ','')
if(!$src.Contains('let dir = shot_dir()') -or $src.Contains('$base/tests/')){throw 'Unexpected output path'}
Set-Content -LiteralPath 'shotbar.blood' -Value $src -Encoding utf8
foreach($file in 'bar.blood','snip.blood') {
    $src=(Get-Content $file -Raw).Replace('Win.clipboard(hwnd)','Win.exists(hwnd)').Replace('Win.end_clipboard()','Win.exists(hwnd)').Replace('Win.empty_clipboard()','Win.exists(hwnd)').Replace('Win.write_clipboard(13,mem)','mock_text(hwnd,url,mem)').Replace('Win.write_clipboard(2,bitmap)','mock_image(hwnd,bitmap)')
    if($src -match 'Win\.\w*clipboard\('){throw 'Refused real clipboard access'}
    Set-Content -LiteralPath $file -Value $src -Encoding utf8
}
# Route shell calls exclusively to the fixture. The guard must never see
# a real taskbar handle, even when Explorer has several monitors.
$src=(Get-Content 'taskbar.blood' -Raw).Replace('Desk.appbar(','mock_shell(').Replace('"Leaf Blood Bar"','"Leaf test-only owner"')
$src=$src.Replace('Desk.by_class(wide("Shell_TrayWnd"),0)','Win.find(0,wide("Leaf synthetic OS"))')
$src=$src -replace '(?s)priv fn system_bars\(primary: u64\).*?(?=priv fn hidden_system_bars)', 'priv fn system_bars(_primary: u64) -> Vec<u64> { [] } '
$src=$src.Replace('fn system_state() -> u64 needs { Desk }','fn system_state() -> u64 needs { Win }')
$src=$src.Replace('fn restore_bar(original: u64) needs { Desk }','fn restore_bar(original: u64) needs { Win }')
$src=$src.Replace('fn hidden_system_bars() -> Vec<u64> needs { Desk }','fn hidden_system_bars() -> Vec<u64> needs { Desk,Win }')
if($src -match 'Desk\.appbar\(|Shell_TrayWnd|Shell_SecondaryTrayWnd|Desk\.confirm\(' -or !$src.Contains('mock_shell(10,')){throw 'Refused system changes'}
Set-Content -LiteralPath 'taskbar.blood' -Value $src -Encoding utf8
Build-LeafFixture 'Test-Session.exe'
Set-Location -LiteralPath $source
    if($CheckOnly){return}
    & "$PSScriptRoot/session.ps1" -Binary "$tools/session-probe/Test-Session.exe" -Output "$tools/session-result"
    & "$PSScriptRoot/diary.ps1" -Binary "$tools/diary-proof/Test-Diary.exe"
    & "$PSScriptRoot/serve.ps1" -Fixture $tools
    & "$PSScriptRoot/companion.ps1" -Binary "$tools/serve-ui/Test-Serve.exe" -Output "$tools/mobile-result"
    & "$PSScriptRoot/panel.ps1" -Binary "$tools/bar-ui/Test-Panel.exe" -Output "$tools/panel-result"
    & "$PSScriptRoot/crash.ps1" -Binary "$tools/crash-ui/Test-Recovery.exe" -Output "$tools/crash-result"
} finally {
    Pop-Location
    $env:BLOOD_DB=$store
    $env:LOCALAPPDATA=$profileRoot
}
