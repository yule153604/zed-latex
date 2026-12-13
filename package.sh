#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app="Zed LaTeX.app"
resources="$app/Contents/Resources"
bin="$app/Contents/MacOS"
mkdir -p "$resources" "$bin" dist
cp "$CARGO_TARGET_DIR"/release-fast/{zed-latex,cli} "$bin/"
cp src/assets/licenses.md "$resources/"
mkdir Zed.iconset
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" src/crates/zed/resources/app-icon@2x.png --out "Zed.iconset/icon_${size}x${size}.png" >/dev/null
    sips -z "$((size * 2))" "$((size * 2))" src/crates/zed/resources/app-icon@2x.png --out "Zed.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns Zed.iconset -o "$resources/Zed.icns"
python3 - "$app/Contents/Info.plist" <<'PY'
import os, plistlib, sys
from pathlib import Path
info = dict(
    CFBundleName="Zed LaTeX", CFBundleDisplayName="Zed LaTeX",
    CFBundleExecutable="zed-latex", CFBundleIdentifier="dev.zed.Zed-Latex",
    CFBundleIconFile="Zed.icns", CFBundlePackageType="APPL",
    CFBundleShortVersionString="1.32.0", CFBundleVersion="1.32." + os.environ.get("GITHUB_RUN_NUMBER","0"),
    CFBundleDevelopmentRegion="English", CFBundleInfoDictionaryVersion="6.0",
    CFBundleSupportedPlatforms=["MacOSX"], NSHighResolutionCapable=True,
    LSApplicationCategoryType="public.app-category.developer-tools", LSMinimumSystemVersion="12.0",
    CFBundleDocumentTypes=[dict(CFBundleTypeName="Text and notebooks", CFBundleTypeRole="Editor",
                                LSHandlerRank="Alternate", LSItemContentTypes=["public.text", "public.json"],
                                CFBundleTypeExtensions=["md", "ipynb"])],
)
permissions=Path("src/crates/zed/resources/info/Permissions.plist").read_bytes()
info.update(plistlib.loads(b'<plist version="1.0"><dict>' + permissions + b'</dict></plist>'))
Path(sys.argv[1]).write_bytes(plistlib.dumps(info))
PY
plutil -lint "$app/Contents/Info.plist"
lipo "$bin/zed-latex" -verify_arch x86_64
codesign --force --sign - "$bin/cli"
codesign --force --sign - "$app"
codesign --verify --deep --strict --verbose=2 "$app"
"$bin/cli" --version
otool -L "$bin/zed-latex"
ditto -c -k --keepParent "$app" dist/Zed-LaTeX-x86_64.zip
cp zed.tar.gz dist/zed-1.32.0-source.tar.gz
cp zed-latex.patch LICENSE README.md licenses.py package.sh .github/workflows/build.yml dist/
(cd dist && shasum -a 256 * > SHA256SUMS)
