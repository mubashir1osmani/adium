#!/bin/bash
set -euo pipefail

app=$(cd "$1" && pwd -P)
output_dir=$2
frameworks="$app/Contents/Frameworks"
info="$app/Contents/Info.plist"
lipo_tool=$(xcrun --find lipo)
otool_tool=$(xcrun --find otool)

version=$(plutil -extract CFBundleShortVersionString raw "$info")
executable=$(plutil -extract CFBundleExecutable raw "$info")
if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]]; then
    echo "Expected a numeric release version, got: $version" >&2
    exit 1
fi
test -x "$app/Contents/MacOS/$executable"

# Inspect every executable and bundled library, not just the main executable.
while IFS= read -r -d '' binary; do
    if [[ $(file -b "$binary") != Mach-O* ]]; then
        continue
    fi
    if [[ $("$lipo_tool" -archs "$binary") != arm64 ]]; then
        echo "Not a native arm64 binary: $binary" >&2
        exit 1
    fi

    dependencies=$("$otool_tool" -arch arm64 -L "$binary")
    while IFS= read -r dependency; do
        case "$dependency" in
            /System/Library/*|/usr/lib/*) continue ;;
            @executable_path/../Frameworks/*)
                target="$frameworks/${dependency#@executable_path/../Frameworks/}" ;;
            @rpath/*) target="$frameworks/${dependency#@rpath/}" ;;
            @loader_path/*) target="${binary%/*}/${dependency#@loader_path/}" ;;
            *) target= ;;
        esac
        if [[ -z "$target" || ! -f "$target" ]] || [[ $(realpath "$target") != "$app/Contents/"* ]]; then
            echo "Missing or external dependency in $binary: $dependency" >&2
            exit 1
        fi
    done < <(printf '%s\n' "$dependencies" | sed -n 's/^[[:space:]]*\(.*\) (compatibility version .*$/\1/p')
done < <(find "$app/Contents" -type f \( -perm -111 -o -path '*/Frameworks/*' -o -name '*.so' -o -name '*.dylib' \) -print0)

codesign --verify --deep --strict "$app"

mkdir -p "$output_dir"
staging_dir=$(mktemp -d "$output_dir/.adium-package.XXXXXXXX")
trap 'rm -f "$staging_dir/Adium.zip"; rmdir "$staging_dir"' EXIT
archive="$output_dir/Adium-$version-arm64.zip"
ditto -c -k --keepParent "$app" "$staging_dir/Adium.zip"
unzip -tq "$staging_dir/Adium.zip"
mv -f "$staging_dir/Adium.zip" "$archive"
shasum -a 256 "$archive"
