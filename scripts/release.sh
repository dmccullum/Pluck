#!/bin/zsh
# Releases Pluck: raises the build number and commits it, builds a Developer ID–signed
# Pluck.app into dist/, notarizes it and wraps it in a signed, notarized, stapled DMG via
# DMKit's release-app.sh (expects ../DMKit next to this repo), then tags v<version> locally.
set -euo pipefail

ROOT="${0:A:h:h}"
PBXPROJ="$ROOT/Pluck.xcodeproj/project.pbxproj"
DIST="$ROOT/dist"
WORK="$DIST/build"
ARCHIVE="$WORK/Pluck.xcarchive"

cd "$ROOT"

if [[ -n "$(git status --porcelain)" ]]; then
    echo "Working tree has uncommitted changes. Commit or stash them first." >&2
    exit 1
fi

VERSION="$(grep -m1 -oE 'MARKETING_VERSION = [0-9]+\.[0-9]+\.[0-9]+;' "$PBXPROJ" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')"
[[ -n "$VERSION" ]] || { echo "Couldn't read MARKETING_VERSION (X.Y.Z) from $PBXPROJ." >&2; exit 1; }
if git rev-parse -q --verify "refs/tags/v$VERSION" > /dev/null; then
    echo "Tag v$VERSION already exists. Raise MARKETING_VERSION in Xcode before releasing again." >&2
    exit 1
fi

OLD_BUILD="$(grep -m1 -oE 'CURRENT_PROJECT_VERSION = [0-9]+;' "$PBXPROJ" | grep -oE '[0-9]+')"
BUILD=$(( OLD_BUILD + 1 ))
sed -i '' -E "s/CURRENT_PROJECT_VERSION = [0-9]+;/CURRENT_PROJECT_VERSION = $BUILD;/" "$PBXPROJ"
git add "$PBXPROJ"
git commit -q -m "Build $BUILD ($VERSION)" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
print -P "%B==> Pluck $VERSION ($BUILD)%b"

rm -rf "$WORK" "$DIST/Pluck.app"
mkdir -p "$WORK"

print -P "%B==> Archiving Pluck (Release)%b"
xcodebuild archive \
    -project Pluck.xcodeproj \
    -scheme Pluck \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -archivePath "$ARCHIVE" \
    -derivedDataPath "$WORK/DerivedData" \
    -allowProvisioningUpdates \
    > "$WORK/archive.log" 2>&1 || { grep -E "error:" "$WORK/archive.log" | sort -u >&2; echo "Full log: $WORK/archive.log" >&2; exit 1; }

print -P "%B==> Exporting with Developer ID%b"
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE" \
    -exportOptionsPlist "$ROOT/scripts/ExportOptions.plist" \
    -exportPath "$WORK/export" \
    -allowProvisioningUpdates \
    > "$WORK/export.log" 2>&1 || { grep -E "error" "$WORK/export.log" | sort -u >&2; echo "Full log: $WORK/export.log" >&2; exit 1; }

/usr/bin/ditto "$WORK/export/Pluck.app" "$DIST/Pluck.app"

"$ROOT/../DMKit/tools/release-app.sh" "$DIST/Pluck.app" "$DIST"

git tag -a "v$VERSION" -m "Pluck $VERSION ($BUILD)"
print -P "%B==> Tagged v$VERSION (not pushed)%b"
