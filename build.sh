#!/bin/bash
set -e

# 用法:
#   ./build.sh                 # 通用二进制 + ai-island.app + ai-island.dmg（可直接拷到新 Mac 打开安装）
#   ./build.sh --no-dmg        # 只要 .app，不打 DMG
#   ./build.sh --notarize      # 需 Developer ID + keychain profile「AIIsland」；公证并装订 .app 与 DMG
#
# 环境变量 SIGN_ID 可指定签名身份；未设置时自动探测（无证书则用 ad-hoc「-」）。

# Mach-O / SPM 可执行文件名（与 Package.swift 目标名一致）
APP_NAME="AIIsland"
# 磁盘上的 .app 包名（ASCII）
APP_BUNDLE_NAME="ai-island"
BUILD_DIR=".build/release"
APP_BUNDLE="$BUILD_DIR/${APP_BUNDLE_NAME}.app"
DMG_PATH="$BUILD_DIR/${APP_BUNDLE_NAME}.dmg"
ICON_CATALOG="Assets.xcassets"
ICON_SOURCE="AppIcon.icon"
ICON_INFO_PLIST=".build/AppIcon.partial.plist"

echo "Building ${APP_BUNDLE_NAME}.app (executable: $APP_NAME, universal)..."
swift build -c release --arch arm64
swift build -c release --arch x86_64

echo "Creating universal binaries..."
ARM_DIR=".build/arm64-apple-macosx/release"
X86_DIR=".build/x86_64-apple-macosx/release"

echo "Creating app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Helpers"
mkdir -p "$APP_BUNDLE/Contents/Resources"

lipo -create "$ARM_DIR/$APP_NAME" "$X86_DIR/$APP_NAME" \
     -output "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
lipo -create "$ARM_DIR/ai-island-bridge" "$X86_DIR/ai-island-bridge" \
     -output "$APP_BUNDLE/Contents/Helpers/ai-island-bridge"
cp Info.plist "$APP_BUNDLE/Contents/Info.plist"

echo "Compiling app icon assets..."
xcrun actool \
    --output-format human-readable-text \
    --warnings \
    --errors \
    --notices \
    --platform macosx \
    --target-device mac \
    --minimum-deployment-target 14.0 \
    --app-icon AppIcon \
    --output-partial-info-plist "$ICON_INFO_PLIST" \
    --compile "$APP_BUNDLE/Contents/Resources" \
    "$ICON_CATALOG" \
    "$ICON_SOURCE"

# Copy SPM resource bundles into Contents/Resources/ (required for code signing)
for bundle in .build/*/release/*.bundle; do
    if [ -e "$bundle" ]; then
        cp -R "$bundle" "$APP_BUNDLE/Contents/Resources/"
        break
    fi
done

ENTITLEMENTS="AIIsland.entitlements"

# Use SIGN_ID env var, or auto-detect: prefer "Developer ID Application" for distribution,
# fall back to any valid identity, then ad-hoc
if [ -z "$SIGN_ID" ]; then
    SIGN_ID=$(security find-identity -v -p codesigning | grep "Developer ID Application" | head -1 | sed 's/.*"\(.*\)".*/\1/' 2>/dev/null || true)
fi
if [ -z "$SIGN_ID" ]; then
    SIGN_ID=$(security find-identity -v -p codesigning | grep -v "REVOKED" | head -1 | sed 's/.*"\(.*\)".*/\1/' 2>/dev/null || true)
fi
if [ -z "$SIGN_ID" ]; then
    echo "No developer certificate found, using ad-hoc signing..."
    SIGN_ID="-"
fi

echo "Code signing ($SIGN_ID)..."
codesign --force --options runtime --sign "$SIGN_ID" "$APP_BUNDLE/Contents/Helpers/ai-island-bridge"
codesign --force --options runtime --sign "$SIGN_ID" --entitlements "$ENTITLEMENTS" "$APP_BUNDLE"

# App notarization (before DMG — 装订后的 .app 再打进磁盘映像)
if [[ "$*" == *"--notarize"* ]] && [[ "$SIGN_ID" == *"Developer ID"* ]]; then
    echo "Creating ZIP for app notarization..."
    ZIP_PATH="$BUILD_DIR/${APP_BUNDLE_NAME}.zip"
    ditto -c -k --keepParent "$APP_BUNDLE" "$ZIP_PATH"

    echo "Submitting app for notarization..."
    if xcrun notarytool submit "$ZIP_PATH" --keychain-profile "AIIsland" --wait 2>&1 | tee /dev/stderr | grep -q "status: Accepted"; then
        echo "Stapling app notarization ticket..."
        xcrun stapler staple "$APP_BUNDLE"
    else
        echo "ERROR: App notarization failed. Run 'xcrun notarytool log <submission-id> --keychain-profile AIIsland' for details."
        rm -f "$ZIP_PATH"
        exit 1
    fi
    rm -f "$ZIP_PATH"
elif [[ "$*" == *"--notarize"* ]]; then
    echo "WARNING: --notarize ignored (needs Developer ID identity). DMG will be ad-hoc signed only."
fi

# DMG：仅用系统 hdiutil，不依赖 create-dmg；内含 .app + 应用程序 替身便于拖拽安装
if [[ "$*" != *"--no-dmg"* ]]; then
    echo "Creating DMG: $DMG_PATH"
    STAGING="$BUILD_DIR/.dmg-staging"
    rm -rf "$STAGING" "$DMG_PATH"
    mkdir -p "$STAGING"
    ditto "$APP_BUNDLE" "$STAGING/${APP_BUNDLE_NAME}.app"
    ln -sf /Applications "$STAGING/Applications"
    hdiutil create -volname "$APP_BUNDLE_NAME" -srcfolder "$STAGING" -ov -format UDZO "$DMG_PATH"
    rm -rf "$STAGING"

    if [[ "$*" == *"--notarize"* ]] && [[ "$SIGN_ID" == *"Developer ID"* ]]; then
        echo "Signing DMG..."
        codesign --force --sign "$SIGN_ID" "$DMG_PATH"
        echo "Notarizing DMG..."
        if xcrun notarytool submit "$DMG_PATH" --keychain-profile "AIIsland" --wait 2>&1 | tee /dev/stderr | grep -q "status: Accepted"; then
            xcrun stapler staple "$DMG_PATH"
            echo "DMG notarized and stapled."
        else
            echo "WARNING: DMG notarization failed; app bundle is still stapled."
        fi
    fi
fi

echo ""
echo "Done."
echo "  App: $APP_BUNDLE"
echo "  Run: open \"$APP_BUNDLE\""
if [[ "$*" != *"--no-dmg"* ]]; then
    echo "  DMG: $DMG_PATH"
    echo "  拷到新电脑: 复制该 .dmg，双击挂载，把 ${APP_BUNDLE_NAME}.app 拖进「应用程序」。"
    echo "  若未公证: 首次可能需在 系统设置 → 隐私与安全性 中允许打开。"
    echo "  Open: open \"$DMG_PATH\""
fi
