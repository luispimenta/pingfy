#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

build_args=(-c release)
archive=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        --universal) build_args=(-c release --arch arm64 --arch x86_64) ;;
        --zip) archive=true ;;
        *)
            printf 'Uso: %s [--universal] [--zip]\n' "$0" >&2
            exit 2
            ;;
    esac
    shift
done

swift build "${build_args[@]}"
bin_dir="$(swift build "${build_args[@]}" --show-bin-path)"

mkdir -p dist
staging="$(mktemp -d dist/.pingfy.XXXXXX)"
trap 'rm -rf "$staging"' EXIT
app="$staging/Pingfy.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
install -m 755 "$bin_dir/Pingfy" "$app/Contents/MacOS/Pingfy"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/Pingfy.icns "$app/Contents/Resources/Pingfy.icns"

if [[ -n "${PINGFY_VERSION:-}" ]]; then
    if [[ ! "$PINGFY_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        printf 'PINGFY_VERSION deve usar o formato X.Y.Z.\n' >&2
        exit 2
    fi
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $PINGFY_VERSION" "$app/Contents/Info.plist"
fi

codesign --force --sign - "$app"
codesign --verify --strict "$app"

if [[ "$archive" == true ]]; then
    ditto -c -k --keepParent "$app" "$staging/Pingfy-macOS.zip"
    mv -f "$staging/Pingfy-macOS.zip" dist/
    printf 'ZIP: %s\n' "$PWD/dist/Pingfy-macOS.zip"
fi

if [[ -e dist/Pingfy.app ]]; then
    mv dist/Pingfy.app "$staging/previous.app"
fi
mv "$app" dist/Pingfy.app
printf 'App: %s\n' "$PWD/dist/Pingfy.app"
