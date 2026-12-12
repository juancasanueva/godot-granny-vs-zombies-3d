#!/bin/bash
#
# release-macos.sh — sign, notarize, staple, package and verify a macOS build
# of Granny vs Zombies 3D exported from Godot.
#
# Godot exports the app with an ad-hoc signature, which Gatekeeper rejects.
# This script turns an exported folder into a release zip that opens without
# warnings. It never touches the input folder, never publishes anything and
# never creates or edits a keychain: uploading the zip stays a separate step.
#
# Usage:
#   scripts/release-macos.sh <export-dir>
#
#   <export-dir> holds exactly one .app plus any companion files
#   (Controls.md, LICENSE.txt, Godot-LICENSE.txt, ...). Its whole content
#   becomes the root of the release zip.
#
# Environment:
#   VERSION          release version, e.g. 1.0.0. Must match the app's
#                    CFBundleShortVersionString.                      (required)
#   ASC_KEY_PATH     App Store Connect API key (.p8) path             (required)
#   ASC_KEY_ID       App Store Connect API key id                     (required)
#   ASC_ISSUER_ID    App Store Connect issuer id                      (required)
#   SIGN_IDENTITY    codesign identity, default
#                    "Developer ID Application: Juan Casanueva (Z3S5JK8E38)"
#   ENTITLEMENTS     optional entitlements plist for the app
#   OUT_DIR          output directory, default "build/macos" (git-ignored)
#
# Output:
#   $OUT_DIR/Granny-vs-Zombies-3D-v<VERSION>-macos-<arch>.zip
#   and its SHA-256 line, printed last, ready for SHA256SUMS.txt.

set -euo pipefail

PRODUCT="Granny-vs-Zombies-3D"
SIGN_IDENTITY="${SIGN_IDENTITY:-Developer ID Application: Juan Casanueva (Z3S5JK8E38)}"
OUT_DIR="${OUT_DIR:-build/macos}"

fail() {
	echo "error: $*" >&2
	exit 1
}

usage() {
	sed -n '3,/^$/p' "$0" | sed 's/^# \{0,1\}//'
}

require_env() {
	local name
	for name in "$@"; do
		[ -n "${!name:-}" ] || fail "$name is not set"
	done
}

plist_value() {
	/usr/libexec/PlistBuddy -c "Print :$2" "$1/Contents/Info.plist" 2>/dev/null || true
}

is_macho() {
	file -b "$1" | grep -q '^Mach-O'
}

# --- inputs ---------------------------------------------------------------

if [ $# -ne 1 ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
	usage
	[ $# -eq 1 ] && exit 0
	exit 1
fi

INPUT="$1"
[ -d "$INPUT" ] || fail "export folder not found: $INPUT"
require_env VERSION ASC_KEY_PATH ASC_KEY_ID ASC_ISSUER_ID
[ -f "$ASC_KEY_PATH" ] || fail "ASC_KEY_PATH does not point to a file"

apps=()
while IFS= read -r -d '' app; do
	apps+=("$app")
done < <(find "$INPUT" -mindepth 1 -maxdepth 1 -name '*.app' -type d -print0)
[ ${#apps[@]} -eq 1 ] || fail "expected exactly one .app in $INPUT, found ${#apps[@]}"
APP_NAME="$(basename "${apps[0]}")"

bundle_version="$(plist_value "${apps[0]}" CFBundleShortVersionString)"
[ "$bundle_version" = "$VERSION" ] ||
	fail "VERSION is $VERSION but the app reports ${bundle_version:-no version}"

executable="$(plist_value "${apps[0]}" CFBundleExecutable)"
[ -n "$executable" ] || fail "the app's Info.plist has no CFBundleExecutable"
archs="$(lipo -archs "${apps[0]}/Contents/MacOS/$executable")"
case "$archs" in
arm64) ARCH="arm64" ;;
x86_64) ARCH="x86_64" ;;
*arm64*x86_64* | *x86_64*arm64*) ARCH="universal" ;;
*) fail "unexpected architectures: $archs" ;;
esac

mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"
ZIP="$OUT_DIR/$PRODUCT-v$VERSION-macos-$ARCH.zip"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/release-macos.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

STAGE="$WORK/stage"
APP="$STAGE/$APP_NAME"
ditto "$INPUT" "$STAGE"

# --- sign -----------------------------------------------------------------

echo "==> sign ($ARCH, $SIGN_IDENTITY)"
sign_flags=(--force --options runtime --timestamp --sign "$SIGN_IDENTITY")

# Nested code (GDExtension libraries, frameworks) is signed before the app.
if [ -d "$APP/Contents/Frameworks" ]; then
	while IFS= read -r -d '' nested; do
		if is_macho "$nested"; then
			codesign "${sign_flags[@]}" "$nested"
		fi
	done < <(find "$APP/Contents/Frameworks" -type f -print0)
fi

app_flags=("${sign_flags[@]}")
if [ -n "${ENTITLEMENTS:-}" ]; then
	[ -f "$ENTITLEMENTS" ] || fail "ENTITLEMENTS does not point to a file"
	app_flags+=(--entitlements "$ENTITLEMENTS")
fi
codesign "${app_flags[@]}" "$APP"
codesign --verify --strict --deep "$APP"

# --- notarize -------------------------------------------------------------

echo "==> notarize"
UPLOAD="$WORK/notarize-upload.zip"
ditto -c -k --keepParent "$APP" "$UPLOAD"

response="$(xcrun notarytool submit "$UPLOAD" \
	--key "$ASC_KEY_PATH" --key-id "$ASC_KEY_ID" --issuer "$ASC_ISSUER_ID" \
	--wait --timeout 30m --output-format json)" || response=""
printf '%s\n' "$response"
status="$(printf '%s' "$response" | plutil -extract status raw -o - - 2>/dev/null || true)"
submission="$(printf '%s' "$response" | plutil -extract id raw -o - - 2>/dev/null || true)"

if [ "$status" != "Accepted" ]; then
	if [ -n "$submission" ]; then
		xcrun notarytool log "$submission" \
			--key "$ASC_KEY_PATH" --key-id "$ASC_KEY_ID" --issuer "$ASC_ISSUER_ID" >&2 || true
	fi
	fail "notarization did not succeed (status: ${status:-unknown})"
fi

# --- staple and package ---------------------------------------------------

echo "==> staple"
xcrun stapler staple "$APP"

echo "==> package"
rm -f "$ZIP"
ditto -c -k --norsrc --noextattr --noacl "$STAGE" "$ZIP"

# --- verify the zip that will be published --------------------------------

echo "==> verify"
CHECK="$WORK/check"
ditto -x -k "$ZIP" "$CHECK"
codesign --verify --strict --deep "$CHECK/$APP_NAME"
xcrun stapler validate "$CHECK/$APP_NAME" >/dev/null
assessment="$(spctl -a -vv -t exec "$CHECK/$APP_NAME" 2>&1)" ||
	fail "Gatekeeper rejected the packaged app: $assessment"
printf '%s\n' "$assessment" | grep -q 'source=Notarized Developer ID' ||
	fail "the packaged app is not reported as notarized: $assessment"
printf '%s\n' "$assessment"

echo "==> done"
(cd "$OUT_DIR" && shasum -a 256 "$(basename "$ZIP")")
