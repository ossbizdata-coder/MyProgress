#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

trap 'status=$?; echo; if [[ $status -eq 0 ]]; then echo "SUCCESS: Deploy completed successfully."; else echo "FAILED: Deploy stopped. Review the error above."; fi; echo "Press Enter to close..."; read -r _; exit $status' EXIT

PUSH_ONLY=false
TRACK="${PLAY_TRACK:-internal}"
COMMIT_MSG=""

usage() {
  cat <<'EOF'
Usage: ./deploy.sh [--track internal|alpha|beta|production] [commit message]

Builds the signed Android App Bundle, commits source changes, pushes to Git,
and optionally uploads to Google Play with Fastlane.

Examples:
  ./deploy.sh
  ./deploy.sh --track internal "Release: updated UI"
  ./deploy.sh --track beta
  ./deploy.sh --push-only "Source-only update"
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --push-only)
      PUSH_ONLY=true
      shift
      ;;
    --track)
      [[ $# -ge 2 ]] || { echo "Missing track value"; exit 1; }
      TRACK="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      COMMIT_MSG="$1"
      shift
      ;;
  esac
done

COMMIT_MSG="${COMMIT_MSG:-Auto-deploy: MyProgress update $(date +'%Y-%m-%d %H:%M:%S')}"
PLAY_TRACK="$TRACK"
RELEASE_STATUS="draft"
[[ "$TRACK" == "production" ]] && RELEASE_STATUS="completed"

print_play_upload_steps() {
  local bundle_path="$1"
  cat <<EOF

Google Play upload steps:
1. Open Play Console > Test and release > ${PLAY_TRACK}
2. Create new release
3. Upload this file:
   ${bundle_path}
4. Add release notes and save
5. Review release and start rollout

If Play blocks rollout, complete required sections first:
- App content
- Data safety
- Privacy policy URL
- Store listing (icon, screenshots, descriptions)
- Target audience and content rating
EOF
}

validate_keystore_credentials() {
  keytool -list -v \
    -keystore "$ANDROID_KEYSTORE_PATH" \
    -storepass "$ANDROID_KEYSTORE_PASSWORD" \
    -alias "$ANDROID_KEY_ALIAS" \
    -keypass "$ANDROID_KEY_PASSWORD" >/dev/null 2>&1
}

for cmd in git java flutter; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required command: $cmd"; exit 1; }
done

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "This project is not a Git repository"
  exit 1
fi

DEFAULT_REMOTE="https://github.com/ossbizdata-coder/MyProgress.git"
REMOTE="${MYPROGRESS_REMOTE:-$DEFAULT_REMOTE}"
if git remote get-url origin >/dev/null 2>&1; then
  echo "Origin: $(git remote get-url origin)"
else
  git remote add origin "$REMOTE"
  echo "Configured origin: $REMOTE"
fi

if [[ "$PUSH_ONLY" == false ]]; then
  if [[ -f "C:/secure/myprogress-upload.jks" ]]; then
    export ANDROID_KEYSTORE_PATH="C:/secure/myprogress-upload.jks"
    echo "Using original Play upload keystore: $ANDROID_KEYSTORE_PATH"
  elif [[ -z "${ANDROID_KEYSTORE_PATH:-}" ]]; then
    if [[ -f "C:/secure/myprogress-upload.jks" ]]; then
      export ANDROID_KEYSTORE_PATH="C:/secure/myprogress-upload.jks"
    elif [[ -f "C:/secure/myprogress-release.jks" ]]; then
      export ANDROID_KEYSTORE_PATH="C:/secure/myprogress-release.jks"
    fi
  fi

  if [[ -z "${ANDROID_KEYSTORE_PASSWORD:-}" || -z "${ANDROID_KEY_PASSWORD:-}" ]]; then
    DPAPI_FILE="C:/secure/myprogress-upload-password.dpapi"
    if [[ -f "$DPAPI_FILE" ]] && command -v powershell.exe >/dev/null 2>&1; then
      PASSWORD="$(powershell.exe -NoProfile -Command '$p=(Get-Content -Raw "C:\secure\myprogress-upload-password.dpapi").Trim(); $s=ConvertTo-SecureString -String $p; [Net.NetworkCredential]::new("", $s).Password' | tr -d '\r')"
      export ANDROID_KEYSTORE_PASSWORD="$PASSWORD"
      export ANDROID_KEY_PASSWORD="$PASSWORD"
    fi
  fi

  DPAPI_FILE="C:/secure/myprogress-upload-password.dpapi"
  if [[ -f "$DPAPI_FILE" ]] && command -v powershell.exe >/dev/null 2>&1; then
    PASSWORD="$(powershell.exe -NoProfile -Command '$p=(Get-Content -Raw "C:\secure\myprogress-upload-password.dpapi").Trim(); $s=ConvertTo-SecureString -String $p; [Net.NetworkCredential]::new("", $s).Password' | tr -d '\r')"
    if [[ -n "$PASSWORD" ]]; then
      export ANDROID_KEYSTORE_PASSWORD="$PASSWORD"
      export ANDROID_KEY_PASSWORD="$PASSWORD"
      echo "Using saved keystore password."
    fi
  fi

  export ANDROID_KEY_ALIAS="${ANDROID_KEY_ALIAS:-upload}"
  for var in ANDROID_KEYSTORE_PATH ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD; do
    [[ -n "${!var:-}" ]] || { echo "Missing release signing variable: $var"; exit 1; }
  done
  [[ -f "$ANDROID_KEYSTORE_PATH" ]] || { echo "Keystore not found: $ANDROID_KEYSTORE_PATH"; exit 1; }
  echo "Signing config -> keystore: $ANDROID_KEYSTORE_PATH | alias: $ANDROID_KEY_ALIAS"

  if [[ -t 0 ]] && [[ "${ANDROID_KEYSTORE_PASSWORD:-}" == "" ]]; then
    read -r -s -p "Enter keystore password: " MANUAL_KEYSTORE_PASSWORD
    echo
    read -r -s -p "Enter key password (press Enter to use same): " MANUAL_KEY_PASSWORD
    echo
    export ANDROID_KEYSTORE_PASSWORD="${MANUAL_KEYSTORE_PASSWORD%$'\r'}"
    [[ -z "$MANUAL_KEY_PASSWORD" ]] && MANUAL_KEY_PASSWORD="$MANUAL_KEYSTORE_PASSWORD"
    export ANDROID_KEY_PASSWORD="${MANUAL_KEY_PASSWORD%$'\r'}"

    keytool -list -keystore "$ANDROID_KEYSTORE_PATH" -storepass "$ANDROID_KEYSTORE_PASSWORD" -alias "$ANDROID_KEY_ALIAS" >/dev/null 2>&1 || {
      echo "Keystore password or alias is incorrect."
      exit 1
    }
  fi

  if [[ -x "$SCRIPT_DIR/android/gradlew" ]]; then
    (cd "$SCRIPT_DIR/android" && ./gradlew --stop >/dev/null 2>&1 || true)
  fi
  if [[ -d "$SCRIPT_DIR/build/app/intermediates/lint-cache" ]]; then
    echo "Lint cache is locked by another process; leaving it untouched and continuing."
  fi

  flutter clean
  flutter pub get

  if [[ -x "$SCRIPT_DIR/android/gradlew" ]]; then
    (cd "$SCRIPT_DIR/android" && ./gradlew app:bundleRelease)
  else
    echo "Gradle wrapper not found: $SCRIPT_DIR/android/gradlew"
    exit 1
  fi

  BUNDLE="build/app/outputs/bundle/release/app-release.aab"
  [[ -f "$BUNDLE" ]] || { echo "App Bundle was not created: $BUNDLE"; exit 1; }
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
git add -A

if [[ "$PUSH_ONLY" == false ]]; then
  AAB="$SCRIPT_DIR/build/app/outputs/bundle/release/app-release.aab"
  if [[ -f "$AAB" ]]; then
    git add -f -- "$AAB"
    echo "Including release bundle: $AAB"
  fi
fi

if git diff --cached --quiet; then
  echo "No source changes to commit"
else
  git commit -m "$COMMIT_MSG" -m "Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
fi

git push -u origin "$BRANCH"

if [[ "$PUSH_ONLY" == false ]]; then
  AAB="$SCRIPT_DIR/build/app/outputs/bundle/release/app-release.aab"
  echo "Release App Bundle: $AAB"

  if [[ -n "${GOOGLE_PLAY_JSON_KEY:-}" ]]; then
    if command -v fastlane >/dev/null 2>&1; then
      fastlane supply \
        --json_key "$GOOGLE_PLAY_JSON_KEY" \
        --package_name "com.myprogress.student" \
        --aab "$AAB" \
        --track "$TRACK" \
        --release_status "$RELEASE_STATUS"
    else
      echo "fastlane is not installed; the AAB was built and Play upload was skipped."
      print_play_upload_steps "$AAB"
    fi
  else
    print_play_upload_steps "$AAB"
  fi
fi
echo "Pushed branch: $BRANCH"
