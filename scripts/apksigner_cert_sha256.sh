#!/usr/bin/env bash
# Reads `apksigner verify --verbose --print-certs` output on stdin and prints
# the single signer's certificate SHA-256 as 64 lowercase hex chars (no colons).
#
# Fails closed (exit 1, nothing on stdout) on: no certificate digest line,
# more than one signer, a digest line with an unrecognised label, or a
# malformed digest. Only labels observed in real apksigner output are accepted;
# see scripts/fixtures/apksigner/ and scripts/test_apksigner_cert_sha256.sh.
set -euo pipefail

fail() { echo "apksigner cert parser: $*" >&2; exit 1; }

# Verified labels for the certificate SHA-256 line:
#   legacy (build-tools <= 36): "Signer #<n> certificate SHA-256 digest: <hex>"
#   build-tools 37.0.0 (apksigner 0.9), v2-signed APK: "V2 Signer: certificate SHA-256 digest: <hex>"
legacy_re='^Signer #([0-9]+) certificate SHA-256 digest: (.*)$'
bt37_re='^V2 Signer: certificate SHA-256 digest: (.*)$'

digests=() signers=()
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%$'\r'}"
  if [[ "$line" =~ $legacy_re ]]; then
    signers+=("${BASH_REMATCH[1]}")
    digests+=("${BASH_REMATCH[2]}")
  elif [[ "$line" =~ $bt37_re ]]; then
    signers+=(1)
    digests+=("${BASH_REMATCH[1]}")
  elif [[ "$line" =~ [Cc]ertificate.*SHA-?256 && ! "$line" =~ ^(Verified|WARNING) ]]; then
    # Looks like a cert digest but in a format we have not verified: refuse to guess.
    fail "unrecognised certificate digest line: $line"
  fi
  if [[ "$line" =~ ^Number\ of\ signers:\ ([0-9]+)$ && "${BASH_REMATCH[1]}" != 1 ]]; then
    fail "expected exactly one signer, apksigner reports ${BASH_REMATCH[1]}"
  fi
  if [[ "$line" =~ ^Signer\ #([0-9]+) && "${BASH_REMATCH[1]}" != 1 ]]; then
    fail "expected exactly one signer, found Signer #${BASH_REMATCH[1]}"
  fi
done

(( ${#digests[@]} > 0 )) || fail "no certificate SHA-256 digest found"
(( ${#digests[@]} == 1 )) || fail "expected one certificate SHA-256 digest, found ${#digests[@]}"
[[ "${signers[0]}" == 1 ]] || fail "unexpected signer index ${signers[0]}"

raw="${digests[0]}"
# Accept plain hex or colon-separated byte pairs; either case.
if [[ "$raw" =~ ^[0-9A-Fa-f]{64}$ ]]; then
  hex="$raw"
elif [[ "$raw" =~ ^([0-9A-Fa-f]{2}:){31}[0-9A-Fa-f]{2}$ ]]; then
  hex="${raw//:/}"
else
  fail "malformed certificate SHA-256 digest: '$raw'"
fi
printf '%s\n' "${hex,,}"
