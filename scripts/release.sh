#!/usr/bin/env bash
# Build U-Fit release artifacts (signed Android APK + unsigned iOS IPA) locally
# and upload them to a GitHub Release.
#
# Usage:
#   scripts/release.sh [dev|staging|prod] [options]
#
# Flavor defaults to `prod`.
#
# Options:
#   --android-only   build only Android artifacts (skip iOS IPA)
#   --ios-only       build only the unsigned iOS IPA (requires macOS)
#   --aab            also build the Play Store Android App Bundle (.aab)
#   --skip-upload    build & package locally in build/release/ without uploading to GitHub
#   --dry-run        print every step, run nothing that builds, pushes or hits the network
#   --notes "text"   release notes (default: GitHub auto-generated notes)
#   -h, --help       show this help message
#
# Needs: flutter (or fvm), dart, git, tar, android/key.properties (for Android),
# env/<flavor>.json, Xcode (for iOS on macOS), and `gh` (logged in, unless --skip-upload).
set -euo pipefail

usage() { sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-1}"; }

FLAVOR="prod"
BUILD_ANDROID=1
BUILD_IOS=1
AAB=0
SKIP_UPLOAD=0
DRY=0
NOTES=""

while [ $# -gt 0 ]; do
  case "$1" in
    dev|staging|prod) FLAVOR="$1" ;;
    --android-only) BUILD_IOS=0 ;;
    --ios-only) BUILD_ANDROID=0 ;;
    --aab) AAB=1 ;;
    --skip-upload) SKIP_UPLOAD=1 ;;
    --dry-run) DRY=1 ;;
    --notes)
      shift
      [ $# -gt 0 ] || { echo "ERROR: --notes requires a value" >&2; usage; }
      NOTES="$1"
      ;;
    -h|--help) usage 0 ;;
    *) echo "Unknown argument: $1" >&2; usage ;;
  esac
  shift
done

if [ "$BUILD_ANDROID" = 0 ] && [ "$BUILD_IOS" = 0 ]; then
  echo "ERROR: --android-only and --ios-only cannot be used together" >&2
  exit 64
fi
if [ "$BUILD_ANDROID" = 0 ] && [ "$AAB" = 1 ]; then
  echo "ERROR: --aab cannot be used with --ios-only" >&2
  exit 64
fi

cd "$(git rev-parse --show-toplevel)"

# Run a command, or only print it in dry-run mode.
run() {
  if [ "$DRY" = 1 ]; then echo "[dry-run] $*"; else echo "+ $*"; "$@"; fi
}
fail() { echo "ERROR: $*" >&2; exit 1; }
# In dry-run a failed check is only a warning, so the plan can still be printed.
check() { if [ "$DRY" = 1 ]; then echo "WARN: $*" >&2; else fail "$*"; fi; }

# Prefer fvm when installed, falling back to system flutter / dart.
if command -v fvm >/dev/null 2>&1; then
  FLUTTER=(fvm flutter)
  DART=(fvm dart)
else
  FLUTTER=(flutter)
  DART=(dart)
fi

# Handle iOS host platform check.
IS_MACOS=0
[ "$(uname -s)" = "Darwin" ] && IS_MACOS=1
if [ "$BUILD_IOS" = 1 ] && [ "$IS_MACOS" = 0 ]; then
  if [ "$BUILD_ANDROID" = 0 ]; then
    check "iOS builds require macOS (current OS: $(uname -s))"
  else
    echo "NOTE: Skipping unsigned iOS IPA build (macOS required; current OS: $(uname -s))."
    BUILD_IOS=0
  fi
fi

# --- Version and names ------------------------------------------------------
PRODUCT="U-Fit"
APP="$(sed -n 's/^name:[[:space:]]*//p' pubspec.yaml | head -n1 | tr -d '\r')"
FULL="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -n1 | tr -d '\r')"
VERSION="${FULL%%+*}"                     # 1.2.3+4 -> 1.2.3
BUILD=""
if [[ "$FULL" == *+* ]]; then
  BUILD="${FULL#*+}"                      # 1.2.3+4 -> 4
fi
[ -n "$APP" ] && [ -n "$VERSION" ] || fail "cannot read name/version from pubspec.yaml"

TAG="v$VERSION"
PRERELEASE=()
if [ "$FLAVOR" != "prod" ]; then
  TAG="$TAG-$FLAVOR"
  PRERELEASE=(--prerelease)
fi
if [ -n "$BUILD" ]; then
  TAG="$TAG+$BUILD"
fi

ENV_FILE="env/$FLAVOR.json"
OUT="build/release"
BASE="$PRODUCT-$VERSION${BUILD:+-b$BUILD}-$FLAVOR"
SYMBOLS_DIR="build/symbols/$FLAVOR"

echo "Releasing $PRODUCT ($APP $FULL, flavor=$FLAVOR) as $TAG"
echo "Targets: android=$BUILD_ANDROID (aab=$AAB), ios=$BUILD_IOS, upload=$((1 - SKIP_UPLOAD))"

# --- Safety checks ----------------------------------------------------------
[ -f "$ENV_FILE" ] || check "$ENV_FILE not found (copy env/$FLAVOR.example.json)"

if [ "$BUILD_ANDROID" = 1 ]; then
  if [ ! -f android/key.properties ]; then
    check "android/key.properties missing: refusing to build an Android release signed with the DEBUG key"
  else
    store_file="$(sed -n 's/^storeFile=//p' android/key.properties | head -n1 | tr -d '\r')"
    if [ -z "$store_file" ]; then
      check "android/key.properties is missing storeFile="
    elif [ ! -f "android/app/$store_file" ] && [ ! -f "$store_file" ]; then
      check "Android keystore not found at android/app/$store_file (from android/key.properties)"
    fi
  fi
fi

build_commit="$(git rev-parse HEAD)"
tag_exists=""
release_url=""

check_release_tag() {
  # ls-remote includes a peeled ^{} entry for annotated tags.
  local refs target
  refs="$(git ls-remote "$release_url" "refs/tags/$TAG" "refs/tags/$TAG^{}")" || fail "cannot verify release tag $TAG"
  target="$(awk 'NF == 2 { sha=$1 } END { print sha }' <<< "$refs")"
  [ -z "$target" ] || [ "$target" = "$build_commit" ] || fail "$TAG points to $target, but this build is from $build_commit"
  tag_exists="${target:+yes}"
}

if [ "$SKIP_UPLOAD" = 0 ]; then
  [ -z "$(git status --porcelain)" ] || check "git working tree is not clean (commit changes or pass --skip-upload)"
  if [ "$DRY" = 0 ]; then
    command -v gh >/dev/null || fail "GitHub CLI (gh) not installed"
    gh auth status >/dev/null 2>&1 || fail "not logged in: run 'gh auth login'"
    [ -n "$(git branch -r --contains HEAD)" ] || fail "HEAD is not pushed; push your commit first (or pass --skip-upload)"
    release_url="$(gh repo view --json url --jq .url)"
    check_release_tag
    if gh release view "$TAG" >/dev/null 2>&1; then
      echo "Release $TAG exists; artifacts will be re-uploaded (--clobber)."
    fi
  fi
fi

# --- Verify APK signing certificate -----------------------------------------
find_apksigner() {
  if command -v apksigner >/dev/null 2>&1; then
    command -v apksigner
    return 0
  fi
  local sdk_dir candidate
  for sdk_dir in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Library/Android/sdk" "$HOME/Android/Sdk"; do
    [ -n "$sdk_dir" ] && [ -d "$sdk_dir/build-tools" ] || continue
    candidate="$(ls -1 "$sdk_dir"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -n1 || true)"
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

verify_apk_signature() {
  local apk="$1"
  if [ "$DRY" = 1 ]; then
    echo "[dry-run] verify release signature on $apk (must not be CN=Android Debug)"
    return 0
  fi
  local apksigner_bin cert_info=""
  if apksigner_bin="$(find_apksigner)"; then
    cert_info="$("$apksigner_bin" verify --print-certs "$apk" 2>&1)" || fail "apksigner verification failed for $apk:\n$cert_info"
  elif command -v keytool >/dev/null 2>&1; then
    cert_info="$(keytool -printcert -jarfile "$apk" 2>&1)" || fail "keytool certificate check failed for $apk:\n$cert_info"
    if grep -q "Not a signed jar file" <<< "$cert_info"; then
      echo "WARN: APK uses v2/v3 signing only (no v1 JAR signature) and apksigner was not found; install Android build-tools to verify v2/v3 certs." >&2
      return 0
    fi
  else
    echo "WARN: neither apksigner nor keytool found; skipping APK signature verification." >&2
    return 0
  fi
  if grep -q "CN=Android Debug" <<< "$cert_info"; then
    fail "$apk is signed with the Android Debug certificate! Check android/key.properties."
  fi
  echo "Verified release signature on $apk:"
  grep -E 'Owner:|Signer #1 certificate DN:' <<< "$cert_info" | head -n 2 || true
}

# --- Dependencies & codegen -------------------------------------------------
run "${FLUTTER[@]}" pub get
run "${DART[@]}" run build_runner build --delete-conflicting-outputs
run "${DART[@]}" run easy_localization:generate -S assets/translations -s en-GB.json -f keys \
  -O lib/config/constants/gen -o locale_keys.g.dart

# --- Build & package artifacts ----------------------------------------------
ASSETS=()
run mkdir -p "$OUT"

if [ "$BUILD_ANDROID" = 1 ]; then
  BUILD_FLAGS=(--release --obfuscate "--split-debug-info=$SYMBOLS_DIR" "--dart-define-from-file=$ENV_FILE")
  run "${FLUTTER[@]}" build apk "${BUILD_FLAGS[@]}"
  verify_apk_signature "build/app/outputs/flutter-apk/app-release.apk"

  APK_OUT="$OUT/$BASE-signed.apk"
  run cp build/app/outputs/flutter-apk/app-release.apk "$APK_OUT"
  ASSETS+=("$APK_OUT")

  if [ "$AAB" = 1 ]; then
    run "${FLUTTER[@]}" build appbundle "${BUILD_FLAGS[@]}"
    AAB_OUT="$OUT/$BASE-signed.aab"
    run cp build/app/outputs/bundle/release/app-release.aab "$AAB_OUT"
    ASSETS+=("$AAB_OUT")
  fi

  # Dart symbols (needed to de-obfuscate crash stack traces) + R8 mapping if present.
  SYMBOLS_TAR="$OUT/$BASE-symbols.tar.gz"
  TAR_INPUTS=("$SYMBOLS_DIR")
  [ -f build/app/outputs/mapping/release/mapping.txt ] && TAR_INPUTS+=(build/app/outputs/mapping/release/mapping.txt)
  run tar -czf "$SYMBOLS_TAR" "${TAR_INPUTS[@]}"
  ASSETS+=("$SYMBOLS_TAR")
fi

if [ "$BUILD_IOS" = 1 ]; then
  run bash scripts/build_unsigned_ipa.sh "$FLAVOR"
  IPA_OUT="$OUT/$BASE-unsigned.ipa"
  run cp "build/ipa/$PRODUCT-$FLAVOR-unsigned.ipa" "$IPA_OUT"
  ASSETS+=("$IPA_OUT")
fi

echo "Packaged artifacts:"
for asset in "${ASSETS[@]}"; do
  echo "  - $asset"
done

# --- Publish ----------------------------------------------------------------
if [ "$SKIP_UPLOAD" = 1 ]; then
  echo "Skipping GitHub Release upload (--skip-upload). Artifacts are in $OUT/."
  exit 0
fi

if [ "$DRY" = 0 ]; then
  [ "$(git rev-parse HEAD)" = "$build_commit" ] || fail "HEAD changed during build"
  check_release_tag
  if [ -z "$tag_exists" ]; then
    # Atomically claim the tag. A concurrently created tag fails this request.
    gh api --method POST 'repos/{owner}/{repo}/git/refs' -f "ref=refs/tags/$TAG" -f "sha=$build_commit" >/dev/null
  fi
fi

if [ "$DRY" = 0 ] && gh release view "$TAG" >/dev/null 2>&1; then
  run gh release upload "$TAG" "${ASSETS[@]}" --clobber
else
  NOTE_ARGS=(--generate-notes)
  [ -z "$NOTES" ] || NOTE_ARGS=(--notes "$NOTES")
  run gh release create "$TAG" "${ASSETS[@]}" --title "$PRODUCT $TAG" \
    --verify-tag "${NOTE_ARGS[@]}" ${PRERELEASE[@]+"${PRERELEASE[@]}"}
fi
echo "Done: $TAG"
