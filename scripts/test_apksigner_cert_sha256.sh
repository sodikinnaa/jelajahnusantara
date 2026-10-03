#!/usr/bin/env bash
# Deterministic fixture tests for scripts/apksigner_cert_sha256.sh.
#
#   bash scripts/test_apksigner_cert_sha256.sh
#
# fixtures/apksigner/ok-*.txt   must parse to the digest in the sibling ok-*.sha256
# fixtures/apksigner/bad-*.txt  must be rejected (non-zero exit, empty stdout)
# Mutations of each ok-* fixture (case/colon/CRLF accepted; extra signer,
# duplicate, truncated, non-hex, mis-grouped, relabelled/unverified-scheme rejected) are derived
# in memory below.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
parser="$here/apksigner_cert_sha256.sh"
fx="$here/fixtures/apksigner"
pass=0 failed=0

expect_ok() { # name want <input
  local got
  if got="$(bash "$parser" 2>/dev/null)" && [[ "$got" == "$2" ]]; then
    pass=$((pass + 1))
  else
    echo "FAIL (expected $2, got '${got:-}'): $1" >&2
    failed=$((failed + 1))
  fi
}

expect_reject() { # name <input
  local got rc=0
  got="$(bash "$parser" 2>/dev/null)" || rc=$?
  if ((rc != 0)) && [[ -z "$got" ]]; then
    pass=$((pass + 1))
  else
    echo "FAIL (expected rejection, rc=$rc out='$got'): $1" >&2
    failed=$((failed + 1))
  fi
}

shopt -s nullglob
ok_files=("$fx"/ok-*.txt)
bad_files=("$fx"/bad-*.txt)
((${#ok_files[@]} > 0 && ${#bad_files[@]} > 0)) || { echo "fixtures missing in $fx" >&2; exit 1; }

d256='SHA-256 digest: '
for f in "${ok_files[@]}"; do
  n="$(basename "$f" .txt)"
  want="$(tr -d '[:space:]' <"${f%.txt}.sha256")"
  [[ "$want" =~ ^[0-9a-f]{64}$ ]] || { echo "bad expectation file for $n" >&2; exit 1; }
  src="$(cat "$f")"
  # Line carrying the certificate digest; mutations below rewrite only that line.
  cert_line="$(grep -F "certificate $d256$want" "$f")"
  [[ -n "$cert_line" ]] || { echo "no certificate digest line in $n" >&2; exit 1; }
  other="$(rev <<<"$want")"
  upper_colon="$(tr 'a-f' 'A-F' <<<"$want" | sed -E 's/(..)/\1:/g; s/:$//')"

  expect_ok "$n" "$want" <"$f"
  expect_ok "$n+uppercase-colons" "$want" <<<"${src/"$want"/"$upper_colon"}"
  expect_ok "$n+crlf" "$want" < <(sed 's/$/\r/' "$f")

  expect_reject "$n+second-signer" <<<"$src"$'\n'"Signer #2 certificate $d256$other"
  expect_reject "$n+second-digest-same-label" <<<"$src"$'\n'"${cert_line/"$want"/"$other"}"
  expect_reject "$n+duplicate-digest" <<<"$src"$'\n'"$cert_line"
  expect_reject "$n+unverified-v3-label" < <(grep -v -F "$cert_line" "$f"; echo "V3 Signer: certificate $d256$want")
  expect_reject "$n+signer-count-2" <<<"${src/Number of signers: 1/Number of signers: 2}"$'\n'"Number of signers: 2"
  expect_reject "$n+truncated" <<<"${src/"$want"/"${want:0:63}"}"
  expect_reject "$n+non-hex" <<<"${src/"$want"/"${want:0:62}zz"}"
  expect_reject "$n+colons-misgrouped" <<<"${src/"$want"/"$(sed -E 's/(....)/\1:/g; s/:$//' <<<"$want")"}"
  expect_reject "$n+empty-digest" <<<"${src/"$want"/}"
  expect_reject "$n+unknown-label" <<<"${src/certificate SHA-256 digest/certificate SHA256 digest}"
  expect_reject "$n+digest-removed" < <(grep -v -F "$cert_line" "$f")
done

for f in "${bad_files[@]}"; do
  expect_reject "$(basename "$f" .txt)" <"$f"
done
expect_reject "empty-input" </dev/null

echo "apksigner cert parser tests: $pass passed, $failed failed"
((failed == 0))
