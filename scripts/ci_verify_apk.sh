#!/usr/bin/env bash
# Verifies package metadata and signature of a built APK with the Android SDK
# build-tools (aapt2 + apksigner) and fails on mismatch.
#
#   bash scripts/ci_verify_apk.sh <apk> <applicationId> <versionName> <versionCode> [certSha256]
#
# certSha256 (lowercase hex, no colons): if given, the single signer's
# certificate must match it (e.g. the upload key from the release keystore).
set -euo pipefail

apk="$1" want_id="$2" want_name="$3" want_code="$4" want_cert="${5:-}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:?ANDROID_HOME not set}}"
# Newest stable build-tools (skip -rc previews).
bt="$(ls -d "$sdk"/build-tools/* | grep -E '/[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)"
echo "build-tools: $bt"

badging="$("$bt/aapt2" dump badging "$apk")"
pkg_line="$(grep -m1 '^package:' <<<"$badging")"
echo "$pkg_line"
grep -m1 '^application-label:' <<<"$badging" || true
grep -E "^(sdkVersion|targetSdkVersion|uses-permission):" <<<"$badging" || true

expect="package: name='$want_id' versionCode='$want_code' versionName='$want_name'"
if [[ "$pkg_line" != "$expect"* ]]; then
  echo "APK metadata mismatch; expected prefix: $expect" >&2
  exit 1
fi

sig="$("$bt/apksigner" verify --verbose --print-certs "$apk")"
grep -E "Verified using|Number of signers|Signer( #[0-9]+|:) certificate (DN|SHA-256)" <<<"$sig" || true
if ! grep -qE 'Verified using v(2|3) scheme.*: true' <<<"$sig"; then
  echo "APK is not signed with APK Signature Scheme v2/v3" >&2
  exit 1
fi

if [[ -n "$want_cert" ]]; then
  if [[ ! "$want_cert" =~ ^[0-9a-f]{64}$ ]]; then
    echo "Expected certificate SHA-256 must be 64 lowercase hex chars" >&2
    exit 1
  fi
  # Fails closed on zero/multiple signers or unrecognised/malformed digest lines.
  got="$(bash "$(dirname "$0")/apksigner_cert_sha256.sh" <<<"$sig")"
  if [[ "$got" != "$want_cert" ]]; then
    echo "APK signer certificate $got does not match expected $want_cert" >&2
    exit 1
  fi
  echo "Signer certificate matches expected SHA-256 $want_cert"
fi
