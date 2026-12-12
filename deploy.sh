#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PUSH_ONLY=false
if [[ "${1:-}" == "--push-only" ]]; then
  PUSH_ONLY=true
  shift
fi
COMMIT_MSG="${1:-Auto-deploy: MyProgress update $(date +'%Y-%m-%d %H:%M:%S')}"
PLAY_TRACK="${PLAY_TRACK:-Internal testing}"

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
  for var in ANDROID_KEYSTORE_PATH ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD; do
    [[ -n "${!var:-}" ]] || { echo "Missing release signing variable: $var"; exit 1; }
  done
  [[ -f "$ANDROID_KEYSTORE_PATH" ]] || { echo "Keystore not found: $ANDROID_KEYSTORE_PATH"; exit 1; }

  flutter build appbundle --release
  BUNDLE="build/app/outputs/bundle/release/app-release.aab"
  [[ -f "$BUNDLE" ]] || { echo "App Bundle was not created: $BUNDLE"; exit 1; }
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
git add -A
if git diff --cached --quiet; then
  echo "No source changes to commit"
else
  git commit -m "$COMMIT_MSG" -m "Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
fi

git push -u origin "$BRANCH"

if [[ "$PUSH_ONLY" == false ]]; then
  echo "Release App Bundle: $SCRIPT_DIR/build/app/outputs/bundle/release/app-release.aab"
  print_play_upload_steps "$SCRIPT_DIR/build/app/outputs/bundle/release/app-release.aab"
fi
echo "Pushed branch: $BRANCH"
