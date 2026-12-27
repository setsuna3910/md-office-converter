#!/usr/bin/env bash
set -euo pipefail
project_dir="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$project_dir"
: "${LINUXDEPLOY:=linuxdeploy}"
: "${APPIMAGETOOL:=appimagetool}"
tool_dir="$project_dir/.packaging-tools"
mkdir -p "$tool_dir"
download_tool() {
    local target="$1"
    local url="$2"
    if [ ! -x "$target" ]; then
        echo "Downloading $(basename "$target")"
        if command -v curl >/dev/null 2>&1; then
            curl -L --fail --retry 3 -o "$target" "$url"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$target" "$url"
        else
            echo "需要 curl 或 wget 才能下载 AppImage 工具" >&2
            exit 1
        fi
        chmod +x "$target"
    fi
}
if ! command -v "$LINUXDEPLOY" >/dev/null 2>&1; then
    LINUXDEPLOY="$tool_dir/linuxdeploy-x86_64.AppImage"
    download_tool "$LINUXDEPLOY" "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage"
fi
if ! command -v "$APPIMAGETOOL" >/dev/null 2>&1; then
    APPIMAGETOOL="$tool_dir/appimagetool-x86_64.AppImage"
    download_tool "$APPIMAGETOOL" "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"
fi
qt_plugin="$tool_dir/linuxdeploy-plugin-qt-x86_64.AppImage"
download_tool "$qt_plugin" "https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage"
export PATH="$tool_dir:$PATH"
cmake --build build-fixed -j"$(nproc)"
rm -rf AppDir
mkdir -p AppDir/usr/bin AppDir/usr/share/applications AppDir/usr/share/icons/hicolor/256x256/apps
cp build-fixed/md-office-converter AppDir/usr/bin/
cp packaging/icons/md-office-converter.png AppDir/usr/share/icons/hicolor/256x256/apps/
if [ -f tools/pdftotext ]; then mkdir -p AppDir/usr/bin/tools; cp tools/pdftotext AppDir/usr/bin/tools/; chmod +x AppDir/usr/bin/tools/pdftotext; fi
if [ -d /nix/store ]; then
    zlib_library="$(find /nix/store -maxdepth 3 -path '*/lib/libz.so.1' -print -quit 2>/dev/null || true)"
    if [ -n "$zlib_library" ]; then
        mkdir -p AppDir/usr/lib
        cp -L "$zlib_library" AppDir/usr/lib/libz.so.1
        chmod u+w AppDir/usr/lib/libz.so.1
    fi
    for library_name in libEGL.so.1 libGL.so.1 libGLX.so.0 libOpenGL.so.0 libstdc++.so.6 libX11.so.6 libXext.so.6 libxcb.so.1 libX11-xcb.so.1 libXrender.so.1 libXi.so.6 libXfixes.so.3 libXcursor.so.1 libXrandr.so.2 libxkbcommon-x11.so.0 libharfbuzz.so.0 libfontconfig.so.1 libfreetype.so.6 libexpat.so.1 libbz2.so.1; do
        library_path="$(find /nix/store -maxdepth 3 -path "*/lib/$library_name" -print -quit 2>/dev/null || true)"
        if [ -n "$library_path" ]; then
            cp -L "$library_path" AppDir/usr/lib/"$library_name"
            chmod u+w AppDir/usr/lib/"$library_name"
        fi
    done
fi
cp packaging/md-office-converter.desktop AppDir/usr/share/applications/
cp packaging/md-office-converter.desktop AppDir/
export LD_LIBRARY_PATH="$project_dir/AppDir/usr/lib:${LD_LIBRARY_PATH:-}"
if [ -d /nix/store ]; then
    gcc_lib="$(find /nix/store -maxdepth 3 -path '*/lib/libstdc++.so.6' -printf '%h' -quit 2>/dev/null || true)"
    if [ -n "$gcc_lib" ]; then export LD_LIBRARY_PATH="$gcc_lib:$LD_LIBRARY_PATH"; fi
    if command -v nix-store >/dev/null 2>&1 && [ -e "$HOME/.nix-profile" ]; then
        nix_libs=""
        while IFS= read -r store_path; do
            if [ -d "$store_path/lib" ]; then nix_libs="$store_path/lib:$nix_libs"; fi
        done < <(nix-store -q --references "$HOME/.nix-profile" 2>/dev/null || true)
        export LD_LIBRARY_PATH="$nix_libs$LD_LIBRARY_PATH"
    fi
fi
"$LINUXDEPLOY" --appdir AppDir --executable AppDir/usr/bin/md-office-converter --desktop-file AppDir/md-office-converter.desktop --plugin qt
env -u LD_LIBRARY_PATH "$APPIMAGETOOL" AppDir
