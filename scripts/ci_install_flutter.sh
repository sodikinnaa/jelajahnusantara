#!/usr/bin/env bash
# Installs the pinned Flutter SDK from the official repository and verifies
# the tag resolves to the expected commit (same revision as .metadata).
# Prints the SDK path; in GitHub Actions also exports FLUTTER_ROOT and PATH.
#
#   bash scripts/ci_install_flutter.sh [install_dir]
set -euo pipefail

FLUTTER_VERSION=3.38.7
FLUTTER_COMMIT=3b62efc2a3da49882f43c372e0bc53daef7295a6

dest="${1:-${RUNNER_TOOL_CACHE:-$HOME}/flutter-$FLUTTER_VERSION}"

if [[ ! -x "$dest/bin/flutter" ]]; then
  git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$dest"
fi

actual="$(git -C "$dest" rev-parse HEAD)"
if [[ "$actual" != "$FLUTTER_COMMIT" ]]; then
  echo "Flutter $FLUTTER_VERSION resolved to $actual, expected $FLUTTER_COMMIT" >&2
  exit 1
fi

export PATH="$dest/bin:$PATH"
flutter config --no-analytics >/dev/null
dart --disable-analytics >/dev/null
flutter --version

if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "FLUTTER_ROOT=$dest" >>"$GITHUB_ENV"
  echo "$dest/bin" >>"$GITHUB_PATH"
fi
echo "$dest"
