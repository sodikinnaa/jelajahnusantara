#!/usr/bin/env bash
# Quality gates shared by CI (.github/workflows/*.yml) and local runs.
# Fails if: lockfile drifts, generated code / web worker is stale, the
# committed sqlite3.wasm differs from the pinned official build, formatting,
# analyzer issues (infos included), or any test fails.
#
#   bash scripts/ci_check.sh            # uses `flutter`/`dart` from PATH
#   FLUTTER_ROOT=/path/to/flutter bash scripts/ci_check.sh
set -euo pipefail

cd "$(dirname "$0")/.."
if [[ -n "${FLUTTER_ROOT:-}" ]]; then
  export PATH="$FLUTTER_ROOT/bin:$PATH"
fi

# Official sqlite3.dart release asset (sqlite3-2.9.4/sqlite3.wasm); digest read
# from the GitHub release asset metadata. Must match web/web_runtime_assets.json.
SQLITE3_WASM_SHA256=922a76b182b6af69b030c8e2fdd3283ecc8e827248b20e4b1f3f3db170b52117

step() { printf '\n== %s\n' "$*"; }

step "flutter --version"
flutter --version

step "pub get (lockfile enforced)"
flutter pub get --enforce-lockfile

step "sqlite3.wasm checksum"
echo "$SQLITE3_WASM_SHA256  web/sqlite3.wasm" | sha256sum -c -

step "drift codegen is up to date"
before="$(sha256sum lib/data/db/app_database.g.dart)"
# --force-jit: AOT build script fails with "dart compile does not support
# build hooks" (hooks/jni/objective_c transitive deps) on Dart 3.10.
dart run build_runner build --force-jit --delete-conflicting-outputs
after="$(sha256sum lib/data/db/app_database.g.dart)"
[[ "$before" == "$after" ]] || { echo "app_database.g.dart is stale; commit the regenerated file" >&2; exit 1; }

step "drift web worker is up to date"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
dart compile js -O4 web/drift_worker.dart -o "$tmp/drift_worker.js"
cmp "$tmp/drift_worker.js" web/drift_worker.js

step "format"
dart format --output=none --set-exit-if-changed lib test web/drift_worker.dart

step "analyze"
flutter analyze --fatal-infos

step "test"
flutter test

step "OK"
