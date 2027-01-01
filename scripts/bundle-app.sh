#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Scrollable StatusBar"
PROJECT="${PROJECT:-${ROOT_DIR}/ScrollableStatusBar.xcodeproj}"
SCHEME="${SCHEME:-ScrollableStatusBar}"
BUNDLE_ID="${BUNDLE_ID:-com.psenger.scrollable-statusbar}"
BUILD_CONFIG="${1:-release}"
APP_VERSION="${APP_VERSION:-$(tr -d '[:space:]' < "${ROOT_DIR}/VERSION")}"
BUILD_NUMBER="${BUILD_NUMBER:-$(git -C "${ROOT_DIR}" rev-list --count HEAD 2>/dev/null || echo 1)}"
OUTPUT_DIR="${OUTPUT_DIR:-${ROOT_DIR}/build}"
DERIVED_DATA="${DERIVED_DATA:-${ROOT_DIR}/DerivedData}"
SIGNING_IDENTITY="${SIGNING_IDENTITY:--}"
SKIP_SIGNING="${SKIP_SIGNING:-0}"

case "${BUILD_CONFIG}" in
    debug|Debug) XCODE_CONFIG="Debug" ;;
    release|Release) XCODE_CONFIG="Release" ;;
    *)
        echo "Error: Unknown build configuration '${BUILD_CONFIG}'. Use debug or release." >&2
        exit 1
        ;;
esac

if [[ ! -d "${PROJECT}" ]]; then
    echo "Error: Missing Xcode project at ${PROJECT}. Scaffold the MVP project first via /openspec-propose." >&2
    exit 1
fi

echo "Building ${APP_NAME} (${XCODE_CONFIG}, version ${APP_VERSION}, build ${BUILD_NUMBER})..."
xcodebuild \
    -project "${PROJECT}" \
    -scheme "${SCHEME}" \
    -configuration "${XCODE_CONFIG}" \
    -destination "platform=macOS,arch=arm64" \
    -derivedDataPath "${DERIVED_DATA}" \
    MARKETING_VERSION="${APP_VERSION}" \
    CURRENT_PROJECT_VERSION="${BUILD_NUMBER}" \
    PRODUCT_BUNDLE_IDENTIFIER="${BUNDLE_ID}" \
    CODE_SIGNING_ALLOWED=NO \
    build

BUILT_APP="${DERIVED_DATA}/Build/Products/${XCODE_CONFIG}/${APP_NAME}.app"
if [[ ! -d "${BUILT_APP}" ]]; then
    echo "Error: Built app not found at ${BUILT_APP}" >&2
    exit 1
fi

APP_BUNDLE="${OUTPUT_DIR}/${APP_NAME}.app"
rm -rf "${APP_BUNDLE}"
mkdir -p "${OUTPUT_DIR}"
ditto "${BUILT_APP}" "${APP_BUNDLE}"

# Ensure Info.plist version and agent settings match project specification
PLIST="${APP_BUNDLE}/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${APP_VERSION}" "${PLIST}" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string ${APP_VERSION}" "${PLIST}"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${BUILD_NUMBER}" "${PLIST}" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleVersion string ${BUILD_NUMBER}" "${PLIST}"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier ${BUNDLE_ID}" "${PLIST}" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string ${BUNDLE_ID}" "${PLIST}"
/usr/libexec/PlistBuddy -c "Set :LSUIElement true" "${PLIST}" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" "${PLIST}"
/usr/libexec/PlistBuddy -c "Set :LSMinimumSystemVersion 26.0" "${PLIST}" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :LSMinimumSystemVersion string 26.0" "${PLIST}"

if [[ -f "${ROOT_DIR}/Resources/AppIcon/AppIcon.icns" ]]; then
    mkdir -p "${APP_BUNDLE}/Contents/Resources"
    cp "${ROOT_DIR}/Resources/AppIcon/AppIcon.icns" "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"
fi

if [[ "${SKIP_SIGNING}" != "1" ]]; then
    sign_flags=(--force)
    if [[ "${SIGNING_IDENTITY}" != "-" ]]; then
        sign_flags+=(--options runtime --timestamp)
    fi

    if [[ -d "${APP_BUNDLE}/Contents/Frameworks" ]]; then
        find "${APP_BUNDLE}/Contents/Frameworks" -depth \( -name "*.framework" -o -name "*.dylib" -o -name "*.xpc" -o -name "*.app" \) -print0 | \
            while IFS= read -r -d '' nested; do
                codesign "${sign_flags[@]}" --sign "${SIGNING_IDENTITY}" "${nested}"
            done
    fi

    if [[ "${SIGNING_IDENTITY}" == "-" ]]; then
        codesign "${sign_flags[@]}" --sign "-" "${APP_BUNDLE}" >/dev/null 2>&1 || true
    else
        codesign "${sign_flags[@]}" --sign "${SIGNING_IDENTITY}" "${APP_BUNDLE}"
        codesign --verify --deep --strict --verbose=2 "${APP_BUNDLE}"
    fi
fi

touch "${APP_BUNDLE}"
echo "Created app bundle at: ${APP_BUNDLE}"
