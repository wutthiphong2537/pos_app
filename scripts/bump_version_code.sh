#!/usr/bin/env bash
# Increment the +build number (Android versionCode) in the root pubspec.yaml.
# Prints: VERSION_NAME BUILD_NUMBER  (e.g. 1.0.0 2)
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
pubspec="${root}/pubspec.yaml"

if [[ ! -f "${pubspec}" ]]; then
  echo "error: pubspec.yaml not found at ${pubspec}" >&2
  exit 1
fi

python3 - "${pubspec}" <<'PY'
import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
match = re.search(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+(\d+)\s*$", text, re.M)
if not match:
    print("error: could not find version: x.y.z+N in pubspec.yaml", file=sys.stderr)
    sys.exit(1)

name, build = match.group(1), int(match.group(2))
new_build = build + 1
new_line = f"version: {name}+{new_build}"
updated = re.sub(
    r"^version:\s*[0-9]+\.[0-9]+\.[0-9]+\+\d+\s*$",
    new_line,
    text,
    count=1,
    flags=re.M,
)
path.write_text(updated, encoding="utf-8")
print(f"{name} {new_build}")
PY
