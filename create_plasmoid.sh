#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="deepseek-monitor-theme"
OUTPUT="deepseek-monitor-theme.plasmoid"
TEMP_OUTPUT="${OUTPUT}.tmp"
VERSION_FILE="$SCRIPT_DIR/$SOURCE_DIR/VERSION"

if [[ ! -d "$SCRIPT_DIR/$SOURCE_DIR" ]]; then
    printf 'Plasmoid source directory not found: %s\n' "$SCRIPT_DIR/$SOURCE_DIR" >&2
    exit 1
fi

if [[ ! -f "$VERSION_FILE" ]]; then
    printf 'Version file not found: %s\n' "$VERSION_FILE" >&2
    exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
    printf 'The zip command is required. Install it with: apt-get install zip\n' >&2
    exit 1
fi

VERSION="$(tr -d '[:space:]' < "$VERSION_FILE")"
if [[ ! "$VERSION" =~ ^[0-9]+([.][0-9]+)*$ ]]; then
    printf 'Invalid version in %s: %s\n' "$VERSION_FILE" "$VERSION" >&2
    exit 1
fi

BUILD_DIR="$(mktemp -d)"
cleanup() {
    rm -rf -- "$BUILD_DIR"
    rm -f -- "$SCRIPT_DIR/$TEMP_OUTPUT"
}
trap cleanup EXIT
rm -f -- "$SCRIPT_DIR/$TEMP_OUTPUT"
cp -R -- "$SCRIPT_DIR/$SOURCE_DIR" "$BUILD_DIR/$SOURCE_DIR"
sed -i "s/@VERSION@/$VERSION/g" \
    "$BUILD_DIR/$SOURCE_DIR/metadata.json"
rm -- "$BUILD_DIR/$SOURCE_DIR/VERSION"
(
    cd -- "$BUILD_DIR"
    zip -qr "$SCRIPT_DIR/$TEMP_OUTPUT" "$SOURCE_DIR"
)
mv -- "$SCRIPT_DIR/$TEMP_OUTPUT" "$SCRIPT_DIR/$OUTPUT"
cleanup
trap - EXIT
printf 'Created %s\n' "$SCRIPT_DIR/$OUTPUT"