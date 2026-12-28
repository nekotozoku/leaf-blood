# Run with PowerShell 7 from the release account. This script never creates
# a signing identity or exports private key material.
param([string]$KeyName = 'LeafBlood.Update.v1')
$ErrorActionPreference = 'Stop'
$package = Get-Content -LiteralPath "$PSScriptRoot/package.blood" -Raw
if ($package -cnotmatch '(?m)^    version: "(\d+\.\d+\.\d+)"\s*$') { throw 'Invalid package version' }
$version = $Matches[1]
$code = Get-Content -LiteralPath "$PSScriptRoot/release.blood" -Raw
if (!$code.Contains('fn leaf_version() -> str { "' + $version + '" }')) { throw 'Version mismatch' }
$msi = "$PSScriptRoot/dist/Leaf-Blood-$version-win-x64.msi"
$sha = (Get-FileHash -LiteralPath $msi -Algorithm SHA256).Hash.ToLowerInvariant()
$key = [Security.Cryptography.CngKey]::Open($KeyName)
try {
    $pub = [Convert]::ToHexString($key.Export([Security.Cryptography.CngKeyBlobFormat]::EccPublicBlob)).ToLowerInvariant()
    if (!$code.Contains('fn release_key() -> str { "' + $pub + '" }')) { throw 'Signing identity mismatch' }
    $ec = [Security.Cryptography.ECDsaCng]::new($key)
    try {
        $body = [Text.Encoding]::UTF8.GetBytes(("Leaf Blood Windows x64",$version,$sha,"" -join [char]10))
        $sig = $ec.SignData($body,[Security.Cryptography.HashAlgorithmName]::SHA256)
        if ($sig.Length -ne 64 -or !$ec.VerifyData($body,$sig,[Security.Cryptography.HashAlgorithmName]::SHA256)) { throw 'Signature verification failed' }
        $json = [ordered]@{version=$version;sha256=$sha;signature=[Convert]::ToHexString($sig).ToLowerInvariant()} | ConvertTo-Json -Compress
        [IO.File]::WriteAllText("$PSScriptRoot/dist/Leaf-Blood-win-x64.update.json",$json,[Text.UTF8Encoding]::new($false))
    } finally { $ec.Dispose() }
} finally { $key.Dispose() }
