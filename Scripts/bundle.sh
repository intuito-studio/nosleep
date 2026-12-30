#!/bin/bash
# Assembles .build/NoSleep.app from the SPM binary and prints its path.
# No Xcode project needed — `swift build` stays the source of truth.
#
#   Scripts/bundle.sh [debug|release] [--universal]
set -euo pipefail

CONFIG="${1:-release}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

ARCH_FLAGS=()
if [ "${2:-}" = "--universal" ]; then
	# Release downloads have to run on Intel Macs too.
	ARCH_FLAGS=(--arch arm64 --arch x86_64)
fi

swift build -c "$CONFIG" ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --product NoSleep >&2
BIN_PATH="$(swift build -c "$CONFIG" ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)"

APP="$ROOT/.build/NoSleep.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$BIN_PATH/NoSleep" "$APP/Contents/MacOS/NoSleep"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
# The MIT notice for the code ported from Mac Duo travels with the app.
cp "$ROOT/THIRD-PARTY-NOTICES.md" "$APP/Contents/Resources/"
# What Settings' Save Starter Kit… hands out, so it works offline.
cp -R "$ROOT/Resources/MascotKit" "$APP/Contents/Resources/"

# The Icon Composer bundle becomes Assets.car, which macOS 26 and later draws
# as Liquid Glass, plus AppIcon.icns, a flat render for macOS 14 and 15.
# actool ships with Xcode, not with the Command Line Tools.
PARTIAL_PLIST="$(mktemp)"
xcrun actool "$ROOT/Resources/AppIcon.icon" --compile "$APP/Contents/Resources" \
	--platform macosx --target-device mac --minimum-deployment-target 14.0 \
	--app-icon AppIcon --output-partial-info-plist "$PARTIAL_PLIST" >/dev/null
rm -f "$PARTIAL_PLIST"

VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $VERSION" "$APP/Contents/Info.plist"

# Signed with "NoSleep Signing", a self-made certificate kept in the login
# keychain, not a Developer ID: there is nothing to notarise, and curl installs
# carry no quarantine flag for Gatekeeper to check. What it buys is a stable
# designated requirement (the bundle id plus this certificate), so Screen
# Recording, which macOS ties to that requirement, survives every update. Ad hoc
# ties it to the build's hash and drops it each time.
# A Mac without the certificate builds ad hoc, which runs but can't be released.
IDENTITY="${NOSLEEP_SIGN_IDENTITY:-NoSleep Signing}"
if security find-identity -p codesigning | grep -qF "\"$IDENTITY\""; then
	codesign --force --sign "$IDENTITY" "$APP" >&2
else
	echo "warning: no \"$IDENTITY\" certificate in the keychain; signing ad hoc" >&2
	codesign --force --sign - "$APP" >&2
fi

echo "$APP"
