# Release checklist

## Windows 11 x64

Use PowerShell 7, an x64 Visual Studio developer shell with Git, the Windows SDK, Clang and lld-link, Blood 0.0.25 and WiX 4. The packaging script generates a link-time import library from system-ucrt.def. Windows 11 provides the UCRT. The package excludes the Visual C++ redistributable DLL.

```powershell
Set-Location blood
.\package-windows.ps1
```

For just the executable, run these commands from the `blood` directory. The script applies the Direct3D 12 patch to a temporary copy of the locked SDK. The shared cache stays unchanged.

```powershell
lld-link /lib /def:system-ucrt.def /machine:x64 /out:leaf-ucrt.lib
blood pkg fetch
.\engine\build-windows.ps1 -OutputPath "$PWD/Leaf.exe"
```

The packaging script verifies the locked dependencies, runs the compiler, linter and tests, builds the executable and checks the MSI and portable archive against the staged files. Use `-PackageOnly` to skip checks when packaging an already validated revision. The installer, ZIP and SHA-256 file are written to `blood/dist`. Keep installer logs and intermediate directories local.

### Publish Windows updates

After packaging the final version, the release maintainer runs the following command in PowerShell 7.

~~~powershell
.\sign-update.ps1
~~~

The script uses the existing per-user CNG signing identity and checks its public key against the one pinned in release.blood. It writes Leaf-Blood-win-x64.update.json to dist. Attach that file under its exact name together with the versioned MSI, ZIP and SHA-256 list to a stable GitHub Release tagged vX.Y.Z. Publish all four assets together. Do not replace an already published MSI. Use a higher version for corrections. A new signing identity requires a trust migration for existing installations.

For independent distributions, change the public key and release repository in release.blood before shipping your first build. Keep the signing key outside the source tree. Release manifest signing and Windows Authenticode are independent.

To check the Windows integration fixtures without opening any test windows, use a fresh, short output path outside the repository.

```powershell
.\tests\integration.ps1 -CheckOnly -Output (Join-Path $env:TEMP ("Leaf-" + [guid]::NewGuid().ToString("N").Substring(0,8)))
```

## macOS

Use Apple Silicon with macOS 15 or newer and the Apple SDK. From `blood`, run `sh package-macos.sh`. A public Mac build requires native validation, Developer ID signing and notarization. The local ad-hoc build is for development only.

## Before publishing

- Check the version in `blood/package.blood`, the mobile API response, the upgrade path, the README and release notes.
- Inspect the selected Git history, commit author metadata and the contents of the source archive. Run a secret scan on the release history and extracted packages.
- Use only demonstration data in screenshots. Exclude credentials, local profiles, folder indexes, notes, exports, crash dumps and build logs.
- Verify the hashes of the files to distribute. Check that each package includes the project MIT license and the third-party notices for bundled components.
