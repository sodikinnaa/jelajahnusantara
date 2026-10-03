#!/usr/bin/env bash
# Verifies manifest metadata (bundletool) and JAR signature (jarsigner/keytool)
# of a built Android App Bundle and fails on mismatch.
#
#   BUNDLETOOL_JAR=/path/bundletool-all.jar \
#     bash scripts/ci_verify_aab.sh <aab> <applicationId> <versionName> <versionCode> <certSha256>
#
# certSha256: lowercase hex, no colons (the upload key certificate).
set -euo pipefail

aab="$1" want_id="$2" want_name="$3" want_code="$4" want_cert="$5"
bt="${BUNDLETOOL_JAR:?BUNDLETOOL_JAR not set}"
if [[ ! "$want_cert" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Expected certificate SHA-256 must be 64 lowercase hex chars" >&2
  exit 1
fi

echo "bundletool: $(java -jar "$bt" version)"
manifest() { java -jar "$bt" dump manifest --bundle="$aab" --xpath="$1"; }
got_id="$(manifest /manifest/@package)"
got_code="$(manifest /manifest/@android:versionCode)"
got_name="$(manifest /manifest/@android:versionName)"
echo "package: name='$got_id' versionCode='$got_code' versionName='$got_name'"
if [[ "$got_id" != "$want_id" || "$got_code" != "$want_code" || "$got_name" != "$want_name" ]]; then
  echo "AAB metadata mismatch; expected name='$want_id' versionCode='$want_code' versionName='$want_name'" >&2
  exit 1
fi

verify="$(jarsigner -verify "$aab" 2>&1)"
# Not -strict: that rejects the (expected) self-signed upload certificate chain.
if ! grep -qx 'jar verified.' <<<"$verify" || grep -qi 'unsigned entries' <<<"$verify"; then
  echo "$verify" >&2
  echo "AAB JAR signature does not verify" >&2
  exit 1
fi
echo "jarsigner: jar verified."

certs="$(keytool -printcert -jarfile "$aab")"
grep -E '^(Signer #|Owner:|\s*SHA256:)' <<<"$certs"
if grep -q '^Signer #2' <<<"$certs"; then
  echo "AAB has more than one signer" >&2
  exit 1
fi
got="$(grep -m1 -E '^\s*SHA256:' <<<"$certs" | sed -E 's/^\s*SHA256:\s*//' | tr -d ':' | tr 'A-F' 'a-f')"
if [[ ! "$got" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Could not parse AAB signer certificate SHA-256 from keytool output" >&2
  exit 1
fi
if [[ "$got" != "$want_cert" ]]; then
  echo "AAB signer certificate $got does not match expected $want_cert" >&2
  exit 1
fi
echo "Signer certificate matches expected SHA-256 $want_cert"
