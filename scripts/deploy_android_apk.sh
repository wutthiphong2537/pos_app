#!/usr/bin/env bash
# Build a release APK with Fastlane and upload it to Firebase Storage.
# Usage (from the repo root):
#   ./scripts/deploy_android_apk.sh              # flavor prd
#   ./scripts/deploy_android_apk.sh flavor:stg
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root/android"
bundle exec fastlane android deploy "$@"
