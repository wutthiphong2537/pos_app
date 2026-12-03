#!/usr/bin/env bash
# Bump Android versionCode in pubspec.yaml, commit it, then build + upload APK.
# Usage (from the repo root):
#   ./scripts/deploy_android_apk.sh              # flavor prd
#   ./scripts/deploy_android_apk.sh flavor:stg
#   SKIP_VERSION_COMMIT=1 ./scripts/deploy_android_apk.sh   # bump but do not git commit
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}"

read -r version_name build_number < <("${root}/scripts/bump_version_code.sh")
echo "Bumped version to ${version_name}+${build_number}"

if [[ "${SKIP_VERSION_COMMIT:-0}" != "1" ]]; then
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "error: not a git repository; cannot commit version bump" >&2
    exit 1
  fi
  git add pubspec.yaml
  if git diff --cached --quiet; then
    echo "error: pubspec.yaml version bump produced no staged change" >&2
    exit 1
  fi
  git commit -m "$(cat <<EOF
bump Android versionCode เป็น ${version_name}+${build_number} สำหรับ deploy

EOF
)"
  echo "Committed pubspec.yaml ${version_name}+${build_number}"
fi

echo "Cleaning Flutter build before release deploy (fvm flutter clean)"
fvm flutter clean

cd "${root}/android"
bundle exec fastlane android deploy build_number:"${build_number}" "$@"
