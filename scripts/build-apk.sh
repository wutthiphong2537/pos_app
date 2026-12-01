#!/usr/bin/env bash
# Builds a Flutter APK using --dart-define (and related args) from .vscode/launch.json.
# Release builds are signed with upload-keystore.jks via android/key.properties.
#
# Usage:
#   ./scripts/build-apk.sh [flavor] [build-mode] [build-number]
#   bash scripts/build-apk.sh …   # do not use `sh` — needs bash

# `sh scripts/build-apk.sh` ignores the shebang. On macOS /bin/sh is often
# bash in POSIX mode (BASH_VERSION set, but no process substitution / arrays).
if [ "${_BUILD_APK_BASH_REEXEC:-}" != 1 ]; then
  _BUILD_APK_BASH_REEXEC=1 exec /usr/bin/env bash "$0" "$@"
fi
#
# Examples:
#   ./scripts/build-apk.sh              # flavor=dev, mode=release (upload keystore)
#   ./scripts/build-apk.sh stg          # flavor=stg, mode from launch.json (profile)
#   ./scripts/build-apk.sh prd release
#   ./scripts/build-apk.sh stg profile
#   ./scripts/build-apk.sh dev release 42
#   BUILD_NUMBER=42 ./scripts/build-apk.sh dev release
#
# Requires for release:
#   ./upload-keystore.jks
#   ./keystore-key.text   # lines: "alias: …" and "password: …"
#
# launch.json ${env:VAR} placeholders are expanded from the current environment.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAUNCH_JSON="${ROOT_DIR}/.vscode/launch.json"
KEYSTORE_FILE="${ROOT_DIR}/upload-keystore.jks"
KEYSTORE_CREDS="${ROOT_DIR}/keystore-key.text"
KEY_PROPERTIES="${ROOT_DIR}/android/key.properties"
FLAVOR="${1:-dev}"
BUILD_MODE_OVERRIDE="${2:-}"
BUILD_NUMBER="${BUILD_NUMBER:-${3:-}}"

if [[ ! -f "${LAUNCH_JSON}" ]]; then
  echo "error: launch.json not found at ${LAUNCH_JSON}" >&2
  exit 1
fi

# Parse matching launch config: program, args, flutterMode (JSON on stdout).
parse_launch_config() {
  local flavor="$1"
  python3 - "${LAUNCH_JSON}" "${flavor}" <<'PY'
import json, re, sys

path, flavor = sys.argv[1], sys.argv[2]
raw = open(path, encoding="utf-8").read()
# Strip // line comments (JSONC)
raw = re.sub(r"(?m)^\s*//.*$", "", raw)
# Strip trailing commas before } or ]
raw = re.sub(r",(\s*[}\]])", r"\1", raw)
data = json.loads(raw)

configs = data.get("configurations") or []
match = next((c for c in configs if c.get("name") == flavor), None)
if match is None:
    names = ", ".join(c.get("name", "?") for c in configs)
    print(f"error: no launch configuration named '{flavor}'. Available: {names}", file=sys.stderr)
    sys.exit(1)

program = match.get("program") or f"lib/main_{flavor}.dart"
args = match.get("args") or []
flutter_mode = match.get("flutterMode") or "release"

print(json.dumps({"program": program, "args": args, "flutterMode": flutter_mode}))
PY
}

expand_env_placeholders() {
  # Expand ${env:VAR} → value of $VAR (empty if unset)
  local value="$1"
  while [[ "${value}" =~ \$\{env:([A-Za-z_][A-Za-z0-9_]*)\} ]]; do
    local var_name="${BASH_REMATCH[1]}"
    local var_value="${!var_name-}"
    value="${value//\$\{env:${var_name}\}/${var_value}}"
  done
  printf '%s' "${value}"
}

# Write android/key.properties from upload-keystore.jks + keystore-key.text.
# If either file is missing, skip and let Gradle fall back to debug signing.
prepare_release_signing() {
  if [[ ! -f "${KEYSTORE_FILE}" ]]; then
    echo "warning: upload keystore not found at ${KEYSTORE_FILE}" >&2
    echo "warning: release APK will be signed with the debug keystore" >&2
    rm -f "${KEY_PROPERTIES}"
    return 0
  fi
  if [[ ! -f "${KEYSTORE_CREDS}" ]]; then
    echo "warning: keystore credentials not found at ${KEYSTORE_CREDS}" >&2
    echo "warning: release APK will be signed with the debug keystore" >&2
    rm -f "${KEY_PROPERTIES}"
    return 0
  fi

  local key_alias key_password
  key_alias="$(sed -n 's/^[[:space:]]*alias:[[:space:]]*//p' "${KEYSTORE_CREDS}" | head -n1)"
  key_password="$(sed -n 's/^[[:space:]]*password:[[:space:]]*//p' "${KEYSTORE_CREDS}" | head -n1)"

  if [[ -z "${key_alias}" || -z "${key_password}" ]]; then
    echo "warning: could not parse alias/password from ${KEYSTORE_CREDS}" >&2
    echo "warning: release APK will be signed with the debug keystore" >&2
    rm -f "${KEY_PROPERTIES}"
    return 0
  fi

  # storeFile is resolved relative to android/app/
  cat > "${KEY_PROPERTIES}" <<EOF
storePassword=${key_password}
keyPassword=${key_password}
keyAlias=${key_alias}
storeFile=../../upload-keystore.jks
EOF

  echo "Release signing: ${KEYSTORE_FILE} (alias=${key_alias})"
}

CONFIG_JSON="$(parse_launch_config "${FLAVOR}")"
PROGRAM="$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["program"])' "${CONFIG_JSON}")"
FLUTTER_MODE="$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["flutterMode"])' "${CONFIG_JSON}")"
BUILD_MODE="${BUILD_MODE_OVERRIDE:-${FLUTTER_MODE}}"

case "${BUILD_MODE}" in
  debug|profile|release) ;;
  *)
    echo "error: invalid build mode '${BUILD_MODE}'. Use debug, profile, or release." >&2
    exit 1
    ;;
esac

# Collect launch.json args, expanding env placeholders; skip --flavor (passed explicitly).
ARGS=()
skip_next=0
while IFS= read -r arg; do
  [[ -z "${arg}" ]] && continue
  if [[ "${skip_next}" -eq 1 ]]; then
    skip_next=0
    continue
  fi
  if [[ "${arg}" == "--flavor" ]]; then
    skip_next=1
    continue
  fi
  if [[ "${arg}" == --flavor=* ]]; then
    continue
  fi
  expanded="$(expand_env_placeholders "${arg}")"
  if [[ "${expanded}" =~ ^--dart-define=.+=$ ]]; then
    echo "warning: empty dart-define value: ${expanded}" >&2
  fi
  ARGS+=("${expanded}")
done < <(
  python3 -c 'import json,sys
for a in json.loads(sys.argv[1])["args"]:
    print(a)
' "${CONFIG_JSON}"
)

cd "${ROOT_DIR}"

if [[ "${BUILD_MODE}" == "release" ]]; then
  prepare_release_signing
fi

echo "Building APK"
echo "  flavor:     ${FLAVOR}"
echo "  mode:       ${BUILD_MODE}"
echo "  target:     ${PROGRAM}"
echo "  build-no:   ${BUILD_NUMBER:-"(from pubspec)"}"
echo "  dart-defs:  ${ARGS[*]}"
echo

BUILD_CMD=(
  fvm flutter build apk
  --flavor "${FLAVOR}"
  --target "${PROGRAM}"
  "--${BUILD_MODE}"
  "${ARGS[@]}"
)

if [[ -n "${BUILD_NUMBER}" ]]; then
  if [[ ! "${BUILD_NUMBER}" =~ ^[0-9]+$ ]]; then
    echo "error: build number must be a positive integer, got '${BUILD_NUMBER}'" >&2
    exit 1
  fi
  BUILD_CMD+=(--build-number "${BUILD_NUMBER}")
fi

printf '+ %q' "${BUILD_CMD[0]}"
printf ' %q' "${BUILD_CMD[@]:1}"
printf '\n\n'

"${BUILD_CMD[@]}"

APK_DIR="${ROOT_DIR}/build/app/outputs/flutter-apk"
echo
echo "Done. APK output under: ${APK_DIR}"
ls -la "${APK_DIR}"/*.apk 2>/dev/null || true
