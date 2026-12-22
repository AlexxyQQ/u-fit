#!/usr/bin/env bash
# Builds build/ipa/U-Fit-<flavor>-unsigned.ipa for sideloading.
# Usage: bash scripts/build_unsigned_ipa.sh [dev|staging|prod]   (default: prod)
set -euo pipefail

cd "$(dirname "$0")/.."
flavor="${1:-prod}"
case "$flavor" in
  dev | staging | prod) ;;
  *) echo "Unknown flavor: $flavor (use dev, staging or prod)" >&2; exit 64 ;;
esac

env_file="env/$flavor.json"
[ -f "$env_file" ] || env_file="env/$flavor.example.json"

flutter=(flutter)
command -v fvm >/dev/null 2>&1 && flutter=(fvm flutter)

# permission_handler compiles in only the permissions this plist declares.
export PERMISSION_HANDLER_INFO_PLIST="$PWD/ios/Runner/Info.plist"

mkdir -p build/ipa
log="build/ipa/flutter_build.log"
echo "Building $flavor with $env_file (log: $log)"
# Flutter reports most unsigned failures as "no Development Team", so show
# Xcode's own errors.
"${flutter[@]}" build ios -v --release --no-codesign \
  --dart-define-from-file="$env_file" >"$log" 2>&1 || {
  grep -iE "error:|error \(|BUILD FAILED|xcodebuild: " "$log" | head -80 >&2
  exit 1
}

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
app="$stage/Payload/Runner.app"
cp -R build/ios/iphoneos/Runner.app "$app"

# Earlier signed builds can leave signatures in the incremental output.
rm -f "$app/embedded.mobileprovision"
while IFS= read -r -d '' item; do
  codesign --remove-signature "$item"
done < <(find "$app" \( -name '*.framework' -o -name '*.dylib' -o -name '*.appex' \) -print0)
codesign --remove-signature "$app"
find "$app" -name _CodeSignature -type d -prune -exec rm -rf {} +

ipa="$PWD/build/ipa/U-Fit-$flavor-unsigned.ipa"
rm -f "$ipa"
(cd "$stage" && zip -qry "$ipa" Payload)
echo "Created $ipa"
