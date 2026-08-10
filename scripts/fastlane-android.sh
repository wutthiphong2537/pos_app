#!/usr/bin/env bash
# Run Android Fastlane with Homebrew Ruby 3.3 (not macOS system Ruby 2.6).
#
# Usage:
#   ./scripts/fastlane-android.sh distribute_dev
#   ./scripts/fastlane-android.sh next_build_number flavor:dev
#   ./scripts/fastlane-android.sh lanes

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_DIR="${ROOT_DIR}/android"

RUBY33_BIN="/opt/homebrew/opt/ruby@3.3/bin"
RUBY33_GEM_BIN="/opt/homebrew/lib/ruby/gems/3.3.0/bin"

if [[ ! -x "${RUBY33_BIN}/ruby" ]]; then
  echo "error: Ruby 3.3 not found at ${RUBY33_BIN}" >&2
  echo "Install with: brew install ruby@3.3" >&2
  exit 1
fi

export PATH="${RUBY33_BIN}:${RUBY33_GEM_BIN}:${PATH}"

cd "${ANDROID_DIR}"

if [[ ! -d vendor/bundle ]]; then
  echo "Installing gems into android/vendor/bundle ..."
  bundle install
fi

if [[ $# -eq 0 ]]; then
  exec bundle exec fastlane lanes
fi

exec bundle exec fastlane "$@"
