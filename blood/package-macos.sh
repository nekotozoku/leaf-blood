#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "$(uname -s)" != Darwin ] || [ "$(uname -m)" != arm64 ]; then
    printf '%s\n' 'Build on macOS 15+ using a native Apple Silicon shell.' >&2
    exit 2
fi
case "${1:-}" in
    --package-only) checks=0 ;;
    "") checks=1 ;;
    *) printf '%s\n' 'Usage: sh package-macos.sh [--package-only]' >&2; exit 2 ;;
esac
version="$(sed -nE 's/^    version: "([0-9]+\.[0-9]+\.[0-9]+)"[[:space:]]*$/\1/p' package.blood)"
[ -n "$version" ] || { printf '%s\n' 'Invalid version in package.blood' >&2; exit 1; }
build="$(printf '%s\n' "$version" | awk -F. '{ print $1*10000 + $2*100 + $3 }')"
mkdir -p "$PWD/dist"
work="$(mktemp -d "$PWD/dist/work-XXXXXXXX")"
cleanup() {
    case "$work" in
        "$PWD"/dist/work-????????) rm -rf -- "$work" ;;
    esac
}
trap cleanup EXIT
app="$work/Leaf.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$work/profile"
xcrun --sdk macosx --show-sdk-path >/dev/null
blood pkg fetch
if [ "$checks" = 1 ]; then
    blood check
    blood lint
    blood test
fi
blood build --release -o "$app/Contents/MacOS/Leaf"
cp ../docs/blood/assets/leaf-blood-5120x1440.png "$app/Contents/Resources/"
cp fonts/LeafSans-Regular.ttf fonts/LeafSans-SemiBold.ttf THIRD-PARTY-Blood.txt "$app/Contents/Resources/"
cp ../LICENSE "$app/Contents/Resources/LICENSE.txt"
cp ../docs/blood/assets/leaf.icns "$app/Contents/Resources/leaf.icns"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Leaf</string>
  <key>CFBundleExecutable</key><string>Leaf</string>
  <key>CFBundleIdentifier</key><string>app.leaf.blood</string>
  <key>CFBundleIconFile</key><string>leaf.icns</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$build</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
entry="$app/Contents/MacOS/Leaf"
lipo -verify_arch arm64 "$entry"
if [ -n "${LEAF_SIGN_IDENTITY:-}" ]; then
    codesign --force --options runtime --timestamp --sign "$LEAF_SIGN_IDENTITY" "$app"
    suffix="signed"
else
    codesign --force --sign - "$app"
    suffix="local"
fi
codesign --verify --strict "$app"
if [ "$checks" = 1 ]; then
    for check in --test-secret-vault --test-vault --test-knowledge --test-apple; do
        HOME="$work/profile" "$entry" "$check"
    done
fi
file="Leaf-Blood-$version-macos-arm64-$suffix.zip"
ditto -c -k --norsrc --keepParent "$app" "$work/$file"
ditto -x -k "$work/$file" "$work/check"
codesign --verify --strict "$work/check/Leaf.app"
cmp "$entry" "$work/check/Leaf.app/Contents/MacOS/Leaf"
cp "$work/$file" "$PWD/dist/$file"
(cd "$PWD/dist" && shasum -a 256 "$file" > "$file.sha256")
printf '%s\n' "$PWD/dist/$file" "$PWD/dist/$file.sha256"
